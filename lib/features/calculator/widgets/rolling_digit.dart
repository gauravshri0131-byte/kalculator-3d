import 'package:flutter/material.dart';
import 'package:numera/core/theme/app_skin.dart';
import 'extruded_text.dart';

class RollingDigit extends StatefulWidget {
  final String char;
  final double fontSize;
  final SkinDefinition skin;
  final bool reducedMotion;

  const RollingDigit({
    super.key,
    required this.char,
    required this.fontSize,
    required this.skin,
    this.reducedMotion = false,
  });

  @override
  State<RollingDigit> createState() => _RollingDigitState();
}

class _RollingDigitState extends State<RollingDigit>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  String _currentChar = '';
  String _previousChar = '';

  @override
  void initState() {
    super.initState();
    _currentChar = widget.char;
    _previousChar = widget.char;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );

    _slideAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant RollingDigit oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.char != widget.char) {
      _previousChar = oldWidget.char;
      _currentChar = widget.char;

      if (widget.reducedMotion) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reducedMotion || !_controller.isAnimating) {
      return ExtrudedText(
        text: _currentChar,
        fontSize: widget.fontSize,
        skin: widget.skin,
        tightLayout: true,
      );
    }

    final rollHeight = widget.fontSize * 0.9;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _slideAnimation.value;
        final fade = _fadeAnimation.value;

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Outgoing old character rolling upwards
            if (_previousChar.isNotEmpty && progress < 0.99)
              Transform.translate(
                offset: Offset(0, -progress * rollHeight),
                child: Opacity(
                  opacity: (1.0 - progress).clamp(0.0, 1.0),
                  child: ExtrudedText(
                    text: _previousChar,
                    fontSize: widget.fontSize,
                    skin: widget.skin,
                    enableShadow: false,
                    tightLayout: true,
                  ),
                ),
              ),

            // Incoming new character rolling in from below
            Transform.translate(
              offset: Offset(0, (1.0 - progress) * rollHeight),
              child: Opacity(
                opacity: fade.clamp(0.0, 1.0),
                child: ExtrudedText(
                  text: _currentChar,
                  fontSize: widget.fontSize,
                  skin: widget.skin,
                  tightLayout: true,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
