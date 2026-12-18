import 'package:flutter/material.dart';

enum GridLineTheme {
  apex(
      name: 'Apex Night',
      background: Color(0xff080f1c),
      cardBackground: Color(0xff131f33),
      accentPrimary: Color(0xffc2fc4c),
      accentSecondary: Color(0xffa4da3e),
      accentTertiary: Color(0xff8ab2ff),
      textPrimary: Color(0xfff4f8ff),
      textSecondary: Color(0xffafbfda),
      textMuted: Color(0xff93a7c7),
      border: Color(0xff283a55)),
  carbonRed(
    name: 'Carbon Red',
    background: Color(0xFF0C0D0F),
    cardBackground: Color(0xFF1C1D20),
    accentPrimary: Color(0xFFD91E2B),
    accentSecondary: Color(0xFFFF3B30),
    accentTertiary: Color(0xFFFF5A50),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFC1C3CA),
    textMuted: Color(0xFF91949D),
    border: Color(0xFF393A3D),
  ),
  midnightBlue(
    name: 'Midnight Blue',
    background: Color(0xFF080D18),
    cardBackground: Color(0xFF121C2D),
    accentPrimary: Color(0xFF2684FF),
    accentSecondary: Color(0xFF5BA3FF),
    accentTertiary: Color(0xFF80BCFF),
    textPrimary: Color(0xFFF4F7FF),
    textSecondary: Color(0xFFA0AEC0),
    textMuted: Color(0xFF65748B),
    border: Color(0xFF1E2D45),
  ),
  titaniumSilver(
    name: 'Titanium Silver',
    background: Color(0xFF101214),
    cardBackground: Color(0xFF20252A),
    accentPrimary: Color(0xFFB7C0C9),
    accentSecondary: Color(0xFFD1D6DE),
    accentTertiary: Color(0xFFE8ECF0),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA0A5AE),
    textMuted: Color(0xFF656B75),
    border: Color(0xFF2E333A),
  ),
  racingGreen(
    name: 'Racing Green',
    background: Color(0xFF08120F),
    cardBackground: Color(0xFF14251E),
    accentPrimary: Color(0xFF00C781),
    accentSecondary: Color(0xFF33D49B),
    accentTertiary: Color(0xFF66E0B5),
    textPrimary: Color(0xFFF2FFF8),
    textSecondary: Color(0xFFA0D4BE),
    textMuted: Color(0xFF65957E),
    border: Color(0xFF1E3D30),
  ),
  championshipGold(
    name: 'Championship Gold',
    background: Color(0xFF11100B),
    cardBackground: Color(0xFF211E15),
    accentPrimary: Color(0xFFD6AE52),
    accentSecondary: Color(0xFFE4C070),
    accentTertiary: Color(0xFFF0D28E),
    textPrimary: Color(0xFFFFF9E9),
    textSecondary: Color(0xFFD4C498),
    textMuted: Color(0xFF9A8E6A),
    border: Color(0xFF3A3222),
  ),
  alpinePurple(
    name: 'Alpine Purple',
    background: Color(0xFF100D19),
    cardBackground: Color(0xFF211A30),
    accentPrimary: Color(0xFFA77BFF),
    accentSecondary: Color(0xFFBF9FFF),
    accentTertiary: Color(0xFFD7C3FF),
    textPrimary: Color(0xFFF8F3FF),
    textSecondary: Color(0xFFC4B0E8),
    textMuted: Color(0xFF8A78A8),
    border: Color(0xFF332850),
  );

  final String name;
  final Color background;
  final Color cardBackground;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color accentTertiary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;

  const GridLineTheme({
    required this.name,
    required this.background,
    required this.cardBackground,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.accentTertiary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
  });
}

// Team colors
class TeamColors {
  static const Map<String, Color> colors = {
    'red_bull': Color(0xFF3671C6),
    'ferrari': Color(0xFFE8002D),
    'mercedes': Color(0xFF27F4D2),
    'mclaren': Color(0xFFFF8000),
    'aston_martin': Color(0xFF229971),
    'alpine': Color(0xFF0090FF),
    'williams': Color(0xFF64C4FF),
    'rb': Color(0xFF6692FF),
    'kick_sauber': Color(0xFF52E252),
    'haas': Color(0xFFB6BABD),
  };

  static Color getColor(String? constructorId) {
    if (constructorId == null) return const Color(0xFF929292);
    return colors[constructorId] ?? const Color(0xFF929292);
  }
}
