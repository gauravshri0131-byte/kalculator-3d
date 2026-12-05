import 'package:flutter/material.dart';
import 'package:numera/core/theme/app_skin.dart';
import 'package:numera/core/services/audio_service.dart';
import '../logic/calculator_engine.dart';
import '../logic/scientific_parser.dart';

/// Compact scientific keypad grid displayed above the basic keypad in Scientific Mode.
/// Conforms to dark theme typography and subtle dark-gray button surfaces with crisp white symbols.
class ScientificKeypad extends StatelessWidget {
  final CalculatorEngine engine;
  final SkinDefinition skin;
  final bool soundEnabled;
  final bool reducedMotion;

  const ScientificKeypad({
    super.key,
    required this.engine,
    required this.skin,
    this.soundEnabled = true,
    this.reducedMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    final isInverse = engine.isInverse;
    final angleMode = engine.angleMode;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Row 1: DEG/RAD, INV, sin, cos, tan
          _buildRow([
            _KeyData(
              label: angleMode == AngleMode.deg ? 'DEG' : 'RAD',
              onTap: () {
                _vibrateAndSound('DEG');
                engine.toggleAngleMode();
              },
              isActive: true,
              activeColor: const Color(0xFFC88208),
            ),
            _KeyData(
              label: 'INV',
              onTap: () {
                _vibrateAndSound('INV');
                engine.toggleInverse();
              },
              isActive: isInverse,
              activeColor: const Color(0xFFC88208),
            ),
            _KeyData(
              label: isInverse ? 'sin⁻¹' : 'sin',
              onTap: () {
                _vibrateAndSound(isInverse ? 'sin⁻¹' : 'sin');
                engine.inputScientificFunction(isInverse ? 'sin⁻¹' : 'sin');
              },
            ),
            _KeyData(
              label: isInverse ? 'cos⁻¹' : 'cos',
              onTap: () {
                _vibrateAndSound(isInverse ? 'cos⁻¹' : 'cos');
                engine.inputScientificFunction(isInverse ? 'cos⁻¹' : 'cos');
              },
            ),
            _KeyData(
              label: isInverse ? 'tan⁻¹' : 'tan',
              onTap: () {
                _vibrateAndSound(isInverse ? 'tan⁻¹' : 'tan');
                engine.inputScientificFunction(isInverse ? 'tan⁻¹' : 'tan');
              },
            ),
          ]),

          // Row 2: π, e, ln/eˣ, log/10ˣ, √/x²
          _buildRow([
            _KeyData(
              label: 'π',
              onTap: () {
                _vibrateAndSound('π');
                engine.inputConstant('π');
              },
            ),
            _KeyData(
              label: 'e',
              onTap: () {
                _vibrateAndSound('e');
                engine.inputConstant('e');
              },
            ),
            _KeyData(
              label: isInverse ? 'eˣ' : 'ln',
              onTap: () {
                _vibrateAndSound(isInverse ? 'exp' : 'ln');
                if (isInverse) {
                  engine.inputScientificFunction('exp');
                } else {
                  engine.inputScientificFunction('ln');
                }
              },
            ),
            _KeyData(
              label: isInverse ? '10ˣ' : 'log',
              onTap: () {
                _vibrateAndSound('log');
                if (isInverse) {
                  engine.inputScientificFunction('pow10');
                } else {
                  engine.inputScientificFunction('log');
                }
              },
            ),
            _KeyData(
              label: isInverse ? 'x²' : '√',
              onTap: () {
                _vibrateAndSound('sqrt');
                if (isInverse) {
                  engine.inputPostfix('²');
                } else {
                  engine.inputScientificFunction('sqrt');
                }
              },
            ),
          ]),

          // Row 3: x², x³, xʸ, 1/x, x!
          _buildRow([
            _KeyData(
              label: 'x²',
              onTap: () {
                _vibrateAndSound('²');
                engine.inputPostfix('²');
              },
            ),
            _KeyData(
              label: 'x³',
              onTap: () {
                _vibrateAndSound('³');
                engine.inputPostfix('³');
              },
            ),
            _KeyData(
              label: 'xʸ',
              onTap: () {
                _vibrateAndSound('^');
                engine.inputPostfix('^');
              },
            ),
            _KeyData(
              label: '1/x',
              onTap: () {
                _vibrateAndSound('1/x');
                engine.inputReciprocal();
              },
            ),
            _KeyData(
              label: 'x!',
              onTap: () {
                _vibrateAndSound('!');
                engine.inputPostfix('!');
              },
            ),
          ]),

          // Row 4: |x|, (, ), MC, MR
          _buildRow([
            _KeyData(
              label: '|x|',
              onTap: () {
                _vibrateAndSound('abs');
                engine.inputScientificFunction('abs');
              },
            ),
            _KeyData(
              label: '(',
              onTap: () {
                _vibrateAndSound('+');
                engine.inputLeftParen();
              },
            ),
            _KeyData(
              label: ')',
              onTap: () {
                _vibrateAndSound('−');
                engine.inputRightParen();
              },
            ),
            _KeyData(
              label: 'MC',
              onTap: () {
                _vibrateAndSound('MC');
                engine.memoryClear();
              },
            ),
            _KeyData(
              label: 'MR',
              onTap: () {
                _vibrateAndSound('MR');
                engine.memoryRecall();
              },
            ),
          ]),

          // Row 5: M+, M−, ∛, ʸ√x, %
          _buildRow([
            _KeyData(
              label: 'M+',
              onTap: () {
                _vibrateAndSound('M+');
                engine.memoryAdd();
              },
            ),
            _KeyData(
              label: 'M−',
              onTap: () {
                _vibrateAndSound('M−');
                engine.memorySubtract();
              },
            ),
            _KeyData(
              label: '∛',
              onTap: () {
                _vibrateAndSound('cbrt');
                engine.inputScientificFunction('cbrt');
              },
            ),
            _KeyData(
              label: 'ʸ√x',
              onTap: () {
                _vibrateAndSound('sqrt');
                engine.inputPostfix('^(1/');
              },
            ),
            _KeyData(
              label: '%',
              onTap: () {
                _vibrateAndSound('%');
                engine.percentage();
              },
            ),
          ]),
        ],
      ),
    );
  }

  void _vibrateAndSound([String key = '+']) {
    AudioService.vibrateButtonTap();
    AudioService.playPianoNote(key, soundEnabled: soundEnabled);
  }

  Widget _buildRow(List<_KeyData> keys) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: keys.map((k) => Expanded(child: _ScientificKey(data: k))).toList(),
      ),
    );
  }
}

class _KeyData {
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Color? activeColor;

  const _KeyData({
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.activeColor,
  });
}

class _ScientificKey extends StatefulWidget {
  final _KeyData data;
  const _ScientificKey({required this.data});

  @override
  State<_ScientificKey> createState() => _ScientificKeyState();
}

class _ScientificKeyState extends State<_ScientificKey> with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
      reverseDuration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.90).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final isHighlighted = d.isActive && d.activeColor != null;

    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _anim.forward(),
        onTapUp: (_) => _anim.reverse(),
        onTapCancel: () => _anim.reverse(),
        onTap: d.onTap,
        child: AnimatedBuilder(
          animation: _scale,
          builder: (context, child) => Transform.scale(
            scale: _scale.value,
            child: child,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isHighlighted
                  ? d.activeColor!.withOpacity(0.22)
                  : const Color(0xFF242220).withOpacity(0.85),
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(
                color: isHighlighted
                    ? d.activeColor!.withOpacity(0.8)
                    : Colors.white.withOpacity(0.08),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              d.label,
              style: TextStyle(
                fontFamily: 'BarlowCondensed',
                fontSize: 16.5,
                fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w500,
                color: isHighlighted ? d.activeColor : const Color(0xFFEDE8E1),
                fontFamilyFallback: const ['sans-serif-condensed'],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
