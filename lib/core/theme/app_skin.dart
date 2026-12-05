import 'package:flutter/material.dart';

enum AppSkinId {
  andy,
  graphite,
  chroma,
  opal,
  karat,
  cedar,
  normal,
  wireframe,
}

class SkinDefinition {
  final AppSkinId id;
  final String name;
  final bool isPremium;
  final Color backgroundColor;
  final Color idleZeroColor;
  final Color activeDigitColor;
  final Color expressionColor;
  final Color equationEqualsColor;
  final Color digitFaceColor;
  final List<Color>? digitFaceGradient;
  final Color digitHighlightColor;
  final Color extrusionStartColor;
  final Color extrusionEndColor;
  final Color shadowColor;
  final double shadowBlur;
  final Offset shadowOffset;
  final double extrusionAngle; // radians
  final double extrusionStep;
  final int extrusionLayers;
  final Color burstColor;
  
  // Keypad colors
  final Color keypadNumberColor;
  final Color keypadOperatorColor;
  final Color keypadTopRowColor;
  final Color keypadEqualsColor;
  final Color keypadEqualsTextColor;
  final Color keypadSignColor;
  final Color settingsIconColor;
  
  // Carousel Card & 3D Cube preview colors
  final Color cardBg;
  final Color cardText;
  final Color cubeTopColor;
  final Color cubeLeftColor;
  final Color cubeRightColor;
  final Color cubeEdgeColor;

  const SkinDefinition({
    required this.id,
    required this.name,
    required this.isPremium,
    required this.backgroundColor,
    required this.idleZeroColor,
    required this.activeDigitColor,
    required this.expressionColor,
    required this.equationEqualsColor,
    required this.digitFaceColor,
    this.digitFaceGradient,
    required this.digitHighlightColor,
    required this.extrusionStartColor,
    required this.extrusionEndColor,
    required this.shadowColor,
    this.shadowBlur = 30.0,
    this.shadowOffset = const Offset(-14.0, 24.0),
    this.extrusionAngle = 1.95,
    this.extrusionStep = 1.15,
    this.extrusionLayers = 18,
    required this.burstColor,
    required this.keypadNumberColor,
    required this.keypadOperatorColor,
    required this.keypadTopRowColor,
    required this.keypadEqualsColor,
    required this.keypadEqualsTextColor,
    required this.keypadSignColor,
    required this.settingsIconColor,
    required this.cardBg,
    required this.cardText,
    required this.cubeTopColor,
    required this.cubeLeftColor,
    required this.cubeRightColor,
    required this.cubeEdgeColor,
  });

  Color getExtrusionColor(int layerIndex) {
    final t = layerIndex / (extrusionLayers > 1 ? extrusionLayers - 1 : 1);
    return Color.lerp(extrusionStartColor, extrusionEndColor, t) ?? extrusionEndColor;
  }
}

class AppSkins {
  // Andy (Default Muted Golden Ochre) - Master Reconstruction Spec V2
  static const SkinDefinition andy = SkinDefinition(
    id: AppSkinId.andy,
    name: 'Andy',
    isPremium: false,
    backgroundColor: Color(0xFFB37F2B),
    idleZeroColor: Color(0xFFB37F2B),
    activeDigitColor: Color(0xFF090900),
    expressionColor: Color(0xFF624315),
    equationEqualsColor: Color(0xFFA81732),
    digitFaceColor: Color(0xFF090900),
    digitFaceGradient: [Color(0xFF121200), Color(0xFF090900)],
    digitHighlightColor: Color(0xFFB58A42),
    extrusionStartColor: Color(0xFF171307),
    extrusionEndColor: Color(0xFF0B0903),
    shadowColor: Color(0xFF4C310F),
    shadowBlur: 18.0,
    shadowOffset: Offset(10.0, 26.0),
    extrusionAngle: 1.25, // Downwards and slightly right
    extrusionStep: 1.4,
    extrusionLayers: 16,
    burstColor: Color(0xFFFFF7D6),
    keypadNumberColor: Color(0xFF30230D),
    keypadOperatorColor: Color(0xFFF2E9D5),
    keypadTopRowColor: Color(0xFF30230D),
    keypadEqualsColor: Color(0xFFA81732),
    keypadEqualsTextColor: Color(0xFFFFFFFF),
    keypadSignColor: Color(0xFF30230D),
    settingsIconColor: Color(0xFF30230D),
    cardBg: Color(0xFFB37F2B),
    cardText: Color(0xFF30230D),
    cubeTopColor: Color(0xFFB98532),
    cubeLeftColor: Color(0xFFB37F2B),
    cubeRightColor: Color(0xFFA66E20),
    cubeEdgeColor: Color(0xFFB58A42),
  );

  // Graphite (Matte Dark)
  static const SkinDefinition graphite = SkinDefinition(
    id: AppSkinId.graphite,
    name: 'Graphite',
    isPremium: false,
    backgroundColor: Color(0xFF191919),
    idleZeroColor: Color(0xFF222222),
    activeDigitColor: Color(0xFFD8D8D8),
    expressionColor: Color(0xFF707070),
    equationEqualsColor: Color(0xFFC96576),
    digitFaceColor: Color(0xFFD8D8D8),
    digitFaceGradient: [Color(0xFFEEEEEE), Color(0xFFCCCCCC)],
    digitHighlightColor: Color(0x80FFFFFF),
    extrusionStartColor: Color(0xFF2C2F38),
    extrusionEndColor: Color(0xFF0F1014),
    shadowColor: Color(0xBF000000), // #000000 with 0.75 opacity
    shadowBlur: 32.0,
    shadowOffset: Offset(-14.0, 26.0),
    extrusionAngle: 1.95,
    extrusionStep: 1.15,
    extrusionLayers: 18,
    burstColor: Color(0xFFFFFFFF),
    keypadNumberColor: Color(0xFFE4E4E4),
    keypadOperatorColor: Color(0xFFDF9B1A),
    keypadTopRowColor: Color(0xFF7A7A7A),
    keypadEqualsColor: Color(0xFFD46A7E),
    keypadEqualsTextColor: Color(0xFFFFFFFF),
    keypadSignColor: Color(0xFFE4E4E4),
    settingsIconColor: Color(0xFF7A7A7A),
    cardBg: Color(0xFF1C1C1E),
    cardText: Color(0xFFFFFFFF),
    cubeTopColor: Color(0xFF3A3A3C),
    cubeLeftColor: Color(0xFF252528),
    cubeRightColor: Color(0xFF141416),
    cubeEdgeColor: Color(0xFF55555A),
  );

  // Chroma (Iridescent Dark)
  static const SkinDefinition chroma = SkinDefinition(
    id: AppSkinId.chroma,
    name: 'Chroma',
    isPremium: false,
    backgroundColor: Color(0xFF111115),
    idleZeroColor: Color(0xFF1C1C24),
    activeDigitColor: Color(0xFFFFFFFF),
    expressionColor: Color(0xFF888899),
    equationEqualsColor: Color(0xFFFF3366),
    digitFaceColor: Color(0xFFFFFFFF),
    digitFaceGradient: [Color(0xFFFFFFFF), Color(0xFFE6F4FF)],
    digitHighlightColor: Color(0xFF00E5FF),
    extrusionStartColor: Color(0xFF1A1A2E),
    extrusionEndColor: Color(0xFF080812),
    shadowColor: Color(0xCC000000), // #000000 with 0.80 opacity
    shadowBlur: 34.0,
    shadowOffset: Offset(-14.0, 26.0),
    extrusionAngle: 1.95,
    extrusionStep: 1.15,
    extrusionLayers: 18,
    burstColor: Color(0xFF00E5FF),
    keypadNumberColor: Color(0xFFF0F0F5),
    keypadOperatorColor: Color(0xFF00E5FF),
    keypadTopRowColor: Color(0xFF8A8A9E),
    keypadEqualsColor: Color(0xFFFF2A6D),
    keypadEqualsTextColor: Color(0xFFFFFFFF),
    keypadSignColor: Color(0xFFF0F0F5),
    settingsIconColor: Color(0xFF8A8A9E),
    cardBg: Color(0xFFEAEAEA),
    cardText: Color(0xFF111111),
    cubeTopColor: Color(0xFF00E5FF),
    cubeLeftColor: Color(0xFFFF2A6D),
    cubeRightColor: Color(0xFF7B2CBF),
    cubeEdgeColor: Color(0xFFFFAE00),
  );

  // Opal (Locked)
  static const SkinDefinition opal = SkinDefinition(
    id: AppSkinId.opal,
    name: 'Opal',
    isPremium: true,
    backgroundColor: Color(0xFFE8ECEF),
    idleZeroColor: Color(0xFFD6DBE2),
    activeDigitColor: Color(0xFF2D3748),
    expressionColor: Color(0xFF6B7280),
    equationEqualsColor: Color(0xFFEC4899),
    digitFaceColor: Color(0xFF2D3748),
    digitFaceGradient: [Color(0xFF3A475C), Color(0xFF232B38)],
    digitHighlightColor: Color(0xFF64748B),
    extrusionStartColor: Color(0xFF1E2633),
    extrusionEndColor: Color(0xFF0F141C),
    shadowColor: Color(0x55364152),
    shadowBlur: 24.0,
    shadowOffset: Offset(16.0, 22.0),
    extrusionAngle: 0.94,
    extrusionStep: 1.0,
    extrusionLayers: 16,
    burstColor: Color(0xFFEC4899),
    keypadNumberColor: Color(0xFF2D3748),
    keypadOperatorColor: Color(0xFF6366F1),
    keypadTopRowColor: Color(0xFF64748B),
    keypadEqualsColor: Color(0xFFEC4899),
    keypadEqualsTextColor: Color(0xFFFFFFFF),
    keypadSignColor: Color(0xFF64748B),
    settingsIconColor: Color(0xFF64748B),
    cardBg: Color(0xFF161618),
    cardText: Color(0xFF8E8E93),
    cubeTopColor: Color(0xFFE0E7FF),
    cubeLeftColor: Color(0xFFC7D2FE),
    cubeRightColor: Color(0xFFA5B4FC),
    cubeEdgeColor: Color(0xFFFFFFFF),
  );

  // Karat (Locked)
  static const SkinDefinition karat = SkinDefinition(
    id: AppSkinId.karat,
    name: 'Karat',
    isPremium: true,
    backgroundColor: Color(0xFF13110E),
    idleZeroColor: Color(0xFF1C1914),
    activeDigitColor: Color(0xFFFFD56B),
    expressionColor: Color(0xFFB89E68),
    equationEqualsColor: Color(0xFFFFB300),
    digitFaceColor: Color(0xFFFFD56B),
    digitFaceGradient: [Color(0xFFFFF0B3), Color(0xFFD4A028)],
    digitHighlightColor: Color(0xFFFFFFFF),
    extrusionStartColor: Color(0xFF7A5813),
    extrusionEndColor: Color(0xFF1F1604),
    shadowColor: Color(0xB3000000),
    shadowBlur: 32.0,
    shadowOffset: Offset(22.0, 30.0),
    extrusionAngle: 0.94,
    extrusionStep: 1.15,
    extrusionLayers: 18,
    burstColor: Color(0xFFFFB300),
    keypadNumberColor: Color(0xFFE8D5A3),
    keypadOperatorColor: Color(0xFFFFC233),
    keypadTopRowColor: Color(0xFFB89E68),
    keypadEqualsColor: Color(0xFFFFB300),
    keypadEqualsTextColor: Color(0xFF140F00),
    keypadSignColor: Color(0xFFB89E68),
    settingsIconColor: Color(0xFFB89E68),
    cardBg: Color(0xFF161618),
    cardText: Color(0xFF8E8E93),
    cubeTopColor: Color(0xFFFFE17D),
    cubeLeftColor: Color(0xFFD49E22),
    cubeRightColor: Color(0xFF8F630A),
    cubeEdgeColor: Color(0xFFFFF2B8),
  );

  // Cedar (Locked)
  static const SkinDefinition cedar = SkinDefinition(
    id: AppSkinId.cedar,
    name: 'Cedar',
    isPremium: true,
    backgroundColor: Color(0xFF0F1713),
    idleZeroColor: Color(0xFF17241D),
    activeDigitColor: Color(0xFFD0E6D8),
    expressionColor: Color(0xFF769B82),
    equationEqualsColor: Color(0xFF2DB362),
    digitFaceColor: Color(0xFFD0E6D8),
    digitFaceGradient: [Color(0xFFE3F2E9), Color(0xFFB0CEBC)],
    digitHighlightColor: Color(0xFFFFFFFF),
    extrusionStartColor: Color(0xFF263D2E),
    extrusionEndColor: Color(0xFF0A120D),
    shadowColor: Color(0xB3000000),
    shadowBlur: 30.0,
    shadowOffset: Offset(20.0, 28.0),
    extrusionAngle: 0.94,
    extrusionStep: 1.15,
    extrusionLayers: 18,
    burstColor: Color(0xFF2DB362),
    keypadNumberColor: Color(0xFFD8EBE0),
    keypadOperatorColor: Color(0xFF4EBA74),
    keypadTopRowColor: Color(0xFF769B82),
    keypadEqualsColor: Color(0xFF2DB362),
    keypadEqualsTextColor: Color(0xFF0B1B10),
    keypadSignColor: Color(0xFF769B82),
    settingsIconColor: Color(0xFF769B82),
    cardBg: Color(0xFF161618),
    cardText: Color(0xFF8E8E93),
    cubeTopColor: Color(0xFF3F6A4F),
    cubeLeftColor: Color(0xFF274734),
    cubeRightColor: Color(0xFF172D20),
    cubeEdgeColor: Color(0xFF558E6B),
  );

  // Normal (Locked)
  static const SkinDefinition normal = SkinDefinition(
    id: AppSkinId.normal,
    name: 'Normal',
    isPremium: true,
    backgroundColor: Color(0xFF0D0F18),
    idleZeroColor: Color(0xFF131724),
    activeDigitColor: Color(0xFF4C8DFF),
    expressionColor: Color(0xFF7F8EA3),
    equationEqualsColor: Color(0xFFA855F7),
    digitFaceColor: Color(0xFF4C8DFF),
    digitFaceGradient: [Color(0xFF54B4FF), Color(0xFF9E4BFF), Color(0xFFFF4B8B)],
    digitHighlightColor: Color(0x80FFFFFF),
    extrusionStartColor: Color(0xFF22365E),
    extrusionEndColor: Color(0xFF080D1A),
    shadowColor: Color(0xB3000000),
    shadowBlur: 30.0,
    shadowOffset: Offset(20.0, 28.0),
    extrusionAngle: 0.94,
    extrusionStep: 1.15,
    extrusionLayers: 18,
    burstColor: Color(0xFFA855F7),
    keypadNumberColor: Color(0xFFE2E8F0),
    keypadOperatorColor: Color(0xFF38BDF8),
    keypadTopRowColor: Color(0xFF94A3B8),
    keypadEqualsColor: Color(0xFFA855F7),
    keypadEqualsTextColor: Color(0xFFFFFFFF),
    keypadSignColor: Color(0xFF94A3B8),
    settingsIconColor: Color(0xFF94A3B8),
    cardBg: Color(0xFF161618),
    cardText: Color(0xFF8E8E93),
    cubeTopColor: Color(0xFF4F83F5),
    cubeLeftColor: Color(0xFF3B5BDB),
    cubeRightColor: Color(0xFF7048E8),
    cubeEdgeColor: Color(0xFF91A7FF),
  );

  // Wireframe (Locked)
  static const SkinDefinition wireframe = SkinDefinition(
    id: AppSkinId.wireframe,
    name: 'Wireframe',
    isPremium: true,
    backgroundColor: Color(0xFF050505),
    idleZeroColor: Color(0xFF111111),
    activeDigitColor: Color(0xFF00E5FF),
    expressionColor: Color(0xFF44505A),
    equationEqualsColor: Color(0xFF00E5FF),
    digitFaceColor: Color(0xFF00E5FF),
    digitFaceGradient: [Color(0xFFB2F5EA), Color(0xFF00E5FF)],
    digitHighlightColor: Color(0xFFE6FFFA),
    extrusionStartColor: Color(0xFF006064),
    extrusionEndColor: Color(0xFF001A1C),
    shadowColor: Color(0x9900E5FF),
    shadowBlur: 32.0,
    shadowOffset: Offset(16.0, 24.0),
    extrusionAngle: 0.94,
    extrusionStep: 1.0,
    extrusionLayers: 16,
    burstColor: Color(0xFF00E5FF),
    keypadNumberColor: Color(0xFFE6FFFA),
    keypadOperatorColor: Color(0xFF00E5FF),
    keypadTopRowColor: Color(0xFF4DD0E1),
    keypadEqualsColor: Color(0xFF00E5FF),
    keypadEqualsTextColor: Color(0xFF002022),
    keypadSignColor: Color(0xFF4DD0E1),
    settingsIconColor: Color(0xFF4DD0E1),
    cardBg: Color(0xFF161618),
    cardText: Color(0xFF8E8E93),
    cubeTopColor: Color(0xFF004D40),
    cubeLeftColor: Color(0xFF00251A),
    cubeRightColor: Color(0xFF00140E),
    cubeEdgeColor: Color(0xFF00E5FF),
  );

  static const List<SkinDefinition> all = [
    andy,
    graphite,
    chroma,
    opal,
    karat,
    cedar,
    normal,
    wireframe,
  ];

  static SkinDefinition getById(AppSkinId id) {
    return all.firstWhere((s) => s.id == id, orElse: () => andy);
  }
}
