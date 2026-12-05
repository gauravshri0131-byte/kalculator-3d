import 'package:flutter/material.dart';

/// Renders the iOS SF Symbol `sliders.horizontal.2`
/// (Two horizontal tracks with knob handles, matching the reference app)
class SettingsSlidersIcon extends StatelessWidget {
  final Color color;
  final double size;

  const SettingsSlidersIcon({
    super.key,
    required this.color,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _SettingsSlidersIconPainter(color: color),
    );
  }
}

class _SettingsSlidersIconPainter extends CustomPainter {
  final Color color;

  const _SettingsSlidersIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeWidth = (h * 0.085).clamp(1.8, 2.4);

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Two horizontal tracks:
    // Top track at y = 0.33 with knob at x = 0.38
    // Bottom track at y = 0.67 with knob at x = 0.62
    final y1 = h * 0.33;
    final y2 = h * 0.67;

    final knobRadius = strokeWidth * 1.55;

    // Track 1
    canvas.drawLine(Offset(w * 0.12, y1), Offset(w * 0.88, y1), linePaint);
    canvas.drawCircle(Offset(w * 0.38, y1), knobRadius, dotPaint);

    // Track 2
    canvas.drawLine(Offset(w * 0.12, y2), Offset(w * 0.88, y2), linePaint);
    canvas.drawCircle(Offset(w * 0.62, y2), knobRadius, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SettingsSlidersIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
