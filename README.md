# Catch the Phish

Escape game coopératif de sensibilisation au phishing, pour deux joueurs et deux téléphones. L'**Utilisateur** reçoit les emails de la journée ; la **DSI** détient le référentiel du jour (domaines officiels, annuaire, procédures, signaux d'alerte). Aucun des deux ne peut décider seul, et rien n'est synchronisé entre les téléphones : ils doivent se parler à voix haute pour décider de chaque email, Accepter ou Signaler, sous quota et sous timer.

Projet du module info701 (M1, Université Savoie Mont Blanc, 2026), réalisé par Léopold Jay et Briac Joëssel.

- Application Flutter : Android, iOS et Linux.
- Contenu : un tutoriel (5 emails, sans timer) et une journée 1 (7 emails, 7 minutes).
- Entreprise fictive **Nordaxis**, domaines en `.example` : aucune marque réelle, aucun lien cliquable.
- Plan de développement et décisions : [docs/PLAN.md](docs/PLAN.md).

## Sommaire

1. [Installation](#installation)
2. [Construire un exécutable](#construire-un-exécutable)
3. [Mode d'emploi](#mode-demploi)
4. [Supabase (facultatif)](#supabase-facultatif)
5. [Tests](#tests)
6. [Organisation du code](#organisation-du-code)
7. [Ajouter une journée](#ajouter-une-journée)
8. [Données personnelles](#données-personnelles)
9. [Limites connues](#limites-connues)

## Installation

### Prérequis

- **Flutter 3.47** ou plus récent (Dart 3.13), installé selon [la documentation officielle](https://docs.flutter.dev/get-started/install). `flutter doctor` indique ce qu'il manque.
- **Linux (bureau)** : les outils de compilation et GTK 3.
  ```sh
  sudo dnf install clang cmake ninja-build gtk3-devel        # Fedora
  sudo apt install clang cmake ninja-build libgtk-3-dev      # Debian, Ubuntu
  ```
- **Android** : le SDK Android (via Android Studio), puis un téléphone en mode développeur branché en USB, ou un émulateur.
- **iOS** : un Mac avec Xcode. Avec un Apple ID gratuit, l'app installée sur un iPhone expire au bout de 7 jours.

### Récupérer et lancer

```sh
git clone https://github.com/LeopoldJay/Catch-the-Phish.git
cd Catch-the-Phish
flutter pub get
flutter devices              # liste les appareils disponibles
flutter run -d linux         # ou -d <identifiant du téléphone>
```

L'app se lance sans aucune configuration : les scénarios sont embarqués, et le jeu tourne entièrement hors-ligne.

## Construire un exécutable

| Plateforme | Commande | Résultat |
|---|---|---|
| Linux | `flutter build linux --release` | dossier `build/linux/x64/release/bundle/`, à copier en entier ; on lance `catch_the_phish` |
| Android | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk`, à installer sur le téléphone |
| iOS | `flutter build ios` (sur Mac) | à installer depuis Xcode |

L'APK est signé avec la clé de débogage de Flutter : il s'installe sur n'importe quel Android (en autorisant les sources inconnues), mais n'est pas publiable sur le Play Store.

Pour envoyer les résultats à Supabase depuis un exécutable, ajouter `--dart-define-from-file=env.json` à la commande (voir [Supabase](#supabase-facultatif)).

## Mode d'emploi

### Avant de jouer

Il faut **deux appareils**, un par joueur, dans la même pièce. Pour tester seul, l'un des deux peut être un PC Linux : par exemple la DSI sur le PC et l'Utilisateur sur un téléphone.

1. Chaque joueur ouvre l'app et choisit son rôle : **Utilisateur** ou **DSI**.
2. L'Utilisateur lit ce qui est collecté, puis saisit un pseudo (2 à 20 caractères, pas son vrai nom) ou choisit **Jouer sans envoyer mes résultats**.
3. Les deux joueurs choisissent **la même journée**. Commencez par le tutoriel.
4. Chaque écran affiche un **code de version** (par exemple `tutoriel · v1`). Lisez-le à voix haute : s'il est identique des deux côtés, vous jouez bien la même journée. Appuyez alors sur **Top départ**.

### Pendant la journée

1. L'Utilisateur ouvre un email et le **décrit à voix haute** : expéditeur, adresse (bouton **Détails**), sujet, liens, pièces jointes.
2. La DSI cherche dans ses rubriques (**Domaines**, **Annuaire**, **Procédures**, **Signaux**) et **cite la règle** qui s'applique, par exemple : « P1, la DSI ne demande jamais de mot de passe ». Les entrées marquées **NOUVEAU** changent d'une journée à l'autre ; **Nouveautés du jour** les rassemble.
3. Ensemble, vous décidez : l'Utilisateur appuie sur **Accepter** ou **Signaler**.
4. Le **feedback** s'affiche aussitôt, timer en pause : bonne ou mauvaise décision, explication, règles de la DSI qui permettaient de trancher, et conséquence pour l'entreprise en cas de faux positif.
5. **Email suivant**, et ainsi de suite.

La journée se termine quand tous les emails sont traités, quand le timer arrive à zéro, ou sur **Terminer la journée**. Le récapitulatif affiche le score, le quota et la réussite par type d'email.

### Score

| Email | Décision | Points |
|---|---|---|
| Phishing | Signaler | +2 |
| Phishing | Accepter | −2 |
| Légitime | Accepter | +1 |
| Légitime | Signaler | −1, avec la conséquence métier |

Un faux positif est pénalisé exprès : le jeu apprend à vérifier, pas à se méfier de tout.

## Supabase (facultatif)

Sans configuration, l'app reste entièrement jouable : les résultats attendent sur le téléphone. Pour les envoyer dans une base Supabase :

1. Copier `env.example.json` en `env.json` (ignoré par git) et y mettre l'URL du projet et la clé **publishable**. Jamais la clé `service_role`.
2. Lancer avec `flutter run --dart-define-from-file=env.json` (même option pour `flutter build`).

Mise en place de la base, dans l'éditeur SQL du dashboard Supabase :

1. Exécuter `supabase/schema.sql`. Il crée trois tables : `scenario_utilisateur` et `scenario_dsi` en lecture seule, `resultats_parties` en insertion seule, toutes protégées par RLS.
2. Publier les scénarios : `dart run tool/publish_sql.dart` écrit les `insert` à coller. Une version déjà publiée n'est jamais modifiée : pour corriger un scénario, augmenter sa `version`.

En fin de journée, le résultat est d'abord enregistré sur le téléphone, puis envoyé. Sans réseau, il repart au lancement suivant de l'app. Chaque partie a un identifiant généré sur le téléphone : un renvoi n'est jamais compté deux fois.

## Tests

```sh
flutter analyze
flutter test
```

Les 113 tests couvrent :

- **la logique** : matrice de score, temps de jeu sans les pauses, fin du timer, file d'envoi des résultats ;
- **le contenu** : chaque fichier JSON est validé, et chaque règle citée par un email existe dans le référentiel de la DSI du même jour ;
- **les parcours**, joués comme par un humain : le corrigé n'apparaît jamais avant la décision, les confirmations avant de quitter, l'affichage sur un petit écran avec un texte agrandi.

## Organisation du code

```
lib/
├─ main.dart, app.dart, theme.dart, backend.dart   socle commun et configuration Supabase
├─ screens/      accueil (choix du rôle), entrées des rôles Utilisateur et DSI
├─ user/         partie de l'Utilisateur : Game (état de la partie), boîte mail,
│                email, feedback, récapitulatif, file d'envoi des résultats
└─ dsi/          partie de la DSI : référentiel, poste, rubriques, boîtes de dialogue
assets/
├─ scenarios/user/   part Utilisateur de chaque journée (emails et corrigé)
├─ scenarios/dsi/    part DSI de chaque journée (référentiel du jour)
└─ fonts/            polices embarquées (licence OFL)
supabase/schema.sql  schéma de la base
tool/publish_sql.dart  publication des scénarios vers Supabase
docs/                plan de développement et contenu rédigé des journées
test/                tests automatiques
```

Tout l'état d'une partie vit sur le téléphone de l'Utilisateur, dans l'objet `Game`. Le téléphone de la DSI ne fait que lire le référentiel du jour. Le réseau ne sert qu'à envoyer le résultat en fin de journée.

## Ajouter une journée

1. Rédiger le contenu (sur le modèle de [docs/contenu/journee-1.md](docs/contenu/journee-1.md)).
2. Créer deux fichiers portant **le même nom**, par exemple `02_journee_2.json`, l'un dans `assets/scenarios/user/`, l'autre dans `assets/scenarios/dsi/`, avec le même `id` et la même `version`. Le préfixe numérique fixe l'ordre des journées.
3. Lancer `flutter test` : les tests valident le contenu et la cohérence entre les deux fichiers.
4. Si Supabase est utilisé, publier la journée avec `dart run tool/publish_sql.dart`.

Aucune ligne de code à écrire : l'app lit les dossiers de scénarios.

## Données personnelles

L'app ne collecte qu'un pseudo, les décisions et leur durée, et seulement si le joueur l'accepte : un écran d'information précède la partie, et l'on peut jouer sans rien envoyer. La base est hébergée dans l'Union européenne. Les données sont supprimées au 31/12/2026, ou plus tôt sur demande à partir du pseudo.

## Limites connues

- **Pas d'anti-triche** : le corrigé est embarqué sur le téléphone de l'Utilisateur. Il n'est jamais affiché avant la décision, mais un joueur qui inspecte l'app pourrait le lire.
- **Pas de synchronisation** entre les téléphones : la partie repose sur l'échange oral et la vérification du code de version.
- **Les scénarios sont lus dans l'app** : leur chargement depuis Supabase est prévu, mais pas encore fait.
- **La journée 2** n'a pas été réalisée.
