import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // اللون الأساسي: تركواز مائل للزرقة (مأخوذ من أيقونة غَرْسُ الهُدَى)
  static const Color skyBlue = Color(0xFF4FA3E0);
  static const Color deepTeal = Color(0xFF1F6F78);
  static const Color sunGold = Color(0xFFF2B93B);
  static const Color grassGreen = Color(0xFF6BBF59);
  static const Color cream = Color(0xFFFFF8E6);
  static const Color darkBackground = Color(0xFF10252B);
  static const Color ink = Color(0xFF1B3A4B);
  static const Color lightInk = Color(0xFF5B7480);
  static const Color primary = deepTeal;
  static const Color accent = sunGold;

  // أسماء قديمة تستخدمها شاشات سابقة، وقيمها الآن من الألوان الجديدة.
  static const Color emeraldGreen = deepTeal;
  static const Color softGold = sunGold;
  static const Color parchment = cream;
  static const Color background = cream;
  static const Color sky = skyBlue;
  static const Color candy = Color(0xFFD9643A);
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
