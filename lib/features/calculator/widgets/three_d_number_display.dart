import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:numera/core/theme/app_skin.dart';
import 'package:numera/core/geometry/glyph_3d_loader.dart';
import 'package:numera/core/geometry/glyph_contours.dart';
import 'package:numera/core/services/audio_service.dart';
import 'extruded_text.dart';
import 'starburst_overlay.dart';

/// Holds the real-time 3D perspective orientation, depth elevation, and living wobble
class DigitTiltState {
  final double pitch; // rotateX: forward/backward tilt (-8° to +8°)
  final double yaw;   // rotateY: left/right lean (-8° to +8°)
  final double z;     // translateZ: gentle depth elevation (0..20px)

  const DigitTiltState({
    this.pitch = 0.0,
    this.yaw = 0.0,
    this.z = 0.0,
  });
}

/// Touch-Responsive Interactive 3D Perspective Tilt Stage for numerical digits
class ThreeDNumberDisplay extends StatefulWidget {
  final String formattedValue;
  final SkinDefinition skin;
  final double? targetHeight;
  final bool reducedMotion;
  final bool soundEnabled;
  final bool isIdleZero;
  final StarburstOverlayController? starburstController;

  const ThreeDNumberDisplay({
    super.key,
    required this.formattedValue,
    required this.skin,
    this.targetHeight,
    this.reducedMotion = false,
    this.soundEnabled = true,
    this.isIdleZero = false,
    this.starburstController,
  });

  @override
  State<ThreeDNumberDisplay> createState() => _ThreeDNumberDisplayState();
}

class _ThreeDNumberDisplayState extends State<ThreeDNumberDisplay>
    with TickerProviderStateMixin {
  // Max tilt angle: heightened sensitivity ~12 degrees (0.20944 rad)
  static const double _maxTilt = 0.20944;

  // Active tilt state notifier for 120 FPS repaint without widget rebuilding
  late final ValueNotifier<DigitTiltState> _tiltNotifier;

  // High-performance VSync ticker (requestAnimationFrame equivalent)
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  double _elapsedSeconds = 0.0;

  // Real-time smoothed physical orientation
  double _currentPitch = 0.0;
  double _currentYaw = 0.0;
  double _currentZ = 0.0;

  // Inertial velocities for damped spring dynamics
  double _pitchVel = 0.0;
  double _yawVel = 0.0;
  double _zVel = 0.0;

  // Interactive touch targets
  double _targetPitch = 0.0;
  double _targetYaw = 0.0;
  double _targetZ = 0.0;

  // Pointer tracking
  bool _isInteracting = false;
  Offset _pointerStartPos = Offset.zero;
  DateTime _pointerStartTime = DateTime.now();
  double _releaseDuration = 0.0;

  // Pop bounce animation on value change
  late AnimationController _popController;
  late Animation<double> _popAnimation;

  @override
  void initState() {
    super.initState();

    _tiltNotifier = ValueNotifier<DigitTiltState>(const DigitTiltState());

    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    _popAnimation = Tween<double>(begin: 1.04, end: 1.0).animate(
      CurvedAnimation(
        parent: _popController,
        curve: Curves.easeOutBack,
      ),
    );

    _ticker = createTicker(_onTick);
    if (!widget.reducedMotion) {
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(covariant ThreeDNumberDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion) {
      _currentPitch = 0.0;
      _currentYaw = 0.0;
      _currentZ = 0.0;
      _targetPitch = 0.0;
      _targetYaw = 0.0;
      _targetZ = 0.0;
      _pitchVel = 0.0;
      _yawVel = 0.0;
      _zVel = 0.0;
      _popController.stop();
      if (_ticker.isActive) {
        _ticker.stop();
      }
      _tiltNotifier.value = const DigitTiltState();
    }
    if (oldWidget.formattedValue != widget.formattedValue && !widget.reducedMotion) {
      _popController.forward(from: 0.0);
      _zVel = 6.0; // Subtle lively pop bounce
      if (!_ticker.isActive) {
        _lastElapsed = Duration.zero;
        _ticker.start();
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _popController.dispose();
    _tiltNotifier.dispose();
    super.dispose();
  }

  /// High-performance animation frame loop (requestAnimationFrame equivalent)
  void _onTick(Duration elapsed) {
    if (!mounted) return;

    final dt = _lastElapsed == Duration.zero
        ? 1.0 / 60.0
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    _elapsedSeconds += dt;

    if (widget.reducedMotion) {
      if (_ticker.isActive) _ticker.stop();
      _currentPitch = 0.0;
      _currentYaw = 0.0;
      _currentZ = 0.0;
      _tiltNotifier.value = const DigitTiltState();
      return;
    }

    if (_isInteracting) {
      // Controlled motion lag: physical inertia chasing finger movement
      const double lagSpeed = 16.0;
      final lagFactor = 1.0 - math.exp(-dt * lagSpeed);

      _currentPitch += (_targetPitch - _currentPitch) * lagFactor;
      _currentYaw += (_targetYaw - _currentYaw) * lagFactor;
      _currentZ += (_targetZ - _currentZ) * lagFactor;

      _pitchVel = 0.0;
      _yawVel = 0.0;
      _zVel = 0.0;
    } else {
      _releaseDuration += dt;
      // Release behavior: snappy critically-damped harmonic spring returning swiftly to neutral (0, 0, 0)
      const double stiffness = 280.0;
      const double damping = 34.0;

      final accP = -stiffness * _currentPitch - damping * _pitchVel;
      _pitchVel += accP * dt;
      _currentPitch += _pitchVel * dt;

      final accY = -stiffness * _currentYaw - damping * _yawVel;
      _yawVel += accY * dt;
      _currentYaw += _yawVel * dt;

      final accZ = -stiffness * _currentZ - damping * _zVel;
      _zVel += accZ * dt;
      _currentZ += _zVel * dt;

      // When settled at neutral (or after 0.35s critical damping), firmly lock to exact neutral
      final isNearRest = _currentPitch.abs() < 0.001 &&
          _currentYaw.abs() < 0.001 &&
          _currentZ.abs() < 0.02 &&
          _pitchVel.abs() < 0.02 &&
          _yawVel.abs() < 0.02 &&
          _zVel.abs() < 0.02;

      if (isNearRest || _releaseDuration > 0.35) {
        _currentPitch = 0.0;
        _currentYaw = 0.0;
        _currentZ = 0.0;
        _pitchVel = 0.0;
        _yawVel = 0.0;
        _zVel = 0.0;
        _tiltNotifier.value = const DigitTiltState(pitch: 0.0, yaw: 0.0, z: 0.0);
        if (_ticker.isActive) {
          _ticker.stop();
        }
        _lastElapsed = Duration.zero;
        return;
      }
    }

    // Natural, organic 3D living wobble (~0.23° micro harmonic float) while actively touching
    final double wobbleAmp = _isInteracting ? 1.0 : 0.0;
    final wobblePitch = math.sin(_elapsedSeconds * 1.8) * 0.004 * wobbleAmp;
    final wobbleYaw = math.cos(_elapsedSeconds * 1.4) * 0.004 * wobbleAmp;
    final wobbleZ = (math.sin(_elapsedSeconds * 2.0) + 1.0) * 0.6 * wobbleAmp;

    final effectivePitch = (_currentPitch + wobblePitch).clamp(-_maxTilt, _maxTilt);
    final effectiveYaw = (_currentYaw + wobbleYaw).clamp(-_maxTilt, _maxTilt);
    final effectiveZ = (_currentZ + wobbleZ).clamp(0.0, 24.0);

    _tiltNotifier.value = DigitTiltState(
      pitch: effectivePitch,
      yaw: effectiveYaw,
      z: effectiveZ,
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    if (widget.reducedMotion) return;
    _pointerStartPos = event.localPosition;
    _pointerStartTime = DateTime.now();
    _isInteracting = true;
    _targetZ = 18.0; // Tactical depth lift elevation toward the user
    if (!_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (widget.reducedMotion || !_isInteracting) return;
    final delta = event.localPosition - _pointerStartPos;

    // Heightened sensitivity: ~65px drag reaches full tilt
    const double sensitivity = _maxTilt / 65.0;

    // Horizontal drag: lean left / right
    _targetYaw = (delta.dx * sensitivity).clamp(-_maxTilt, _maxTilt);
    // Vertical drag: tilt forward / backward
    _targetPitch = (delta.dy * sensitivity).clamp(-_maxTilt, _maxTilt);
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_isInteracting) {
      final delta = event.localPosition - _pointerStartPos;
      final elapsed = DateTime.now().difference(_pointerStartTime).inMilliseconds;
      if (delta.distance < 12.0 && elapsed < 350) {
        _onTap();
      }
    }
    _endInteraction();
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _endInteraction();
  }

  void _endInteraction() {
    _isInteracting = false;
    _targetPitch = 0.0;
    _targetYaw = 0.0;
    _targetZ = 0.0;
    _releaseDuration = 0.0;
    if (!_ticker.isActive && !widget.reducedMotion) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _onTap() {
    AudioService.playDigitTapSound(soundEnabled: widget.soundEnabled);
    if (!widget.reducedMotion) {
      _popController.forward(from: 0.0);
    }
  }

  double _measureTotalAdvance(String text) {
    double total = 0.0;
    for (int i = 0; i < text.length; i++) {
      final ch = text[i];
      final mesh = Glyph3DLoader.get(ch);
      if (mesh != null) {
        total += mesh.advance;
      } else {
        final geom = GlyphContours.get(ch);
        total += (geom?.advance ?? 0.42);
      }
    }
    if (text.length > 1) {
      total += (text.length - 1) * 0.025;
    }
    return total > 0 ? total : 0.42;
  }

  double _calculateFontSize(String text, double maxWidth, double defaultTargetHeight) {
    final totalAdvance = _measureTotalAdvance(text);
    final availableWidth = maxWidth * 0.88;

    // In BarlowCondensed-ExtraBold, refMesh '9' height is 0.58, and scaleX = scaleY * 0.488
    final scaleXFactor = (defaultTargetHeight / 0.58) * 0.488;
    final reqWidth = totalAdvance * scaleXFactor;

    if (availableWidth > 60 && reqWidth > availableWidth) {
      final scale = (availableWidth / reqWidth).clamp(0.20, 1.0);
      return (defaultTargetHeight * scale).clamp(38.0, defaultTargetHeight);
    }

    return defaultTargetHeight;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.hasBoundedWidth ? constraints.maxWidth : 400.0;
        final defaultH = widget.targetHeight ?? (constraints.hasBoundedHeight ? constraints.maxHeight : 449.0);
        final fontSize = _calculateFontSize(widget.formattedValue, maxWidth, defaultH);

        // Check if value is idle zero
        final isIdle = widget.isIdleZero || (widget.formattedValue == '0');

        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Equals Starburst Animation (behind the 3D digits)
              Positioned.fill(
                child: StarburstOverlay(
                  skin: widget.skin,
                  controller: widget.starburstController,
                  reducedMotion: widget.reducedMotion,
                ),
              ),

              // 3D Number Display with True Perspective Matrix Tilt & Auto-fit
              AnimatedBuilder(
                animation: _popController,
                builder: (context, child) {
                  final pop = _popController.isAnimating ? _popAnimation.value : 1.0;

                  return ValueListenableBuilder<DigitTiltState>(
                    valueListenable: _tiltNotifier,
                    builder: (context, tilt, child) {
                      return Transform(
                        key: const Key('three_d_perspective_transform'),
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0012) // Camera perspective
                          ..translate(0.0, 0.0, tilt.z) // translateZ depth movement
                          ..rotateX(tilt.pitch) // rotateX: forward/backward tilt
                          ..rotateY(tilt.yaw), // rotateY: left/right lean
                        child: Container(
                          alignment: Alignment.center,
                          child: ExtrudedText(
                            text: widget.formattedValue,
                            fontSize: fontSize,
                            skin: widget.skin,
                            pitch: tilt.pitch,
                            yaw: tilt.yaw,
                            popScale: pop,
                            isIdleZero: isIdle,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
