import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/user/user_scenario.dart';
import 'package:catch_the_phish/user/user_scenario_repository.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final files = Directory('assets/scenarios/user')
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.json'))
      .toList();

  test('au moins une journée est embarquée', () {
    expect(files, isNotEmpty);
  });

  test('les journées se chargent depuis les assets déclarés', () async {
    final scenarios = await const AssetUserScenarioRepository().loadAll();
    expect(scenarios, hasLength(files.length));
  });

  for (final file in files) {
    group(file.uri.pathSegments.last, () {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final scenario = UserScenario.fromJson(json);
      final emails = scenario.emails;

      test('a un identifiant, une version et un titre', () {
        expect(scenario.id, isNotEmpty);
        expect(scenario.version, greaterThan(0));
        expect(scenario.title, isNotEmpty);
        expect(emails, isNotEmpty);
      });

      test('le quota est atteignable', () {
        expect(scenario.requiredQuota, inInclusiveRange(1, emails.length));
      });

      test('les identifiants des emails sont uniques', () {
        final ids = emails.map((email) => email.id).toList();
        expect(ids.toSet().length, ids.length);
      });

      test('chaque email cite des entrées du référentiel de la DSI', () {
        for (final email in emails) {
          expect(email.rules, isNotEmpty, reason: email.id);
          for (final rule in email.rules) {
            // D1, A3, P1, S4… : les identifiants que la DSI voit.
            expect(rule.id, matches(RegExp(r'^[ADPS]\d+$')), reason: email.id);
          }
        }
      });

      test('chaque email légitime a sa conséquence de faux positif', () {
        for (final email in emails) {
          expect(
            email.businessConsequence != null,
            !email.isPhishing,
            reason: email.id,
          );
        }
      });

      test('chaque lien figure dans le corps du message', () {
        for (final email in emails) {
          for (final link in email.links) {
            expect(email.body, contains(link), reason: email.id);
          }
        }
      });

      test('les adresses et les liens sont en .example', () {
        for (final email in emails) {
          expect(email.senderAddress, endsWith('.example'));
          for (final link in email.links) {
            expect(Uri.parse(link).host, endsWith('.example'));
          }
        }
      });

      test('ne contient pas le référentiel de la DSI', () {
        final raw = file.readAsStringSync();
        for (final key in ['official_domains', 'contacts', 'procedures']) {
          expect(raw, isNot(contains('"$key"')));
        }
      });
    });
  }

  group('tutoriel', () {
    final emails = tutorial.emails;

    test('se joue sans timer, avec le code de la DSI', () {
      expect(tutorial.versionCode, 'tutoriel · v1');
      expect(tutorial.timeLimit, isNull);
    });

    test('reprend les décisions du contenu validé', () {
      expect(emails.map((email) => email.expectedDecision), [
        Decision.accept,
        Decision.report,
        Decision.accept,
        Decision.report,
        Decision.report,
      ]);
    });

    test('la matrice de score suit le plan', () {
      final phishing = emails.firstWhere((email) => email.isPhishing);
      final legit = emails.firstWhere((email) => !email.isPhishing);

      expect(phishing.pointsFor(Decision.report), 2);
      expect(phishing.pointsFor(Decision.accept), -2);
      expect(legit.pointsFor(Decision.accept), 1);
      expect(legit.pointsFor(Decision.report), -1);
      expect(tutorial.maxScore, 8);
    });
  });

  group('journée 1', () {
    test('se joue en 7 minutes, avec le code de la DSI', () {
      expect(day1.versionCode, 'journee-1 · v1');
      expect(day1.day, 1);
      expect(day1.timeLimit, const Duration(minutes: 7));
      expect(day1.requiredQuota, 6);
    });

    test('reprend les décisions du contenu validé', () {
      expect(day1.emails.map((email) => email.expectedDecision), [
        Decision.accept,
        Decision.report,
        Decision.accept,
        Decision.report,
        Decision.accept,
        Decision.report,
        Decision.accept,
      ]);
      expect(day1.maxScore, 10);
    });

    test("cite l'annuaire dans l'ordre du tutoriel", () {
      final contacts = {
        for (final email in day1.emails)
          for (final rule in email.rules)
            if (rule.id.startsWith('A')) rule.id: rule.title,
      };
      expect(contacts, {
        'A1': 'Sophie Laurent',
        'A2': 'Marc Petit',
        'A3': 'Claire Martin',
        'A6': 'Léa Moreau',
        'A7': 'Papeterie Durand',
      });
    });
  });
}
