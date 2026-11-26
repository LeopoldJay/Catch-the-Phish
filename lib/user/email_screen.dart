import 'package:flutter/material.dart';

import '../theme.dart';
import 'feedback_sheet.dart';
import 'game.dart';
import 'mail_theme.dart';
import 'mail_widgets.dart';
import 'result_outbox.dart';
import 'summary_screen.dart';
import 'user_scenario.dart';

/// Un email ouvert : on le lit, on décide, puis le feedback s'affiche.
class EmailScreen extends StatefulWidget {
  const EmailScreen({
    super.key,
    required this.game,
    required this.outbox,
    required this.email,
  });

  final Game game;
  final ResultOutbox outbox;
  final Email email;

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  bool _showDetails = false;
  bool _showFeedback = false;

  void _decide(Decision decision) {
    widget.game.decide(widget.email, decision);
    setState(() => _showFeedback = true);
  }

  /// Ouvre le prochain email à traiter, ou le récapitulatif s'il n'y en a
  /// plus.
  void _continue() {
    final game = widget.game;
    final next = game.nextAfter(widget.email);
    if (next == null) {
      _finishDay();
    } else {
      game.open(next);
      _replaceWith(EmailScreen(game: game, outbox: widget.outbox, email: next));
    }
  }

  /// Fin de la journée : tout est traité, ou le timer est écoulé.
  void _finishDay() {
    widget.game.finish();
    _replaceWith(SummaryScreen(game: widget.game, outbox: widget.outbox));
  }

  void _replaceWith(Widget screen) {
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final email = widget.email;
    final decision = game.decisionFor(email);

    // Retour pendant le feedback (bouton ou geste) : le temps reprend.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) game.resume();
      },
      child: Theme(
        data: mailTheme,
        child: Scaffold(
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(
                      game: game,
                      quota:
                          '${game.treatedCount}/${game.scenario.requiredQuota}',
                      onTimeUp: _finishDay,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 14,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text(
                                  email.subject,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    height: 1.25,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "Aujourd'hui, ${email.time}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: MailColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            _SenderRow(
                              email: email,
                              index: game.scenario.emails.indexOf(email),
                              detailsShown: _showDetails,
                              onToggleDetails: () =>
                                  setState(() => _showDetails = !_showDetails),
                            ),
                            if (_showDetails) _SenderDetails(email),
                            for (final paragraph in email.body)
                              email.links.contains(paragraph)
                                  ? _DisabledLink(paragraph)
                                  : Text(
                                      paragraph,
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        height: 1.5,
                                      ),
                                    ),
                            for (final attachment in email.attachments)
                              _Attachment(attachment),
                          ],
                        ),
                      ),
                    ),
                    if (decision == null)
                      _DecisionBar(onDecide: _decide)
                    else
                      _DecisionDone(decision),
                  ],
                ),
              ),
              if (_showFeedback && decision != null)
                Positioned.fill(
                  child: FeedbackSheet(
                    email: email,
                    decision: decision,
                    isLast: game.nextAfter(email) == null,
                    timed: game.scenario.timeLimit != null,
                    onContinue: _continue,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.game,
    required this.quota,
    required this.onTimeUp,
  });

  final Game game;
  final String quota;
  final VoidCallback onTimeUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          MailTextButton(
            '‹ Boîte',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                quota,
                style: const TextStyle(
                  fontSize: 14,
                  color: MailColors.textMuted,
                ),
              ),
              TimerPill(game: game, onTimeUp: onTimeUp),
            ],
          ),
        ],
      ),
    );
  }
}

/// « De : » et le nom de l'expéditeur. Son adresse n'apparaît qu'en
/// ouvrant les détails, comme dans une vraie messagerie.
class _SenderRow extends StatelessWidget {
  const _SenderRow({
    required this.email,
    required this.index,
    required this.detailsShown,
    required this.onToggleDetails,
  });

  final Email email;
  final int index;
  final bool detailsShown;
  final VoidCallback onToggleDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: Color(0xFFEEEEEE)),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text(
                'De :',
                style: TextStyle(fontSize: 15, color: MailColors.textMuted),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                  decoration: BoxDecoration(
                    color: MailColors.chip,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 7,
                    children: [
                      SenderAvatar(
                        name: email.senderName,
                        index: index,
                        small: true,
                      ),
                      Flexible(
                        child: Text(
                          email.senderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          MailTextButton(
            detailsShown ? 'Masquer' : 'Détails',
            fontSize: 16,
            onPressed: onToggleDetails,
          ),
        ],
      ),
    );
  }
}

class _SenderDetails extends StatelessWidget {
  const _SenderDetails(this.email);

  final Email email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        spacing: 6,
        children: [
          _DetailLine('Adresse', email.senderAddress),
          const _DetailLine('À', 'vous@nordaxis.example'),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: MailColors.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            breakableAddress(value),
            style: const TextStyle(fontFamily: AppFonts.mono, fontSize: 13.5),
          ),
        ),
      ],
    );
  }
}

/// Un lien du message, affiché mais jamais ouvrable.
class _DisabledLink extends StatelessWidget {
  const _DisabledLink(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCFCFD4)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            url,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF555555),
              decoration: TextDecoration.underline,
            ),
          ),
          const Text(
            'Lien désactivé dans le jeu',
            style: TextStyle(fontSize: 12, color: MailColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _Attachment extends StatelessWidget {
  const _Attachment(this.fileName);

  final String fileName;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: MailColors.fill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            // Icône de fichier avec la vraie extension : « EXE ».
            Container(
              width: 30,
              height: 36,
              alignment: Alignment.bottomCenter,
              padding: const EdgeInsets.only(bottom: 3),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFDDDDDD)),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                fileName.split('.').last.toUpperCase(),
                style: const TextStyle(
                  fontFamily: AppFonts.mono,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: MailColors.textMuted,
                ),
              ),
            ),
            Flexible(
              child: Text(fileName, style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecisionBar extends StatelessWidget {
  const _DecisionBar({required this.onDecide});

  final ValueChanged<Decision> onDecide;

  Widget _button(
    Decision decision,
    IconData icon, {
    required Color color,
    required Color background,
    BorderSide? border,
  }) {
    return Expanded(
      child: FilledButton(
        onPressed: () => onDecide(decision),
        style: FilledButton.styleFrom(
          foregroundColor: color,
          backgroundColor: background,
          side: border,
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        // Icône et texte : la décision ne repose pas que sur la couleur.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Icon(icon, size: 22),
            Text(decision.label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MailBottomBar(
      child: Row(
        spacing: 8,
        children: [
          _button(
            Decision.accept,
            Icons.check_rounded,
            color: MailColors.good,
            background: Colors.white,
            border: const BorderSide(color: MailColors.border),
          ),
          _button(
            Decision.report,
            Icons.flag_outlined,
            color: Colors.white,
            background: MailColors.report,
          ),
        ],
      ),
    );
  }
}

class _DecisionDone extends StatelessWidget {
  const _DecisionDone(this.decision);

  final Decision decision;

  @override
  Widget build(BuildContext context) {
    return MailBottomBar(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text.rich(
          TextSpan(
            text: 'Décision : ',
            children: [
              TextSpan(
                text: decision.doneLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: MailColors.text,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: MailColors.textSoft),
        ),
      ),
    );
  }
}
