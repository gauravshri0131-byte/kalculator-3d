import 'package:flutter/material.dart';

/// KALCULATOR 3D Exact Color System
/// Defined per Master UI Reconstruction Specification V2.0 (Section 02)
class AppColors {
  // Background
  static const Color backgroundBase = Color(0xFFB37F2B);
  static const Color backgroundHighlight = Color(0xFFB08028);
  static const Color backgroundSecondaryShadow = Color(0xFFA06820);
  static const Color backgroundLightRegion = Color(0xFFB98532);
  static const Color backgroundDarkRegion = Color(0xFFA66E20);

  // 3D Digit Material
  static const Color digitFrontFace = Color(0xFF090900);
  static const Color digitPrimaryExtrusion = Color(0xFF171307);
  static const Color digitDeepSide = Color(0xFF0B0903);
  static const Color digitBevel = Color(0xFF25200F);
  static const Color digitEdgeHighlight = Color(0xFFB58A42);
  static const Color digitCastShadow = Color(0xFF4C310F);
  static const double digitCastShadowOpacity = 0.35;

  // Keypad
  static const Color keypadDarkText = Color(0xFF30230D);
  static const Color keypadLightOperators = Color(0xFFF2E9D5);
  static const Color keypadEquals = Color(0xFFA81732);
  static const Color keypadExpression = Color(0xFF624315);
  static const Color keypadSettingsIcon = Color(0xFF30230D);
}
