import 'package:flutter/material.dart';
import 'package:numera/core/theme/app_skin.dart';
import '../logic/calculator_engine.dart';
import 'keypad_button.dart';
import 'backspace_icon.dart';

class Keypad extends StatelessWidget {
  final CalculatorEngine engine;
  final SkinDefinition skin;
  final bool soundEnabled;
  final bool reducedMotion;

  const Keypad({
    super.key,
    required this.engine,
    required this.skin,
    this.soundEnabled = true,
    this.reducedMotion = false,
  });

  Widget _btn({
    required String label,
    Widget? icon,
    required Color textColor,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    bool isEquals = false,
    Color? equalsBgColor,
  }) {
    return Expanded(
      child: KeypadButton(
        label: label,
        icon: icon,
        textColor: textColor,
        soundEnabled: soundEnabled,
        reducedMotion: reducedMotion,
        isEquals: isEquals,
        equalsBgColor: equalsBgColor,
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Row 1: C, %, ⌫, ÷
        Expanded(
          child: Row(
            children: [
              _btn(
                label: 'C',
                textColor: skin.keypadTopRowColor,
                onTap: engine.clear,
              ),
              _btn(
                label: '%',
                textColor: skin.keypadTopRowColor,
                onTap: engine.percentage,
              ),
              _btn(
                label: '⌫',
                icon: BackspaceIcon(
                  size: 32.0,
                  color: skin.keypadTopRowColor,
                ),
                textColor: skin.keypadTopRowColor,
                onTap: engine.backspace,
              ),
              _btn(
                label: '÷',
                textColor: skin.keypadOperatorColor,
                onTap: () => engine.setOperator('÷'),
              ),
            ],
          ),
        ),

        // Row 2: 7, 8, 9, ×
        Expanded(
          child: Row(
            children: [
              _btn(
                label: '7',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('7'),
              ),
              _btn(
                label: '8',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('8'),
              ),
              _btn(
                label: '9',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('9'),
              ),
              _btn(
                label: '×',
                textColor: skin.keypadOperatorColor,
                onTap: () => engine.setOperator('×'),
              ),
            ],
          ),
        ),

        // Row 3: 4, 5, 6, −
        Expanded(
          child: Row(
            children: [
              _btn(
                label: '4',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('4'),
              ),
              _btn(
                label: '5',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('5'),
              ),
              _btn(
                label: '6',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('6'),
              ),
              _btn(
                label: '−',
                textColor: skin.keypadOperatorColor,
                onTap: () => engine.setOperator('−'),
              ),
            ],
          ),
        ),

        // Row 4: 1, 2, 3, +
        Expanded(
          child: Row(
            children: [
              _btn(
                label: '1',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('1'),
              ),
              _btn(
                label: '2',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('2'),
              ),
              _btn(
                label: '3',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('3'),
              ),
              _btn(
                label: '+',
                textColor: skin.keypadOperatorColor,
                onTap: () => engine.setOperator('+'),
              ),
            ],
          ),
        ),

        // Row 5: 0, ., +/−, =
        Expanded(
          child: Row(
            children: [
              _btn(
                label: '0',
                textColor: skin.keypadNumberColor,
                onTap: () => engine.inputDigit('0'),
              ),
              _btn(
                label: '.',
                textColor: skin.keypadNumberColor,
                onTap: engine.inputDecimal,
              ),
              _btn(
                label: '+/−',
                textColor: skin.keypadSignColor,
                onTap: engine.toggleSign,
                onLongPress: engine.inputParenthesis,
              ),
              _btn(
                label: '=',
                textColor: skin.keypadEqualsColor,
                onTap: engine.equals,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
