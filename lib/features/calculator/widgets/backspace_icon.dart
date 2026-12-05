import 'package:flutter/material.dart';

class BackspaceIcon extends StatelessWidget {
  final Color color;
  final double size;

  const BackspaceIcon({
    super.key,
    required this.color,
    this.size = 32.0, // Matches height of C and %
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size * 1.15, size),
      painter: _BackspaceIconPainter(color: color),
    );
  }
}

class _BackspaceIconPainter extends CustomPainter {
  final Color color;

  const _BackspaceIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final strokeWidth = (h * 0.075).clamp(1.9, 2.4);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Outer tag badge:
    // Left arrow tip at (w * 0.05, h * 0.5)
    // Top-left shoulder at (w * 0.30, h * 0.16)
    // Top-right corner at (w * 0.94, h * 0.16)
    // Bottom-right corner at (w * 0.94, h * 0.84)
    // Bottom-left shoulder at (w * 0.30, h * 0.84)
    final path = Path()
      ..moveTo(w * 0.05, h * 0.5)
      ..lineTo(w * 0.30, h * 0.16)
      ..lineTo(w * 0.94, h * 0.16)
      ..lineTo(w * 0.94, h * 0.84)
      ..lineTo(w * 0.30, h * 0.84)
      ..close();

    canvas.drawPath(path, paint);

    // Inner cross '×' centered in the rectangular body
    final cx = w * 0.62;
    final cy = h * 0.5;
    final crossRadius = h * 0.17;

    canvas.drawLine(
      Offset(cx - crossRadius, cy - crossRadius),
      Offset(cx + crossRadius, cy + crossRadius),
      paint,
    );
    canvas.drawLine(
      Offset(cx - crossRadius, cy + crossRadius),
      Offset(cx + crossRadius, cy - crossRadius),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BackspaceIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
