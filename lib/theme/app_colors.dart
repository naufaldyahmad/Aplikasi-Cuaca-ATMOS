import 'package:flutter/material.dart';

/// ATMOS Design Tokens - Color Palette
/// Tailored dark theme by default with clean contrast and refined accents,
/// plus a matching elegant light theme.
class AppColors {
  AppColors._();

  // Dark Theme Colors
  static const Color darkBackground = Color(0xFF0B0F16);
  static const Color darkPrimarySurface = Color(0xFF141B26);
  static const Color darkSecondarySurface = Color(0xFF1B2533);
  static const Color darkElevatedSurface = Color(0xFF222E3E);

  static const Color darkPrimaryText = Color(0xFFF7F9FC);
  static const Color darkSecondaryText = Color(0xFFA7B3C4);
  static const Color darkMutedText = Color(0xFF728093);

  // Light Theme Colors
  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightPrimarySurface = Color(0xFFFFFFFF);
  static const Color lightSecondarySurface = Color(0xFFEDF2F7);
  static const Color lightElevatedSurface = Color(0xFFE2E8F0);

  static const Color lightPrimaryText = Color(0xFF1A202C);
  static const Color lightSecondaryText = Color(0xFF4A5568);
  static const Color lightMutedText = Color(0xFF718096);

  // Brand & Semantic Accents
  static const Color accent = Color(0xFF9DC6F8);
  static const Color accentVariant = Color(0xFF689EE3);
  static const Color success = Color(0xFF7ED5B0);
  static const Color warning = Color(0xFFF1C27D);
  static const Color error = Color(0xFFF08C8C);

  // Weather Condition Gradients / Tints
  static const Color sunnyTint = Color(0xFFF6AD55);
  static const Color rainTint = Color(0xFF63B3ED);
  static const Color thunderTint = Color(0xFF9F7AEA);
  static const Color cloudTint = Color(0xFFA0AEC0);
}
