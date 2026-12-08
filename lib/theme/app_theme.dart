import 'package:flutter/material.dart';
import 'app_colors.dart';

/// AppTheme configuration for Material 3 with ATMOS design tokens
class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        onPrimary: AppColors.darkBackground,
        surface: AppColors.darkPrimarySurface,
        onSurface: AppColors.darkPrimaryText,
        secondary: AppColors.accentVariant,
        error: AppColors.error,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkPrimarySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.darkPrimaryText),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkElevatedSurface,
        thickness: 1,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accentVariant,
        onPrimary: Colors.white,
        surface: AppColors.lightPrimarySurface,
        onSurface: AppColors.lightPrimaryText,
        secondary: AppColors.accent,
        error: AppColors.error,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightPrimarySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.lightPrimaryText),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightElevatedSurface,
        thickness: 1,
      ),
    );
  }
}
