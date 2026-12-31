import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static final ColorScheme lightColorScheme = ColorScheme.light(
    primary: AppColors.lightPrimary,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFC81E3A),
    onPrimaryContainer: const Color(0xFFFFDFDE),

    secondary: AppColors.lightSecondary,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFFD8A42),
    onSecondaryContainer: const Color(0xFF682C00),

    tertiary: AppColors.lightTertiary,
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFF007374),
    onTertiaryContainer: const Color(0xFF9FF5F5),

    error: const Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: const Color(0xFFFFDAD6),
    onErrorContainer: const Color(0xFF93000A),

    surface: AppColors.lightSurface,
    onSurface: AppColors.lightOnSurface,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: const Color(0xFFFFF0F0),
    surfaceContainer: const Color(0xFFFFE9E8),
    surfaceContainerHigh: const Color(0xFFFFE1E1),
    surfaceContainerHighest: const Color(0xFFF9DCDB),

    onSurfaceVariant: AppColors.lightOnSurfaceVariant,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightOutlineVariant,

    inverseSurface: const Color(0xFF3E2C2C),
    onInverseSurface: const Color(0xFFFFEDEC),
    inversePrimary: const Color(0xFFFFB3B3),
  );

  static final ColorScheme darkColorScheme = ColorScheme.dark(
    primary: AppColors.darkPrimary,
    onPrimary: const Color(0xFF680016),
    primaryContainer: const Color(0xFFC81E3A),
    onPrimaryContainer: const Color(0xFFFFDFDE),

    secondary: AppColors.darkSecondary,
    onSecondary: const Color(0xFF532200),
    secondaryContainer: const Color(0xFFAB4C00),
    onSecondaryContainer: const Color(0xFFFFE2D5),

    tertiary: AppColors.darkTertiary,
    onTertiary: const Color(0xFF003737),
    tertiaryContainer: const Color(0xFF007374),
    onTertiaryContainer: const Color(0xFF9FF5F5),

    error: const Color(0xFFFFB4AB),
    onError: const Color(0xFF690005),
    errorContainer: const Color(0xFF93000A),
    onErrorContainer: const Color(0xFFFFDAD6),

    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    surfaceContainerLowest: const Color(0xFF180A0B),
    surfaceContainerLow: const Color(0xFF271718),
    surfaceContainer: const Color(0xFF2C1B1B),
    surfaceContainerHigh: const Color(0xFF372626),
    surfaceContainerHighest: const Color(0xFF433030),

    onSurfaceVariant: AppColors.darkOnSurfaceVariant,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,

    inverseSurface: const Color(0xFFF9DCDB),
    onInverseSurface: const Color(0xFF3E2C2C),
    inversePrimary: const Color(0xFFBB1132),
  );

  static ThemeData get lightTheme {
    return _buildTheme(lightColorScheme);
  }

  static ThemeData get darkTheme {
    return _buildTheme(darkColorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,

      scaffoldBackgroundColor: colorScheme.surface,

      fontFamily: AppTypography.bodyFont,

      textTheme: AppTypography.textTheme.apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: colorScheme.onSurface,
        ),
      ),

      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerLow
            : const Color(0xFFFFF0F0),

        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.regular),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.regular),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.regular),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTypography.labelLarge,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
    );
  }
}
