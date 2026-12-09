import 'package:flutter/material.dart';
import 'package:numera/core/theme/app_typography.dart';
import 'package:numera/core/services/audio_service.dart';

class KeypadButton extends StatefulWidget {
  final String label;
  final Widget? icon;
  final Color textColor;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool soundEnabled;
  final bool isEquals;
  final Color? equalsBgColor;
  final bool reducedMotion;
  final double? fontSize;
  final TextStyle? customStyle;

  const KeypadButton({
    super.key,
    required this.label,
    this.icon,
    required this.textColor,
    required this.onTap,
    this.onLongPress,
    this.soundEnabled = true,
    this.isEquals = false,
    this.equalsBgColor,
    this.reducedMotion = false,
    this.fontSize,
    this.customStyle,
  });

  @override
  State<KeypadButton> createState() => _KeypadButtonState();
}

class _KeypadButtonState extends State<KeypadButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 140),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(
        parent: _pressController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.reducedMotion) {
      _pressController.forward();
    }
    AudioService.playPianoNote(widget.label, soundEnabled: widget.soundEnabled);
    if (widget.isEquals || widget.label == '=') {
      AudioService.vibrateCalculation();
    } else {
      AudioService.vibrateButtonTap();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.reducedMotion) {
      _pressController.reverse();
    }
    widget.onTap();
  }

  void _handleTapCancel() {
    if (!widget.reducedMotion) {
      _pressController.reverse();
    }
  }

  TextStyle _resolveTextStyle() {
    if (widget.customStyle != null) {
      return widget.customStyle!;
    }

    final label = widget.label;
    final isOperator = const ['÷', '×', '−', '-', '+', '='].contains(label);
    final isTopUtility = const ['C', '%'].contains(label);

    if (isOperator) {
      return AppTypography.getKeypadOperatorFont(
        fontSize: widget.fontSize ?? 34.0, // 32-34px font size (+60%)
        color: widget.textColor,
        fontWeight: FontWeight.w500,
      );
    } else if (isTopUtility) {
      return AppTypography.getKeypadUtilityFont(
        fontSize: widget.fontSize ?? 32.0,
        color: widget.textColor,
        fontWeight: FontWeight.w500,
      );
    } else {
      // Numbers (0-9, ., +/-): tall, narrow condensed sans-serif, weight 400-500
      return AppTypography.getKeypadNumberFont(
        fontSize: widget.fontSize ?? 36.0,
        color: widget.textColor,
        fontWeight: FontWeight.w500,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onLongPress: widget.onLongPress != null
          ? () {
              AudioService.vibrateCalculation();
              AudioService.playPianoNote(widget.label, soundEnabled: widget.soundEnabled);
              widget.onLongPress!();
            }
          : null,
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              alignment: Alignment.center,
              child: widget.icon ??
                  Text(
                    widget.label,
                    style: _resolveTextStyle(),
                  ),
            ),
          );
        },
      ),
    );
  }
}
