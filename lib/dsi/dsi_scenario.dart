/// Les quatre rubriques du référentiel.
enum ReferentialTab {
  domains('Domaines'),
  contacts('Annuaire'),
  procedures('Procédures'),
  signals('Signaux');

  const ReferentialTab(this.label);

  final String label;
}

/// Une entrée du référentiel, quelle que soit sa rubrique.
class ReferentialEntry {
  const ReferentialEntry({
    required this.id,
    required this.tab,
    required this.title,
    required this.text,
    this.detail,
    this.isNew = false,
  });

  /// Identifiant lu à voix haute : D1, A2, P3, S4…
  final String id;
  final ReferentialTab tab;
  final String title;
  final String text;

  /// Ligne technique optionnelle (adresse et poste d'un contact).
  final String? detail;

  /// Vrai si l'entrée apparaît pour la première fois dans cette journée.
  final bool isNew;
}

/// La part de la DSI pour une journée : le référentiel du jour.
class DsiScenario {
  const DsiScenario({
    required this.id,
    required this.version,
    required this.title,
    required this.entries,
    this.timeLimit,
  });

  factory DsiScenario.fromJson(Map<String, dynamic> json) {
    final referential = json['referential'] as Map<String, dynamic>;
    final seconds = json['time_limit_seconds'] as int?;

    List<Map<String, dynamic>> list(String key) =>
        (referential[key] as List<dynamic>).cast<Map<String, dynamic>>();

    ReferentialEntry rule(ReferentialTab tab, Map<String, dynamic> item) =>
        ReferentialEntry(
          id: item['id'] as String,
          tab: tab,
          title: item['title'] as String,
          text: item['text'] as String,
          isNew: item['is_new'] as bool? ?? false,
        );

    final domains = list('official_domains');
    final contacts = list('contacts');

    return DsiScenario(
      id: json['id'] as String,
      version: json['version'] as int,
      title: json['title'] as String,
      timeLimit: seconds == null ? null : Duration(seconds: seconds),
      entries: [
        for (final (index, item) in domains.indexed)
          ReferentialEntry(
            id: 'D${index + 1}',
            tab: ReferentialTab.domains,
            title: item['domain'] as String,
            text: item['description'] as String,
            isNew: item['is_new'] as bool? ?? false,
          ),
        for (final (index, item) in contacts.indexed)
          ReferentialEntry(
            id: 'A${index + 1}',
            tab: ReferentialTab.contacts,
            title: item['name'] as String,
            detail: [
              item['email'] as String,
              if (item['phone'] case final String phone) phone,
            ].join(' · '),
            text: item['role'] as String,
            isNew: item['is_new'] as bool? ?? false,
          ),
        for (final item in list('procedures'))
          rule(ReferentialTab.procedures, item),
        for (final item in list('warning_signals'))
          rule(ReferentialTab.signals, item),
      ],
    );
  }

  final String id;
  final int version;
  final String title;
  final List<ReferentialEntry> entries;

  /// Durée de la journée, ou `null` si elle se joue sans timer.
  final Duration? timeLimit;

  /// Code à comparer à l'oral avec l'Utilisateur avant le top départ.
  String get versionCode => '$id · v$version';

  List<ReferentialEntry> entriesOf(ReferentialTab tab) =>
      entries.where((entry) => entry.tab == tab).toList();

  List<ReferentialEntry> get newEntries =>
      entries.where((entry) => entry.isNew).toList();
}
