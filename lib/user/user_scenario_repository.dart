import 'dart:convert';

import 'package:flutter/services.dart';

import 'user_scenario.dart';

/// D'où viennent les journées proposées à l'Utilisateur.
abstract interface class UserScenarioRepository {
  /// Les journées disponibles, dans l'ordre où elles se jouent.
  Future<List<UserScenario>> loadAll();

  /// Provenance affichée au chargement d'une journée.
  String get sourceLabel;
}

/// Copie embarquée dans l'app : les fichiers JSON de `assets/scenarios/user/`.
/// Leur préfixe numérique (`00_`, `01_`…) fixe l'ordre des journées.
class AssetUserScenarioRepository implements UserScenarioRepository {
  const AssetUserScenarioRepository();

  static const _folder = 'assets/scenarios/user/';

  @override
  String get sourceLabel => 'copie embarquée (hors-ligne)';

  @override
  Future<List<UserScenario>> loadAll() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths =
        manifest
            .listAssets()
            .where((path) => path.startsWith(_folder) && path.endsWith('.json'))
            .toList()
          ..sort();

    return [
      for (final path in paths)
        UserScenario.fromJson(
          jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>,
        ),
    ];
  }
}
