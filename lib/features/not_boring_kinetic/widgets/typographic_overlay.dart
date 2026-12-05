import 'package:flutter/material.dart';

/// Hyper-Minimalist 2D Typographic Overlay.
/// Sits in front of the 3D viewport in a Stack.
/// Uses strategic IgnorePointer so user can still rotate and inspect the 3D model,
/// while tactile buttons capture punches and triggers.
class TypographicOverlay extends StatelessWidget {
  final String timeDisplay;
  final String sessionTitle;
  final String sessionSubtitle;
  final double progress;
  final bool isRunning;
  final Animation<double>? pulseAnimation;
  final VoidCallback onActionTrigger;
  final VoidCallback onReset;
  final VoidCallback onModeCycle;

  const TypographicOverlay({
    super.key,
    required this.timeDisplay,
    required this.sessionTitle,
    required this.sessionSubtitle,
    required this.progress,
    required this.isRunning,
    this.pulseAnimation,
    required this.onActionTrigger,
    required this.onReset,
    required this.onModeCycle,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Top Header Bar (HUD Metadata)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onModeCycle,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1D22),
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(
                        color: const Color(0xFF2C2D35),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8.0,
                          height: 8.0,
                          decoration: BoxDecoration(
                            color: isRunning ? const Color(0xFFFF5400) : const Color(0xFF8E8E93),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          sessionTitle.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'BebasNeue',
                            fontSize: 14.0,
                            letterSpacing: 2.0,
                            color: Color(0xFFF2F4F7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    sessionSubtitle.toUpperCase(),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'BebasNeue',
                      fontSize: 16.0,
                      letterSpacing: 2.0,
                      color: Color(0xFF7A7C85),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16.0),

            // 2. Central Display (Oversized Typographic Time)
            // Non-interactive to allow gesture pass-through to 3D model behind
            IgnorePointer(
              ignoring: true,
              child: Center(
                child: AnimatedBuilder(
                  animation: pulseAnimation ?? const AlwaysStoppedAnimation(1.0),
                  builder: (context, child) {
                    final scale = pulseAnimation != null
                        ? 1.0 - (pulseAnimation!.value * 0.08)
                        : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            timeDisplay,
                            style: const TextStyle(
                              fontFamily: 'BebasNeue',
                              fontSize: 108.0,
                              height: 0.95,
                              letterSpacing: 4.0,
                              color: Color(0xFFFFFFFF),
                              shadows: [
                                Shadow(
                                  color: Color(0x66000000),
                                  offset: Offset(0, 8),
                                  blurRadius: 20.0,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          // Minimalist Progress Bar
                          Container(
                            width: 140.0,
                            height: 3.0,
                            decoration: BoxDecoration(
                              color: const Color(0xFF262830),
                              borderRadius: BorderRadius.circular(2.0),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: progress.clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF5400),
                                  borderRadius: BorderRadius.circular(2.0),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x66FF5400),
                                      blurRadius: 6.0,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            const Spacer(),

            // 3. Tactile Control Bar (Bottom Interactive Punch Button & Reset)
            Row(
              children: [
                // Secondary Reset Button
                GestureDetector(
                  onTap: onReset,
                  child: Container(
                    width: 58.0,
                    height: 58.0,
                    decoration: BoxDecoration(
                      color: const Color(0xFF18191E),
                      borderRadius: BorderRadius.circular(18.0),
                      border: Border.all(
                        color: const Color(0xFF2C2E38),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFF9E9FA8),
                      size: 24.0,
                    ),
                  ),
                ),

                const SizedBox(width: 14.0),

                // Primary Kinetic Action Button (Tactile Punch Trigger)
                Expanded(
                  child: GestureDetector(
                    onTap: onActionTrigger,
                    child: Container(
                      height: 58.0,
                      decoration: BoxDecoration(
                        gradient: isRunning
                            ? const LinearGradient(
                                colors: [Color(0xFF202229), Color(0xFF14151A)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              )
                            : const LinearGradient(
                                colors: [Color(0xFFFF6614), Color(0xFFE54A00)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                        borderRadius: BorderRadius.circular(18.0),
                        boxShadow: [
                          BoxShadow(
                            color: isRunning
                                ? const Color(0x33000000)
                                : const Color(0x55FF5400),
                            blurRadius: 18.0,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        border: Border.all(
                          color: isRunning
                              ? const Color(0xFF323540)
                              : const Color(0xFFFF8533),
                          width: 1.2,
                        ),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: isRunning
                                  ? const Color(0xFFF2F4F7)
                                  : const Color(0xFFFFFFFF),
                              size: 26.0,
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              isRunning ? 'PAUSE' : 'START PUNCH',
                              style: TextStyle(
                                fontFamily: 'BebasNeue',
                                fontSize: 22.0,
                                letterSpacing: 2.5,
                                color: isRunning
                                    ? const Color(0xFFF2F4F7)
                                    : const Color(0xFFFFFFFF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
