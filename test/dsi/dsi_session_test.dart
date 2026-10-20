import 'package:flutter_test/flutter_test.dart';

import 'package:catch_the_phish/dsi/dsi_scenario.dart';
import 'package:catch_the_phish/dsi/dsi_session.dart';

DsiScenario scenario(String id) =>
    DsiScenario(id: id, version: 1, title: id, entries: const []);

void main() {
  test('aucune journée au départ', () {
    expect(DsiSession().scenario, isNull);
  });

  test('charger une journée remplace la précédente et prévient les écrans', () {
    final session = DsiSession();
    var notifications = 0;
    session.addListener(() => notifications++);

    session.load(scenario('tutoriel'));
    session.load(scenario('journee-1'));

    expect(session.scenario?.id, 'journee-1');
    expect(notifications, 2);
  });
}
