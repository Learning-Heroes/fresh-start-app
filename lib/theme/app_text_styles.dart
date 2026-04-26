import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextTheme textTheme = TextTheme(
    displayLarge: GoogleFonts.interTight(fontSize: 48, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.05, letterSpacing: -0.5),
    displayMedium: GoogleFonts.interTight(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.ink, height: 1.1, letterSpacing: -0.3),
    displaySmall: GoogleFonts.interTight(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.15),
    headlineLarge: GoogleFonts.interTight(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.2),
    headlineMedium: GoogleFonts.interTight(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink, height: 1.25),
    headlineSmall: GoogleFonts.interTight(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.ink),
    titleLarge: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
    titleMedium: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.ink),
    titleSmall: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
    bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.ink, height: 1.5),
    bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.ink, height: 1.5),
    bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.onSurfaceMuted, height: 1.4),
    labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
    labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink),
    labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.onSurfaceMuted),
  );

  /// Use for any number that updates frequently (kcal, macros, Bites) so digits don't jitter.
  static TextStyle tabularNum(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}