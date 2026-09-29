# PLAN.md — Jeu sérieux co-op sur le phishing (M1)

> Plan de référence du projet. Soutenance le **30 novembre 2026**.
> Les passages marqués `<!-- ? -->` ont été reconstruits à partir d'une copie tronquée : à vérifier.

## 0. Invariants (à respecter dans tout le code et la doc)

- **Aucune synchro temps réel** entre les deux téléphones. Les joueurs se parlent à l'oral.
- **Tout l'état de la partie vit sur le téléphone de A** (décisions, score, timer, envoi du résultat). Le téléphone de B est un lecteur de référentiel ; son timer est indicatif.
- **La séparation des rôles est côté client, pas une garantie de sécurité.** Ne jamais écrire le contraire dans la doc.
- **La clé `service_role` / secret Supabase n'apparaît jamais dans l'app ni dans le repo.** Uniquement dans un `.env` ignoré par git, pour le script d'envoi des scénarios.
- **Les scénarios s'éditent en JSON dans le repo**, jamais dans le dashboard Supabase. Une version publiée est immuable.
- **Le jeu doit tourner hors-ligne** : Supabase → cache local → scénario embarqué.
- **À ne jamais couper** : le feedback après chaque email (cœur pédagogique) et le tutoriel.
- **Chaque morceau de code a un propriétaire** capable de l'expliquer en soutenance.

---

## 1. Décisions actées

| Sujet | Décision |
|---|---|
| Backend | Supabase (accepté par l'UE), pas de code serveur maison |
| Plateformes | Android et iOS en natif. Un Android et un iPhone réels, un Mac disponible pour compiler iOS (Apple ID gratuit) |
| Échéance | Soutenance le 30/11/2026, soit ~9 semaines. Temps hebdo inconnu, l'IA sert à accélérer |
| Corrigé | Sur le téléphone de A (hors-ligne possible), masqué jusqu'à la décision. Triche possible, assumée comme limite dans le rapport <!-- ? --> |
| Feedback | Après chaque email <!-- ? suite tronquée --> |
| Données joueurs | Un pseudo, utilisé seulement pour l'analyse des résultats. Résultats en écriture seule <!-- ? --> |
| Référentiel de B | Change à chaque journée (règles du jour, contacts, nouveautés) <!-- ? --> |

### Verdicts

- **Pas de synchro temps réel : validée.** Un WebSocket n'apporte rien. Comme le référentiel de B est propre à la journée et ne dépend pas de l'email en cours, B n'a jamais besoin de savoir ce que traite A <!-- ? -->, donc pas de problème de désynchro. À assumer dans le rapport.
- **Choix du rôle en local : validé pour l'UX**, mais aucune sécurité (rôle auto-déclaré).
  - Risque : A et B chargent deux versions différentes d'un même scénario (cache ancien, contenu modifié).
  - Parade : afficher un **code de version court** sur les deux écrans (ex. `J2 · v3 · K7F`), vérifié à l'oral au top départ.
- **Supabase : validé, avec deux ajustements.**
  - Pas de schéma relationnel pour les emails : **un document JSONB par scénario et par rôle**.
  - Scénarios rédigés en JSON dans le repo (versionnés, validés par un test Dart qui les parse avec les modèles `freezed`) <!-- ? -->, puis poussés vers Supabase par un script.
- **Contradiction à corriger dans les docs** : `CLAUDE.md` affirme que chaque rôle n'a accès qu'à ses données <!-- ? formulation exacte tronquée -->, alors que §6 de l'ancien plan accepte qu'un joueur puisse voir les deux JSON. Formulation juste : *la séparation est côté client (chaque rôle ne requête que sa table), ce n'est pas une garantie de sécurité ; le corrigé est sur le téléphone de A, masqué jusqu'à la décision.*

---

## 2. Faisabilité et périmètre

Le périmètre complet ne tient pas en 9 semaines. Le MVP tient si le périmètre est tenu et que le contenu avance en parallèle <!-- ? -->.

L'IA accélère fortement : squelette, UI, RLS, tests. Elle n'accélère presque pas le **chemin critique** :

1. **Contenu pédagogique** : ~1 h par email bien fait (rédaction, explication, entrée correspondante dans le référentiel de B, relecture) <!-- ? -->.
2. **Playtests** : trouver des binômes, les faire jouer, analyser.
3. **Builds sur appareils**, iOS surtout : CocoaPods, signature, app gratuite qui expire à 7 jours <!-- ? -->.
4. **Compréhension du code** par les deux membres (questions en soutenance).

Répartition : **P1** sur la boucle de A (boîte mail, décisions, feedback, score) ; **P2** sur B, le contenu et Supabase.

### MVP (terminé fin S5, 01/11)

- [ ] Journée 0 (tutoriel, 4–5 emails, sans timer) + 2 journées de 6–8 emails, chacune avec son référentiel B
- [ ] Accueil : consentement et pseudo (sur A), choix du rôle, choix de la journée <!-- ? -->
- [ ] **A** : liste des emails, détail, Accepter / Rejeter / Signaler, feedback après chaque email (timer en pause pendant le feedback), timer, quota, récapitulatif de fin de journée
- [ ] **B** : référentiel du jour en onglets (domaines, annuaire, procédures, signaux) avec recherche, « Nouveau aujourd'hui » mis en évidence
- [ ] Score calculé en pur Dart et testé
- [ ] Résultat envoyé via une file d'attente (outbox)
- [ ] Scénario de secours embarqué dans l'app
- [ ] Android et iOS

### Coupes si ça dérape (dans cet ordre)

1. Journée 2 (garder tutoriel + journée 1)
2. Build iOS natif → repli : même app en Flutter web ouverte dans Safari sur l'iPhone <!-- ? -->
3. Recherche dans le référentiel de B → liste simple
4. Récapitulatif détaillé → garder seulement score et quota <!-- ? -->
5. Vue split de debug

### Bonus après le MVP (S6–S7, si le temps le permet)

Journée 3, courte narration entre les journées (conséquences métier), mode révision des erreurs, animations et sons, déblocage progressif des niveaux.

---

## 3. Points techniques

### 3.1 Supabase

**Sécurité**
- La clé `anon` / « publishable » est publique (extractible d'un APK). Toute la sécurité repose sur **RLS**.
- La clé `service_role` / secret ne sert qu'au script d'envoi des scénarios <!-- ? -->, stockée dans un `.env` ignoré par git.
- RLS **ne peut pas** empêcher A de lire le référentiel de B (pas d'auth, les deux rôles sont `anon`). À dire honnêtement dans le rapport.

**Tables**

| Table | Colonnes |
|---|---|
| `scenario_analyste` | `id`, `version`, `statut`, `contenu` JSONB (emails + corrigé) <!-- ? --> |
| `scenario_agent` | `id`, `version`, `statut`, `contenu` JSONB (référentiel) |
| `resultats_parties` | voir §4 |

**Politiques RLS**
- Scénarios : `SELECT` pour `anon`, uniquement si `statut = 'publie'` <!-- ? valeur exacte -->.
- `resultats_parties` : `INSERT` seul pour `anon`. Aucune politique `SELECT`, `UPDATE` ni `DELETE` → pseudos et scores jamais lisibles depuis l'app. **Pas de `.select()` chaîné après l'insert.**
- Contraintes `CHECK` : bornes du score, longueur du pseudo, taille du tableau de décisions. Le spam reste possible (risque résiduel assumé).
- Vérification avec `curl` + clé anon : lecture des résultats refusée, insertion acceptée.

**Mise en pause du free tier** (projet suspendu après une période d'inactivité <!-- ? durée -->)
- Scénario de secours embarqué (l'app tourne même si Supabase est en pause)
- Requête planifiée chaque semaine via GitHub Action
- Vérification le 28 ou 29/11
- Région UE choisie à la création du projet

### 3.2 Hors-ligne

- Le réseau ne sert qu'au chargement et à l'envoi du résultat. Toute la partie se joue en local <!-- ? -->.
- **Chargement** : Supabase → cache local → scénario embarqué. Source et code de version affichés.
- **Envoi** : file d'attente persistée, UUID généré côté client (un doublon rejeté par la clé primaire compte comme un succès) <!-- ? -->, nouvel essai au lancement suivant.
- **Timer** : calculé depuis l'heure de début moins le temps de pause cumulé (feedback). La mise en arrière-plan ne le fausse pas.
- Reprise d'une partie interrompue : **hors MVP**.

### 3.3 Tester à deux

- Sous Linux : rôle B en desktop (`flutter run -d linux`) et rôle A sur le téléphone Android, en même temps <!-- ? -->.
- **Vue split de debug** (build debug uniquement) : les deux rôles côte à côte, pour vérifier le contenu.
- **Tests unitaires** : score, parsing et validation des JSON de scénarios. Quelques tests de widgets sur le parcours de A.

### 3.4 Builds

- **Android** : APK de release signé, construit sous Linux.
- **iOS** : sur le Mac avec Xcode, Apple ID gratuit, iPhone en « Mode développeur ».
  - Premier build iOS **dès S1** (app minimale avec lecture Supabase) pour débusquer tôt CocoaPods / signature.
  - Refaire un build iOS à chaque phase <!-- ? -->.
  - L'app expire au bout de 7 jours → **réinstaller entre le 27 et le 29/11**.
- **Filet de sécurité démo** : vidéo enregistrée d'une partie complète <!-- ? -->.

---

## 4. Modèle de données et contenu

### 4.1 Décision et score

Un booléen `est_phishing` ne suffit pas pour 3 décisions <!-- ? nom du champ -->. Chaque email porte un champ **`decision_attendue`** (`accepter` / `rejeter` / `signaler`) et le score suit une matrice explicite :

| Email | Décision prise | Points |
|---|---|---|
| Phishing | Signaler | +2 |
| Phishing | Rejeter | +1 (« vous l'avez bloqué, mais l'équipe n'est pas prévenue ») <!-- ? --> |
| Phishing | Accepter | −2 |
| Légitime | Rejeter ou Signaler | −1 (faux positif, avec sa conséquence métier) |
| Légitime | Accepter | +1 |
| Tous | Rapidité | Bonus |

### 4.2 Champs à ajouter

**`Email`** : `explication`, `consequence_metier`, `referentiel_ids` <!-- ? liste possiblement incomplète -->.
→ Le feedback peut dire « la règle P3 du référentiel de B permettait de le repérer », ce qui valorise B.

**`ResultatPartie`** :
- `id` (UUID client), `pseudo`, `scenario_id`, `scenario_version`, horodatages <!-- ? champs intermédiaires tronqués -->
- pour chaque décision : `decision_prise`, `decision_attendue`, `temps_decision_ms`
- `emails_non_traites`, `timer_expire`
- `etait_correcte` est **calculé**, pas stocké.

### 4.3 Versioning des scénarios

Une version publiée ne change plus ; toute modification crée une nouvelle version. Les résultats pointent vers `(id, version)`.

### 4.4 Écran de fin

Récapitulatif : score, quota, erreurs par catégorie, état de l'envoi du résultat <!-- ? -->.

### 4.5 Analyse des résultats

- 3 vues SQL : taux d'erreur par catégorie, temps moyen de décision, taux de faux positifs
- Export CSV + analyse descriptive (petit échantillon)
- Effet pédagogique : questionnaire avant/après la partie (Google Forms), le binôme saisit le même pseudo

### 4.6 Accessibilité

- Respecter le `textScaler` système
- Ne jamais coder l'information uniquement par la couleur (icône + texte)
- Contrastes AA, `Semantics` sur les actions
- Option « timer désactivé ou allongé » (le tutoriel se joue sans timer)

### 4.7 Éthique

- Entreprise et domaines fictifs, aucune marque, aucun lien cliquable vers l'extérieur
- Ton bienveillant dans le feedback
- Relecture du contenu par une personne du domaine sécurité (enseignant, RSSI de la fac…)

### 4.8 RGPD (le pseudo est une donnée personnelle)

- Écran d'information et de consentement avant la première partie : finalité (analyse pédagogique, projet de M1), données collectées, durée de conservation, contact
- Message « n'utilisez pas votre vrai nom » ; refus possible (jouer sans envoi)
- Projet hébergé en UE
- Durée de conservation fixée (ex. suppression le 31/12/2026)
- Suppression sur demande via le pseudo (faite à la main dans le dashboard) <!-- ? -->
- En parler à l'encadrant avant les playtests extérieurs

---

## 5. Planning (soutenance le 30/11/2026)

| Sem. | Dates | Livrables | Qui |
|---|---|---|---|
| S1 | 28/09 → 04/10 | **Cadrage** : GDD court, matrice de score, schéma JSON v2 (Scénario A, Scénario B, Résultat), note éthique et RGPD. **Setup** : projet Flutter (riverpod, go_router, freezed), projet Supabase en UE, 3 tables, RLS testé avec curl. **Premier build** Android + iOS (app minimale avec lecture Supabase) | Les deux |
| S2 | 05/10 → 11/10 | **Squelette** : accueil (rôle, scénario), chargement par rôle avec cache et secours embarqué, code de version, script d'envoi des JSON, test de validation des scénarios, vue split de debug. **Contenu** : tutoriel rédigé | P1 : client · P2 : backend et contenu |
| S3–S4 | 12/10 → 25/10 | **Boucle A** : boîte mail, décisions, feedback par email, timer, quota, score testé. **Écran B** : référentiel du jour en onglets, recherche, « Nouveau ». **Contenu** : journée 1 rédigée et relue | P1 : A · P2 : B et contenu |
| S5 | 26/10 → 01/11 | Récapitulatif de fin de journée, consentement et pseudo, envoi avec outbox, accessibilité de base, builds sur les deux OS. **MVP terminé**, puis playtest n°1 (vous deux + 1 binôme) | Les deux |
| S6 | 02/11 → 08/11 | Corrections du playtest 1, journée 2 rédigée, relecture par une personne du domaine sécurité, questionnaire avant/après préparé | Les deux |
| S7 | 09/11 → 15/11 | Playtest n°2 (3–4 binômes extérieurs + questionnaire), bonus éventuels (journée 3, narration) | Les deux |
| S8 | 16/11 → 22/11 | **Gel des fonctionnalités le 16/11.** Vues SQL, export CSV, analyse, rédaction du rapport | P1 : analyse · P2 : rapport |
| S9 | 23/11 → 30/11 | Marge, APK de release, réinstallation iOS (27–29/11), vérif que Supabase n'est pas en pause, vidéo de secours, répétition de la soutenance | Les deux |

**Charge estimée** : 150 à 180 h à deux avec l'aide de l'IA, dont une part importante (contenu, playtests) incompressible <!-- ? chiffre exact tronqué -->.

**Point de contrôle fin S4** : si la boucle A n'est pas jouable, appliquer la liste de coupes du §2.

---

## 6. Prochaine étape

Mettre à jour la documentation existante (dont `CLAUDE.md`) pour qu'elle soit cohérente avec ce plan, en particulier la formulation sur la séparation des rôles (§1). <!-- ? section d'origine absente de la copie -->
