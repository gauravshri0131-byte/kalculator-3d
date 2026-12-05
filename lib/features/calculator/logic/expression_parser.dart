import 'package:decimal/decimal.dart';

class DivisionByZeroException implements Exception {
  final String message;
  DivisionByZeroException([this.message = 'Cannot divide by 0']);
  @override
  String toString() => message;
}

class ExpressionParserException implements Exception {
  final String message;
  ExpressionParserException(this.message);
  @override
  String toString() => message;
}

/// Arbitrary-precision mathematical tokenizer and parser implementing the
/// Shunting-yard algorithm with operator precedence, parentheses, and percentage semantics.
class ExpressionParser {
  static const int scaleOnInfinitePrecision = 16;

  /// Evaluate a mathematical expression string and return the Decimal result.
  /// Throws [DivisionByZeroException] or [ExpressionParserException] on error.
  static Decimal evaluate(String rawExpression) {
    if (rawExpression.trim().isEmpty) {
      return Decimal.zero;
    }

    final tokens = _tokenize(rawExpression);
    if (tokens.isEmpty) {
      return Decimal.zero;
    }

    return _evaluateTokens(tokens);
  }

  /// Tokenize an expression string into numbers, operators, and parentheses.
  static List<String> _tokenize(String input) {
    final tokens = <String>[];
    final clean = input
        .replaceAll(' ', '')
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-');

    int i = 0;
    while (i < clean.length) {
      final ch = clean[i];

      // Parentheses
      if (ch == '(' || ch == ')') {
        tokens.add(ch);
        i++;
        continue;
      }

      // Operators
      if (ch == '+' || ch == '*' || ch == '/' || ch == '%') {
        tokens.add(ch);
        i++;
        continue;
      }

      // Minus could be unary (negative number) or binary subtraction
      if (ch == '-') {
        final isUnary = tokens.isEmpty ||
            tokens.last == '(' ||
            tokens.last == '+' ||
            tokens.last == '-' ||
            tokens.last == '*' ||
            tokens.last == '/';

        if (isUnary) {
          // Read number following unary minus
          i++;
          final numBuffer = StringBuffer('-');
          while (i < clean.length &&
              (clean[i].contains(RegExp(r'[0-9]')) || clean[i] == '.')) {
            numBuffer.write(clean[i]);
            i++;
          }
          final numStr = numBuffer.toString();
          if (numStr == '-') {
            // Standalone minus before parenthesis or expression
            tokens.add('-1');
            tokens.add('*');
          } else {
            tokens.add(numStr);
          }
          continue;
        } else {
          tokens.add('-');
          i++;
          continue;
        }
      }

      // Numbers (digits and decimal point)
      if (ch.contains(RegExp(r'[0-9]')) || ch == '.') {
        final numBuffer = StringBuffer();
        while (i < clean.length &&
            (clean[i].contains(RegExp(r'[0-9]')) || clean[i] == '.')) {
          numBuffer.write(clean[i]);
          i++;
        }
        tokens.add(numBuffer.toString());
        continue;
      }

      // Unknown character, skip
      i++;
    }

    return tokens;
  }

  static int _precedence(String op) {
    switch (op) {
      case '+':
      case '-':
        return 1;
      case '*':
      case '/':
        return 2;
      default:
        return 0;
    }
  }

  /// Evaluate a token list using Shunting-yard with two stacks
  static Decimal _evaluateTokens(List<String> tokens) {
    final values = <Decimal>[];
    final ops = <String>[];

    void applyTopOp() {
      if (ops.isEmpty || values.length < 2) return;
      final op = ops.removeLast();
      final b = values.removeLast();
      final a = values.removeLast();

      Decimal res;
      switch (op) {
        case '+':
          res = a + b;
          break;
        case '-':
          res = a - b;
          break;
        case '*':
          res = a * b;
          break;
        case '/':
          if (b == Decimal.zero) {
            throw DivisionByZeroException();
          }
          res = (a / b).toDecimal(scaleOnInfinitePrecision: scaleOnInfinitePrecision);
          break;
        default:
          throw ExpressionParserException('Unknown operator: $op');
      }
      values.add(res);
    }

    for (int i = 0; i < tokens.length; i++) {
      final token = tokens[i];

      // Percentage postfix operator
      if (token == '%') {
        if (values.isEmpty) continue;
        final currentVal = values.removeLast();

        // Check if percentage is in context of A + B% or A - B%
        if (ops.isNotEmpty && (ops.last == '+' || ops.last == '-') && values.isNotEmpty) {
          final baseVal = values.last;
          // B% of baseVal = baseVal * (B / 100)
          final hundred = Decimal.fromInt(100);
          final pctPortion = baseVal * ((currentVal / hundred).toDecimal(scaleOnInfinitePrecision: scaleOnInfinitePrecision));
          values.add(pctPortion);
        } else {
          // Standard standalone percentage: X / 100
          final hundred = Decimal.fromInt(100);
          final pct = (currentVal / hundred).toDecimal(scaleOnInfinitePrecision: scaleOnInfinitePrecision);
          values.add(pct);
        }
        continue;
      }

      // Number
      final maybeNum = Decimal.tryParse(token);
      if (maybeNum != null) {
        values.add(maybeNum);
        continue;
      }

      // Open parenthesis
      if (token == '(') {
        ops.add(token);
        continue;
      }

      // Close parenthesis
      if (token == ')') {
        while (ops.isNotEmpty && ops.last != '(') {
          applyTopOp();
        }
        if (ops.isNotEmpty && ops.last == '(') {
          ops.removeLast(); // Pop '('
        }
        continue;
      }

      // Operators (+, -, *, /)
      if (token == '+' || token == '-' || token == '*' || token == '/') {
        while (ops.isNotEmpty &&
            ops.last != '(' &&
            _precedence(ops.last) >= _precedence(token)) {
          applyTopOp();
        }
        ops.add(token);
        continue;
      }
    }

    while (ops.isNotEmpty) {
      if (ops.last == '(' || ops.last == ')') {
        ops.removeLast(); // Unmatched parenthesis cleanup
        continue;
      }
      applyTopOp();
    }

    if (values.isEmpty) {
      return Decimal.zero;
    }

    return values.last;
  }

  /// Clean formatting for Decimal values (e.g. 0.3000 -> 0.3, 20.0 -> 20)
  static String formatDecimal(Decimal dec) {
    String str = dec.toString();
    if (str.contains('.')) {
      // Remove trailing zeros
      str = str.replaceFirst(RegExp(r'0+$'), '');
      if (str.endsWith('.')) {
        str = str.substring(0, str.length - 1);
      }
    }
    return str;
  }
}
