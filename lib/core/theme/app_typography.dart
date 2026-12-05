import 'package:flutter/material.dart';

class AppTypography {
  /// Bold condensed tall geometric font for the main display
  /// (Bebas Neue with scale(0.90, 1.35))
  static TextStyle getDisplayFont({
    required double fontSize,
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 1.0,
  }) {
    return TextStyle(
      fontFamily: 'BebasNeue',
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontFamilyFallback: const ['SixCaps', 'sans-serif-condensed', 'Impact', 'Arial Black'],
    );
  }

  /// Top secondary readout font (condensed font, 28px)
  static TextStyle getSecondaryReadoutFont({
    double fontSize = 28.0,
    Color color = const Color.fromRGBO(26, 17, 5, 0.55),
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 1.2,
  }) {
    return TextStyle(
      fontFamily: 'BebasNeue',
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontFamilyFallback: const ['SixCaps', 'sans-serif-condensed', 'Impact', 'Arial'],
    );
  }

  /// Keypad numbers (0-9, ., +/-): tall, narrow condensed sans-serif (Oswald / Barlow Condensed, weight 400-500)
  static TextStyle getKeypadNumberFont({
    double fontSize = 34.0,
    Color color = const Color(0xFF1A1105),
    FontWeight fontWeight = FontWeight.w500,
    double letterSpacing = 0.5,
  }) {
    return TextStyle(
      fontFamily: 'BarlowCondensed',
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontFamilyFallback: const ['BebasNeue', 'sans-serif-condensed', 'Arial Narrow', 'Arial'],
    );
  }

  /// Keypad utility row (C, %): muted warm brown rgba(26, 17, 5, 0.5)
  static TextStyle getKeypadUtilityFont({
    double fontSize = 32.0,
    Color color = const Color.fromRGBO(26, 17, 5, 0.5),
    FontWeight fontWeight = FontWeight.w500,
    double letterSpacing = 0.5,
  }) {
    return TextStyle(
      fontFamily: 'BarlowCondensed',
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontFamilyFallback: const ['BebasNeue', 'sans-serif-condensed', 'Arial'],
    );
  }

  /// Keypad operators (÷, ×, -, +, =): 32px font size (+60%)
  static TextStyle getKeypadOperatorFont({
    double fontSize = 32.0,
    required Color color,
    FontWeight fontWeight = FontWeight.w500,
    double letterSpacing = 0.0,
  }) {
    return TextStyle(
      fontFamily: 'BarlowCondensed',
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontFamilyFallback: const ['BebasNeue', 'sans-serif-condensed', 'Arial'],
    );
  }

  static TextStyle getKeypadFont({
    required double fontSize,
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return getKeypadNumberFont(
      fontSize: fontSize,
      color: color ?? const Color(0xFF1A1105),
      fontWeight: fontWeight,
    );
  }

  static TextStyle getUiFont({
    required double fontSize,
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
    double letterSpacing = 0.0,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }
}
