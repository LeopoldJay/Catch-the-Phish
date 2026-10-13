import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/dsi/dsi_scenario.dart';
import 'package:catch_the_phish/dsi/dsi_session.dart';

DsiScenario scenario({Duration? timeLimit}) => DsiScenario(
  id: 'journee-1',
  version: 3,
  title: 'Journée 1',
  timeLimit: timeLimit,
  entries: const [],
);

void main() {
  final start = DateTime(2026, 11, 30, 9);

  test('sans journée ni timer, rien à afficher', () {
    final session = DsiSession();
    expect(session.remaining(start), isNull);

    session.load(scenario());
    expect(session.limit, isNull);
    expect(formatTimer(session.remaining(start)), '--:--');
  });

  test("le timer se calcule depuis l'heure du top départ", () {
    final session = DsiSession()
      ..load(scenario(timeLimit: const Duration(minutes: 5)));
    expect(formatTimer(session.remaining(start)), '05:00');

    session.start(start);
    final later = start.add(const Duration(minutes: 1, seconds: 30));
    expect(formatTimer(session.remaining(later)), '03:30');
    expect(
      session.remaining(start.add(const Duration(hours: 1))),
      Duration.zero,
    );
  });

  test('charger une journée remet le timer à zéro', () {
    final session = DsiSession()
      ..load(scenario(timeLimit: const Duration(minutes: 5)))
      ..start(start);
    session.load(scenario());
    expect(session.started, isFalse);
  });

  test('le format arrondit à la seconde supérieure', () {
    expect(formatTimer(const Duration(milliseconds: 59001)), '01:00');
    expect(formatTimer(Duration.zero), '00:00');
  });
}
