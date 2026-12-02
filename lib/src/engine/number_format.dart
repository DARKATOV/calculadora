import 'tokens.dart';

/// Formats numbers the way they are written in Spain:
/// `.` groups thousands and `,` separates decimals (`1.234,5`).
abstract final class NumberFormatter {
  /// Values outside this range are shown in scientific notation.
  static const double maxPlain = 1e15;
  static const double minPlain = 1e-9;

  /// Formats a computed value, rounded to 12 significant digits.
  static String format(double value) {
    if (value.isNaN) return 'Error';
    if (value.isInfinite) return value.isNegative ? '−∞' : '∞';
    if (value == 0) return '0';
    final sign = value < 0 ? '−' : '';
    final abs = value.abs();
    if (abs >= maxPlain || abs < minPlain) {
      return '$sign${_scientific(abs)}';
    }
    return '$sign${_group(toPlainDecimal(abs))}';
  }

  /// Formats a number while it is being typed, keeping trailing `,`
  /// and zeros so the user sees exactly what they typed.
  static String formatToken(NumberToken token) {
    if (token.fromResult) return format(token.value);
    final sign = token.negative ? '−' : '';
    return '$sign${_group(token.digits)}';
  }

  static String _group(String plain) {
    final dot = plain.indexOf('.');
    final integer = dot == -1 ? plain : plain.substring(0, dot);
    final decimals = dot == -1 ? null : plain.substring(dot + 1);
    final buffer = StringBuffer();
    for (var i = 0; i < integer.length; i++) {
      if (i > 0 && (integer.length - i) % 3 == 0) buffer.write('.');
      buffer.write(integer[i]);
    }
    if (decimals != null) buffer.write(',$decimals');
    return buffer.toString();
  }

  static String _scientific(double abs) {
    final parts = abs.toStringAsExponential(9).split('e');
    var mantissa = parts[0].replaceFirst(RegExp(r'0+$'), '');
    if (mantissa.endsWith('.')) {
      mantissa = mantissa.substring(0, mantissa.length - 1);
    }
    final exponent = int.parse(parts[1]);
    return '${mantissa.replaceAll('.', ',')}e$exponent';
  }
}
