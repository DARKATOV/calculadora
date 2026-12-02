import 'tokens.dart';

/// Why an expression could not be computed.
enum EvaluationError {
  divisionByZero('No se puede dividir entre 0'),
  overflow('Resultado demasiado grande'),
  malformed('Expresión incompleta');

  const EvaluationError(this.message);

  /// Message shown to the user.
  final String message;
}

/// Thrown when an expression cannot be computed.
final class EvaluationException implements Exception {
  const EvaluationException(this.error);

  final EvaluationError error;

  @override
  String toString() => 'EvaluationException(${error.name})';
}

/// Evaluates a token list with the usual precedence rules.
///
/// Grammar:
/// ```text
/// expression := term (('+' | '−') term)*
/// term       := factor (('×' | '÷') factor)*
/// factor     := number '%'?
/// ```
///
/// Percent follows the convention of handheld calculators: after `+` or `−`
/// it is relative to the value on its left (`200 + 10%` = 220); anywhere
/// else it divides by 100 (`50 × 10%` = 5).
double evaluate(List<Token> tokens) {
  if (tokens.isEmpty) return 0;
  final parser = _Parser(tokens);
  final result = parser.expression();
  if (!parser.isDone) {
    throw const EvaluationException(EvaluationError.malformed);
  }
  if (!result.isFinite) {
    throw const EvaluationException(EvaluationError.overflow);
  }
  return result == 0 ? 0 : result; // avoid −0
}

final class _Parser {
  _Parser(this.tokens);

  final List<Token> tokens;
  int _index = 0;

  bool get isDone => _index >= tokens.length;

  Token? _peek([int offset = 0]) {
    final i = _index + offset;
    return i < tokens.length ? tokens[i] : null;
  }

  Operator? _peekOperator(int precedence) {
    final token = _peek();
    return token is OperatorToken && token.operator.precedence == precedence
        ? token.operator
        : null;
  }

  double expression() {
    var left = term();
    while (true) {
      final operator = _peekOperator(1);
      if (operator == null) return left;
      _index++;
      final right = _isRelativePercent()
          ? left * _percentOperand() / 100
          : term();
      left = operator == Operator.add ? left + right : left - right;
    }
  }

  double term() {
    var left = factor();
    while (true) {
      final operator = _peekOperator(2);
      if (operator == null) return left;
      _index++;
      final right = factor();
      if (operator == Operator.divide) {
        if (right == 0) {
          throw const EvaluationException(EvaluationError.divisionByZero);
        }
        left /= right;
      } else {
        left *= right;
      }
    }
  }

  double factor() {
    final token = _peek();
    if (token is! NumberToken) {
      throw const EvaluationException(EvaluationError.malformed);
    }
    _index++;
    var value = token.value;
    if (_peek() is PercentToken) {
      _index++;
      value /= 100;
    }
    return value;
  }

  /// `a + b%`: the percent term stands alone before the next `+`, `−` or end.
  bool _isRelativePercent() {
    if (_peek() is! NumberToken || _peek(1) is! PercentToken) return false;
    final next = _peek(2);
    return next == null ||
        (next is OperatorToken && next.operator.precedence == 1);
  }

  double _percentOperand() {
    final number = _peek()! as NumberToken;
    _index += 2;
    return number.value;
  }
}
