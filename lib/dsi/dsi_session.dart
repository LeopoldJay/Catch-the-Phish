import 'package:flutter/foundation.dart';

import 'dsi_scenario.dart';

/// État du poste DSI : la journée chargée.
///
/// La DSI n'a pas de timer : il vit sur le téléphone de l'Utilisateur, qui le
/// met en pause pendant chaque feedback. Sans synchronisation entre les deux
/// téléphones, un second timer afficherait une valeur fausse.
class DsiSession extends ChangeNotifier {
  DsiScenario? _scenario;

  DsiScenario? get scenario => _scenario;

  void load(DsiScenario scenario) {
    _scenario = scenario;
    notifyListeners();
  }
}
