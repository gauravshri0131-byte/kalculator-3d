import 'package:flutter/material.dart';
import '../../../core/theme/app_skin.dart';

class SkinCubePreview extends StatelessWidget {
  final SkinDefinition skin;
  final double size;

  const SkinCubePreview({
    super.key,
    required this.skin,
    this.size = 54.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IsometricCubePainter(skin: skin),
      ),
    );
  }
}

class _IsometricCubePainter extends CustomPainter {
  final SkinDefinition skin;

  _IsometricCubePainter({required this.skin});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.44;

    // Cube vertices in isometric projection
    // Center point
    final pCenter = Offset(cx, cy);
    // Top-center vertex
    final pTop = Offset(cx, cy - r);
    // Top-right vertex
    final pTopRight = Offset(cx + r * 0.866, cy - r * 0.5);
    // Bottom-right vertex
    final pBottomRight = Offset(cx + r * 0.866, cy + r * 0.5);
    // Bottom vertex
    final pBottom = Offset(cx, cy + r);
    // Bottom-left vertex
    final pBottomLeft = Offset(cx - r * 0.866, cy + r * 0.5);
    // Top-left vertex
    final pTopLeft = Offset(cx - r * 0.866, cy - r * 0.5);

    // If Wireframe skin, draw wireframe cube
    if (skin.id == AppSkinId.wireframe) {
      final linePaint = Paint()
        ..color = const Color(0xFF00E5FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;

      // Draw outer hexagon
      final hexPath = Path()
        ..moveTo(pTop.dx, pTop.dy)
        ..lineTo(pTopRight.dx, pTopRight.dy)
        ..lineTo(pBottomRight.dx, pBottomRight.dy)
        ..lineTo(pBottom.dx, pBottom.dy)
        ..lineTo(pBottomLeft.dx, pBottomLeft.dy)
        ..lineTo(pTopLeft.dx, pTopLeft.dy)
        ..close();

      canvas.drawPath(hexPath, linePaint);

      // Draw 3 internal edges connecting to center
      canvas.drawLine(pCenter, pTop, linePaint);
      canvas.drawLine(pCenter, pBottomLeft, linePaint);
      canvas.drawLine(pCenter, pBottomRight, linePaint);
      return;
    }

    // 1. Top face
    final topPath = Path()
      ..moveTo(pCenter.dx, pCenter.dy)
      ..lineTo(pTopRight.dx, pTopRight.dy)
      ..lineTo(pTop.dx, pTop.dy)
      ..lineTo(pTopLeft.dx, pTopLeft.dy)
      ..close();

    final topPaint = Paint()..color = skin.cubeTopColor;
    if (skin.id == AppSkinId.normal) {
      topPaint.shader = const LinearGradient(
        colors: [Color(0xFF54B4FF), Color(0xFF8054FF)],
      ).createShader(Rect.fromCircle(center: pCenter, radius: r));
    }
    canvas.drawPath(topPath, topPaint);

    // 2. Left face
    final leftPath = Path()
      ..moveTo(pCenter.dx, pCenter.dy)
      ..lineTo(pTopLeft.dx, pTopLeft.dy)
      ..lineTo(pBottomLeft.dx, pBottomLeft.dy)
      ..lineTo(pBottom.dx, pBottom.dy)
      ..close();

    final leftPaint = Paint()..color = skin.cubeLeftColor;
    if (skin.id == AppSkinId.normal) {
      leftPaint.shader = const LinearGradient(
        colors: [Color(0xFF38BDF8), Color(0xFF4C8DFF)],
      ).createShader(Rect.fromCircle(center: pCenter, radius: r));
    }
    canvas.drawPath(leftPath, leftPaint);

    // 3. Right face
    final rightPath = Path()
      ..moveTo(pCenter.dx, pCenter.dy)
      ..lineTo(pBottom.dx, pBottom.dy)
      ..lineTo(pBottomRight.dx, pBottomRight.dy)
      ..lineTo(pTopRight.dx, pTopRight.dy)
      ..close();

    final rightPaint = Paint()..color = skin.cubeRightColor;
    if (skin.id == AppSkinId.normal) {
      rightPaint.shader = const LinearGradient(
        colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
      ).createShader(Rect.fromCircle(center: pCenter, radius: r));
    }
    canvas.drawPath(rightPath, rightPaint);

    // Subtle edge highlight
    final edgePaint = Paint()
      ..color = skin.cubeEdgeColor.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(topPath, edgePaint);
    canvas.drawPath(leftPath, edgePaint);
    canvas.drawPath(rightPath, edgePaint);
  }

  @override
  bool shouldRepaint(covariant _IsometricCubePainter oldDelegate) {
    return oldDelegate.skin.id != skin.id;
  }
}
