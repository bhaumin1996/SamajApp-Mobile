import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// UI/UX design tokens derived from the 52/22 Kadva Patel Samaj logo.
class AppColors {
  AppColors._();

  static const Color samajRed = Color(0xFFEA303D);
  static const Color deepRed = Color(0xFFC41E2E);
  static const Color maroon = Color(0xFF8E1220);
  static const Color haloYellow = Color(0xFFF8F908);
  static const Color gold = Color(0xFFDDC154);
  static const Color green = Color(0xFF074B26);
  static const Color cream = Color(0xFFFFF8EC);
  static const Color textDark = Color(0xFF2B1B17);
  static const Color textMuted = Color(0xFF6B5B55);
}

class AppTheme {
  AppTheme._();

  static ThemeData buildTheme({
    Color? primaryColor,
    Color? accentColor,
    bool largeTextForElders = false,
    String languageCode = 'gu',
  }) {
    final effectivePrimary = primaryColor ?? AppColors.deepRed;
    final scaleFactor = largeTextForElders ? 1.2 : 1.0;

    final baseTextTheme = languageCode == 'hi'
        ? GoogleFonts.notoSansDevanagariTextTheme()
        : GoogleFonts.notoSansGujaratiTextTheme();

    final scaledTextTheme = baseTextTheme.copyWith(
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 16 * scaleFactor,
        color: AppColors.textDark,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 16 * scaleFactor,
        color: AppColors.textDark,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontSize: 20 * scaleFactor,
        fontWeight: FontWeight.w700,
        color: AppColors.maroon,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 16 * scaleFactor,
        fontWeight: FontWeight.w600,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: effectivePrimary,
        primary: effectivePrimary,
        secondary: accentColor ?? AppColors.gold,
        surface: AppColors.cream,
        error: AppColors.samajRed,
      ),
      textTheme: scaledTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: effectivePrimary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: effectivePrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: effectivePrimary,
          side: BorderSide(color: effectivePrimary),
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: effectivePrimary, width: 2),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.gold,
        thickness: 1,
      ),
    );
  }
}
