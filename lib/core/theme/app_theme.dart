import 'package:flutter/material.dart';

/// ألوان مرحة مناسبة للأطفال.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF7C4DFF);
  static const Color sun = Color(0xFFFFC107);
  static const Color leaf = Color(0xFF43A047);
  static const Color sky = Color(0xFF29B6F6);
  static const Color candy = Color(0xFFFF5C8D);
  static const Color orange = Color(0xFFFF9800);
  static const Color background = Color(0xFFFFF8E1);
  static const Color ink = Color(0xFF3E2C6B);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.ink,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.ink,
        ),
        bodyMedium: TextStyle(fontSize: 16, color: AppColors.ink),
      ),
    );
  }
}
