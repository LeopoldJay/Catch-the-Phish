import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';
import 'dsi_scenario.dart';
import 'dsi_session.dart';

/// Couleurs du terminal de la DSI (maquette « Hamecon Agent »).
abstract final class DsiColors {
  static const accent = Color(0xFF33B5E5);
  static const background = Color(0xFF101010);
  static const wallpaper = Color(0xFF061517);
  static const bar = Color(0xFF222222);
  static const divider = Color(0xFF2A2A2A);
  static const panel = Color(0xFF282828);
  static const panelBorder = Color(0xFF444444);
  static const text = Color(0xFFD6D6D6);
  static const textSoft = Color(0xFFB4B4B4);
  static const textMuted = Color(0xFF8A8A8A);
  static const detail = Color(0xFF9CC9D9);
  static const danger = Color(0xFFFF6B5E);
}

/// Habille un écran de la DSI : thème sombre et police du système, comme un
/// vieux terminal d'entreprise.
class DsiTheme extends StatelessWidget {
  const DsiTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: DsiColors.background,
        colorScheme: const ColorScheme.dark(
          primary: DsiColors.accent,
          surface: DsiColors.panel,
        ),
        dividerColor: DsiColors.divider,
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: DsiColors.panel,
          contentTextStyle: TextStyle(color: Colors.white, fontSize: 14.5),
          behavior: SnackBarBehavior.floating,
          shape: Border.fromBorderSide(BorderSide(color: Color(0xFF555555))),
        ),
      ),
      child: child,
    );
  }
}

/// Barre de titre d'un écran, soulignée de bleu.
class DsiBar extends StatelessWidget {
  const DsiBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.color = DsiColors.bar,
    this.large = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Color color;

  /// Bannière haute, pour les écrans consultés pendant la partie.
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: large ? 72 : 50),
      padding: EdgeInsets.only(left: leading == null ? 12 : 0, right: 6),
      decoration: BoxDecoration(
        color: color,
        border: const Border(
          bottom: BorderSide(color: DsiColors.accent, width: 2),
        ),
      ),
      child: Row(
        children: [
          ?leading,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: large ? 23 : 19,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9FB3B3),
                      ),
                    ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Intertitre bleu en capitales au-dessus d'une liste.
class DsiSectionHeader extends StatelessWidget {
  const DsiSectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.only(bottom: 5),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DsiColors.accent)),
      ),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: DsiColors.accent,
        ),
      ),
    );
  }
}

/// Rangée de boutons à plat, en bas d'un écran ou d'une boîte de dialogue.
class DsiButtonRow extends StatelessWidget {
  const DsiButtonRow({super.key, required this.buttons});

  final List<DsiRowButton> buttons;

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: Color(0xFF3A3A3A));
    return DecoratedBox(
      decoration: const BoxDecoration(border: Border(top: line)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, button) in buttons.indexed)
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(left: index == 0 ? BorderSide.none : line),
                  ),
                  child: button,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DsiRowButton extends StatelessWidget {
  const DsiRowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: primary ? DsiColors.accent : Colors.white,
        padding: const EdgeInsets.all(14),
        minimumSize: const Size(0, 48),
        shape: const RoundedRectangleBorder(),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: primary ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// Boîte de dialogue carrée, à titre bleu souligné.
class DsiDialog extends StatelessWidget {
  const DsiDialog({
    super.key,
    required this.title,
    required this.children,
    required this.buttons,
  });

  final String title;
  final List<Widget> children;
  final List<DsiRowButton> buttons;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: DsiColors.panel,
      insetPadding: const EdgeInsets.all(24),
      shape: const Border.fromBorderSide(
        BorderSide(color: DsiColors.panelBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: DsiColors.accent, width: 2),
                ),
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 20, color: DsiColors.accent),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            DsiButtonRow(buttons: buttons),
          ],
        ),
      ),
    );
  }
}

/// Le timer indicatif, rafraîchi chaque seconde. Il vire au rouge dans la
/// dernière minute.
class DsiTimerText extends StatefulWidget {
  const DsiTimerText({super.key, required this.session, required this.style});

  final DsiSession session;
  final TextStyle style;

  @override
  State<DsiTimerText> createState() => _DsiTimerTextState();
}

class _DsiTimerTextState extends State<DsiTimerText> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (widget.session.started) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final remaining = widget.session.remaining(DateTime.now());
        final ending =
            remaining != null && remaining < const Duration(minutes: 1);
        return Text(
          formatTimer(remaining),
          style: widget.style.copyWith(
            fontFamily: AppFonts.mono,
            color: ending ? DsiColors.danger : widget.style.color,
          ),
        );
      },
    );
  }
}

/// Une ligne du référentiel : identifiant, titre, détail et règle.
class ReferentialEntryTile extends StatelessWidget {
  const ReferentialEntryTile({
    super.key,
    required this.entry,
    this.showNewBadge = true,
    this.showTab = false,
  });

  final ReferentialEntry entry;
  final bool showNewBadge;
  final bool showTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DsiColors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 28),
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                entry.id,
                style: const TextStyle(
                  fontFamily: AppFonts.mono,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: DsiColors.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      entry.title,
                      style: const TextStyle(fontSize: 17, color: Colors.white),
                    ),
                    if (entry.isNew && showNewBadge) const _NewBadge(),
                  ],
                ),
                if (entry.detail case final detail?) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: const TextStyle(
                      fontFamily: AppFonts.mono,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: DsiColors.detail,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  entry.text,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.45,
                    color: DsiColors.textSoft,
                  ),
                ),
                if (showTab) ...[
                  const SizedBox(height: 4),
                  Text(
                    entry.tab.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: DsiColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DsiColors.accent,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      child: const Text(
        'NOUVEAU',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: DsiColors.background,
        ),
      ),
    );
  }
}
