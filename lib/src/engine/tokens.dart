/// Arithmetic operators supported by the calculator.
enum Operator {
  add('+', 1),
  subtract('−', 1),
  multiply('×', 2),
  divide('÷', 2);

  const Operator(this.symbol, this.precedence);

  /// Symbol shown on screen.
  final String symbol;

  /// Binding strength: multiplication and division bind tighter.
  final int precedence;
}

/// A piece of a calculator expression.
sealed class Token {
  const Token();
}

/// A number, either typed by the user or carried over from a result.
final class NumberToken extends Token {
  const NumberToken(
    this.digits, {
    this.negative = false,
    this.fromResult = false,
  }) : assert(digits != '');

  /// Builds a token that carries a previous result.
  factory NumberToken.fromValue(double value) => NumberToken(
    toPlainDecimal(value.abs()),
    negative: value < 0,
    fromResult: true,
  );

  /// Digits as typed, with `.` as decimal separator (`"12.5"`, `"0."`).
  final String digits;

  /// Whether the number is negative.
  final bool negative;

  /// Whether the number comes from a previous result instead of typing.
  final bool fromResult;

  /// Whether a decimal separator has already been typed.
  bool get hasDecimal => digits.contains('.');

  /// Number of digits, ignoring the separator.
  int get digitCount => digits.replaceAll('.', '').length;

  /// Numeric value of the token.
  double get value {
    final text = digits.endsWith('.') ? '${digits}0' : digits;
    final parsed = double.parse(text);
    return negative ? -parsed : parsed;
  }

  NumberToken copyWith({String? digits, bool? negative}) =>
      NumberToken(digits ?? this.digits, negative: negative ?? this.negative);

  /// Same number without a dangling decimal separator (`"5."` → `"5"`).
  NumberToken normalized() => digits.endsWith('.')
      ? NumberToken(
          digits.substring(0, digits.length - 1),
          negative: negative,
          fromResult: fromResult,
        )
      : this;

  @override
  bool operator ==(Object other) =>
      other is NumberToken &&
      other.digits == digits &&
      other.negative == negative;

  @override
  int get hashCode => Object.hash(digits, negative);

  @override
  String toString() => 'Number(${negative ? '-' : ''}$digits)';
}

/// A binary operator between two numbers.
final class OperatorToken extends Token {
  const OperatorToken(this.operator);

  final Operator operator;

  @override
  bool operator ==(Object other) =>
      other is OperatorToken && other.operator == operator;

  @override
  int get hashCode => operator.hashCode;

  @override
  String toString() => 'Operator(${operator.symbol})';
}

/// A percent sign applied to the number before it.
final class PercentToken extends Token {
  const PercentToken();

  @override
  bool operator ==(Object other) => other is PercentToken;

  @override
  int get hashCode => 37;

  @override
  String toString() => 'Percent';
}

/// Converts a non-negative double into plain decimal digits, without
/// exponent and rounded to 12 significant digits (`1e-7` → `"0.0000001"`).
String toPlainDecimal(double value) {
  assert(value >= 0 && value.isFinite);
  if (value == 0) return '0';
  final scientific = value.toStringAsExponential(11);
  final parts = scientific.split('e');
  final mantissa = parts[0].replaceAll('.', '');
  final exponent = int.parse(parts[1]);
  String plain;
  if (exponent >= 0) {
    final intLength = exponent + 1;
    plain = intLength >= mantissa.length
        ? mantissa.padRight(intLength, '0')
        : '${mantissa.substring(0, intLength)}.${mantissa.substring(intLength)}';
  } else {
    plain = '0.${'0' * (-exponent - 1)}$mantissa';
  }
  if (plain.contains('.')) {
    plain = plain.replaceFirst(RegExp(r'0+$'), '');
    if (plain.endsWith('.')) plain = plain.substring(0, plain.length - 1);
  }
  return plain;
}
