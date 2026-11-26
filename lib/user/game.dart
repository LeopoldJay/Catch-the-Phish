import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'user_scenario.dart';

/// Une partie en cours. Tout son état vit sur le téléphone de l'Utilisateur :
/// celui de la DSI n'en sait rien.
class Game extends ChangeNotifier {
  Game(this.scenario, {this.pseudo, DateTime Function()? clock})
    : _now = clock ?? DateTime.now {
    _startedAt = _now();
  }

  final UserScenario scenario;

  /// `null` : l'Utilisateur joue sans envoyer ses résultats.
  final String? pseudo;

  /// L'heure actuelle, remplaçable dans les tests.
  final DateTime Function() _now;

  /// Identifiant de cette partie dans `resultats_parties`. Généré ici : un
  /// envoi répété après un échec ne la compte donc pas deux fois.
  String get id => _id;
  var _id = const Uuid().v4();

  final _decisions = <String, Decision>{};
  final _decisionTimes = <String, Duration>{};
  final _read = <String>{};
  late DateTime _startedAt;

  /// Ouverture de l'email affiché, pour mesurer le temps de décision.
  DateTime? _openedAt;

  /// Début de la pause en cours (feedback ou récapitulatif), sinon `null`.
  DateTime? _pausedAt;
  var _pauses = Duration.zero;

  Decision? decisionFor(Email email) => _decisions[email.id];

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

  /// Un email ouvert au moins une fois perd son point bleu « non lu ».
  bool isRead(Email email) => _read.contains(email.id);

  /// Temps de jeu, pauses déduites : il ne bouge pas pendant le feedback ni
  /// sur le récapitulatif.
  Duration get elapsed =>
      (_pausedAt ?? _now()).difference(_startedAt) - _pauses;

  /// Temps restant, ou `null` pour une journée sans timer.
  Duration? get remaining {
    final limit = scenario.timeLimit;
    if (limit == null) return null;
    final left = limit - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// Le timer est arrivé à 0 : la journée est terminée.
  bool get timerExpired => remaining == Duration.zero;

  bool get quotaReached => treatedCount >= scenario.requiredQuota;

  /// L'Utilisateur ouvre un email : le temps de décision part de là.
  void open(Email email) {
    resume();
    _openedAt = _now();
    _read.add(email.id);
    notifyListeners();
  }

  /// Une seule décision par email : un double appui ne la change pas.
  void decide(Email email, Decision decision) {
    if (_decisions.containsKey(email.id)) return;
    final now = _now();
    _decisions[email.id] = decision;
    _decisionTimes[email.id] = now.difference(_openedAt ?? now);
    // Le feedback s'affiche : le timer est en pause.
    _pausedAt = now;
    notifyListeners();
  }

  /// Fin de la journée : le temps s'arrête sur le récapitulatif.
  void finish() => _pausedAt ??= _now();

  /// Reprend le temps après le feedback ou le récapitulatif.
  void resume() {
    final pausedAt = _pausedAt;
    if (pausedAt == null) return;
    _pauses += _now().difference(pausedAt);
    _pausedAt = null;
  }

  /// Le détail des décisions, au format de `resultats_parties.decisions`.
  List<Map<String, Object>> get decisionsForResults => [
    for (final email in scenario.emails)
      if (decisionFor(email) case final decision?)
        {
          'email_id': email.id,
          'decision_taken': decision.name,
          'expected_decision': email.expectedDecision.name,
          'decision_time_ms': _decisionTimes[email.id]!.inMilliseconds,
        },
  ];

  /// La ligne à envoyer dans `resultats_parties`, ou `null` si l'Utilisateur
  /// joue sans envoyer ses résultats.
  Map<String, Object>? get resultRow {
    final pseudo = this.pseudo;
    if (pseudo == null) return null;
    return {
      'id': id,
      'pseudo': pseudo,
      'scenario_id': scenario.id,
      'scenario_version': scenario.version,
      // L'heure de la partie, pas celle de l'envoi (qui peut être différé).
      'played_at': _startedAt.toUtc().toIso8601String(),
      'duration_seconds': elapsed.inSeconds,
      'score': score,
      'quota_reached': quotaReached,
      'timer_expired': timerExpired,
      'decisions': decisionsForResults,
    };
  }

  /// Le prochain email à traiter après [email], en reprenant au début de la
  /// liste. `null` quand tout est traité.
  Email? nextAfter(Email email) {
    final emails = scenario.emails;
    final index = emails.indexOf(email);
    final following = [...emails.skip(index + 1), ...emails.take(index)];
    return following.where((e) => decisionFor(e) == null).firstOrNull;
  }

  /// Rejouer la journée est une nouvelle partie, avec son propre résultat.
  void restart() {
    _id = const Uuid().v4();
    _decisions.clear();
    _decisionTimes.clear();
    _read.clear();
    _startedAt = _now();
    _openedAt = null;
    _pausedAt = null;
    _pauses = Duration.zero;
    notifyListeners();
  }
}
