import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Primary Flame/Red (C44A3A)
  static const Color flame = Color(0xFFC44A3A);
  // Secondary Orange (D97A2B)
  static const Color pumpkin = Color(0xFFD97A2B);
  // Warm Sand Background (F2D479)
  static const Color sand = Color(0xFFF2D479);
  // Leaf Green (6FAF4F)
  static const Color leaf = Color(0xFF6FAF4F);

  // A very subtle off-white mixed with the sand hex for global scaffold backgrounds
  static const Color offWhite = Color(0xFFFCFAF5);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    // Lato is a highly readable cooking-friendly modern font
    final baseTextTheme = GoogleFonts.latoTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.offWhite,
      colorScheme: const ColorScheme.light(
        primary: AppColors.flame,
        secondary: AppColors.pumpkin,
        tertiary: AppColors.sand,
        surface: Colors.white,
        error: Colors.redAccent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.flame,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        // Fancy Editorial Font for AppBar
        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.playfairDisplay(
          textStyle: baseTextTheme.displayLarge,
          fontWeight: FontWeight.w700,
          color: AppColors.flame,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          textStyle: baseTextTheme.displayMedium,
          fontWeight: FontWeight.w700,
          color: AppColors.flame,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          textStyle: baseTextTheme.headlineMedium,
          fontWeight: FontWeight.w700,
          color: AppColors.flame,
        ),
        headlineSmall: GoogleFonts.playfairDisplay(
          textStyle: baseTextTheme.headlineSmall,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
        titleLarge: GoogleFonts.playfairDisplay(
          textStyle: baseTextTheme.titleLarge,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.flame,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.pumpkin,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.flame,
      ),
    );
  }
}
