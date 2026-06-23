import 'package:flutter/material.dart';

class AppTheme {
  // Cinematic Noir palette
  static const Color bgColor = Color(0xFF0F0F0F);
  static const Color primaryColor = Color(0xFF1A0908);
  static const Color cardColor = Color(0xFF1A1A1A);
  static const Color surfaceHigh = Color(0xFF2A2A2A);
  static const Color outlineVariant = Color(0xFF5E3F3B);

  static const Color accentColor = Color(0xFFE50914);
  static const Color redDark = Color(0xFFB20710);
  static const Color goldColor = Color(0xFFFABD00);
  static const Color heartColor = Color(0xFFE50914);

  static const Color textPrimary = Color(0xFFFFF5F3);
  static const Color textSecondary = Color(0xFFB8A29E);

  // Shared layout tokens (cards, glass panels, buttons).
  static const double cardRadius = 20.0;
  static const double radiusMd = 12.0;
  static const double glassBlur = 20.0;
  static const double authButtonHeight = 52.0;

  static const LinearGradient redGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [accentColor, redDark],
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: accentColor,
    scaffoldBackgroundColor: bgColor,
    fontFamily: 'Inter',
    colorScheme: const ColorScheme.dark(
      primary: accentColor,
      secondary: goldColor,
      surface: cardColor,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: textPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: cardColor,
      selectedItemColor: goldColor,
      unselectedItemColor: textSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: accentColor, width: 1.5),
      ),
      hintStyle: const TextStyle(color: textSecondary),
      prefixIconColor: textSecondary,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(color: textPrimary),
      bodyLarge: TextStyle(color: textPrimary),
      bodyMedium: TextStyle(color: textSecondary),
    ),
  );
}
