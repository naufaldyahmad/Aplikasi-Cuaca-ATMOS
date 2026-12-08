import 'package:flutter/material.dart';

/// ATMOS Typography tokens
/// Clear, accessible typographic hierarchy with graceful fallback font stack.
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Roboto'; // Standard high-legibility system font

  static TextStyle heroTemperature(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 92,
        fontWeight: FontWeight.w200,
        letterSpacing: -2.5,
        height: 1.0,
        color: color,
      );

  static TextStyle screenTitle(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle sectionHeading(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle cardHeading(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle body(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle micro(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: color,
      );
}
