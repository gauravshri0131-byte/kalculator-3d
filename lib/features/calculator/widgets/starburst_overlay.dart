import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_skin.dart';

class StarburstOverlayController extends ChangeNotifier {
  void trigger() {
    notifyListeners();
  }
}

/// Starburst Overlay that spawns 14 thin radial impact lines behind the 3D number
/// that shoot outward and fade over 450ms when equals (=) is pressed.
class StarburstOverlay extends StatefulWidget {
  final SkinDefinition skin;
  final StarburstOverlayController? controller;
  final bool reducedMotion;

  const StarburstOverlay({
    super.key,
    required this.skin,
    this.controller,
    this.reducedMotion = false,
  });

  @override
  State<StarburstOverlay> createState() => StarburstOverlayState();
}

class StarburstOverlayState extends State<StarburstOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _progress;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _progress = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );

    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeIn),
      ),
    );

    widget.controller?.addListener(_onTrigger);
  }

  @override
  void didUpdateWidget(covariant StarburstOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onTrigger);
      widget.controller?.addListener(_onTrigger);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTrigger);
    _animController.dispose();
    super.dispose();
  }

  void _onTrigger() {
    trigger();
  }

  void trigger() {
    if (widget.reducedMotion) return;
    _animController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        if (!_animController.isAnimating && _animController.value == 0.0) {
          return const SizedBox.shrink();
        }

        return RepaintBoundary(
          child: CustomPaint(
            painter: _StarburstPainter(
              progress: _progress.value,
              opacity: _opacity.value,
              color: widget.skin.burstColor,
            ),
            size: Size.infinite,
          ),
        );
      },
    );
  }
}

class _StarburstPainter extends CustomPainter {
  final double progress;
  final double opacity;
  final Color color;

  static const int rayCount = 14;

  _StarburstPainter({
    required this.progress,
    required this.opacity,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0.0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) * 0.52;

    final paint = Paint()
      ..color = color.withOpacity((opacity * 0.95).clamp(0.0, 1.0))
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < rayCount; i++) {
      final angle = (i * 2 * math.pi / rayCount) - (math.pi / 2);
      final lengthMultiplier = 0.75 + 0.35 * ((i % 3) / 2.0);

      // Inner start distance shoots out from center
      final innerDist = (20.0 + progress * 70.0) * lengthMultiplier;
      final outerDist = (innerDist + 35.0 + progress * (maxRadius - 35.0)) * lengthMultiplier;

      final p1 = Offset(
        center.dx + math.cos(angle) * innerDist,
        center.dy + math.sin(angle) * innerDist,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * outerDist,
        center.dy + math.sin(angle) * outerDist,
      );

      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarburstPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.opacity != opacity ||
        oldDelegate.color != color;
  }
}
