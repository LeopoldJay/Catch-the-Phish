import 'package:flutter/material.dart';

/// Couleurs de la messagerie de l'Utilisateur (maquette « Hamecon App »).
/// Contrairement à l'accueil, elle imite une messagerie moderne : fond blanc
/// et police du système.
abstract final class MailColors {
  static const blue = Color(0xFF1E7CF2);
  static const text = Color(0xFF111111);
  static const textSoft = Color(0xFF6B6B70);
  static const textMuted = Color(0xFF8A8A8E);
  static const separator = Color(0xFFE8E8EC);
  static const border = Color(0xFFE3E3E8);
  static const fill = Color(0xFFF4F4F7);
  static const chip = Color(0xFFF1F1F4);
  static const bar = Color(0xFFFAFAFA);

  static const good = Color(0xFF1F8A4C);
  static const bad = Color(0xFFC0362C);
  static const report = Color(0xFFD8342C);
  static const acceptTag = Color(0xFFE6F5EC);
  static const acceptTagText = Color(0xFF1F7A45);
  static const reportTag = Color(0xFFFDE8E7);
  static const reportTagText = Color(0xFFB3261E);
}

/// Couleurs des dégradés d'avatars, attribuées selon la position de l'email.
const avatarColors = [
  [Color(0xFF5B8CFF), Color(0xFFA24BF0)],
  [Color(0xFF3DDC97), Color(0xFF20B8A8)],
  [Color(0xFF35C8F0), Color(0xFF2A86F0)],
  [Color(0xFFF59B8A), Color(0xFFE46F7A)],
  [Color(0xFFE58AF0), Color(0xFFA86AF2)],
  [Color(0xFF2FE0E0), Color(0xFF27A3F0)],
  [Color(0xFFF5A36B), Color(0xFFEF6F8E)],
];

/// Thème des écrans de l'Utilisateur. Sans `fontFamily`, Flutter prend la
/// police du système (Roboto sur Android, SF Pro sur iOS).
final mailTheme = ThemeData(
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(
    seedColor: MailColors.blue,
    primary: MailColors.blue,
    surface: Colors.white,
    onSurface: MailColors.text,
  ),
);
