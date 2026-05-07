import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette
  static const Color darkBrown = Color(0xFF3E1C00);
  static const Color brown = Color(0xFF7B3F00);
  static const Color gold = Color(0xFFD4A017);
  static const Color yellow = Color(0xFFF5C842);
  static const Color orange = Color(0xFFE07B39);
  static const Color teal = Color(0xFF2A7F62);
  static const Color cream = Color(0xFFFDF6EC);
  static const Color white = Color(0xFFFFFFFF);

  // Functional Colors
  static const Color important = Color(0xFFE07B39);   // orange untuk penting
  static const Color normal = Color(0xFF2A7F62);       // teal untuk biasa
  static const Color cardBg = Color(0xFFFFFAF0);
  static const Color divider = Color(0xFFE8D5B7);
  static const Color textPrimary = Color(0xFF3E1C00);
  static const Color textSecondary = Color(0xFF7B5C3E);
  static const Color textHint = Color(0xFFBFA880);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.teal,
          primary: AppColors.teal,
          secondary: AppColors.gold,
          surface: AppColors.cream,
          background: AppColors.cream,
        ),
        scaffoldBackgroundColor: AppColors.cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkBrown,
          foregroundColor: AppColors.cream,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: AppColors.cream,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.teal, width: 2),
          ),
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          hintStyle: const TextStyle(color: AppColors.textHint),
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardBg,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}