import 'package:flutter/material.dart';

import '../theme.dart';
import 'email_screen.dart';
import 'game.dart';
import 'mail_theme.dart';
import 'mail_widgets.dart';
import 'result_outbox.dart';
import 'summary_screen.dart';
import 'user_scenario.dart';

/// La boîte de réception d'une journée. Le score vit sur ce téléphone.
class InboxScreen extends StatefulWidget {
  const InboxScreen({
    super.key,
    required this.scenario,
    this.outbox = const ResultOutbox(),
    this.pseudo,
    this.clock,
  });

  final UserScenario scenario;
  final ResultOutbox outbox;

  /// `null` : partie jouée sans envoi des résultats.
  final String? pseudo;

  /// L'heure actuelle, remplaçable dans les tests.
  final DateTime Function()? clock;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late final _game = Game(
    widget.scenario,
    pseudo: widget.pseudo,
    clock: widget.clock,
  );

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  /// Fin de la journée, par le bouton ou par le timer.
  void _finishDay() {
    _game.finish();
    _open(SummaryScreen(game: _game, outbox: widget.outbox));
  }

  /// « Terminer la journée » avec des emails non traités : on demande
  /// confirmation, ils ne rapporteront aucun point.
  Future<void> _confirmFinish() async {
    final untreated = _game.scenario.emails.length - _game.treatedCount;
    if (untreated == 0) {
      _finishDay();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: mailTheme,
        child: AlertDialog(
          scrollable: true,
          title: const Text('Terminer la journée ?'),
          content: Text(
            untreated > 1
                ? '$untreated emails ne sont pas traités.'
                : '1 email n\'est pas traité.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Continuer'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Terminer'),
            ),
          ],
        ),
      ),
    );
    if ((confirmed ?? false) && mounted) _finishDay();
  }

  /// Quitter abandonne la journée : on demande confirmation. Le timer
  /// continue pendant la question.
  Future<void> _confirmQuit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: mailTheme,
        child: AlertDialog(
          scrollable: true,
          title: const Text('Quitter la journée ?'),
          content: const Text(
            'La partie en cours sera perdue et aucun résultat ne sera envoyé.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Continuer'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Quitter'),
            ),
          ],
        ),
      ),
    );
    if ((confirmed ?? false) && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scenario = _game.scenario;

    // « Quitter » et le retour d'Android passent tous deux par ici.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmQuit();
      },
      child: _buildInbox(scenario),
    );
  }

  Widget _buildInbox(UserScenario scenario) {
    return Theme(
      data: mailTheme,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: _game,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      MailTextButton(
                        'Quitter',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      TimerPill(game: _game, onTimeUp: _finishDay),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            const Text(
                              'Boîte de réception',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [
                                Expanded(
                                  child: StatCard(
                                    label: 'Quota',
                                    value:
                                        '${_game.treatedCount}/'
                                        '${scenario.requiredQuota}',
                                  ),
                                ),
                                Expanded(
                                  child: StatCard(
                                    label: 'Score',
                                    value: formatPoints(_game.score),
                                  ),
                                ),
                                Expanded(
                                  child: StatCard(
                                    label: 'Journée',
                                    value: 'J${scenario.day}',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      for (final (index, email) in scenario.emails.indexed)
                        _EmailTile(
                          email: email,
                          index: index,
                          read: _game.isRead(email),
                          decision: _game.decisionFor(email),
                          onTap: () {
                            _game.open(email);
                            _open(
                              EmailScreen(
                                game: _game,
                                outbox: widget.outbox,
                                email: email,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
                MailBottomBar(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          scenario.versionCode,
                          style: const TextStyle(
                            fontFamily: AppFonts.mono,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: MailColors.textSoft,
                          ),
                        ),
                      ),
                      MailTextButton(
                        'Terminer la journée',
                        fontSize: 16,
                        onPressed: _confirmFinish,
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
}

/// Une ligne de la boîte : expéditeur, sujet, début du message.
class _EmailTile extends StatelessWidget {
  const _EmailTile({
    required this.email,
    required this.index,
    required this.read,
    required this.decision,
    required this.onTap,
  });

  final Email email;
  final int index;
  final bool read;
  final Decision? decision;
  final VoidCallback onTap;

  /// Le début du message, sans la formule de politesse.
  String get _preview {
    final body = email.body;
    return body.first.startsWith('Bonjour') && body.length > 1
        ? body[1]
        : body.first;
  }

  @override
  Widget build(BuildContext context) {
    final decision = this.decision;
    const muted = TextStyle(fontSize: 14, color: MailColors.textMuted);

    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: decision == null ? 1 : 0.55,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              SenderAvatar(name: email.senderName, index: index),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: MailColors.separator),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          if (!read)
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: MailColors.blue,
                                shape: BoxShape.circle,
                              ),
                            ),
                          Expanded(
                            child: Text(
                              email.senderName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (email.attachments.isNotEmpty)
                            const Icon(
                              Icons.attach_file,
                              size: 15,
                              color: Color(0xFF9A9AA0),
                            ),
                          Text(email.time, style: muted),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: Color(0xFFC4C4C7),
                          ),
                        ],
                      ),
                      Text(
                        email.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14.5),
                      ),
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Text(
                              _preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: muted,
                            ),
                          ),
                          if (decision != null) _DecisionTag(decision),
                        ],
                      ),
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

/// Étiquette « Accepté » ou « Signalé » d'un email traité.
class _DecisionTag extends StatelessWidget {
  const _DecisionTag(this.decision);

  final Decision decision;

  @override
  Widget build(BuildContext context) {
    final accepted = decision == Decision.accept;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: accepted ? MailColors.acceptTag : MailColors.reportTag,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        decision.doneLabel,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: accepted ? MailColors.acceptTagText : MailColors.reportTagText,
        ),
      ),
    );
  }
}
