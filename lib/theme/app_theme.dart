import 'package:flutter/material.dart';

// ============================================================
// PALET WARNA: California Beaches
// #FFC067 = Sandy Gold (warm accent)
// #66F4FF = Aqua Cyan (bright accent)
// #66C4FF = Sky Blue (primary)
// #7D99AA = Steel Blue (secondary/muted)
// ============================================================

class AppColors {
  // California Beaches Palette
  static const Color sandy     = Color(0xFFFFC067); // Sandy Gold
  static const Color aqua      = Color(0xFF66F4FF); // Aqua Cyan
  static const Color skyBlue   = Color(0xFF66C4FF); // Sky Blue (primary)
  static const Color steel     = Color(0xFF7D99AA); // Steel Blue (secondary)

  // Derived / supporting colors
  static const Color white     = Color(0xFFFFFFFF);
  static const Color background= Color(0xFFF0F8FF); // Alice Blue - latar lembut
  static const Color cardBg    = Color(0xFFFFFFFF);
  static const Color divider   = Color(0xFFD6EAF8);

  // Category colors
  static const Color important = Color(0xFFFF7B7B); // merah soft untuk penting
  static const Color normal    = Color(0xFF66C4FF); // biru sky untuk biasa

  // Text
  static const Color textPrimary   = Color(0xFF1A3A4A); // dark navy
  static const Color textSecondary = Color(0xFF5A7A8A); // steel muted
  static const Color textHint      = Color(0xFFAAC4D0); // light steel

  // Alias agar tidak perlu ubah referensi lama di file lain
  static const Color teal      = skyBlue;
  static const Color gold      = sandy;
  static const Color orange    = Color(0xFFFF7B7B);
  static const Color darkBrown = Color(0xFF1A3A4A);
  static const Color brown     = steel;
  static const Color cream     = background;
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.skyBlue,
          primary: AppColors.skyBlue,
          secondary: AppColors.sandy,
          surface: AppColors.background,
          background: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,

        // AppBar biru sky modern
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.skyBlue,
          foregroundColor: AppColors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),

        // Tombol utama
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.skyBlue,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // Input field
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
            borderSide:
                const BorderSide(color: AppColors.skyBlue, width: 2),
          ),
          labelStyle:
              const TextStyle(color: AppColors.textSecondary),
          hintStyle:
              const TextStyle(color: AppColors.textHint),
        ),

        // Card
        cardTheme: CardThemeData(
          color: AppColors.cardBg,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}