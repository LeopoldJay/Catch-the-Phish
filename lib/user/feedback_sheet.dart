import 'package:flutter/material.dart';

import '../theme.dart';
import 'mail_theme.dart';
import 'mail_widgets.dart';
import 'user_scenario.dart';

/// Le feedback pédagogique, en bas de l'écran, après chaque décision.
class FeedbackSheet extends StatelessWidget {
  const FeedbackSheet({
    super.key,
    required this.email,
    required this.decision,
    required this.isLast,
    required this.timed,
    required this.onContinue,
  });

  final Email email;
  final Decision decision;
  final bool isLast;

  /// Journée avec timer : il est en pause pendant le feedback.
  final bool timed;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final correct = decision == email.expectedDecision;
    final color = correct ? MailColors.good : MailColors.bad;
    final falsePositive = !email.isPhishing && decision == Decision.report;
    final falseNegative = email.isPhishing && decision == Decision.accept;
    const bodyStyle = TextStyle(fontSize: 15.5, height: 1.5);

    return Stack(
      children: [
        // Bloque l'email en dessous : on ne peut que continuer.
        const ModalBarrier(color: Color(0x52000000), dismissible: false),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.88,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 30,
                  offset: Offset(0, -8),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4D4D8),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _PausePill(timed: timed),
                    ),
                    Row(
                      spacing: 12,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            correct
                                ? Icons.check_rounded
                                : Icons.priority_high_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                correct ? 'Bien vu !' : 'Pas tout à fait',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Vous : ${decision.doneLabel} · Attendu : '
                                '${email.expectedDecision.label}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: MailColors.textSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatPoints(email.pointsFor(decision)),
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    if (falseNegative)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECEC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          "Faux négatif : c'était un phishing, et vous "
                          "l'avez laissé passer.",
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: Color(0xFF8A1C1C),
                          ),
                        ),
                      ),
                    if (falsePositive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF6E5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Faux positif : ce message était légitime.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: Color(0xFF6A4300),
                          ),
                        ),
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        const SectionLabel('Pourquoi'),
                        Text(email.explanation, style: bodyStyle),
                      ],
                    ),
                    if (falsePositive && email.businessConsequence != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          const SectionLabel("Conséquence pour l'entreprise"),
                          Text(email.businessConsequence!, style: bodyStyle),
                        ],
                      ),
                    _Rules(email.rules),
                    MailPrimaryButton(
                      isLast ? 'Voir le récapitulatif' : 'Email suivant',
                      onPressed: onContinue,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PausePill extends StatelessWidget {
  const _PausePill({required this.timed});

  final bool timed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: MailColors.chip,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          const Icon(Icons.pause_rounded, size: 14, color: MailColors.textSoft),
          Flexible(
            child: Text(
              timed ? 'Timer en pause' : 'Tutoriel : prenez votre temps',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: MailColors.textSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Les règles de la DSI qui permettaient de décider.
class _Rules extends StatelessWidget {
  const _Rules(this.rules);

  final List<RuleRef> rules;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1559B3);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF5FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text(
            'Dans le référentiel de la DSI',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: blue,
            ),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final rule in rules)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${rule.id}  ',
                          style: const TextStyle(
                            fontFamily: AppFonts.mono,
                            fontWeight: FontWeight.w600,
                            color: blue,
                          ),
                        ),
                        TextSpan(text: rule.title),
                      ],
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
