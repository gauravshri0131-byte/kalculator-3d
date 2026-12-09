import 'package:flutter_test/flutter_test.dart';
import 'package:numera/features/calculator/logic/calculator_engine.dart';
import 'package:numera/features/calculator/logic/number_formatter.dart';

void main() {
  group('CalculatorEngine V2 Specification Tests', () {
    late CalculatorEngine engine;

    setUp(() {
      engine = CalculatorEngine();
    });

    test('Initial state is 0', () {
      expect(engine.resultText, '0');
      expect(engine.expression, '');
      expect(engine.hasError, false);
    });

    // Required Test: 12+8=20
    test('Test 12+8=20', () {
      engine.inputDigit('1');
      engine.inputDigit('2');
      expect(engine.resultText, '12');

      engine.setOperator('+');
      expect(engine.expression, '12+');

      engine.inputDigit('8');
      expect(engine.resultText, '8');

      engine.equals();
      expect(engine.resultText, '20');
      expect(engine.expression, '12+8=');
    });

    // Required Test: 9×7=63
    test('Test 9×7=63', () {
      engine.inputDigit('9');
      engine.setOperator('×');
      engine.inputDigit('7');
      engine.equals();
      expect(engine.resultText, '63');
      expect(engine.expression, '9×7=');
    });

    // Required Test: 100÷4=25
    test('Test 100÷4=25', () {
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.inputDigit('0');
      engine.setOperator('÷');
      engine.inputDigit('4');
      engine.equals();
      expect(engine.resultText, '25');
      expect(engine.expression, '100÷4=');
    });

    // Required Test: 10−15=−5
    test('Test 10−15=−5', () {
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.setOperator('−');
      engine.inputDigit('1');
      engine.inputDigit('5');
      engine.equals();
      expect(engine.resultText, '-5');
      expect(engine.expression, '10−15=');
    });

    // Required Test: 2+3×4=14 (operator precedence)
    test('Test 2+3×4=14 (operator precedence)', () {
      engine.inputDigit('2');
      engine.setOperator('+');
      engine.inputDigit('3');
      engine.setOperator('×');
      engine.inputDigit('4');
      engine.equals();
      expect(engine.resultText, '14');
      expect(engine.expression, '2+3×4=');
    });

    // Required Test: (2+3)×4=20 (parentheses support)
    test('Test (2+3)×4=20 (parentheses)', () {
      engine.inputLeftParen();
      engine.inputDigit('2');
      engine.setOperator('+');
      engine.inputDigit('3');
      engine.inputRightParen();
      engine.setOperator('×');
      engine.inputDigit('4');
      engine.equals();
      expect(engine.resultText, '20');
      expect(engine.expression, '(2+3)×4=');
    });

    // Direct parser expression evaluation test
    test('Test parser evaluateExpression directly', () {
      expect(engine.evaluateExpression('(2+3)*4'), '20');
      expect(engine.evaluateExpression('2+3*4'), '14');
    });

    // Required Test: 0.1+0.2=0.3 (arbitrary-precision decimal arithmetic)
    test('Test 0.1+0.2=0.3 decimal precision', () {
      engine.inputDigit('0');
      engine.inputDecimal();
      engine.inputDigit('1');
      engine.setOperator('+');
      engine.inputDigit('0');
      engine.inputDecimal();
      engine.inputDigit('2');
      engine.equals();
      expect(engine.resultText, '0.3');
    });

    // Required Test: 25%=0.25 (percentage)
    test('Test 25%=0.25 percentage', () {
      engine.inputDigit('2');
      engine.inputDigit('5');
      engine.percentage();
      expect(engine.resultText, '0.25');

      // Chained percentage: 100 + 10% = 110
      engine.clear();
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.inputDigit('0');
      engine.setOperator('+');
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.percentage();
      engine.equals();
      expect(engine.resultText, '110');
    });

    // Required Test: divide by zero -> Error
    test('Test divide by zero safe error handling', () {
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.inputDigit('0');
      engine.setOperator('÷');
      engine.inputDigit('0');
      engine.equals();
      expect(engine.resultText, 'Error');
      expect(engine.hasError, true);
    });

    // Required Test: negative decimals (e.g. -0.5 × 4 = -2, -2.5 + 1.2 = -1.3)
    test('Test negative decimals', () {
      engine.inputDigit('0');
      engine.inputDecimal();
      engine.inputDigit('5');
      engine.toggleSign();
      expect(engine.resultText, '-0.5');

      engine.setOperator('×');
      engine.inputDigit('4');
      engine.equals();
      expect(engine.resultText, '-2');

      // -2.5 + 1.2 = -1.3
      engine.clear();
      engine.inputDigit('2');
      engine.inputDecimal();
      engine.inputDigit('5');
      engine.toggleSign();
      engine.setOperator('+');
      engine.inputDigit('1');
      engine.inputDecimal();
      engine.inputDigit('2');
      engine.equals();
      expect(engine.resultText, '-1.3');
    });

    // Required Test: backspace
    test('Test backspace', () {
      engine.inputDigit('1');
      engine.inputDigit('2');
      engine.inputDigit('3');
      expect(engine.resultText, '123');

      engine.backspace();
      expect(engine.resultText, '12');

      engine.backspace();
      expect(engine.resultText, '1');

      engine.backspace();
      expect(engine.resultText, '0');
    });

    // Required Test: clear
    test('Test clear', () {
      engine.inputDigit('9');
      engine.setOperator('×');
      engine.inputDigit('9');
      engine.clear();
      expect(engine.resultText, '0');
      expect(engine.expression, '');
      expect(engine.hasError, false);
    });

    // Required Test: sign toggle
    test('Test sign toggle', () {
      engine.inputDigit('4');
      engine.inputDigit('2');
      expect(engine.resultText, '42');

      engine.toggleSign();
      expect(engine.resultText, '-42');

      engine.toggleSign();
      expect(engine.resultText, '42');
    });

    // Repeated equals: subsequent equals retains stable result (e.g. 5 × 2 = 10, = 10, = 10)
    test('Test equals stability: 5 × 2 = 10, subsequent = remains 10', () {
      engine.inputDigit('5');
      engine.setOperator('×');
      engine.inputDigit('2');
      engine.equals();
      expect(engine.resultText, '10');

      engine.equals();
      expect(engine.resultText, '10');

      engine.equals();
      expect(engine.resultText, '10');
    });

    // Trailing dangling operator before equals:
    // e.g. 2 + 2 + = -> 4 (NOT 6), 8 + 2 + = -> 10 (NOT 12)
    test('Test trailing dangling binary operator before equals', () {
      engine.inputDigit('2');
      engine.setOperator('+');
      engine.inputDigit('2');
      engine.setOperator('+');
      engine.equals();
      expect(engine.resultText, '4');
      expect(engine.expression, '2+2=');

      engine.clear();
      engine.inputDigit('8');
      engine.setOperator('+');
      engine.inputDigit('2');
      engine.setOperator('+');
      engine.equals();
      expect(engine.resultText, '10');
      expect(engine.expression, '8+2=');

      engine.clear();
      engine.inputDigit('5');
      engine.setOperator('+');
      engine.equals();
      expect(engine.resultText, '5');
      expect(engine.expression, '5=');

      engine.clear();
      engine.inputDigit('1');
      engine.inputDigit('0');
      engine.setOperator('×');
      engine.inputDigit('3');
      engine.setOperator('−');
      engine.equals();
      expect(engine.resultText, '30');
      expect(engine.expression, '10×3=');
    });

    // Required Test: long values and Indian comma formatting: 9875642312
    test('Test long values and Indian comma formatting: 9875642312', () {
      const longNumber = '9875642312';
      final formatted = NumberFormatter.format(longNumber);
      expect(formatted, '9,87,56,42,312');
    });

    // Required Test: international 4 digit formatting: 8888
    test('Test international 4 digit formatting: 8888', () {
      const fourDigits = '8888';
      final formatted = NumberFormatter.format(fourDigits);
      expect(formatted, '8,888');
    });

    // ==========================================
    // SCIENTIFIC MODE CHECKLIST TESTS
    // ==========================================
    test('Scientific: sin(30) in DEG mode = 0.5', () {
      engine.setMode(CalculatorMode.scientific);
      engine.inputScientificFunction('sin');
      engine.inputDigit('3');
      engine.inputDigit('0');
      engine.inputRightParen();
      engine.equals();
      expect(engine.resultText, '0.5');
    });

    test('Scientific: cos(60) in DEG mode = 0.5', () {
      engine.setMode(CalculatorMode.scientific);
      engine.inputScientificFunction('cos');
      engine.inputDigit('6');
      engine.inputDigit('0');
      engine.inputRightParen();
      engine.equals();
      expect(engine.resultText, '0.5');
    });

    test('Scientific: 5² = 25', () {
      engine.setMode(CalculatorMode.scientific);
      engine.inputDigit('5');
      engine.inputPostfix('²');
      engine.equals();
      expect(engine.resultText, '25');
    });

    test('Scientific: √144 = 12', () {
      engine.setMode(CalculatorMode.scientific);
      engine.inputScientificFunction('sqrt');
      engine.inputDigit('1');
      engine.inputDigit('4');
      engine.inputDigit('4');
      engine.inputRightParen();
      engine.equals();
      expect(engine.resultText, '12');
    });

    test('Scientific: 5! = 120', () {
      engine.setMode(CalculatorMode.scientific);
      engine.inputDigit('5');
      engine.inputPostfix('!');
      engine.equals();
      expect(engine.resultText, '120');
    });

    test('Scientific: nested parentheses ((2 + 3) * (4 - 1)) = 15', () {
      engine.setMode(CalculatorMode.scientific);
      engine.inputLeftParen();
      engine.inputLeftParen();
      engine.inputDigit('2');
      engine.setOperator('+');
      engine.inputDigit('3');
      engine.inputRightParen();
      engine.setOperator('×');
      engine.inputLeftParen();
      engine.inputDigit('4');
      engine.setOperator('−');
      engine.inputDigit('1');
      engine.inputRightParen();
      engine.inputRightParen();
      engine.equals();
      expect(engine.resultText, '15');
    });

    test('Scientific: DEG / RAD switching', () {
      engine.setMode(CalculatorMode.scientific);
      // In DEG mode: sin(90) = 1
      engine.inputScientificFunction('sin');
      engine.inputDigit('9');
      engine.inputDigit('0');
      engine.inputRightParen();
      engine.equals();
      expect(engine.resultText, '1');

      // Toggle to RAD mode
      engine.toggleAngleMode();
      engine.clear();
      // In RAD mode: sin(pi) ~ 0
      engine.inputScientificFunction('sin');
      engine.inputConstant('π');
      engine.inputRightParen();
      engine.equals();
      expect(double.parse(engine.resultText).abs() < 1e-10, true);
    });

    test('Scientific: Memory functions (MC, MR, M+, M-)', () {
      engine.setMode(CalculatorMode.scientific);
      engine.clear();
      engine.memoryClear();
      expect(engine.memoryValue, 0.0);

      engine.inputDigit('5');
      engine.inputDigit('0');
      engine.memoryAdd();
      expect(engine.memoryValue, 50.0);

      engine.clear();
      engine.inputDigit('2');
      engine.inputDigit('0');
      engine.memorySubtract();
      expect(engine.memoryValue, 30.0);

      engine.clear();
      expect(engine.resultText, '0');
      engine.memoryRecall();
      expect(engine.resultText, '30');

      engine.memoryClear();
      expect(engine.memoryValue, 0.0);
    });
  });
}
