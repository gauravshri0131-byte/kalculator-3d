import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:decimal/decimal.dart';
import 'expression_parser.dart' hide DivisionByZeroException;
import 'scientific_parser.dart';
import 'number_formatter.dart';

enum CalculatorMode {
  basic,
  scientific,
  conversion,
}

class CalculatorEngine extends ChangeNotifier {
  CalculatorMode _mode = CalculatorMode.basic;
  AngleMode _angleMode = AngleMode.deg;
  bool _isInverse = false;
  double _memoryValue = 0.0;

  String _currentInput = '0';
  String _expression = '';
  String _resultText = '0';
  final List<String> _tokens = [];

  bool _waitingForOperand = false;
  bool _isIdleZeroState = true;
  bool _hasEvaluated = false;
  bool _hasError = false;

  // Callbacks for sound and visual effects
  VoidCallback? onStarburstTriggered;
  void Function(String type, [int digitVal])? onPlaySound;
  void Function(String expression, String result)? onCalculationCompleted;

  CalculatorMode get mode => _mode;
  AngleMode get angleMode => _angleMode;
  bool get isInverse => _isInverse;
  double get memoryValue => _memoryValue;
  bool get hasMemory => _memoryValue != 0.0;

  String get currentInput => _currentInput;
  String get expression => _expression;
  String get resultText => _resultText;
  bool get isIdleZeroState => _isIdleZeroState;
  bool get hasError => _hasError;
  bool get hasEvaluated => _hasEvaluated;

  void setMode(CalculatorMode m) {
    if (_mode != m) {
      _mode = m;
      notifyListeners();
    }
  }

  void toggleAngleMode() {
    _angleMode = _angleMode == AngleMode.deg ? AngleMode.rad : AngleMode.deg;
    notifyListeners();
  }

  void toggleInverse() {
    _isInverse = !_isInverse;
    notifyListeners();
  }

  void memoryClear() {
    _memoryValue = 0.0;
    notifyListeners();
  }

  void memoryRecall() {
    if (_hasEvaluated) {
      _tokens.clear();
      _hasEvaluated = false;
    }
    _currentInput = ScientificParser.formatResult(_memoryValue);
    _waitingForOperand = false;
    _isIdleZeroState = false;
    _updateDisplay();
  }

  void memoryAdd() {
    final val = double.tryParse(_currentInput.replaceAll(',', '')) ?? 0.0;
    _memoryValue += val;
    notifyListeners();
  }

  void memorySubtract() {
    final val = double.tryParse(_currentInput.replaceAll(',', '')) ?? 0.0;
    _memoryValue -= val;
    notifyListeners();
  }

  /// Input scientific prefix function: sin, cos, tan, asin, acos, atan, sqrt, cbrt, log, ln, abs, exp
  void inputScientificFunction(String func) {
    onPlaySound?.call('op');
    if (_hasError) clear();

    if (_hasEvaluated) {
      _tokens.clear();
      _hasEvaluated = false;
    }

    if (_tokens.isNotEmpty && !_waitingForOperand && _tokens.last != '(') {
      _tokens.add(_currentInput);
      _tokens.add('×');
    }

    _tokens.add('$func(');
    _expression = _tokens.join('');
    _waitingForOperand = true;
    _isIdleZeroState = false;
    _currentInput = '0';
    notifyListeners();
  }

  /// Input mathematical constant: π or e
  void inputConstant(String c) {
    onPlaySound?.call('digit', 5);
    if (_hasError) clear();

    if (_hasEvaluated) {
      _tokens.clear();
      _hasEvaluated = false;
    }

    if (_tokens.isNotEmpty && !_waitingForOperand && _tokens.last != '(') {
      _tokens.add(_currentInput);
      _tokens.add('×');
    }

    final val = c == 'π' ? math.pi.toString() : math.e.toString();
    _currentInput = val;
    _waitingForOperand = false;
    _isIdleZeroState = false;
    _resultText = c;
    notifyListeners();
  }

  static bool _isBinaryOperator(String t) =>
      t == '+' ||
      t == '−' ||
      t == '-' ||
      t == '×' ||
      t == '*' ||
      t == '÷' ||
      t == '/' ||
      t == '^';

  /// Input scientific postfix operator: ², ³, !, or power ^
  void inputPostfix(String op) {
    onPlaySound?.call('op');
    if (_hasError) return;

    if (_hasEvaluated) {
      _tokens.clear();
      _tokens.add(_currentInput);
      _hasEvaluated = false;
    } else if (_waitingForOperand) {
      if (_tokens.isNotEmpty && _isBinaryOperator(_tokens.last)) {
        if (op == '^') {
          _tokens[_tokens.length - 1] = op;
          _expression = _tokens.join('');
          notifyListeners();
          return;
        } else {
          _tokens.removeLast();
        }
      }
    } else {
      _tokens.add(_currentInput);
    }
    _tokens.add(op);
    _expression = _tokens.join('');
    _waitingForOperand = (op == '^');
    _isIdleZeroState = false;
    notifyListeners();
  }

  /// Input reciprocal 1/x
  void inputReciprocal() {
    onPlaySound?.call('op');
    if (_hasError) return;

    if (_hasEvaluated) {
      _tokens.clear();
      _tokens.add('1/(');
      _tokens.add(_currentInput);
      _tokens.add(')');
      _hasEvaluated = false;
    } else {
      _tokens.add('1/(');
      _tokens.add(_currentInput);
      _tokens.add(')');
    }
    _expression = _tokens.join('');
    _waitingForOperand = false;
    _isIdleZeroState = false;
    equals();
  }

  /// Input a digit '0' - '9'
  void inputDigit(String digit) {
    onPlaySound?.call('digit', int.tryParse(digit) ?? 0);

    if (_hasError) {
      clear();
    }

    if (_hasEvaluated) {
      _tokens.clear();
      _currentInput = digit;
      _hasEvaluated = false;
      _isIdleZeroState = false;
    } else if (_waitingForOperand) {
      _currentInput = digit;
      _waitingForOperand = false;
      _isIdleZeroState = false;
    } else {
      final rawDigits = _currentInput.replaceAll('-', '').replaceAll('.', '');
      if (rawDigits.length >= 12) return; // Max 12 digits like 22,22,22,22,222

      if (_currentInput == '0' && digit == '0' && _isIdleZeroState) {
        _isIdleZeroState = true;
        _updateDisplay();
        return;
      }

      _currentInput = (_currentInput == '0' && _isIdleZeroState)
          ? digit
          : (_currentInput == '0' ? digit : _currentInput + digit);
      _isIdleZeroState = false;
    }

    _updateDisplay();
  }

  /// Input decimal point '.'
  void inputDecimal() {
    onPlaySound?.call('digit', 5);

    if (_hasError) {
      clear();
    }

    if (_hasEvaluated || _waitingForOperand) {
      if (_hasEvaluated) _tokens.clear();
      _currentInput = '0.';
      _waitingForOperand = false;
      _hasEvaluated = false;
      _isIdleZeroState = false;
      _updateDisplay();
      return;
    }

    if (!_currentInput.contains('.')) {
      _currentInput += '.';
      _isIdleZeroState = false;
      _updateDisplay();
    }
  }

  /// Set operator: '+', '−', '×', '÷'
  void setOperator(String op) {
    onPlaySound?.call('op');

    if (_hasError) return;

    final normalizedOp = op == '-' ? '−' : (op == '*' ? '×' : (op == '/' ? '÷' : op));

    if (_hasEvaluated) {
      _tokens.clear();
      _tokens.add(_currentInput);
      _tokens.add(normalizedOp);
      _expression = _tokens.join('');
      _waitingForOperand = true;
      _hasEvaluated = false;
      notifyListeners();
      return;
    }

    if (_waitingForOperand) {
      if (_tokens.isNotEmpty) {
        final last = _tokens.last;
        if (last == '+' || last == '−' || last == '×' || last == '÷') {
          _tokens[_tokens.length - 1] = normalizedOp;
          _expression = _tokens.join('');
          notifyListeners();
          return;
        }
      }
    }

    if (_tokens.isEmpty || _tokens.last != ')') {
      _tokens.add(_currentInput);
    }
    _tokens.add(normalizedOp);
    _expression = _tokens.join('');
    _waitingForOperand = true;
    _isIdleZeroState = false;
    notifyListeners();
  }

  /// Input open parenthesis '('
  void inputLeftParen() {
    onPlaySound?.call('op');

    if (_hasError) clear();

    if (_hasEvaluated) {
      _tokens.clear();
      _hasEvaluated = false;
    }

    if (_tokens.isNotEmpty && !_waitingForOperand && _tokens.last != '(') {
      _tokens.add(_currentInput);
      _tokens.add('×');
    }

    _tokens.add('(');
    _expression = _tokens.join('');
    _waitingForOperand = true;
    _isIdleZeroState = false;
    _currentInput = '0';
    notifyListeners();
  }

  /// Input close parenthesis ')'
  void inputRightParen() {
    onPlaySound?.call('op');

    if (_hasError) return;

    int openCount = 0;
    int closeCount = 0;
    for (final t in _tokens) {
      if (t == '(') openCount++;
      if (t == ')') closeCount++;
    }
    if (openCount <= closeCount) return;

    if (!_waitingForOperand && (_tokens.isEmpty || _tokens.last != ')')) {
      _tokens.add(_currentInput);
    }

    _tokens.add(')');
    _expression = _tokens.join('');
    _waitingForOperand = false;
    notifyListeners();
  }

  /// Single smart parenthesis toggle
  void inputParenthesis() {
    int openCount = 0;
    int closeCount = 0;
    for (final t in _tokens) {
      if (t == '(') openCount++;
      if (t == ')') closeCount++;
    }

    if (openCount > closeCount && !_waitingForOperand) {
      inputRightParen();
    } else {
      inputLeftParen();
    }
  }

  /// Percentage '%'
  void percentage() {
    onPlaySound?.call('op');

    if (_hasError) return;

    try {
      final currentDec = Decimal.tryParse(_currentInput) ?? Decimal.zero;
      final hundred = Decimal.fromInt(100);

      if (_tokens.isNotEmpty && (_tokens.last == '+' || _tokens.last == '−' || _tokens.last == '-')) {
        Decimal baseDec = Decimal.zero;
        for (int i = _tokens.length - 2; i >= 0; i--) {
          final t = _tokens[i];
          final maybe = Decimal.tryParse(t);
          if (maybe != null) {
            baseDec = maybe;
            break;
          }
        }
        final pctPortion = baseDec * ((currentDec / hundred).toDecimal(scaleOnInfinitePrecision: 16));
        _currentInput = ExpressionParser.formatDecimal(pctPortion);
      } else {
        // Standalone percentage: 25% -> 0.25
        final pct = (currentDec / hundred).toDecimal(scaleOnInfinitePrecision: 16);
        _currentInput = ExpressionParser.formatDecimal(pct);
      }

      _resultText = NumberFormatter.format(_currentInput);
      _isIdleZeroState = false;
      notifyListeners();
    } catch (_) {
      _showError();
    }
  }

  /// Equals '='
  void equals() {
    onPlaySound?.call('equals');
    onStarburstTriggered?.call();

    if (_hasError) return;

    if (_hasEvaluated) {
      // Equation is already evaluated. Keep result stable (do not re-apply or mutate)
      notifyListeners();
      return;
    }

    if (_tokens.isEmpty && !_isIdleZeroState) {
      final fmt = NumberFormatter.format(_currentInput);
      _expression = '$fmt=';
      _hasEvaluated = true;
      notifyListeners();
      return;
    }

    if (_tokens.isNotEmpty) {
      // If user pressed a trailing binary operator (e.g. 2+2+= or 8+2+=)
      // without entering another operand, ignore/drop the trailing binary operator(s).
      while (_tokens.isNotEmpty && _waitingForOperand && _isBinaryOperator(_tokens.last)) {
        _tokens.removeLast();
      }

      if (_tokens.isNotEmpty) {
        final lastToken = _tokens.last;
        final isBinaryOp = _isBinaryOperator(lastToken);
        final isOpenParenOrFunc = lastToken == '(' || lastToken.endsWith('(');

        if (isBinaryOp || isOpenParenOrFunc) {
          _tokens.add(_currentInput);
        }
      }

      // Auto-close any unclosed parentheses
      int openCount = 0;
      int closeCount = 0;
      for (final t in _tokens) {
        if (t == '(' || t.endsWith('(')) openCount++;
        if (t == ')') closeCount++;
      }
      while (openCount > closeCount) {
        _tokens.add(')');
        closeCount++;
      }

      final exprStr = _tokens.join('');
      _expression = '$exprStr=';

      try {
        final bool isScientific = _mode == CalculatorMode.scientific ||
            exprStr.contains(RegExp(r'[a-zA-Z√∛!^π]'));
        if (isScientific) {
          final val = ScientificParser.evaluate(exprStr, angleMode: _angleMode);
          final formatted = ScientificParser.formatResult(val);
          _currentInput = formatted;
          _resultText = formatted;
        } else {
          final dec = ExpressionParser.evaluate(exprStr);
          _currentInput = ExpressionParser.formatDecimal(dec);
          _resultText = NumberFormatter.format(_currentInput);
        }
        _hasEvaluated = true;
        _isIdleZeroState = false;
        _tokens.clear();
        onCalculationCompleted?.call(exprStr, _resultText);
        notifyListeners();
      } on DivisionByZeroException {
        _showError(message: 'Cannot divide by 0');
      } on DomainException {
        _showError(message: 'Domain Error');
      } catch (_) {
        _showError();
      }
    }
  }

  /// Clear 'C'
  void clear() {
    onPlaySound?.call('clear');

    _currentInput = '0';
    _resultText = '0';
    _expression = '';
    _tokens.clear();
    _waitingForOperand = false;
    _hasEvaluated = false;
    _isIdleZeroState = true;
    _hasError = false;
    notifyListeners();
  }

  /// Backspace '⌫'
  void backspace() {
    onPlaySound?.call('clear');

    if (_hasError || _hasEvaluated) {
      clear();
      return;
    }
    if (_waitingForOperand) return;

    if (_currentInput.length > 1) {
      _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      if (_currentInput == '-' || _currentInput == '') {
        _currentInput = '0';
        _isIdleZeroState = true;
      }
    } else {
      _currentInput = '0';
      _isIdleZeroState = true;
    }

    _resultText = NumberFormatter.format(_currentInput);
    notifyListeners();
  }

  /// Sign toggle '+/-'
  void toggleSign() {
    onPlaySound?.call('op');

    if (_hasError || _currentInput == '0') return;

    if (_currentInput.startsWith('-')) {
      _currentInput = _currentInput.substring(1);
    } else {
      _currentInput = '-$_currentInput';
    }

    _resultText = NumberFormatter.format(_currentInput);
    notifyListeners();
  }

  /// Evaluate math expression directly (used by parser / verification tests)
  String evaluateExpression(String expr) {
    try {
      final bool isScientific = _mode == CalculatorMode.scientific ||
          expr.contains(RegExp(r'[a-zA-Z√∛!^π]'));
      if (isScientific) {
        final val = ScientificParser.evaluate(expr, angleMode: _angleMode);
        final formatted = ScientificParser.formatResult(val);
        _currentInput = formatted;
        _resultText = formatted;
        _expression = '$expr=';
        _hasEvaluated = true;
        _isIdleZeroState = false;
        notifyListeners();
        return formatted;
      }
      final dec = ExpressionParser.evaluate(expr);
      final str = ExpressionParser.formatDecimal(dec);
      _currentInput = str;
      _resultText = NumberFormatter.format(str);
      _expression = '$expr=';
      _hasEvaluated = true;
      _isIdleZeroState = false;
      notifyListeners();
      return str;
    } on DivisionByZeroException {
      _showError(message: 'Cannot divide by 0');
      return 'Cannot divide by 0';
    } on DomainException {
      _showError(message: 'Domain Error');
      return 'Domain Error';
    } catch (_) {
      _showError();
      return 'Error';
    }
  }

  /// Set custom display and expression state (for tests and visual verification)
  void setDisplayState({required String display, String expression = ''}) {
    _resultText = display;
    _currentInput = display;
    _expression = expression;
    _isIdleZeroState = (display == '0');
    notifyListeners();
  }

  void _updateDisplay() {
    _resultText = NumberFormatter.format(_currentInput);
    notifyListeners();
  }

  void _showError({String message = 'Error'}) {
    _resultText = message;
    _currentInput = '0';
    _expression = '';
    _tokens.clear();
    _hasError = true;
    _hasEvaluated = false;
    _isIdleZeroState = false;
    notifyListeners();
  }
}
