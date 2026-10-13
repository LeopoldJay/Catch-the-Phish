import 'dart:convert';

import 'package:flutter/services.dart';

import 'dsi_scenario.dart';

/// D'où viennent les référentiels proposés à la DSI.
abstract interface class DsiScenarioRepository {
  /// Les journées disponibles, dans l'ordre où elles se jouent.
  Future<List<DsiScenario>> loadAll();

  /// Provenance affichée au chargement d'une journée.
  String get sourceLabel;
}

/// Copie embarquée dans l'app : les fichiers JSON de `assets/scenarios/dsi/`.
/// Leur préfixe numérique (`00_`, `01_`…) fixe l'ordre des journées.
class AssetDsiScenarioRepository implements DsiScenarioRepository {
  const AssetDsiScenarioRepository();

  static const _folder = 'assets/scenarios/dsi/';

  @override
  String get sourceLabel => 'copie embarquée (hors-ligne)';

  @override
  Future<List<DsiScenario>> loadAll() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths =
        manifest
            .listAssets()
            .where((path) => path.startsWith(_folder) && path.endsWith('.json'))
            .toList()
          ..sort();

    return [
      for (final path in paths)
        DsiScenario.fromJson(
          jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>,
        ),
    ];
  }
}
