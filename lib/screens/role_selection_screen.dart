import 'package:flutter/material.dart';

import '../app.dart';
import '../theme.dart';
import 'dsi_screen.dart';
import 'user_screen.dart';

/// Page d'accueil : chaque joueur choisit son rôle sur son téléphone.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 36, 22, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        appName,
                        style: TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -2.24,
                          height: 0.92,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 310),
                        child: const Text(
                          "L'un trie les emails, l'autre détient le "
                          'référentiel du jour. Vous ne communiquez '
                          "qu'à l'oral.",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.45,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const ColoredBox(
                        color: AppColors.ink,
                        child: SizedBox(height: 2),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Qui tient ce téléphone ?'.toUpperCase(),
                        style: overlineStyle,
                      ),
                      const SizedBox(height: 18),
                      _RoleCard(
                        color: AppColors.user,
                        title: 'Utilisateur',
                        description:
                            'Traite la boîte mail. Le score et le timer '
                            'vivent sur ce téléphone.',
                        onTap: () => _open(context, const UserScreen()),
                      ),
                      const SizedBox(height: 18),
                      _RoleCard(
                        color: AppColors.dsi,
                        title: 'DSI',
                        description:
                            'Consulte le référentiel du jour sur le terminal '
                            "de l'entreprise et guide l'utilisateur.",
                        onTap: () => _open(context, const DsiScreen()),
                      ),
                      const SizedBox(height: 18),
                      const Spacer(),
                      const _Step(
                        '01',
                        'Chacun choisit un rôle sur son téléphone.',
                      ),
                      const SizedBox(height: 8),
                      const _Step(
                        '02',
                        'Chargez la même journée et comparez le code.',
                      ),
                      const SizedBox(height: 8),
                      const _Step(
                        '03',
                        "Rien n'est synchronisé : parlez-vous.",
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatefulWidget {
  const _RoleCard({
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    const border = BorderSide(color: AppColors.ink, width: 2);
    // Enfoncée, la carte glisse vers son ombre (5 px au repos, 2 px appuyée).
    final shift = _pressed ? 3.0 : 0.0;

    return Semantics(
      button: true,
      label: '${widget.title}. ${widget.description}',
      excludeSemantics: true,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: Transform.translate(
          offset: Offset(shift, shift),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.card,
              border: const Border.fromBorderSide(border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink,
                  offset: Offset(5 - shift, 5 - shift),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 18,
                      decoration: BoxDecoration(
                        color: widget.color,
                        border: const Border(right: border),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.description,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: AppColors.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.text);

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            number,
            style: const TextStyle(
              fontFamily: AppFonts.mono,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
          ),
        ),
      ],
    );
  }
}
