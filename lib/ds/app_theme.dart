import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Global theme for Knife Throw — halloween, dark, gold accents.
class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.bungeeTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.text,
        secondary: AppColors.secondary,
        onSecondary: AppColors.text,
        tertiary: AppColors.accent,
        onTertiary: AppColors.background,
        surface: AppColors.background,
        onSurface: AppColors.text,
        surfaceContainerHigh: AppColors.backgroundAlt,
        surfaceContainerHighest: AppColors.cardSurface,
        outline: AppColors.outline,
        outlineVariant: AppColors.outline,
        error: AppColors.danger,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.transparent,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      iconTheme: const IconThemeData(color: AppColors.text),
    );
  }
}
