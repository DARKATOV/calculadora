import 'number_format.dart';
import 'tokens.dart';

/// An immutable calculator expression built key by key.
///
/// Every edit returns a new [Expression]; invalid edits (two operators in a
/// row, a second decimal separator…) are corrected or ignored, so the
/// expression is always well formed or at most missing its last operand.
final class Expression {
  const Expression(this.tokens);

  static const Expression empty = Expression([]);

  /// Maximum number of digits a typed number can have.
  static const int maxDigits = 15;

  final List<Token> tokens;

  bool get isEmpty => tokens.isEmpty;

  Token? get last => tokens.isEmpty ? null : tokens.last;

  /// Whether the expression ends in an operand and can be evaluated as is.
  bool get isComplete => last is NumberToken || last is PercentToken;

  /// Whether there is at least one operator or percent to compute.
  bool get hasOperation =>
      tokens.any((t) => t is OperatorToken || t is PercentToken);

  /// The expression without a trailing operator, ready to evaluate.
  Expression get evaluable {
    var result = this;
    while (result.last is OperatorToken) {
      result = result._dropLast();
    }
    return result;
  }

  Expression appendDigit(String digit) {
    assert(RegExp(r'^[0-9]$').hasMatch(digit));
    final current = last;
    switch (current) {
      case NumberToken(fromResult: true):
        return Expression([NumberToken(digit)]);
      case NumberToken(:final digits) when digits == '0':
        return _replaceLast(current.copyWith(digits: digit));
      case NumberToken():
        if (current.digitCount >= maxDigits) return this;
        return _replaceLast(current.copyWith(digits: current.digits + digit));
      case PercentToken():
        return this;
      case OperatorToken() || null:
        return _append(NumberToken(digit));
    }
  }

  Expression appendDecimal() {
    final current = last;
    switch (current) {
      case NumberToken(fromResult: true):
        return const Expression([NumberToken('0.')]);
      case NumberToken():
        if (current.hasDecimal || current.digitCount >= maxDigits) return this;
        return _replaceLast(current.copyWith(digits: '${current.digits}.'));
      case PercentToken():
        return this;
      case OperatorToken() || null:
        return _append(const NumberToken('0.'));
    }
  }

  Expression appendOperator(Operator operator) {
    final current = last;
    switch (current) {
      case null:
        return this;
      case OperatorToken():
        return _replaceLast(OperatorToken(operator));
      case NumberToken():
        return _replaceLast(current.normalized())
            ._append(OperatorToken(operator));
      case PercentToken():
        return _append(OperatorToken(operator));
    }
  }

  Expression appendPercent() {
    final current = last;
    if (current is! NumberToken) return this;
    return _replaceLast(current.normalized())._append(const PercentToken());
  }

  /// Flips the sign of the number being typed, or starts a negative one.
  Expression toggleSign() {
    final current = last;
    switch (current) {
      case NumberToken():
        return _replaceLast(
          NumberToken(
            current.digits,
            negative: !current.negative,
            fromResult: current.fromResult,
          ),
        );
      case PercentToken():
        final number = tokens[tokens.length - 2] as NumberToken;
        return _dropLast()
            ._dropLast()
            ._append(number.copyWith(negative: !number.negative))
            ._append(const PercentToken());
      case OperatorToken() || null:
        return _append(const NumberToken('0', negative: true));
    }
  }

  /// Removes the last typed character.
  Expression backspace() {
    final current = last;
    if (current is NumberToken &&
        !current.fromResult &&
        current.digits.length > 1) {
      return _replaceLast(
        current.copyWith(
          digits: current.digits.substring(0, current.digits.length - 1),
        ),
      );
    }
    return isEmpty ? this : _dropLast();
  }

  /// Human readable expression, e.g. `1.250 + 3 × −2`.
  String format() {
    final buffer = StringBuffer();
    for (final token in tokens) {
      switch (token) {
        case NumberToken():
          buffer.write(NumberFormatter.formatToken(token));
        case OperatorToken(:final operator):
          buffer.write(' ${operator.symbol} ');
        case PercentToken():
          buffer.write('%');
      }
    }
    return buffer.toString().trimRight();
  }

  Expression _append(Token token) => Expression([...tokens, token]);

  Expression _dropLast() => Expression(tokens.sublist(0, tokens.length - 1));

  Expression _replaceLast(Token token) => _dropLast()._append(token);

  @override
  bool operator ==(Object other) =>
      other is Expression &&
      other.tokens.length == tokens.length &&
      Iterable<int>.generate(tokens.length)
          .every((i) => other.tokens[i] == tokens[i]);

  @override
  int get hashCode => Object.hashAll(tokens);

  @override
  String toString() => 'Expression(${format()})';
}
