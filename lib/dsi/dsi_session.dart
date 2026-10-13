import 'package:flutter/foundation.dart';

import 'dsi_scenario.dart';

/// État du poste DSI : la journée chargée et son timer indicatif.
///
/// Le vrai timer vit sur le téléphone de l'Utilisateur. Celui-ci se calcule à
/// partir de l'heure du top départ, donc une mise en arrière-plan ne le fausse
/// pas.
class DsiSession extends ChangeNotifier {
  DsiScenario? _scenario;
  DateTime? _startedAt;

  DsiScenario? get scenario => _scenario;
  bool get started => _startedAt != null;

  /// Durée de la journée chargée, ou `null` si elle se joue sans timer.
  Duration? get limit => _scenario?.timeLimit;

  void load(DsiScenario scenario) {
    _scenario = scenario;
    _startedAt = null;
    notifyListeners();
  }

  void start(DateTime now) {
    _startedAt = now;
    notifyListeners();
  }

  /// Temps restant à l'instant [now], ou `null` sans timer.
  Duration? remaining(DateTime now) {
    final limit = this.limit;
    if (limit == null) return null;
    final startedAt = _startedAt;
    if (startedAt == null) return limit;
    final left = limit - now.difference(startedAt);
    return left.isNegative ? Duration.zero : left;
  }
}

/// `mm:ss`, arrondi à la seconde supérieure, ou `--:--` sans timer.
String formatTimer(Duration? remaining) {
  if (remaining == null) return '--:--';
  final seconds = (remaining.inMilliseconds / 1000).ceil();
  final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
  return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
}
