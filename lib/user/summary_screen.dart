import 'package:flutter/material.dart';

import 'game.dart';
import 'mail_theme.dart';
import 'mail_widgets.dart';
import 'result_outbox.dart';

/// Où en est l'envoi du résultat de la partie.
enum _Sending {
  disabled('Partie sans envoi des résultats'),
  inProgress('Envoi des résultats…'),
  sent('Résultats envoyés'),
  queued('Résultats enregistrés : envoi au prochain lancement');

  const _Sending(this.label);

  final String label;
}

/// Récapitulatif de fin de journée : score, quota et réussite par type
/// d'email. C'est ici que le résultat de la partie est envoyé.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key, required this.game, required this.outbox});

  final Game game;
  final ResultOutbox outbox;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  var _sending = _Sending.disabled;

  Game get game => widget.game;

  @override
  void initState() {
    super.initState();
    final row = game.resultRow;
    if (row != null) {
      _sending = _Sending.inProgress;
      _send(row);
    }
  }

  /// Met le résultat en file d'attente, puis tente l'envoi. En cas d'échec,
  /// il reste sur le téléphone jusqu'au prochain lancement de l'app.
  Future<void> _send(Map<String, Object> row) async {
    var sent = false;
    try {
      sent = await widget.outbox.submit(row);
    } catch (_) {
      // Stockage local indisponible : rien à faire de plus.
    }
    if (mounted) {
      setState(() => _sending = sent ? _Sending.sent : _Sending.queued);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scenario = game.scenario;
    final emails = scenario.emails;
    final untreated = emails.length - game.treatedCount;
    final results = [
      for (final category in {for (final email in emails) email.category})
        _categoryRow(category),
      if (untreated > 0)
        _ResultRow(
          label: 'Non traités',
          value: '$untreated email${untreated > 1 ? 's' : ''}',
          ok: null,
        ),
    ];

    // La journée est finie : le retour d'Android mène à l'accueil, pas à la
    // boîte de réception.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome(context);
      },
      child: Theme(
        data: mailTheme,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(
                              game.timerExpired
                                  ? 'Temps écoulé : journée terminée'
                                  : 'Journée terminée',
                              style: const TextStyle(
                                fontSize: 14,
                                color: MailColors.textMuted,
                              ),
                            ),
                            Text(
                              scenario.title,
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        _ScoreCard(
                          score: game.score,
                          maxScore: scenario.maxScore,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            Expanded(
                              child: StatCard(
                                label: 'Quota',
                                value:
                                    '${game.treatedCount}/'
                                    '${scenario.requiredQuota} · '
                                    '${game.quotaReached ? 'atteint' : 'non atteint'}',
                              ),
                            ),
                            Expanded(
                              child: StatCard(
                                label: 'Temps de jeu',
                                value: formatDuration(game.elapsed),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: SectionLabel("Par type d'email"),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: MailColors.fill,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                children: [
                                  for (final (index, row)
                                      in results.indexed) ...[
                                    if (index > 0)
                                      const Divider(
                                        height: 1,
                                        color: MailColors.border,
                                      ),
                                    row,
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _sending.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: MailColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      MailPrimaryButton(
                        'Rejouer la journée',
                        onPressed: () {
                          game.restart();
                          // La boîte de réception est juste en dessous.
                          Navigator.of(context).pop();
                        },
                      ),
                      MailTextButton(
                        "Retour à l'accueil",
                        fontSize: 16,
                        onPressed: () => _goHome(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  /// « 1/2 corrects » pour une catégorie d'emails. Seuls les emails traités
  /// comptent : les autres sont dans la ligne « Non traités ».
  Widget _categoryRow(String category) {
    final treated = game.scenario.emails.where(
      (email) => email.category == category && game.decisionFor(email) != null,
    );
    final total = treated.length;
    if (total == 0) {
      return _ResultRow(label: category, value: 'non traité', ok: null);
    }
    final correct = treated.where(game.isCorrect).length;

    return _ResultRow(
      label: category,
      value: '$correct/$total correct${total > 1 ? 's' : ''}',
      ok: correct == total,
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score, required this.maxScore});

  final int score;
  final int maxScore;

  @override
  Widget build(BuildContext context) {
    const soft = TextStyle(fontSize: 14, color: MailColors.textSoft);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEEF3FF), Color(0xFFF5EDFF)],
        ),
      ),
      child: Column(
        spacing: 4,
        children: [
          Text(
            'SCORE',
            style: soft.copyWith(fontSize: 13, letterSpacing: 0.65),
          ),
          Text(
            formatPoints(score),
            style: const TextStyle(
              fontSize: 56,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'sur $maxScore points possibles',
            textAlign: TextAlign.center,
            style: soft,
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    required this.ok,
  });

  final String label;
  final String value;

  /// `true` en vert, `false` en rouge, `null` en gris (non traité).
  final bool? ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 10,
        children: [
          Expanded(
            flex: 3,
            child: Text(label, style: const TextStyle(fontSize: 15)),
          ),
          Flexible(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: switch (ok) {
                  true => MailColors.acceptTagText,
                  false => MailColors.reportTagText,
                  null => MailColors.textMuted,
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
