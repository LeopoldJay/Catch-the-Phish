# Plan de développement — Catch the Phish (escape game phishing co-op, Flutter)

> Soutenance le **30/11/2026**.

## Concept en une phrase

Deux joueurs, deux téléphones, un seul objectif. Le **Joueur A** (l'Analyste) reçoit des emails dans une boîte de réception simulée. Le **Joueur B** (l'Agent Sécurité) détient le référentiel légitime du jour : domaines officiels, annuaire, procédures, signaux d'alerte. Ils se parlent **à voix haute**, dans la même pièce, pour décider de chaque email : Accepter, Rejeter ou Signaler. Ils jouent sous quota et sous timer, façon *Papers, Please*.

Le découplage de l'information est le moteur du jeu : A voit l'email, B voit le référentiel, et aucun des deux ne peut décider seul.

---

## 1. Décisions actées

| Sujet | Décision |
|---|---|
| Synchro réseau | **Aucune** entre les deux téléphones : pas de WebSocket ni de salon. La communication est orale. |
| Démarrage | Écran local sur chaque téléphone : choix du rôle, puis choix du même scénario (sans code de session). Un **code de version** (ex. « tutoriel · v1 ») s'affiche sur les deux écrans et se vérifie à l'oral au top départ. |
| Backend | **Supabase** (Postgres et API générée automatiquement), accepté par l'UE. Pas de code serveur maison. |
| Plateformes | **Android et iOS natifs**. Il y a un Android et un iPhone pour les tests, et un Mac pour compiler iOS avec un Apple ID gratuit (l'app expire au bout de 7 jours). Linux desktop sert au développement. |
| Corrigé | Embarqué sur le téléphone de A (`expected_decision`, `explanation`…) et **jamais affiché avant la décision**. Un joueur qui inspecte le trafic réseau pourrait tricher : on l'assume comme limite dans le rapport. |
| Feedback | **Après chaque email**, avec le timer en pause, plus un récapitulatif en fin de journée. |
| Référentiel de B | **Change à chaque journée** (règles du jour). B n'a jamais besoin de savoir quel email A regarde. |
| Données joueurs | Un **pseudo**, utilisé **seulement pour l'analyse**. Il n'est jamais relu par l'app : les résultats sont en écriture seule. |

### Conséquences sur l'architecture
- **Tout l'état de la partie vit sur le téléphone de A** : décisions, score, envoi du résultat. Celui de B sert de lecteur du référentiel du jour, et le timer de B est seulement indicatif.
- Le réseau ne sert qu'à deux moments : **au chargement du scénario** et **à l'envoi du résultat**. La partie elle-même tourne entièrement en local.

```mermaid
flowchart LR
    subgraph A [Téléphone A - Analyste]
        UIA[Boîte mail + décisions + score]
    end
    subgraph B [Téléphone B - Agent Sécurité]
        UIB[Référentiel du jour]
    end
    subgraph S [Supabase]
        SA[(scenario_analyste)]
        SB[(scenario_agent)]
        R[(resultats_parties)]
    end
    SA -- lecture --> UIA
    SB -- lecture --> UIB
    UIA -- insertion seule --> R
    A <-. oral .-> B
```

---

## 2. Stack technique

- **Client** : Flutter, `flutter_riverpod`, `go_router`, `supabase_flutter`, `freezed` avec `json_serializable`.
- **Serveur** : Supabase, projet en **région UE**. Trois tables :
  - `scenario_analyste` : la part de A (emails et corrigé) ;
  - `scenario_agent` : la part de B (référentiel du jour) ;
  - `resultats_parties` : les résultats envoyés en fin de partie.
- **Contenu** : les scénarios sont **rédigés en JSON dans le repo** (une part A et une part B par scénario). Ils sont versionnés, relus et validés par des tests, puis publiés vers Supabase. Les mêmes fichiers servent de **copie embarquée hors-ligne** dans l'app.
- **Clés** : seule la clé publishable Supabase est utilisée côté client, et aucune clé n'est commitée dans le repo.

---

## 3. Modèle de données (v2)

```
AnalystScenario  (part de A — table scenario_analyste)
 ├─ id, version, title, difficulty, required_quota, time_limit_seconds
 └─ emails[]
     ├─ id, sender {name, address}, subject, body, attachments[], links[]
     ├─ category          (typosquatting, usurpation RH, pièce jointe piégée…)
     ├─ visible_clues[]
     ├─ expected_decision (accept | reject | report)       ┐
     ├─ explanation                                         │ corrigé : jamais
     ├─ business_consequence (si faux positif)              │ affiché avant
     └─ referential_rule_ids[] (règles de B concernées)     ┘ la décision

AgentScenario  (part de B — table scenario_agent)
 ├─ id, version, title
 └─ referential
     ├─ official_domains[]
     ├─ contacts[] {name, role, email, phone?}
     ├─ procedures[] {id, text}       ex. P1 « La DSI ne demande jamais de mot de passe par email »
     └─ warning_signals[] {id, text}  ex. S1 « Pièce jointe à double extension »

ResultatPartie  (table resultats_parties, insertion seule)
 ├─ id (UUID généré côté client), pseudo, scenario_id, scenario_version, app_version
 ├─ played_at, duration_seconds, score, quota_reached, timer_expired
 └─ decisions[] {email_id, decision_taken, expected_decision, decision_time_ms}
```

- **Versioning** : la clé est `(id, version)` et `status` vaut `draft` ou `published`. Une version publiée n'est plus jamais modifiée : on en publie une nouvelle. Les résultats pointent vers `(scenario_id, scenario_version)`.
- `etait_correcte` n'est plus stocké. On le calcule en comparant `decision_taken` à `expected_decision`.

### Matrice de score (à affiner en playtest)
| Email | Décision | Points |
|---|---|---|
| Phishing | Signaler | +2 |
| Phishing | Rejeter | +1 (« bloqué, mais la sécurité n'est pas prévenue ») |
| Phishing | Accepter | −2 |
| Légitime | Accepter | +1 |
| Légitime | Rejeter ou Signaler | −1, avec affichage de `business_consequence` (faux positif) |
| — | Rapidité | Bonus |

---

## 4. Boucle de jeu

1. Un email arrive dans la boîte de A. Le timer local tourne : il est calculé à partir de l'heure de début, en déduisant les pauses.
2. A décrit à voix haute ce qu'il voit : expéditeur, sujet, liens, pièces jointes.
3. B consulte le référentiel du jour, puis confirme ou infirme la légitimité de l'email.
4. A saisit la décision commune : **Accepter / Rejeter / Signaler**.
5. **Feedback immédiat**, timer en pause : bonne ou mauvaise décision, `explanation`, et règles de B concernées (« la règle P1 permettait de le repérer »). En cas de faux positif, la conséquence métier s'affiche.
6. La journée se poursuit jusqu'au quota ou jusqu'à la fin du timer.
7. **Fin de journée** : récapitulatif (score, quota, erreurs par catégorie), puis envoi du résultat.

---

## 5. Hors-ligne

- **Chargement** : d'abord Supabase (délai de 5 s), sinon la copie embarquée. La provenance s'affiche (« hors-ligne »). Un cache local de la dernière version téléchargée pourra être ajouté.
- **Envoi du résultat** : une file d'attente locale persistée (outbox). L'UUID est généré côté client, et un conflit de clé est traité comme un succès. Un nouvel essai a lieu au lancement suivant.
- **Timer** : calculé à partir de l'heure de début. Une mise en arrière-plan (appel entrant, par exemple) ne le fausse donc pas. La reprise d'une partie interrompue est hors MVP.

## 6. Tester à deux pendant le développement

- **Rôle B en desktop Linux** et **rôle A sur le téléphone Android** (ou l'émulateur), en même temps.
- **Vue « split » de debug** (build debug uniquement) : les deux rôles côte à côte, pratique pour vérifier le contenu.
- **Tests unitaires** :
  - la validation des scénarios (ids uniques, règles citées présentes chez B, absence d'emails dans la part de B) ;
  - le score ;
  - la file d'attente d'envoi.
- **Tests de widgets** sur les parcours de A et de B, qui vérifient notamment que le corrigé n'est jamais affiché avant la décision.

---

## 7. Périmètre

### MVP
- Journée 0 (tutoriel, 4 ou 5 emails, sans timer) et 2 journées de 6 à 8 emails, chacune avec son référentiel B
- Accueil : consentement et pseudo côté A, choix du rôle, choix du scénario, code de version
- A : liste des emails, détail, Accepter / Rejeter / Signaler, **feedback après chaque email**, timer, quota, récapitulatif de fin de journée
- B : référentiel du jour en onglets, recherche, nouveautés du jour mises en évidence
- Score testé, envoi via la file d'attente, copie embarquée
- Android et iOS

### À couper en priorité si ça dérape (dans cet ordre)
1. La journée 2 (garder le tutoriel et la journée 1)
2. Le build iOS natif (repli : Flutter web ouvert dans Safari sur l'iPhone)
3. La recherche dans le référentiel de B (une liste simple suffit)
4. Le récapitulatif détaillé de fin de journée (garder seulement le score)
5. La vue split de debug

### Bonus après le MVP (si le temps le permet)
Journée 3, courte narration entre les journées (conséquences métier), mode révision des erreurs, animations et sons, déblocage progressif des niveaux.

**À ne jamais couper** : le feedback après chaque email, qui est le cœur pédagogique, et le tutoriel.

Répartition naturelle du travail :
- **P1** : la boucle de A (boîte mail, décisions, feedback, score) ;
- **P2** : l'écran de B, le contenu et Supabase.

---

## 8. Pédagogie, analyse, accessibilité, éthique

- **Analyse des résultats** :
  - vues SQL : taux d'erreur par catégorie, temps moyen de décision, taux de faux positifs ;
  - export CSV ;
  - analyse **descriptive** seulement, car l'échantillon est petit ;
  - pour montrer un effet pédagogique, un **mini-questionnaire avant et après** la partie (Google Forms), relié par le même pseudo.
- **Accessibilité** :
  - respecter la taille de texte du système ;
  - ne jamais coder une décision uniquement par la couleur (ajouter icône et texte) ;
  - contrastes AA et libellés lisibles par les lecteurs d'écran sur les actions ;
  - une option « timer désactivé ou allongé ».
- **Éthique du contenu** :
  - entreprise fictive (**Nordaxis**) et domaines en `.example`, un nom de domaine réservé ;
  - aucune marque ni aucun logo réels, aucun lien cliquable vers l'extérieur ;
  - un ton bienveillant dans le feedback ;
  - une relecture par une personne du domaine sécurité, pour éviter les clichés du type « une faute d'orthographe = phishing ».
- **RGPD** (le pseudo est une donnée personnelle) :
  - un écran d'information et de consentement avant la première partie : finalité, données collectées, durée de conservation, contact ;
  - un message « n'utilisez pas votre vrai nom », et la possibilité de refuser (on joue alors sans envoi du résultat) ;
  - l'hébergement en UE ;
  - une durée de conservation fixée (suppression le 31/12/2026, par exemple) ;
  - la suppression sur demande à partir du pseudo ;
  - l'encadrant prévenu avant les playtests extérieurs.

## 9. Limites assumées

- Pas d'anti-triche : le corrigé est sur le téléphone de A, et la séparation A/B se fait côté client.
- Pas de synchro de progression : la partie repose sur la discipline orale du binôme, épaulée par le code de version.
- Insertion anonyme des résultats : du spam reste possible, limité par les contraintes `CHECK`.
