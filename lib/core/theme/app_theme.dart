import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color emeraldGreen = Color(0xFF0D4D3B);
  static const Color softGold = Color(0xFFC8A951);
  static const Color parchment = Color(0xFFFBF9F4);
  static const Color darkBackground = Color(0xFF121816);
  static const Color ink = Color(0xFF1E2923);
  static const Color lightInk = Color(0xFF64748B);
  static const Color primary = Color(0xFF0D4D3B);
  static const Color accent = Color(0xFFC8A951);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emeraldGreen,
      brightness: Brightness.light,
      primary: AppColors.emeraldGreen,
      secondary: AppColors.softGold,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.parchment,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.emeraldGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontFamily: 'AmiriQuran',
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: Colors.white,
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.ink,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.ink,
        ),
        bodyMedium: TextStyle(fontSize: 16, color: AppColors.ink),
      ),
    );
  }
}
