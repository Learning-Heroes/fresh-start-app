import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light = FlexThemeData.light(
    colors: const FlexSchemeColor(
      primary: AppColors.primary,
      primaryContainer: AppColors.primaryContainer,
      secondary: AppColors.accent,
      secondaryContainer: AppColors.accentContainer,
      tertiary: AppColors.highlight,
      tertiaryContainer: AppColors.highlightContainer,
      appBarColor: AppColors.paper,
      error: AppColors.danger,
    ),
    scaffoldBackground: AppColors.paper,
    surface: AppColors.paper,
    surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
    blendLevel: 4,
    appBarStyle: FlexAppBarStyle.background,
    appBarElevation: 0,
    subThemesData: const FlexSubThemesData(
      defaultRadius: AppSpacing.radiusLg,
      elevatedButtonRadius: AppSpacing.radiusFull,
      filledButtonRadius: AppSpacing.radiusFull,
      outlinedButtonRadius: AppSpacing.radiusFull,
      inputDecoratorRadius: AppSpacing.radiusMd,
      cardRadius: AppSpacing.radiusLg,
      bottomSheetRadius: AppSpacing.radiusLg,
      elevatedButtonElevation: 0,
      cardElevation: 0,
      thickBorderWidth: 1.5,
      bottomNavigationBarElevation: 0,
    ),
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    textTheme: AppTextStyles.textTheme,
    useMaterial3: true,
  );
}