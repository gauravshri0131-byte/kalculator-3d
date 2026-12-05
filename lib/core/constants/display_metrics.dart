/// KALCULATOR 3D Master Display Metrics
/// Defined per Master UI Reconstruction Specification V2.0 (Section 03, 06, 07, 08)
class DisplayMetrics {
  // Reference resolution
  static const double refWidth = 692.0;
  static const double refHeight = 1536.0;

  // Main Display Bounding Box (Section 03)
  // Left: 209 px (30.2%), Right: 487 px (70.4%), Top: 213 px (13.9%), Bottom: 662 px (43.1%)
  static const double mainDigitLeftFraction = 209.0 / refWidth;     // ~0.302
  static const double mainDigitRightFraction = 487.0 / refWidth;   // ~0.704
  static const double mainDigitTopFraction = 213.0 / refHeight;    // ~0.1387
  static const double mainDigitBottomFraction = 662.0 / refHeight; // ~0.4310

  static const double mainDigitWidthFraction = 278.0 / refWidth;   // ~0.4017 (40.2%)
  static const double mainDigitHeightFraction = 449.0 / refHeight; // ~0.2923 (29.2%)

  // Small Expression Display (Section 06)
  // X: 320–374 px, Y: 129–189 px
  static const double expressionTopFraction = 145.0 / refHeight;   // ~0.0944
  static const double expressionHeightFraction = 48.0 / refHeight;

  // Settings Icon (Section 07)
  // X: 85–92%, Y: 9–12%
  static const double settingsIconXFraction = 0.885;
  static const double settingsIconYFraction = 0.104;
  static const double settingsIconSize = 24.0;

  // Keypad Grid (Section 08)
  // Columns: 15.5%, 39.0%, 62.0%, 84.0%
  static const double col0Fraction = 0.155;
  static const double col1Fraction = 0.390;
  static const double col2Fraction = 0.620;
  static const double col3Fraction = 0.840;

  // Rows: First row ~54%, Last row ~91%
  static const double row0Fraction = 0.5400; // C, %, ⌫, ÷
  static const double row1Fraction = 0.6325; // 7, 8, 9, ×
  static const double row2Fraction = 0.7250; // 4, 5, 6, -
  static const double row3Fraction = 0.8175; // 1, 2, 3, +
  static const double row4Fraction = 0.9100; // 0, ., +/-, =

  // 3D Geometry Extrusion Parameters (Section 04)
  // Depth: 6–9% of visible digit height (approx 27–40 px for 449 px height)
  static const double extrusionDepthFraction = 0.075; // 7.5% -> ~33.7 px
  // Bevel width: 1.5–2.5% of front-face stroke width
  static const double bevelWidthFraction = 0.020;

  // Cast Shadow (Section 04)
  static const double shadowOffsetXRef = 10.0;
  static const double shadowOffsetYRef = 26.0;
  static const double shadowBlurRadiusRef = 18.0;
  static const double shadowOpacity = 0.35;
}
