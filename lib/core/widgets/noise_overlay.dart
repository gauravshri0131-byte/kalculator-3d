import 'package:flutter/material.dart';

/// Subtle 1.2% opacity fine monochromatic grain for tactile matte background (Section 02)
class NoiseGrainOverlay extends StatelessWidget {
  final double opacity;
  final Widget? child;

  const NoiseGrainOverlay({
    super.key,
    this.opacity = 0.012,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (child != null) child!,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _NoiseGrainPainter(opacity: opacity),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NoiseGrainPainter extends CustomPainter {
  final double opacity;

  const _NoiseGrainPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paintBlack = Paint()
      ..color = Colors.black.withOpacity(opacity * 0.7)
      ..style = PaintingStyle.fill;

    final paintWhite = Paint()
      ..color = Colors.white.withOpacity(opacity * 0.5)
      ..style = PaintingStyle.fill;

    // Deterministic pseudo-random noise generator using linear congruential steps
    int seed = 1337;
    int nextRandom() {
      seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF;
      return seed;
    }

    const step = 3.5;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final rand = nextRandom() % 100;
        if (rand < 28) {
          final offsetX = (nextRandom() % 1000) / 1000.0 * 2.0;
          final offsetY = (nextRandom() % 1000) / 1000.0 * 2.0;
          final dotSize = 0.8 + ((nextRandom() % 100) / 100.0 * 0.6);
          canvas.drawRect(
            Rect.fromLTWH(x + offsetX, y + offsetY, dotSize, dotSize),
            rand < 14 ? paintBlack : paintWhite,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NoiseGrainPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
