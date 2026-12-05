import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:numera/core/theme/app_skin.dart';
import 'package:numera/core/theme/app_colors.dart';
import 'package:numera/core/geometry/glyph_3d_loader.dart';
import 'package:numera/core/constants/display_metrics.dart';

/// KALCULATOR 3D — Master 3D Extruded Vector Mesh Widget
/// Defined per Master UI Reconstruction Specification V2.0 (Section 03 & 04)
///
/// Implements actual extruded vector glyph geometry with:
/// - Front faces (#090900 flat deep black surface)
/// - Directional side walls (#171307 primary extrusion, #0B0903 deep side)
/// - Precision chiseled chamfer bevels (#25200F with #B58A42 specular highlights)
/// - Directional cast shadow (#4C310F at 35% opacity, offset (10, 26), blur 18px)
/// - Monolithic idle 0 state carved directly out of the muted ochre plate
class ExtrudedText extends StatelessWidget {
  final String text;
  final double fontSize;
  final SkinDefinition skin;
  final TextStyle? customStyle;
  final bool enableShadow;
  final bool tightLayout;
  final double pitch;
  final double yaw;
  final double popScale;
  final bool isIdleZero;

  const ExtrudedText({
    super.key,
    required this.text,
    required this.fontSize,
    required this.skin,
    this.customStyle,
    this.enableShadow = true,
    this.tightLayout = false,
    this.pitch = 0.0,
    this.yaw = 0.0,
    this.popScale = 1.0,
    this.isIdleZero = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = fontSize * popScale;

    // Check if 3D meshes are available for all characters in the string
    bool canUse3DMesh = Glyph3DLoader.isLoaded;
    if (canUse3DMesh) {
      for (int i = 0; i < text.length; i++) {
        if (!Glyph3DLoader.has(text[i])) {
          canUse3DMesh = false;
          break;
        }
      }
    }

    if (canUse3DMesh) {
      final meshSize = _calculateMeshSize(effectiveHeight);
      return RepaintBoundary(
        child: CustomPaint(
          size: meshSize,
          painter: _Extruded3DMeshPainter(
            text: text,
            targetHeight: effectiveHeight,
            skin: skin,
            pitch: pitch,
            yaw: yaw,
            isIdleZero: isIdleZero,
            enableShadow: enableShadow,
          ),
        ),
      );
    }

    // High quality fallback when meshes are not loaded
    return _buildFallback(effectiveHeight);
  }

  Size _calculateMeshSize(double targetHeight) {
    final refMesh = Glyph3DLoader.get('9') ?? Glyph3DLoader.get(text[0])!;
    final scaleY = targetHeight / refMesh.height;
    final scaleX = scaleY * 0.488;

    double totalWidth = 0.0;
    for (int i = 0; i < text.length; i++) {
      final m = Glyph3DLoader.get(text[i]);
      if (m != null) {
        if (i == text.length - 1) {
          totalWidth += m.width * scaleX;
        } else {
          totalWidth += m.advance * scaleX;
        }
      }
    }

    return Size(totalWidth, targetHeight);
  }

  Widget _buildFallback(double effectiveHeight) {
    Color faceColor;
    if (isIdleZero) {
      faceColor = skin.idleZeroColor;
    } else if (skin.id == AppSkinId.andy) {
      faceColor = AppColors.digitFrontFace;
    } else {
      faceColor = skin.activeDigitColor;
    }

    final shadows = <Shadow>[];
    if (enableShadow) {
      shadows.add(
        Shadow(
          offset: const Offset(10.0, 26.0),
          blurRadius: 18.0,
          color: AppColors.digitCastShadow.withOpacity(AppColors.digitCastShadowOpacity),
        ),
      );
    }

    // Directional extrusion layers
    for (int i = 5; i >= 1; i--) {
      shadows.add(
        Shadow(
          offset: Offset(0.7 * i, 1.4 * i),
          blurRadius: 0.5,
          color: AppColors.digitPrimaryExtrusion,
        ),
      );
    }

    // Bevel highlights
    shadows.add(
      Shadow(
        offset: const Offset(-1.0, -1.0),
        blurRadius: 1.0,
        color: AppColors.digitEdgeHighlight.withOpacity(0.5),
      ),
    );

    final style = TextStyle(
      fontFamily: 'BarlowCondensed',
      fontSize: effectiveHeight,
      color: faceColor,
      fontWeight: FontWeight.w800,
      shadows: shadows,
      fontFamilyFallback: const ['BebasNeue', 'sans-serif-condensed'],
    );

    return Center(
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(0.60, 1.0, 1.0),
        child: Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 1,
          style: style,
        ),
      ),
    );
  }
}

class _Extruded3DMeshPainter extends CustomPainter {
  final String text;
  final double targetHeight;
  final SkinDefinition skin;
  final double pitch;
  final double yaw;
  final bool isIdleZero;
  final bool enableShadow;

  _Extruded3DMeshPainter({
    required this.text,
    required this.targetHeight,
    required this.skin,
    required this.pitch,
    required this.yaw,
    required this.isIdleZero,
    required this.enableShadow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (text.isEmpty) return;

    final refMesh = Glyph3DLoader.get('9') ?? Glyph3DLoader.get(text[0])!;
    final scaleY = targetHeight / refMesh.height;
    // Section 03: Target width 278 px for 99 (approx 40.2% of screen) on 449 px height -> scaleX = scaleY * 0.488
    final scaleX = scaleY * 0.488;

    // Calculate total layout width
    double totalWidth = 0.0;
    for (int i = 0; i < text.length; i++) {
      final m = Glyph3DLoader.get(text[i]);
      if (m != null) {
        if (i == text.length - 1) {
          totalWidth += m.width * scaleX;
        } else {
          totalWidth += m.advance * scaleX;
        }
      }
    }

    final startX = (size.width - totalWidth) / 2.0;

    // Extrusion parameters: 6–9% of visible digit height (~28–34px depth, Section 04)
    final depthFactor = targetHeight * DisplayMetrics.extrusionDepthFraction;

    // ==============================================================
    // 1. DIRECTIONAL CAST SHADOW PASS (Falls to the bottom-left per Section 01 & 04)
    // ==============================================================
    if (enableShadow) {
      final shadowColor = (skin.id == AppSkinId.andy
              ? AppColors.digitCastShadow
              : skin.shadowColor)
          .withOpacity(AppColors.digitCastShadowOpacity);

      final shadowPaint = Paint()
        ..color = shadowColor
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          (targetHeight * (DisplayMetrics.shadowBlurRadiusRef / DisplayMetrics.refHeight * 2.8)).clamp(10.0, 24.0),
        );

      double cursorX = startX;
      for (int chIdx = 0; chIdx < text.length; chIdx++) {
        final m = Glyph3DLoader.get(text[chIdx]);
        if (m == null) continue;

        final centerIdx = (text.length - 1) / 2.0;
        final digitPhase = text.length > 1 ? (chIdx - centerIdx) / (centerIdx > 0 ? centerIdx : 1.0) : 0.0;
        final chYaw = yaw * (1.0 + digitPhase * 0.12);
        final chPitch = pitch * (1.0 - digitPhase.abs() * 0.08);
        final chShearX = -0.015 + (chYaw * 0.12);
        final chShearY = 0.055 - (chPitch * 0.12);

        final chShadowOffset = Offset(
          -targetHeight * (DisplayMetrics.shadowOffsetXRef / 449.0) + (chYaw * 14.0),
          targetHeight * (DisplayMetrics.shadowOffsetYRef / 449.0) - (chPitch * 14.0),
        );

        final maxZ = m.vertices.map((v) => v.z).reduce(math.max);
        final shadowPath = Path();

        for (final face in m.frontCapFaces) {
          if (face.indices.length < 3) continue;
          for (int i = 0; i < face.indices.length; i++) {
            final v = m.vertices[face.indices[i]];
            final dz = (maxZ - v.z);
            final px = cursorX + v.x * scaleX + dz * chShearX * depthFactor + chShadowOffset.dx;
            final py = (refMesh.maxY - v.y) * scaleY + dz * chShearY * depthFactor + chShadowOffset.dy;
            if (i == 0) {
              shadowPath.moveTo(px, py);
            } else {
              shadowPath.lineTo(px, py);
            }
          }
          shadowPath.close();
        }

        canvas.drawPath(shadowPath, shadowPaint);
        cursorX += (chIdx == text.length - 1 ? m.width * scaleX : m.advance * scaleX);
      }
    }

    // ==============================================================
    // 2. 3D GLYPH GEOMETRY PASS (Sides -> Bevels -> Front Caps)
    // ==============================================================
    double cursorX = startX;
    for (int chIdx = 0; chIdx < text.length; chIdx++) {
      final m = Glyph3DLoader.get(text[chIdx]);
      if (m == null) continue;

      final centerIdx = (text.length - 1) / 2.0;
      final digitPhase = text.length > 1 ? (chIdx - centerIdx) / (centerIdx > 0 ? centerIdx : 1.0) : 0.0;
      final chYaw = yaw * (1.0 + digitPhase * 0.12);
      final chPitch = pitch * (1.0 - digitPhase.abs() * 0.08);
      final chShearX = -0.015 + (chYaw * 0.12);
      final chShearY = 0.055 - (chPitch * 0.12);

      // Dynamic light reaction across individual digit facets
      final lx = 0.35 - chYaw * 0.4;
      final ly = 0.65 - chPitch * 0.4;
      const lz = 0.65;
      final lLen = math.sqrt(lx * lx + ly * ly + lz * lz);
      final nlx = lx / lLen;
      final nly = ly / lLen;
      final nlz = lz / lLen;

      final maxZ = m.vertices.map((v) => v.z).reduce(math.max);

      // Precompute 2D screen projections for all 3D vertices
      final projected = <Offset>[];
      for (int i = 0; i < m.vertices.length; i++) {
        final v = m.vertices[i];
        final dz = (maxZ - v.z);
        final px = cursorX + v.x * scaleX + dz * chShearX * depthFactor;
        final py = (refMesh.maxY - v.y) * scaleY + dz * chShearY * depthFactor;
        projected.add(Offset(px, py));
      }

      // -------------------------------------------------------------
      // 2A. Side Wall Faces (Visible extrusion side walls)
      // -------------------------------------------------------------
      for (final face in m.sideFaces) {
        if (face.indices.length < 3) continue;

        // Visibility test: side face must point in extrusion direction
        final nx = face.normal.x;
        final ny = face.normal.y;
        final dot = nx * chShearX - ny * chShearY;
        if (dot <= 0.0001 && chYaw.abs() < 0.04 && chPitch.abs() < 0.04) {
          continue;
        }

        final diff = (face.normal.x * nlx + face.normal.y * nly + face.normal.z * nlz).clamp(0.0, 1.0);

        Color wallColor;
        if (isIdleZero) {
          final darkBase = Color.lerp(skin.idleZeroColor, Colors.black, 0.45)!;
          final lightBase = Color.lerp(skin.idleZeroColor, Colors.black, 0.20)!;
          wallColor = Color.lerp(darkBase, lightBase, diff)!;
        } else if (skin.id == AppSkinId.andy) {
          wallColor = Color.lerp(AppColors.digitDeepSide, AppColors.digitPrimaryExtrusion, diff)!;
        } else {
          wallColor = Color.lerp(skin.extrusionEndColor, skin.extrusionStartColor, diff)!;
        }

        final path = Path();
        for (int i = 0; i < face.indices.length; i++) {
          final pt = projected[face.indices[i]];
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();

        canvas.drawPath(
          path,
          Paint()
            ..color = wallColor
            ..style = PaintingStyle.fill
            ..isAntiAlias = true,
        );
      }

      // -------------------------------------------------------------
      // 2B. Precision Chiseled Chamfer Bevels (Section 04)
      // -------------------------------------------------------------
      for (final face in m.frontBevelFaces) {
        if (face.indices.length < 3) continue;

        final diff = (face.normal.x * nlx + face.normal.y * nly + face.normal.z * nlz).clamp(0.0, 1.0);

        Color bevelColor;
        if (isIdleZero) {
          final shadowBevel = Color.lerp(skin.idleZeroColor, Colors.black, 0.35)!;
          final highlightBevel = Color.lerp(skin.idleZeroColor, Colors.white, 0.35)!;
          bevelColor = diff > 0.35
              ? Color.lerp(skin.idleZeroColor, highlightBevel, (diff - 0.35) / 0.65)!
              : Color.lerp(shadowBevel, skin.idleZeroColor, diff / 0.35)!;
        } else if (skin.id == AppSkinId.andy) {
          bevelColor = diff > 0.35
              ? Color.lerp(AppColors.digitBevel, AppColors.digitEdgeHighlight, (diff - 0.35) / 0.65)!
              : Color.lerp(AppColors.digitDeepSide, AppColors.digitBevel, diff / 0.35)!;
        } else {
          bevelColor = diff > 0.35
              ? Color.lerp(skin.digitFaceColor, skin.digitHighlightColor, (diff - 0.35) / 0.65)!
              : Color.lerp(skin.extrusionStartColor, skin.digitFaceColor, diff / 0.35)!;
        }

        final path = Path();
        for (int i = 0; i < face.indices.length; i++) {
          final pt = projected[face.indices[i]];
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();

        canvas.drawPath(
          path,
          Paint()
            ..color = bevelColor
            ..style = PaintingStyle.fill
            ..isAntiAlias = true,
        );
      }

      // -------------------------------------------------------------
      // 2C. Front Cap Faces (Section 04: Flat, deep black surface #090900)
      // -------------------------------------------------------------
      Color capColor;
      if (isIdleZero) {
        capColor = skin.idleZeroColor;
      } else if (skin.id == AppSkinId.andy) {
        capColor = AppColors.digitFrontFace;
      } else {
        capColor = skin.digitFaceColor;
      }

      final capPaint = Paint()
        ..color = capColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

      for (final face in m.frontCapFaces) {
        if (face.indices.length < 3) continue;

        final path = Path();
        for (int i = 0; i < face.indices.length; i++) {
          final pt = projected[face.indices[i]];
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();

        canvas.drawPath(path, capPaint);
      }

      // -------------------------------------------------------------
      // 2D. Chiseled Ridge Specular Highlight Lines
      // -------------------------------------------------------------
      final ridgeColor = isIdleZero
          ? Color.lerp(skin.idleZeroColor, Colors.white, 0.40)!.withOpacity(0.35)
          : (skin.id == AppSkinId.andy
              ? AppColors.digitEdgeHighlight.withOpacity(0.40)
              : skin.digitHighlightColor.withOpacity(0.40));

      final ridgePaint = Paint()
        ..color = ridgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (targetHeight * 0.003).clamp(0.8, 1.8)
        ..isAntiAlias = true;

      for (final face in m.frontBevelFaces) {
        for (int i = 0; i < face.indices.length; i++) {
          final idxA = face.indices[i];
          final idxB = face.indices[(i + 1) % face.indices.length];
          final vA = m.vertices[idxA];
          final vB = m.vertices[idxB];
          if (vA.z >= maxZ - 0.004 && vB.z >= maxZ - 0.004) {
            canvas.drawLine(projected[idxA], projected[idxB], ridgePaint);
          }
        }
      }

      cursorX += (chIdx == text.length - 1 ? m.width * scaleX : m.advance * scaleX);
    }
  }

  @override
  bool shouldRepaint(covariant _Extruded3DMeshPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.targetHeight != targetHeight ||
        oldDelegate.skin.id != skin.id ||
        oldDelegate.pitch != pitch ||
        oldDelegate.yaw != yaw ||
        oldDelegate.isIdleZero != isIdleZero ||
        oldDelegate.enableShadow != enableShadow;
  }
}
