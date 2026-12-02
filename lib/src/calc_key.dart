import 'engine/tokens.dart';

/// Kind of key, used to style the keypad.
enum KeyKind { digit, operator, function, equals, clear }

/// Every key on the calculator keypad.
enum CalcKey {
  clear('AC', 'Borrar todo', KeyKind.clear),
  backspace('⌫', 'Borrar último', KeyKind.function),
  percent('%', 'Porcentaje', KeyKind.function),
  divide('÷', 'Dividir', KeyKind.operator, Operator.divide),
  seven('7', '7', KeyKind.digit),
  eight('8', '8', KeyKind.digit),
  nine('9', '9', KeyKind.digit),
  multiply('×', 'Multiplicar', KeyKind.operator, Operator.multiply),
  four('4', '4', KeyKind.digit),
  five('5', '5', KeyKind.digit),
  six('6', '6', KeyKind.digit),
  subtract('−', 'Restar', KeyKind.operator, Operator.subtract),
  one('1', '1', KeyKind.digit),
  two('2', '2', KeyKind.digit),
  three('3', '3', KeyKind.digit),
  add('+', 'Sumar', KeyKind.operator, Operator.add),
  toggleSign('±', 'Cambiar signo', KeyKind.function),
  zero('0', '0', KeyKind.digit),
  decimal(',', 'Coma decimal', KeyKind.function),
  equals('=', 'Igual', KeyKind.equals);

  const CalcKey(this.label, this.semanticLabel, this.kind, [this.operator]);

  /// Text printed on the key.
  final String label;

  /// Label announced by screen readers.
  final String semanticLabel;

  final KeyKind kind;

  /// Operator applied by this key, if any.
  final Operator? operator;

  /// Keys in keypad order, four per row.
  static const List<CalcKey> layout = values;

  /// Key for a typed character (`'7'`, `'*'`, `'x'`, `','`…), if any.
  static CalcKey? fromCharacter(String character) => switch (character) {
    '0' => zero,
    '1' => one,
    '2' => two,
    '3' => three,
    '4' => four,
    '5' => five,
    '6' => six,
    '7' => seven,
    '8' => eight,
    '9' => nine,
    '+' => add,
    '-' || '−' => subtract,
    '*' || 'x' || 'X' || '×' => multiply,
    '/' || '÷' || ':' => divide,
    '%' => percent,
    '.' || ',' => decimal,
    '=' => equals,
    _ => null,
  };
}
