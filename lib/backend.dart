import 'package:supabase_flutter/supabase_flutter.dart';

/// L'adresse du projet Supabase et sa clé publishable, lues dans `env.json`
/// au lancement : `flutter run --dart-define-from-file=env.json`.
/// Jamais de clé secrète (`service_role`) ici.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
);

/// Sans `env.json`, l'app reste jouable : les résultats attendent sur le
/// téléphone.
bool get backendConfigured =>
    supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

Future<void> initBackend() async {
  if (!backendConfigured) return;
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );
}
