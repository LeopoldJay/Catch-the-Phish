import 'package:flutter/material.dart';

import '../theme.dart';
import 'inbox_screen.dart';
import 'mail_theme.dart';
import 'mail_widgets.dart';
import 'result_outbox.dart';
import 'user_scenario.dart';
import 'user_scenario_repository.dart';

/// Choix de la journée : la même que celle chargée par la DSI.
class DayScreen extends StatefulWidget {
  const DayScreen({
    super.key,
    required this.repository,
    required this.outbox,
    this.pseudo,
  });

  final UserScenarioRepository repository;
  final ResultOutbox outbox;

  /// `null` : partie jouée sans envoi des résultats.
  final String? pseudo;

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late final Future<List<UserScenario>> _scenarios = widget.repository
      .loadAll();

  void _load(UserScenario scenario) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DayLoadedScreen(
          scenario: scenario,
          sourceLabel: widget.repository.sourceLabel,
          outbox: widget.outbox,
          pseudo: widget.pseudo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: mailTheme,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const MailBackBar('‹ Retour'),
              Expanded(
                child: FutureBuilder(
                  future: _scenarios,
                  builder: (context, snapshot) => ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                    children: [
                      const Text(
                        'Journée',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Choisissez la même journée que votre binôme.',
                        style: TextStyle(
                          fontSize: 15,
                          color: MailColors.textSoft,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (snapshot.hasError)
                        const Text(
                          'Impossible de charger les journées.',
                          style: TextStyle(fontSize: 15, color: MailColors.bad),
                        )
                      else if (snapshot.data case final scenarios?)
                        _DayList(scenarios: scenarios, onTap: _load)
                      else
                        const Center(child: CircularProgressIndicator()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList({required this.scenarios, required this.onTap});

  final List<UserScenario> scenarios;
  final ValueChanged<UserScenario> onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MailColors.fill,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, scenario) in scenarios.indexed) ...[
            if (index > 0) const Divider(height: 1, color: MailColors.border),
            _DayRow(scenario: scenario, onTap: () => onTap(scenario)),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.scenario, required this.onTap});

  final UserScenario scenario;
  final VoidCallback onTap;

  String get _meta {
    final limit = scenario.timeLimit;
    return '${scenario.emails.length} emails · '
        '${limit == null ? 'sans timer' : '${limit.inMinutes} min'}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'J${scenario.day}',
                style: const TextStyle(
                  fontFamily: AppFonts.mono,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MailColors.blue,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    scenario.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _meta,
                    style: const TextStyle(
                      fontSize: 14,
                      color: MailColors.textSoft,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Journée chargée : le code de version à comparer à l'oral avec la DSI,
/// puis le top départ, qui lance le timer.
class DayLoadedScreen extends StatelessWidget {
  const DayLoadedScreen({
    super.key,
    required this.scenario,
    required this.sourceLabel,
    required this.outbox,
    this.pseudo,
  });

  final UserScenario scenario;
  final String sourceLabel;
  final ResultOutbox outbox;
  final String? pseudo;

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 13, color: MailColors.textMuted);

    return Theme(
      data: mailTheme,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const MailBackBar('‹ Journée'),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      spacing: 18,
                      children: [
                        const Text(
                          'Journée chargée',
                          style: TextStyle(
                            fontSize: 15,
                            color: MailColors.textSoft,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: MailColors.fill,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            scenario.versionCode,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: AppFonts.mono,
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Text(
                          "Vérifiez à l'oral que les deux téléphones "
                          'affichent ce code.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.45,
                            color: Color(0xFF333333),
                          ),
                        ),
                        Column(
                          spacing: 4,
                          children: [
                            Text(
                              'Source : $sourceLabel',
                              textAlign: TextAlign.center,
                              style: small,
                            ),
                            Text(
                              pseudo == null
                                  ? 'Partie sans envoi des résultats'
                                  : 'Pseudo : $pseudo',
                              textAlign: TextAlign.center,
                              style: small,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                child: MailPrimaryButton(
                  'Top départ',
                  // « Quitter » dans la boîte ramènera au choix de la journée.
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => InboxScreen(
                        scenario: scenario,
                        outbox: outbox,
                        pseudo: pseudo,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
