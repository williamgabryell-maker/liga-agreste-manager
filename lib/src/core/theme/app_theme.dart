import 'package:flutter/material.dart';

import '../ui/theme/app_colors.dart' as ui_colors;

abstract final class AppTheme {
  static ThemeData get dark {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: ui_colors.AppColors.primary,
          brightness: Brightness.dark,
          surface: ui_colors.AppColors.background,
        ).copyWith(
          primary: ui_colors.AppColors.primary,
          onPrimary: ui_colors.AppColors.background,
          surface: ui_colors.AppColors.background,
          onSurface: ui_colors.AppColors.textPrimary,
          outline: const Color(0xFF4C4A45),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ui_colors.AppColors.background,
      colorScheme: colorScheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ui_colors.AppColors.surface,
        labelStyle: const TextStyle(color: ui_colors.AppColors.mutedText),
        hintStyle: const TextStyle(color: ui_colors.AppColors.mutedText),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: ui_colors.AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: ui_colors.AppColors.primary,
            width: 1.5,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: ui_colors.AppColors.textPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.8,
        ),
        bodyMedium: TextStyle(color: ui_colors.AppColors.textPrimary),
        labelLarge: TextStyle(fontWeight: FontWeight.w700),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ui_colors.AppColors.primary,
          foregroundColor: ui_colors.AppColors.background,
          // Use a finite minimum width (avoid Size.fromHeight which yields
          // an infinite width constraint in some layouts)
          minimumSize: const Size(64, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
