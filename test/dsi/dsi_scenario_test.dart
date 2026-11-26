import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/dsi/dsi_scenario.dart';
import 'package:catch_the_phish/dsi/dsi_scenario_repository.dart';

/// Lettre attendue devant le numéro de chaque entrée, selon sa rubrique.
const _prefixes = {
  ReferentialTab.domains: 'D',
  ReferentialTab.contacts: 'A',
  ReferentialTab.procedures: 'P',
  ReferentialTab.signals: 'S',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final files = Directory('assets/scenarios/dsi')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList();

  test('au moins une journée est embarquée', () {
    expect(files, isNotEmpty);
  });

  // Passe par les assets déclarés dans pubspec.yaml : si la ligne
  // assets/scenarios/dsi/ disparaît, plus aucune journée ne se charge.
  test('les journées se chargent depuis les assets déclarés', () async {
    final scenarios = await const AssetDsiScenarioRepository().loadAll();
    expect(scenarios, hasLength(files.length));
    expect(
      scenarios.map((scenario) => scenario.versionCode),
      contains('tutoriel · v1'),
    );
  });

  for (final file in files) {
    group(file.uri.pathSegments.last, () {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final scenario = DsiScenario.fromJson(json);

      test('a un identifiant, une version et un titre', () {
        expect(scenario.id, isNotEmpty);
        expect(scenario.version, greaterThan(0));
        expect(scenario.title, isNotEmpty);
      });

      test('chaque rubrique du référentiel est remplie', () {
        for (final tab in ReferentialTab.values) {
          expect(scenario.entriesOf(tab), isNotEmpty, reason: tab.label);
        }
      });

      test('les identifiants sont uniques', () {
        final ids = scenario.entries.map((entry) => entry.id).toList();
        expect(ids.toSet().length, ids.length);
      });

      test('chaque identifiant porte la lettre de sa rubrique', () {
        for (final entry in scenario.entries) {
          expect(
            entry.id,
            matches(RegExp('^${_prefixes[entry.tab]}[0-9]+\$')),
            reason: entry.title,
          );
        }
      });

      test('ne contient pas de durée : le timer est côté Utilisateur', () {
        expect(json.containsKey('time_limit_seconds'), isFalse);
      });

      test("ne contient ni email ni corrigé de l'Utilisateur", () {
        final raw = file.readAsStringSync();
        for (final key in ['emails', 'expected_decision', 'explanation']) {
          expect(raw, isNot(contains('"$key"')));
        }
      });

      test('les domaines et adresses sont en .example', () {
        for (final entry in scenario.entriesOf(ReferentialTab.domains)) {
          expect(entry.title, endsWith('.example'));
        }
        for (final entry in scenario.entriesOf(ReferentialTab.contacts)) {
          expect(entry.detail, contains('.example'));
        }
      });
    });
  }

  group('tutoriel', () {
    final scenario = DsiScenario.fromJson(
      jsonDecode(
        File('assets/scenarios/dsi/00_tutoriel.json').readAsStringSync(),
      ) as Map<String, dynamic>,
    );

    test('a son code de version et aucune nouveauté', () {
      expect(scenario.versionCode, 'tutoriel · v1');
      expect(scenario.newEntries, isEmpty);
    });

    test("garde les identifiants cités par l'Utilisateur", () {
      String titleOf(String id) =>
          scenario.entries.singleWhere((entry) => entry.id == id).title;
      expect(titleOf('D1'), 'nordaxis.example');
      expect(titleOf('D2'), 'intranet.nordaxis.example');
      expect(titleOf('A3'), 'Claire Martin');
      expect(titleOf('A4'), 'Hugo Bernard');
    });
  });
}
