import 'package:flutter/material.dart';

import 'dsi_scenario.dart';

/// Les « applications » du terminal : chacune ouvre une vue du référentiel.
enum DsiApp {
  domains(
    label: 'Domaines',
    glyph: '@',
    section: 'Domaines de confiance',
    colors: [0xFF6FE0D2, 0xFF2FB3A6, 0xFF16918A, 0xFF0F6F6E],
    tab: ReferentialTab.domains,
  ),
  contacts(
    label: 'Annuaire',
    glyph: 'A–Z',
    section: 'Contacts',
    colors: [0xFF8FB8FF, 0xFF4F7FE0, 0xFF2F5CC0, 0xFF22438F],
    tab: ReferentialTab.contacts,
  ),
  procedures(
    label: 'Procédures',
    glyph: '§',
    section: 'Procédures internes',
    colors: [0xFFFFD97A, 0xFFE3AA2E, 0xFFC68A12, 0xFF8F6109],
    tab: ReferentialTab.procedures,
  ),
  signals(
    label: 'Signaux',
    glyph: '!',
    section: "Signaux d'alerte",
    colors: [0xFFFFA294, 0xFFE55A4A, 0xFFC93A2C, 0xFF8F231A],
    tab: ReferentialTab.signals,
  ),
  news(
    label: 'Nouveautés du jour',
    glyph: '★',
    section: "Nouveau aujourd'hui",
    colors: [0xFFD5A8FF, 0xFF9A5EE6, 0xFF7A3FC8, 0xFF512A8A],
  );

  const DsiApp({
    required this.label,
    required this.glyph,
    required this.section,
    required this.colors,
    this.tab,
  });

  final String label;
  final String glyph;
  final String section;
  final List<int> colors;

  /// La rubrique affichée, ou `null` pour les nouveautés, qui les traversent
  /// toutes.
  final ReferentialTab? tab;
}

/// Icône carrée à reflet, façon lanceur d'applications.
class DsiAppIcon extends StatelessWidget {
  const DsiAppIcon({
    super.key,
    required this.glyph,
    required this.colors,
    this.size = 58,
  });

  final String glyph;
  final List<int> colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: EdgeInsets.all(size / 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size / 11),
        border: Border.all(color: const Color(0x99000000)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final color in colors) Color(color)],
          stops: const [0, 0.48, 0.52, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xB3000000),
            offset: Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          glyph,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            shadows: const [
              Shadow(color: Color(0x99000000), offset: Offset(0, -1)),
            ],
          ),
        ),
      ),
    );
  }
}
