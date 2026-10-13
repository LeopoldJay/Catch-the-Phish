import 'package:flutter/foundation.dart';

import 'user_scenario.dart';

/// Une partie en cours. Tout son état vit sur le téléphone de l'Utilisateur :
/// celui de la DSI n'en sait rien.
class Game extends ChangeNotifier {
  Game(this.scenario, {this.pseudo});

  final UserScenario scenario;

  /// `null` : l'Utilisateur joue sans envoyer ses résultats.
  final String? pseudo;

  final _decisions = <String, Decision>{};
  final _read = <String>{};
  var _startedAt = DateTime.now();

  Decision? decisionFor(Email email) => _decisions[email.id];

  /// Un email ouvert au moins une fois perd son point bleu « non lu ».
  bool isRead(Email email) => _read.contains(email.id);

  void markRead(Email email) {
    if (_read.add(email.id)) notifyListeners();
  }

  bool isCorrect(Email email) => decisionFor(email) == email.expectedDecision;

  int get treatedCount => _decisions.length;

  int get score {
    var total = 0;
    for (final email in scenario.emails) {
      final decision = decisionFor(email);
      if (decision != null) total += email.pointsFor(decision);
    }
    return total;
  }

  Duration get elapsed => DateTime.now().difference(_startedAt);

  void decide(Email email, Decision decision) {
    _decisions[email.id] = decision;
    notifyListeners();
  }

  /// Le prochain email à traiter après [email], en reprenant au début de la
  /// liste. `null` quand tout est traité.
  Email? nextAfter(Email email) {
    final emails = scenario.emails;
    final index = emails.indexOf(email);
    final following = [...emails.skip(index + 1), ...emails.take(index)];
    return following.where((e) => decisionFor(e) == null).firstOrNull;
  }

  void restart() {
    _decisions.clear();
    _read.clear();
    _startedAt = DateTime.now();
    notifyListeners();
  }
}
