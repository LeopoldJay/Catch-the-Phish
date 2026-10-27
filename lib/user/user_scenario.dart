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

/// L'entrée du référentiel de la DSI qui permettait de décider, citée dans le
/// feedback avec l'identifiant que la DSI voit : « P1 » (Mots de passe),
/// « A3 » (Claire Martin), « D1 » (nordaxis.example)…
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

  factory Email.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'] as Map<String, dynamic>;

    List<String> strings(String key) =>
        (json[key] as List<dynamic>).cast<String>();

    return Email(
      id: json['id'] as String,
      senderName: sender['name'] as String,
      senderAddress: sender['address'] as String,
      time: json['time'] as String,
      subject: json['subject'] as String,
      body: strings('body'),
      links: strings('links'),
      attachments: strings('attachments'),
      category: json['category'] as String,
      expectedDecision: Decision.values.byName(
        json['expected_decision'] as String,
      ),
      explanation: json['explanation'] as String,
      businessConsequence: json['business_consequence'] as String?,
      rules: [
        for (final rule
            in (json['referential_rules'] as List<dynamic>)
                .cast<Map<String, dynamic>>())
          RuleRef(rule['id'] as String, rule['title'] as String),
      ],
    );
  }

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
    required this.requiredQuota,
    this.timeLimit,
  });

  factory UserScenario.fromJson(Map<String, dynamic> json) {
    final seconds = json['time_limit_seconds'] as int?;

    return UserScenario(
      id: json['id'] as String,
      version: json['version'] as int,
      day: json['day'] as int,
      title: json['title'] as String,
      timeLimit: seconds == null ? null : Duration(seconds: seconds),
      requiredQuota: json['required_quota'] as int,
      emails: [
        for (final email
            in (json['emails'] as List<dynamic>).cast<Map<String, dynamic>>())
          Email.fromJson(email),
      ],
    );
  }

  final String id;
  final int version;

  /// Numéro de la journée : 0 pour le tutoriel.
  final int day;
  final String title;
  final List<Email> emails;

  /// Durée de la journée. `null` : sans timer, comme le tutoriel.
  final Duration? timeLimit;

  /// Nombre d'emails à traiter dans la journée. L'atteindre ne termine pas
  /// la journée.
  final int requiredQuota;

  /// Code à comparer à l'oral avec la DSI : « tutoriel · v1 ».
  String get versionCode => '$id · v$version';

  /// Score quand toutes les décisions sont justes.
  int get maxScore => emails.fold(
    0,
    (sum, email) => sum + email.pointsFor(email.expectedDecision),
  );
}
