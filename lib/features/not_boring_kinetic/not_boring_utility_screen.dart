import 'dart:async';
import 'package:flutter/material.dart';
import 'services/tactile_juice_service.dart';
import 'widgets/kinetic_totem_viewport.dart';
import 'widgets/typographic_overlay.dart';

enum KineticTimerMode {
  focus(title: 'Focus Totem', subtitle: 'Session 01 • 25 Min', seconds: 1500),
  rest(title: 'Kinetic Rest', subtitle: 'Recharge • 05 Min', seconds: 300),
  flow(title: 'Deep Flow', subtitle: 'Endurance • 45 Min', seconds: 2700);

  final String title;
  final String subtitle;
  final int seconds;
  const KineticTimerMode({
    required this.title,
    required this.subtitle,
    required this.seconds,
  });
}

/// The Master "Not Boring" Style Kinetic Utility Screen.
/// Combines a 3D tactile kinetic viewport with a hyper-minimalist 2D typographic overlay.
class NotBoringUtilityScreen extends StatefulWidget {
  const NotBoringUtilityScreen({super.key});

  @override
  State<NotBoringUtilityScreen> createState() => _NotBoringUtilityScreenState();
}

class _NotBoringUtilityScreenState extends State<NotBoringUtilityScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<KineticTotemViewportState> _totemKey = GlobalKey();
  final TactileJuiceService _juiceService = TactileJuiceService();

  late final AnimationController _punchAnimController;
  late final Animation<double> _punchCurveAnimation;

  KineticTimerMode _currentMode = KineticTimerMode.focus;
  late int _remainingSeconds;
  bool _isRunning = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _currentMode.seconds;
    _juiceService.init();

    // Tactile punch spring controller (220ms quick snappy physical bounce)
    _punchAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _punchCurveAnimation = CurvedAnimation(
      parent: _punchAnimController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _punchAnimController.dispose();
    _juiceService.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _isRunning = false;
        });
        _juiceService.triggerActionPunch(intensity: 1.0);
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
  }

  /// THE JUICE PHASE:
  /// Coordinated input trigger:
  /// 1. Physical haptic punch
  /// 2. Randomized micro-audio click with pitch modulation
  /// 3. 3D model kinetic spin & physical compression
  /// 4. Typographic pulse animation
  void _handleActionTrigger() {
    // 1 & 2: Haptic Punch + Micro-Audio Click Cue
    _juiceService.triggerActionPunch(intensity: _isRunning ? 0.7 : 1.0);

    // 3: 3D Model Action Animation
    _punchAnimController.forward(from: 0.0);
    _totemKey.currentState?.triggerKineticSpin();

    // 4: Toggle Timer State
    setState(() {
      _isRunning = !_isRunning;
      if (_isRunning) {
        _startTimer();
      } else {
        _pauseTimer();
      }
    });
  }

  void _handleReset() {
    _juiceService.triggerActionPunch(intensity: 0.6);
    _pauseTimer();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _currentMode.seconds;
    });
  }

  void _handleModeCycle() {
    _juiceService.triggerDialTick();
    _pauseTimer();
    setState(() {
      _isRunning = false;
      final nextIndex = (_currentMode.index + 1) % KineticTimerMode.values.length;
      _currentMode = KineticTimerMode.values[nextIndex];
      _remainingSeconds = _currentMode.seconds;
    });
  }

  void _handleDialScrub() {
    _juiceService.triggerDialTick();
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = 1.0 - (_remainingSeconds / _currentMode.seconds);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0D10),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Bottom Layer: High-Contrast Matte Background with Subtle Ambient Vignette
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, -0.1),
                radius: 1.1,
                colors: [
                  Color(0xFF181A22),
                  Color(0xFF0C0D10),
                ],
              ),
            ),
          ),

          // 2. Middle Layer: 3D Kinetic Totem Viewport
          Center(
            child: KineticTotemViewport(
              key: _totemKey,
              punchController: _punchCurveAnimation,
              isRunning: _isRunning,
              onDialScrub: _handleDialScrub,
            ),
          ),

          // 3. Top Layer: Hyper-Minimalist 2D Typographic Overlay
          TypographicOverlay(
            timeDisplay: _formatTime(_remainingSeconds),
            sessionTitle: _currentMode.title,
            sessionSubtitle: _currentMode.subtitle,
            progress: progress,
            isRunning: _isRunning,
            pulseAnimation: _punchCurveAnimation,
            onActionTrigger: _handleActionTrigger,
            onReset: _handleReset,
            onModeCycle: _handleModeCycle,
          ),
        ],
      ),
    );
  }
}
