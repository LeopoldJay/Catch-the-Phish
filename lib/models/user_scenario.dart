/// Décision de l'Utilisateur sur un email.
enum Decision {
  accept('Accepter', 'Accepté'),
  report('Signaler', 'Signalé');

  const Decision(this.label, this.doneLabel);

  /// Libellé du bouton : « Accepter ».
  final String label;

  /// Libellé une fois l'email traité : « Accepté ».
  final String doneLabel;
}

/// Ce que le référentiel de la DSI permettait de vérifier, cité dans le
/// feedback : une règle (« P1 », « Mots de passe ») ou une entrée
/// (« Annuaire », « Claire Martin »).
class RuleRef {
  const RuleRef(this.id, this.title);

  final String id;
  final String title;
}

/// Un email de la boîte de réception, avec son corrigé.
class Email {
  const Email({
    required this.id,
    required this.senderName,
    required this.senderAddress,
    required this.time,
    required this.subject,
    required this.body,
    this.links = const [],
    this.attachments = const [],
    required this.category,
    required this.expectedDecision,
    required this.explanation,
    this.businessConsequence,
    required this.rules,
  });

  final String id;
  final String senderName;
  final String senderAddress;

  /// Heure de réception affichée : « 08:12 ».
  final String time;
  final String subject;

  /// Paragraphes du corps. Un lien y figure comme un paragraphe à part.
  final List<String> body;
  final List<String> links;
  final List<String> attachments;

  /// Type d'email, regroupé dans le récapitulatif.
  final String category;

  // Corrigé : jamais affiché avant la décision.
  final Decision expectedDecision;
  final String explanation;

  /// Conséquence d'un faux positif (emails légitimes seulement).
  final String? businessConsequence;
  final List<RuleRef> rules;

  bool get isPhishing => expectedDecision == Decision.report;

  /// Matrice de score de docs/PLAN.md §3.
  int pointsFor(Decision decision) {
    if (isPhishing) return decision == Decision.report ? 2 : -2;
    return decision == Decision.accept ? 1 : -1;
  }
}

/// La part de l'Utilisateur d'un scénario (table `scenario_utilisateur`).
class UserScenario {
  const UserScenario({
    required this.id,
    required this.version,
    required this.day,
    required this.title,
    required this.emails,
    this.timeLimit,
  });

  final String id;
  final int version;

  /// Numéro de la journée : 0 pour le tutoriel.
  final int day;
  final String title;
  final List<Email> emails;

  /// Durée de la journée. `null` : sans timer, comme le tutoriel.
  final Duration? timeLimit;

  /// Code à comparer à l'oral avec la DSI : « tutoriel · v1 ».
  String get versionCode => '$id · v$version';

  /// Score quand toutes les décisions sont justes.
  int get maxScore => emails.fold(
    0,
    (sum, email) => sum + email.pointsFor(email.expectedDecision),
  );
}
