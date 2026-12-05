import 'dart:math' as math;

enum AngleMode { deg, rad }

class MathException implements Exception {
  final String message;
  const MathException(this.message);
  @override
  String toString() => message;
}

class DivisionByZeroException extends MathException {
  const DivisionByZeroException([super.message = 'Cannot divide by 0']);
}

class DomainException extends MathException {
  const DomainException([super.message = 'Domain Error']);
}

/// Advanced mathematical tokenizer, Shunting-yard parser, and evaluator
/// supporting trigonometry (DEG/RAD), roots, powers, factorials, logarithms,
/// constants, BODMAS precedence, nested parentheses, and scientific formatting.
class ScientificParser {
  static const double epsilon = 1e-12;

  /// Evaluate expression string with given angle mode
  static double evaluate(String expression, {AngleMode angleMode = AngleMode.deg}) {
    final clean = expression.trim();
    if (clean.isEmpty) return 0.0;

    final tokens = tokenize(clean);
    if (tokens.isEmpty) return 0.0;

    return evaluateTokens(tokens, angleMode: angleMode);
  }

  /// Tokenize an expression into numbers, operators, functions, and parentheses
  static List<String> tokenize(String input) {
    final tokens = <String>[];
    final s = input
        .replaceAll(' ', '')
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('·', '*')
        .replaceAll('π', 'pi')
        .replaceAll('sin⁻¹', 'asin')
        .replaceAll('cos⁻¹', 'acos')
        .replaceAll('tan⁻¹', 'atan');

    int i = 0;
    while (i < s.length) {
      final ch = s[i];

      // Multi-character identifiers / functions / constants
      if (RegExp(r'[a-zA-Z]').hasMatch(ch)) {
        final buffer = StringBuffer();
        while (i < s.length && RegExp(r'[a-zA-Z0-9_]').hasMatch(s[i])) {
          buffer.write(s[i]);
          i++;
        }
        tokens.add(buffer.toString().toLowerCase());
        continue;
      }

      // Numbers (digits and decimal point)
      if (RegExp(r'[0-9]').hasMatch(ch) || (ch == '.' && i + 1 < s.length && RegExp(r'[0-9]').hasMatch(s[i + 1]))) {
        final buffer = StringBuffer();
        while (i < s.length && (RegExp(r'[0-9]').hasMatch(s[i]) || s[i] == '.')) {
          buffer.write(s[i]);
          i++;
        }
        // Handle scientific notation e.g. 1e5 or 2.5e-3
        if (i < s.length && (s[i] == 'e' || s[i] == 'E')) {
          if (i + 1 < s.length && (s[i + 1] == '+' || s[i + 1] == '-' || RegExp(r'[0-9]').hasMatch(s[i + 1]))) {
            buffer.write(s[i]);
            i++;
            if (i < s.length && (s[i] == '+' || s[i] == '-')) {
              buffer.write(s[i]);
              i++;
            }
            while (i < s.length && RegExp(r'[0-9]').hasMatch(s[i])) {
              buffer.write(s[i]);
              i++;
            }
          }
        }
        tokens.add(buffer.toString());
        continue;
      }

      // Special symbols
      if (ch == '√') {
        tokens.add('sqrt');
        i++;
        continue;
      }
      if (ch == '∛') {
        tokens.add('cbrt');
        i++;
        continue;
      }
      if (ch == '²') {
        tokens.add('^');
        tokens.add('2');
        i++;
        continue;
      }
      if (ch == '³') {
        tokens.add('^');
        tokens.add('3');
        i++;
        continue;
      }

      // Single-character operators & delimiters
      if (ch == '+' || ch == '*' || ch == '/' || ch == '^' || ch == '!' || ch == '%' || ch == '(' || ch == ')') {
        tokens.add(ch);
        i++;
        continue;
      }

      // Comma for multi-arg functions e.g. root(3, 8) or log(2, 8)
      if (ch == ',') {
        tokens.add(',');
        i++;
        continue;
      }

      // Minus could be unary (negative) or binary subtraction
      if (ch == '-') {
        final isUnary = tokens.isEmpty ||
            tokens.last == '(' ||
            tokens.last == ',' ||
            tokens.last == '+' ||
            tokens.last == '-' ||
            tokens.last == '*' ||
            tokens.last == '/' ||
            tokens.last == '^';

        if (isUnary) {
          tokens.add('neg'); // Unary minus operator
        } else {
          tokens.add('-');
        }
        i++;
        continue;
      }

      i++;
    }

    return tokens;
  }

  static bool _isFunction(String token) {
    const funcs = {
      'sin', 'cos', 'tan',
      'asin', 'acos', 'atan',
      'sinh', 'cosh', 'tanh',
      'sqrt', 'cbrt', 'root',
      'sqr', 'cube', 'recip',
      'abs', 'log', 'ln', 'exp',
      'fact'
    };
    return funcs.contains(token);
  }

  static int _precedence(String op) {
    switch (op) {
      case '!':
        return 6;
      case 'neg':
        return 5;
      case '^':
        return 4;
      case '*':
      case '/':
      case '%':
        return 3;
      case '+':
      case '-':
        return 2;
      default:
        return 0;
    }
  }

  static bool _isRightAssociative(String op) {
    return op == '^' || op == 'neg';
  }

  /// Evaluate tokenized expression
  static double evaluateTokens(List<String> tokens, {AngleMode angleMode = AngleMode.deg}) {
    final values = <double>[];
    final ops = <String>[];

    void applyOperator(String op) {
      if (op == '!') {
        if (values.isEmpty) throw const MathException('Missing argument for factorial');
        final val = values.removeLast();
        values.add(_factorial(val));
        return;
      }

      if (op == 'neg') {
        if (values.isEmpty) throw const MathException('Missing argument for negation');
        final val = values.removeLast();
        values.add(-val);
        return;
      }

      if (values.length < 2) {
        throw MathException('Missing operand for $op');
      }

      final b = values.removeLast();
      final a = values.removeLast();

      switch (op) {
        case '+':
          values.add(a + b);
          break;
        case '-':
          values.add(a - b);
          break;
        case '*':
          values.add(a * b);
          break;
        case '/':
          if (b == 0.0) throw const DivisionByZeroException();
          values.add(a / b);
          break;
        case '%':
          if (b == 0.0) throw const DivisionByZeroException();
          values.add(a % b);
          break;
        case '^':
          if (a == 0.0 && b < 0.0) throw const DivisionByZeroException();
          if (a < 0.0 && (b - b.roundToDouble()).abs() > epsilon) {
            throw const DomainException('Negative base with non-integer power');
          }
          values.add(math.pow(a, b).toDouble());
          break;
        default:
          throw MathException('Unknown operator: $op');
      }
    }

    void applyFunction(String func) {
      if (values.isEmpty) throw MathException('Missing argument for $func');
      final x = values.removeLast();

      switch (func) {
        case 'sin':
          final rad = angleMode == AngleMode.deg ? _degToRad(x) : x;
          values.add(_cleanTrigResult(math.sin(rad)));
          break;
        case 'cos':
          final rad = angleMode == AngleMode.deg ? _degToRad(x) : x;
          values.add(_cleanTrigResult(math.cos(rad)));
          break;
        case 'tan':
          final rad = angleMode == AngleMode.deg ? _degToRad(x) : x;
          final c = math.cos(rad);
          if (c.abs() < 1e-15) throw const DomainException('tan is undefined at 90° + k·180°');
          values.add(_cleanTrigResult(math.tan(rad)));
          break;
        case 'asin':
          if (x < -1.0 - epsilon || x > 1.0 + epsilon) throw const DomainException('asin domain is [-1, 1]');
          final resRad = math.asin(x.clamp(-1.0, 1.0));
          values.add(angleMode == AngleMode.deg ? _radToDeg(resRad) : resRad);
          break;
        case 'acos':
          if (x < -1.0 - epsilon || x > 1.0 + epsilon) throw const DomainException('acos domain is [-1, 1]');
          final resRad = math.acos(x.clamp(-1.0, 1.0));
          values.add(angleMode == AngleMode.deg ? _radToDeg(resRad) : resRad);
          break;
        case 'atan':
          final resRad = math.atan(x);
          values.add(angleMode == AngleMode.deg ? _radToDeg(resRad) : resRad);
          break;
        case 'sqrt':
          if (x < 0.0) throw const DomainException('Cannot compute square root of negative number');
          values.add(math.sqrt(x));
          break;
        case 'cbrt':
          values.add(x >= 0 ? math.pow(x, 1.0 / 3.0).toDouble() : -math.pow(-x, 1.0 / 3.0).toDouble());
          break;
        case 'sqr':
          values.add(x * x);
          break;
        case 'cube':
          values.add(x * x * x);
          break;
        case 'recip':
          if (x == 0.0) throw const DivisionByZeroException();
          values.add(1.0 / x);
          break;
        case 'abs':
          values.add(x.abs());
          break;
        case 'log':
          if (x <= 0.0) throw const DomainException('log domain is x > 0');
          values.add(math.log(x) / math.ln10);
          break;
        case 'ln':
          if (x <= 0.0) throw const DomainException('ln domain is x > 0');
          values.add(math.log(x));
          break;
        case 'exp':
          values.add(math.exp(x));
          break;
        case 'fact':
          values.add(_factorial(x));
          break;
        case 'root':
          // nth root: takes 2 arguments: root(n, val)
          if (values.isEmpty) throw const MathException('root requires 2 arguments');
          final n = values.removeLast();
          if (n == 0.0) throw const DivisionByZeroException();
          if (x < 0.0 && (n % 2 == 0)) throw const DomainException('Even root of negative number');
          final sign = x < 0 ? -1.0 : 1.0;
          values.add(sign * math.pow(x.abs(), 1.0 / n).toDouble());
          break;
        default:
          throw MathException('Unknown function: $func');
      }
    }

    for (int i = 0; i < tokens.length; i++) {
      final t = tokens[i];

      // Constant: pi
      if (t == 'pi') {
        values.add(math.pi);
        continue;
      }
      // Constant: e
      if (t == 'e') {
        values.add(math.e);
        continue;
      }

      // Numbers
      final numVal = double.tryParse(t);
      if (numVal != null) {
        values.add(numVal);
        continue;
      }

      // Functions
      if (_isFunction(t)) {
        ops.add(t);
        continue;
      }

      // Open parenthesis
      if (t == '(') {
        ops.add(t);
        continue;
      }

      // Close parenthesis
      if (t == ')') {
        while (ops.isNotEmpty && ops.last != '(') {
          final top = ops.removeLast();
          if (_isFunction(top)) {
            applyFunction(top);
          } else {
            applyOperator(top);
          }
        }
        if (ops.isNotEmpty && ops.last == '(') {
          ops.removeLast(); // Pop '('
        }
        // If function preceded '(', apply it now
        if (ops.isNotEmpty && _isFunction(ops.last)) {
          applyFunction(ops.removeLast());
        }
        continue;
      }

      // Comma delimiter
      if (t == ',') {
        while (ops.isNotEmpty && ops.last != '(') {
          final top = ops.removeLast();
          if (_isFunction(top)) {
            applyFunction(top);
          } else {
            applyOperator(top);
          }
        }
        continue;
      }

      // Factorial postfix operator
      if (t == '!') {
        applyOperator('!');
        continue;
      }

      // Standard operators (+, -, *, /, %, ^, neg)
      final prec = _precedence(t);
      if (prec > 0) {
        while (ops.isNotEmpty && ops.last != '(') {
          final top = ops.last;
          final topPrec = _precedence(top);
          if (_isFunction(top) ||
              topPrec > prec ||
              (topPrec == prec && !_isRightAssociative(t))) {
            ops.removeLast();
            if (_isFunction(top)) {
              applyFunction(top);
            } else {
              applyOperator(top);
            }
          } else {
            break;
          }
        }
        ops.add(t);
        continue;
      }
    }

    while (ops.isNotEmpty) {
      final top = ops.removeLast();
      if (top == '(' || top == ')') continue;
      if (_isFunction(top)) {
        applyFunction(top);
      } else {
        applyOperator(top);
      }
    }

    if (values.isEmpty) return 0.0;
    return values.last;
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
  static double _radToDeg(double rad) => rad * (180.0 / math.pi);

  static double _cleanTrigResult(double val) {
    if (val.abs() < epsilon) return 0.0;
    if ((val - 1.0).abs() < epsilon) return 1.0;
    if ((val + 1.0).abs() < epsilon) return -1.0;
    if ((val - 0.5).abs() < epsilon) return 0.5;
    if ((val + 0.5).abs() < epsilon) return -0.5;
    return val;
  }

  static double _factorial(double val) {
    if (val < 0.0 || (val - val.floorToDouble()).abs() > epsilon) {
      throw const DomainException('Factorial requires non-negative integer');
    }
    final n = val.toInt();
    if (n > 170) throw const MathException('Overflow (x! > 170)');
    double res = 1.0;
    for (int i = 2; i <= n; i++) {
      res *= i;
    }
    return res;
  }

  /// Clean, standard formatting for calculated mathematical results
  static String formatResult(double val) {
    if (val.isNaN) return 'Error';
    if (val.isInfinite) return val > 0 ? 'Infinity' : '-Infinity';

    // Check for exact integer
    if ((val - val.roundToDouble()).abs() < 1e-11 && val.abs() < 1e12) {
      return val.round().toString();
    }

    // Scientific notation for very large or very small numbers
    final abs = val.abs();
    if (abs >= 1e12 || (abs > 0 && abs < 1e-7)) {
      final s = val.toStringAsExponential(6);
      return s.replaceAll('+', '');
    }

    // Standard floating point: up to 10 significant digits, remove trailing zeros
    String str = val.toStringAsPrecision(10);
    if (str.contains('.')) {
      str = str.replaceAll(RegExp(r'0+$'), '');
      if (str.endsWith('.')) {
        str = str.substring(0, str.length - 1);
      }
    }
    return str;
  }
}
