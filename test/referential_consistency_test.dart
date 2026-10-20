import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/dsi/dsi_scenario.dart';
import 'package:catch_the_phish/user/user_scenario.dart';

/// Les fichiers JSON d'un dossier de scénarios, rangés par nom.
Map<String, Map<String, dynamic>> _load(String folder) => {
  for (final file in Directory(
    folder,
  ).listSync().whereType<File>().where((file) => file.path.endsWith('.json')))
    file.uri.pathSegments.last:
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
};

// Le téléphone de l'Utilisateur ne charge pas le référentiel : ses emails
// recopient l'identifiant et le titre des entrées qu'ils citent. Ce test
// vérifie que la copie correspond toujours au référentiel de la DSI.
void main() {
  final users = _load('assets/scenarios/user');
  final dsis = _load('assets/scenarios/dsi');

  test('chaque journée a ses deux parts, sous le même nom de fichier', () {
    expect(users.keys.toSet(), dsis.keys.toSet());
  });

  for (final name in users.keys.where(dsis.containsKey)) {
    group(name, () {
      final user = UserScenario.fromJson(users[name]!);
      final dsi = DsiScenario.fromJson(dsis[name]!);
      final titles = {for (final entry in dsi.entries) entry.id: entry.title};

      test('les deux parts ont le même identifiant et la même version', () {
        expect(user.versionCode, dsi.versionCode);
      });

      for (final email in user.emails) {
        test("l'email ${email.id} cite des entrées du référentiel", () {
          for (final rule in email.rules) {
            expect(
              titles,
              containsPair(rule.id, rule.title),
              reason: '${rule.id} · ${rule.title}',
            );
          }
        });
      }
    });
  }
}
