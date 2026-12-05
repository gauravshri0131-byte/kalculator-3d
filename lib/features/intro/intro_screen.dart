import 'package:flutter/material.dart';
import '../../core/theme/app_skin.dart';
import '../../core/theme/app_typography.dart';
import '../calculator/widgets/extruded_text.dart';
import '../../core/services/audio_service.dart';

class IntroScreen extends StatefulWidget {
  final VoidCallback onStart;

  const IntroScreen({super.key, required this.onStart});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleStart() {
    AudioService.playKeySound();
    AudioService.vibrateMedium();
    widget.onStart();
  }

  @override
  Widget build(BuildContext context) {
    const skin = AppSkins.graphite;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleStart,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top "TAP TO" label
                const Padding(
                  padding: EdgeInsets.only(top: 24.0),
                  child: Text(
                    'TAP TO',
                    style: TextStyle(
                      color: Color(0xFF8E8E93),
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 4.0,
                    ),
                  ),
                ),

                // Giant stacked "PLAY WITH NUMBERS"
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExtrudedText(
                            text: 'PLAY',
                            fontSize: 105.0,
                            skin: skin,
                            customStyle: AppTypography.getDisplayFont(
                              fontSize: 105.0,
                              color: const Color(0xFFF2F4F7),
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          ExtrudedText(
                            text: 'WITH',
                            fontSize: 105.0,
                            skin: skin,
                            customStyle: AppTypography.getDisplayFont(
                              fontSize: 105.0,
                              color: const Color(0xFFF2F4F7),
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 2.0),
                          ExtrudedText(
                            text: 'NUMBERS',
                            fontSize: 105.0,
                            skin: skin,
                            customStyle: AppTypography.getDisplayFont(
                              fontSize: 105.0,
                              color: const Color(0xFFF2F4F7),
                              letterSpacing: 2.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom "START" prompt with breathing glow
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _glowAnimation.value,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32.0,
                          vertical: 12.0,
                        ),
                        child: const Text(
                          'START',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 5.0,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
