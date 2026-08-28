import 'package:flutter/material.dart';

/// Brand palette for Vialimone: lemon yellow, gelato pistachio and cream.
class AppColors {
  const AppColors._();

  static const Color lemon = Color(0xFFF6C90E);
  static const Color lemonDark = Color(0xFFD9A400);
  static const Color pistachio = Color(0xFF8FBF7F);
  static const Color cream = Color(0xFFFFFBF0);
  static const Color charcoal = Color(0xFF2E2A24);
  static const Color mist = Color(0xFFEFE7D6);
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.lemon,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.lemonDark,
          secondary: AppColors.pistachio,
          surface: AppColors.cream,
        );

    final TextTheme textTheme = Typography.material2021().black.apply(
      bodyColor: AppColors.charcoal,
      displayColor: AppColors.charcoal,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.mist),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.lemonDark,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.charcoal,
          side: const BorderSide(color: AppColors.charcoal),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
