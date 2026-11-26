import 'dart:convert';
import 'dart:io';

import 'package:catch_the_phish/user/result_outbox.dart';
import 'package:catch_the_phish/user/user_scenario.dart';
import 'package:catch_the_phish/user/user_scenario_repository.dart';

/// Une journée embarquée, lue directement dans `assets/scenarios/user/`.
UserScenario loadScenario(String file) => UserScenario.fromJson(
  jsonDecode(File('assets/scenarios/user/$file').readAsStringSync())
      as Map<String, dynamic>,
);

final tutorial = loadScenario('00_tutoriel.json');
final day1 = loadScenario('01_journee_1.json');

/// Le tutoriel, mais en 5 minutes chrono.
final timedDay = UserScenario(
  id: 'test',
  version: 1,
  day: 1,
  title: 'Journée test',
  emails: tutorial.emails,
  requiredQuota: 4,
  timeLimit: const Duration(minutes: 5),
);

/// Des journées choisies par le test, sans passer par les assets.
class FakeRepository implements UserScenarioRepository {
  const FakeRepository(this.scenarios);

  final List<UserScenario> scenarios;

  @override
  String get sourceLabel => 'test';

  @override
  Future<List<UserScenario>> loadAll() async => scenarios;
}

/// Une horloge que le test avance à la main.
class TestClock {
  var now = DateTime(2026, 11, 30, 9);

  void advance(Duration duration) => now = now.add(duration);
}

/// Un faux envoi vers Supabase : il retient les lignes reçues, et échoue
/// tant que [online] est faux.
class FakeSender implements ResultSender {
  var online = true;
  final sent = <Map<String, dynamic>>[];

  @override
  Future<void> send(Map<String, dynamic> row) async {
    if (!online) throw Exception('hors-ligne');
    sent.add(row);
  }
}
