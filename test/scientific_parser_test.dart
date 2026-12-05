import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:numera/features/calculator/logic/scientific_parser.dart';

void main() {
  group('ScientificParser Testing Checklist Suite', () {
    test('sin(30) in DEG mode = 0.5', () {
      final res = ScientificParser.evaluate('sin(30)', angleMode: AngleMode.deg);
      expect(res, closeTo(0.5, 1e-9));
      expect(ScientificParser.formatResult(res), '0.5');
    });

    test('cos(60) in DEG mode = 0.5', () {
      final res = ScientificParser.evaluate('cos(60)', angleMode: AngleMode.deg);
      expect(res, closeTo(0.5, 1e-9));
      expect(ScientificParser.formatResult(res), '0.5');
    });

    test('tan(45) in DEG mode = 1.0', () {
      final res = ScientificParser.evaluate('tan(45)', angleMode: AngleMode.deg);
      expect(res, closeTo(1.0, 1e-9));
      expect(ScientificParser.formatResult(res), '1');
    });

    test('sin(pi/6) in RAD mode = 0.5', () {
      final res = ScientificParser.evaluate('sin(pi / 6)', angleMode: AngleMode.rad);
      expect(res, closeTo(0.5, 1e-9));
      expect(ScientificParser.formatResult(res), '0.5');
    });

    test('asin(0.5) in DEG mode = 30 and in RAD mode = pi/6', () {
      final degRes = ScientificParser.evaluate('asin(0.5)', angleMode: AngleMode.deg);
      expect(degRes, closeTo(30.0, 1e-9));

      final radRes = ScientificParser.evaluate('asin(0.5)', angleMode: AngleMode.rad);
      expect(radRes, closeTo(math.pi / 6, 1e-9));
    });

    test('5² = 25', () {
      final res = ScientificParser.evaluate('5²', angleMode: AngleMode.deg);
      expect(res, 25.0);
      expect(ScientificParser.formatResult(res), '25');

      final resPow = ScientificParser.evaluate('5^2');
      expect(resPow, 25.0);
    });

    test('2³ = 8 and 2^4 = 16', () {
      final res3 = ScientificParser.evaluate('2³');
      expect(res3, 8.0);

      final res4 = ScientificParser.evaluate('2^4');
      expect(res4, 16.0);
    });

    test('√144 = 12', () {
      final res = ScientificParser.evaluate('√144');
      expect(res, 12.0);
      expect(ScientificParser.formatResult(res), '12');

      final resFunc = ScientificParser.evaluate('sqrt(144)');
      expect(resFunc, 12.0);
    });

    test('∛27 = 3', () {
      final res = ScientificParser.evaluate('∛27');
      expect(res, closeTo(3.0, 1e-9));
      expect(ScientificParser.formatResult(res), '3');
    });

    test('nth root: root(4, 16) = 2', () {
      final res = ScientificParser.evaluate('root(4, 16)');
      expect(res, closeTo(2.0, 1e-9));
      expect(ScientificParser.formatResult(res), '2');
    });

    test('5! = 120 and 0! = 1', () {
      final res = ScientificParser.evaluate('5!');
      expect(res, 120.0);
      expect(ScientificParser.formatResult(res), '120');

      final res0 = ScientificParser.evaluate('0!');
      expect(res0, 1.0);
    });

    test('Reciprocal 1/x', () {
      final res = ScientificParser.evaluate('recip(4)');
      expect(res, 0.25);
      expect(ScientificParser.formatResult(res), '0.25');
    });

    test('Absolute value |x|: abs(-9.25) = 9.25', () {
      final res = ScientificParser.evaluate('abs(-9.25)');
      expect(res, 9.25);
    });

    test('Logarithms: log(100) = 2 and ln(e) = 1', () {
      final resLog = ScientificParser.evaluate('log(100)');
      expect(resLog, closeTo(2.0, 1e-9));

      final resLn = ScientificParser.evaluate('ln(e)');
      expect(resLn, closeTo(1.0, 1e-9));
    });

    test('Nested parentheses: ((2 + 3) * (4 - 1)) = 15', () {
      final res = ScientificParser.evaluate('((2 + 3) * (4 - 1))');
      expect(res, 15.0);
      expect(ScientificParser.formatResult(res), '15');
    });

    test('Operator Precedence: 2 + 3 * 4^2 = 2 + 3 * 16 = 50', () {
      final res = ScientificParser.evaluate('2 + 3 * 4^2');
      expect(res, 50.0);
    });

    test('Mathematical error: division by zero throws DivisionByZeroException', () {
      expect(() => ScientificParser.evaluate('10 / 0'), throwsA(isA<DivisionByZeroException>()));
    });

    test('Mathematical error: sqrt(-4) throws DomainException', () {
      expect(() => ScientificParser.evaluate('sqrt(-4)'), throwsA(isA<DomainException>()));
    });

    test('Mathematical error: log(-5) throws DomainException', () {
      expect(() => ScientificParser.evaluate('log(-5)'), throwsA(isA<DomainException>()));
    });

    test('Mathematical error: asin(2) throws DomainException', () {
      expect(() => ScientificParser.evaluate('asin(2)'), throwsA(isA<DomainException>()));
    });
  });
}
