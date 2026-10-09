import 'package:flutter/material.dart';

/// Couleurs de la maquette (claude.ai/design, « Hamecon App »).
abstract final class AppColors {
  static const paper = Color(0xFFEFE9DC);
  static const card = Color(0xFFFBF8F1);
  static const ink = Color(0xFF1D1B17);
  static const inkSoft = Color(0xFF4A453C);
  static const inkMuted = Color(0xFF6D665A);
  static const user = Color(0xFFE0512F);
  static const dsi = Color(0xFF2F6F64);
}

abstract final class AppFonts {
  static const sans = 'SpaceGrotesk';
  static const mono = 'JetBrainsMono';
}

/// Petit libellé en capitales (surtitres de la maquette).
const overlineStyle = TextStyle(
  fontFamily: AppFonts.mono,
  fontSize: 12,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.96,
  color: AppColors.inkMuted,
);

ThemeData buildAppTheme() {
  return ThemeData(
    fontFamily: AppFonts.sans,
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.dsi,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}
