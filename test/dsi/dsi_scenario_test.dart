import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/dsi/dsi_scenario.dart';

void main() {
  final files = Directory('assets/scenarios/dsi')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList();

  test('au moins une journée est embarquée', () {
    expect(files, isNotEmpty);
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

    test('se joue sans timer et sans nouveauté', () {
      expect(scenario.versionCode, 'tutoriel · v1');
      expect(scenario.timeLimit, isNull);
      expect(scenario.newEntries, isEmpty);
    });
  });
}
