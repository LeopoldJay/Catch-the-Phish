# Catch the Phish

Escape game coopératif de sensibilisation au phishing : deux joueurs, deux téléphones, et la voix pour seul lien. Le plan de développement est dans [docs/PLAN.md](docs/PLAN.md).

## Lancer l'app

```sh
flutter pub get
flutter run -d linux   # ou un téléphone / émulateur Android
flutter test
```

## Supabase

L'app se joue sans configuration : les résultats attendent alors sur le téléphone. Pour les envoyer :

1. Copier `env.example.json` en `env.json` (hors de git) et y mettre l'URL du projet et la clé **publishable**. Jamais la clé `service_role`.
2. Lancer avec `flutter run --dart-define-from-file=env.json` (même option pour `flutter build`).

Mise en place de la base, dans l'éditeur SQL du dashboard :

1. Exécuter `supabase/schema.sql`.
2. Publier les scénarios : `dart run tool/publish_sql.dart` écrit les `insert` à coller. Une version déjà publiée n'est pas modifiée : pour corriger un scénario, augmenter sa `version`.
