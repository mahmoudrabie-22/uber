import 'package:flutter/material.dart';

/// Colours for the whole app.
///
/// The app is dark: [background] is the base, [surface] is a card, and
/// [surfaceAlt] is a chip or a secondary button on top of a card. Text is
/// white, secondary text is [textSecondary]. [accent] is the one colour
/// that carries the main action on a screen.
class AppColors {
  const AppColors._();

  // Backgrounds
  static const Color background = Color(0xFF161616);
  static const Color surface = Color(0xFF1E1E20);
  static const Color surfaceAlt = Color(0xFF26262A);
  static const Color surfaceHigh = Color(0xFF2E2E33);
  static const Color border = Color(0xFF32323A);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFC1C1C1);
  static const Color textMuted = Color(0xFF8E8E96);

  // Accents
  static const Color accent = Color(0xFF3B82F6);
  static const Color accentSoft = Color(0x333B82F6);
  static const Color success = Color(0xFF22C55E);
  static const Color successSoft = Color(0x3322C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0x33F59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0x33EF4444);
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  /// Soft shadow used under cards so they lift off the background.
  static List<BoxShadow> get cardShadow => const [
    BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static List<BoxShadow> get softShadow => const [
    BoxShadow(color: Color(0x4D000000), blurRadius: 12, offset: Offset(0, 4)),
  ];
}
