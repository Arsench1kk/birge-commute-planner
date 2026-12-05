import 'package:flutter/material.dart';

ThemeData birgeTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF037AFB),
        brightness: brightness,
      ).copyWith(
        primary: Color(dark ? 0xFF388EFF : 0xFF005BC4),
        onPrimary: Color(dark ? 0xFF021638 : 0xFFFFFFFF),
        surface: Color(dark ? 0xFF021638 : 0xFFFFFFFF),
        surfaceContainerLow: Color(dark ? 0xFF0F2642 : 0xFFF8FAFC),
        surfaceContainer: Color(dark ? 0xFF1C3C5A : 0xFFEEF6FB),
        onSurface: Color(dark ? 0xFFF8FAFC : 0xFF021638),
        onSurfaceVariant: Color(dark ? 0xFFA8C1D5 : 0xFF526579),
        outlineVariant: Color(dark ? 0xFF284766 : 0xFFE2E8F0),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}
