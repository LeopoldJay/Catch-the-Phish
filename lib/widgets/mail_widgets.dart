import 'package:flutter/material.dart';

import '../mail_theme.dart';
import '../theme.dart';

/// Points avec leur signe : « +2 », « -1 », « 0 ».
String formatPoints(int points) => points > 0 ? '+$points' : '$points';

/// Avatar rond d'un expéditeur : ses initiales sur un dégradé.
class SenderAvatar extends StatelessWidget {
  const SenderAvatar({
    super.key,
    required this.name,
    required this.index,
    this.small = false,
  });

  final String name;

  /// Position de l'email dans la boîte : choisit le dégradé.
  final int index;

  /// Petit avatar (ligne « De : ») avec une seule initiale.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final words = name.split(' ').take(small ? 1 : 2);
    final size = small ? 24.0 : 50.0;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: avatarColors[index % avatarColors.length],
        ),
      ),
      child: Text(
        words.map((word) => word[0]).join().toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: small ? 11 : 18,
          fontWeight: small ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }
}

/// Pastille du timer. Le tutoriel se joue sans timer.
class TimerPill extends StatelessWidget {
  const TimerPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: MailColors.chip,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Text(
        'Sans timer',
        style: TextStyle(
          fontFamily: AppFonts.mono,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF333333),
        ),
      ),
    );
  }
}

/// Petite carte grise : un libellé et une valeur (« Quota », « 2/5 »).
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: MailColors.fill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: MailColors.textMuted),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Petit titre de section en capitales (« POURQUOI »).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 13,
        letterSpacing: 0.5,
        color: MailColors.textMuted,
      ),
    );
  }
}

/// Bouton texte bleu, comme dans une messagerie (« ‹ Boîte »).
class MailTextButton extends StatelessWidget {
  const MailTextButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.fontSize = 17,
  });

  final String label;
  final VoidCallback onPressed;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: MailColors.blue,
        textStyle: TextStyle(fontSize: fontSize),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(label),
    );
  }
}

/// Grand bouton bleu (« Email suivant »).
class MailPrimaryButton extends StatelessWidget {
  const MailPrimaryButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: MailColors.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// Barre grise en bas d'écran, au-dessus de la barre de navigation système.
class MailBottomBar extends StatelessWidget {
  const MailBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: MailColors.bar,
        border: Border(top: BorderSide(color: MailColors.separator)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: child,
        ),
      ),
    );
  }
}
