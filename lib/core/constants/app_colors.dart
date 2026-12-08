import 'package:flutter/material.dart';

/// Color tokens matching `src/constants/colors.ts` in the React Native app.
class AppPalette {
  const AppPalette({
    required this.background,
    required this.card,
    required this.text,
    required this.textSecondary,
    required this.textPlaceholder,
    required this.border,
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.accent,
    required this.accentLight,
    required this.danger,
    required this.dangerLight,
    required this.success,
    required this.successLight,
    required this.warning,
    required this.white,
    required this.black,
    required this.gray,
    required this.darkGray,
    required this.lightGray,
    required this.green,
    required this.orange,
    required this.red,
    required this.blue,
    required this.isDark,
  });

  final Color background;
  final Color card;
  final Color text;
  final Color textSecondary;
  final Color textPlaceholder;
  final Color border;
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color accent;
  final Color accentLight;
  final Color danger;
  final Color dangerLight;
  final Color success;
  final Color successLight;
  final Color warning;
  final Color white;
  final Color black;
  final Color gray;
  final Color darkGray;
  final Color lightGray;
  final Color green;
  final Color orange;
  final Color red;
  final Color blue;
  final bool isDark;

  static const light = AppPalette(
    background: Color(0xFFF8FAFC),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF111D2D),
    textSecondary: Color(0xFF64748B),
    textPlaceholder: Color(0xFF94A3B8),
    border: Color(0xFFF1F5F9),
    primary: Color(0xFFCAA052),
    primaryLight: Color(0xFFFEF3C7),
    primaryDark: Color(0xFF111D2D),
    accent: Color(0xFF3B82F6),
    accentLight: Color(0xFFEFF6FF),
    danger: Color(0xFFEF4444),
    dangerLight: Color(0xFFFEF2F2),
    success: Color(0xFF22C55E),
    successLight: Color(0xFFF0FDF4),
    warning: Color(0xFFF59E0B),
    white: Color(0xFFFFFFFF),
    black: Color(0xFF000000),
    gray: Color(0xFF94A3B8),
    darkGray: Color(0xFF64748B),
    lightGray: Color(0xFFF1F5F9),
    green: Color(0xFF22C55E),
    orange: Color(0xFFF59E0B),
    red: Color(0xFFEF4444),
    blue: Color(0xFF3B82F6),
    isDark: false,
  );

  static const dark = AppPalette(
    background: Color(0xFF0F172A),
    card: Color(0xFF1E293B),
    text: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textPlaceholder: Color(0xFF64748B),
    border: Color(0xFF334155),
    primary: Color(0xFFCAA052),
    primaryLight: Color(0xFF451A03),
    primaryDark: Color(0xFF020617),
    accent: Color(0xFF60A5FA),
    accentLight: Color(0xFF1E3A8A),
    danger: Color(0xFFF87171),
    dangerLight: Color(0xFF450A0A),
    success: Color(0xFF4ADE80),
    successLight: Color(0xFF052E16),
    warning: Color(0xFFFBBF24),
    white: Color(0xFFFFFFFF),
    black: Color(0xFF000000),
    gray: Color(0xFF94A3B8),
    darkGray: Color(0xFF64748B),
    lightGray: Color(0xFF1E293B),
    green: Color(0xFF4ADE80),
    orange: Color(0xFFFBBF24),
    red: Color(0xFFF87171),
    blue: Color(0xFF60A5FA),
    isDark: true,
  );
}

class AppFontSizes {
  static const double xs = 12;
  static const double sm = 14;
  static const double md = 16;
  static const double lg = 18;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 28;
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
}

class AppBorderRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double round = 50;
}
