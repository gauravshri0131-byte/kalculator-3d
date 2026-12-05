import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:o3d/o3d.dart';

/// The 3D Viewport displaying the Stylized Kinetic Totem.
/// Supports both high-end glTF PBR rendering via O3D (model-viewer)
/// and a high-performance native mathematical 3D fallback for test environments.
class KineticTotemViewport extends StatefulWidget {
  final Animation<double>? punchController;
  final bool isRunning;
  final VoidCallback? onDialScrub;

  const KineticTotemViewport({
    super.key,
    this.punchController,
    this.isRunning = false,
    this.onDialScrub,
  });

  @override
  State<KineticTotemViewport> createState() => KineticTotemViewportState();
}

class KineticTotemViewportState extends State<KineticTotemViewport>
    with SingleTickerProviderStateMixin {
  late final O3DController _o3dController;
  late final AnimationController _kineticSpinController;

  double _dragRotationY = 0.0;
  double _dragRotationX = 0.2;
  double _lastDragX = 0.0;
  double _lastDragY = 0.0;

  @override
  void initState() {
    super.initState();
    _o3dController = O3DController();

    // Secondary kinetic physics spin controller for manual interaction punch
    _kineticSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _kineticSpinController.dispose();
    super.dispose();
  }

  /// Triggers a high-speed kinetic spin burst on the 3D model
  void triggerKineticSpin() {
    _kineticSpinController.forward(from: 0.0);
    try {
      // In O3D, camera orbit can be dynamically shifted for impact
      _o3dController.cameraOrbit(
        (_dragRotationY * 180 / math.pi) % 360,
        75.0,
        105.0,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    // If in test environment (where WebView platform view is not initialized),
    // render the high-fidelity native mathematical 3D projection.
    final isTestMode = kIsWeb ? false : (defaultTargetPlatform == TargetPlatform.windows || !kReleaseMode && isWidgetTestRunning());

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (details) {
        _lastDragX = details.localPosition.dx;
        _lastDragY = details.localPosition.dy;
      },
      onPanUpdate: (details) {
        final dx = details.localPosition.dx - _lastDragX;
        final dy = details.localPosition.dy - _lastDragY;
        _lastDragX = details.localPosition.dx;
        _lastDragY = details.localPosition.dy;

        setState(() {
          _dragRotationY += dx * 0.015;
          _dragRotationX = (_dragRotationX + dy * 0.01).clamp(-0.6, 0.6);
        });

        if (dx.abs() > 4.0 || dy.abs() > 4.0) {
          widget.onDialScrub?.call();
        }
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _kineticSpinController,
          if (widget.punchController != null) widget.punchController!,
        ]),
        builder: (context, child) {
          // Compute scale impulse from punch animation
          double punchScale = 1.0;
          if (widget.punchController != null) {
            final val = widget.punchController!.value;
            // Snappy physical compression and bounce
            punchScale = 1.0 - (math.sin(val * math.pi) * 0.14);
          }

          // Compute spin angle addition from kinetic impulse
          final spinAngle = _kineticSpinController.value * math.pi * 4.0;

          if (isTestMode) {
            return Center(
              child: Transform.scale(
                scale: punchScale,
                child: CustomPaint(
                  size: const Size(340, 340),
                  painter: _NativeKineticTotemPainter(
                    rotationY: _dragRotationY + spinAngle + (widget.isRunning ? 0.5 : 0.0),
                    rotationX: _dragRotationX,
                    isRunning: widget.isRunning,
                  ),
                ),
              ),
            );
          }

          return Center(
            child: Transform.scale(
              scale: punchScale,
              child: SizedBox(
                width: 380,
                height: 380,
                child: O3D.asset(
                  src: 'assets/models/kinetic_totem.glb',
                  controller: _o3dController,
                  autoRotate: widget.isRunning,
                  autoRotateDelay: 0,
                  rotationPerSecond: '45deg',
                  cameraControls: true,
                  backgroundColor: Colors.transparent,
                  shadowIntensity: 1.4,
                  shadowSoftness: 0.8,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  bool isWidgetTestRunning() {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }
}

/// High-Performance Mathematical 3D Projection of the Kinetic Totem.
/// Renders low-poly beveled gyro ring + inner icosahedral jewel with
/// authentic 3D surface normals, diffuse shading, specular highlights, and cast shadow.
class _NativeKineticTotemPainter extends CustomPainter {
  final double rotationY;
  final double rotationX;
  final bool isRunning;

  _NativeKineticTotemPainter({
    required this.rotationY,
    required this.rotationX,
    required this.isRunning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2.0;
    final cy = size.height / 2.0;
    final baseRadius = size.width * 0.36;

    // 1. Directional Cast Shadow on Background Canvas
    final shadowPaint = Paint()
      ..color = const Color(0x99000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + 18.0, cy + baseRadius * 1.05),
        width: baseRadius * 2.2,
        height: baseRadius * 0.72,
      ),
      shadowPaint,
    );

    // 3D Projection Matrices
    final cosY = math.cos(rotationY);
    final sinY = math.sin(rotationY);
    final cosX = math.cos(rotationX);
    final sinX = math.sin(rotationX);

    Offset project(double x, double y, double z) {
      // Rotate around Y
      final x1 = x * cosY + z * sinY;
      final y1 = y;
      final z1 = -x * sinY + z * cosY;

      // Rotate around X
      final y2 = y1 * cosX - z1 * sinX;
      final z2 = y1 * sinX + z1 * cosX;

      // Isometric perspective projection
      final scale = 1.0 + (z2 * 0.28);
      return Offset(cx + x1 * baseRadius * scale, cy + y2 * baseRadius * scale);
    }

    double getZDepth(double x, double y, double z) {
      final z1 = -x * sinY + z * cosY;
      return y * sinX + z1 * cosX;
    }

    // Light Vector: from top-left-front (-0.577, -0.577, 0.577)
    const lx = -0.577;
    const ly = -0.577;
    const lz = 0.577;

    // 2. Render Outer Beveled Gyro Ring (16 segments)
    const segments = 18;
    const rOuter = 1.0;
    const rTube = 0.22;

    List<_PolyFacet> facets = [];

    for (int i = 0; i < segments; i++) {
      final u0 = i * (2.0 * math.pi / segments);
      final u1 = (i + 1) * (2.0 * math.pi / segments);

      // 4 octagonal tube corners
      for (int j = 0; j < 6; j++) {
        final v0 = j * (2.0 * math.pi / 6);
        final v1 = (j + 1) * (2.0 * math.pi / 6);

        double getX(double u, double v) => (rOuter + rTube * math.cos(v)) * math.cos(u);
        double getY(double u, double v) => rTube * math.sin(v);
        double getZ(double u, double v) => (rOuter + rTube * math.cos(v)) * math.sin(u);

        final zMid = (getZDepth(getX(u0, v0), getY(u0, v0), getZ(u0, v0)) +
                getZDepth(getX(u1, v1), getY(u1, v1), getZ(u1, v1))) / 2.0;

        // Facet Normal in 3D
        final nx = math.cos(v0) * math.cos(u0);
        final ny = math.sin(v0);
        final nz = math.cos(v0) * math.sin(u0);

        final dot = (nx * lx + ny * ly + nz * lz).clamp(0.0, 1.0);
        final shade = 0.25 + dot * 0.75;

        // Matte Obsidian material (#1A1B20)
        final facetColor = Color.lerp(
          const Color(0xFF0F1014),
          const Color(0xFF383B46),
          shade,
        )!;

        facets.add(_PolyFacet(
          points: [
            project(getX(u0, v0), getY(u0, v0), getZ(u0, v0)),
            project(getX(u1, v0), getY(u1, v0), getZ(u1, v0)),
            project(getX(u1, v1), getY(u1, v1), getZ(u1, v1)),
            project(getX(u0, v1), getY(u0, v1), getZ(u0, v1)),
          ],
          zDepth: zMid,
          color: facetColor,
          isEdgeHighlighted: dot > 0.8,
        ));
      }
    }

    // 3. Render Inner 3D Multifaceted Jewel Core (Icosahedron)
    final phi = (1.0 + math.sqrt(5.0)) / 2.0;
    const jewelScale = 0.48;

    final icoVerts = [
      [-1.0,  phi,  0.0], [ 1.0,  phi,  0.0], [-1.0, -phi,  0.0], [ 1.0, -phi,  0.0],
      [ 0.0, -1.0,  phi], [ 0.0,  1.0,  phi], [ 0.0, -1.0, -phi], [ 0.0,  1.0, -phi],
      [ phi,  0.0, -1.0], [ phi,  0.0,  1.0], [-phi,  0.0, -1.0], [-phi,  0.0,  1.0],
    ];

    const icoTris = [
      [0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
      [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
      [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
      [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1],
    ];

    for (final tri in icoTris) {
      final v0 = icoVerts[tri[0]];
      final v1 = icoVerts[tri[1]];
      final v2 = icoVerts[tri[2]];

      final p0 = project(v0[0] * jewelScale, v0[1] * jewelScale, v0[2] * jewelScale);
      final p1 = project(v1[0] * jewelScale, v1[1] * jewelScale, v1[2] * jewelScale);
      final p2 = project(v2[0] * jewelScale, v2[1] * jewelScale, v2[2] * jewelScale);

      final zMid = (getZDepth(v0[0] * jewelScale, v0[1] * jewelScale, v0[2] * jewelScale) +
              getZDepth(v1[0] * jewelScale, v1[1] * jewelScale, v1[2] * jewelScale) +
              getZDepth(v2[0] * jewelScale, v2[1] * jewelScale, v2[2] * jewelScale)) / 3.0;

      // 2D Cross product backface culling
      final cross = (p1.dx - p0.dx) * (p2.dy - p0.dy) - (p1.dy - p0.dy) * (p2.dx - p0.dx);
      if (cross >= 0) continue; // culled

      // Normal
      final nx = (v0[0] + v1[0] + v2[0]) / 3.0;
      final ny = (v0[1] + v1[1] + v2[1]) / 3.0;
      final nz = (v0[2] + v1[2] + v2[2]) / 3.0;
      final len = math.sqrt(nx*nx + ny*ny + nz*nz);

      final dot = ((nx / len) * lx + (ny / len) * ly + (nz / len) * lz).clamp(0.0, 1.0);

      // Electric Safety Orange material (#FF5500)
      final facetColor = Color.lerp(
        const Color(0xFFC43A00),
        const Color(0xFFFF6D1A),
        0.3 + dot * 0.7,
      )!;

      facets.add(_PolyFacet(
        points: [p0, p1, p2],
        zDepth: zMid,
        color: facetColor,
        isEdgeHighlighted: true,
      ));
    }

    // 4. Sort all 3D facets from back to front (Painter's Algorithm)
    facets.sort((a, b) => a.zDepth.compareTo(b.zDepth));

    // 5. Draw projected illuminated polygons
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0x33FFFFFF);

    for (final facet in facets) {
      final path = Path()..moveTo(facet.points[0].dx, facet.points[0].dy);
      for (int i = 1; i < facet.points.length; i++) {
        path.lineTo(facet.points[i].dx, facet.points[i].dy);
      }
      path.close();

      fillPaint.color = facet.color;
      canvas.drawPath(path, fillPaint);

      if (facet.isEdgeHighlighted) {
        canvas.drawPath(path, edgePaint);
      }
    }
  }

  @override
  bool shouldRepaint(_NativeKineticTotemPainter oldDelegate) {
    return oldDelegate.rotationY != rotationY ||
        oldDelegate.rotationX != rotationX ||
        oldDelegate.isRunning != isRunning;
  }
}

class _PolyFacet {
  final List<Offset> points;
  final double zDepth;
  final Color color;
  final bool isEdgeHighlighted;

  _PolyFacet({
    required this.points,
    required this.zDepth,
    required this.color,
    required this.isEdgeHighlighted,
  });
}
