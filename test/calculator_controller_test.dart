import 'package:calculadora/src/calc_key.dart';
import 'package:calculadora/src/calculator_controller.dart';
import 'package:calculadora/src/engine/evaluator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CalculatorController calc;
  var notifications = 0;

  setUp(() {
    calc = CalculatorController()..addListener(() => notifications++);
    notifications = 0;
  });

  void type(String keys) {
    for (final char in keys.split('')) {
      calc.press(switch (char) {
        'C' => CalcKey.clear,
        '<' => CalcKey.backspace,
        'n' => CalcKey.toggleSign,
        _ => CalcKey.fromCharacter(char)!,
      });
    }
  }

  test('starts at zero with an empty history', () {
    expect(calc.primaryText, '0');
    expect(calc.secondaryText, '');
    expect(calc.history, isEmpty);
  });

  test('shows a live preview while typing', () {
    type('2+3*4');
    expect(calc.primaryText, '2 + 3 × 4');
    expect(calc.secondaryText, '= 14');
    expect(notifications, 5);
  });

  test('preview ignores a trailing operator', () {
    type('2+3*');
    expect(calc.secondaryText, '= 5');
  });

  test('= shows the result and records it in the history', () {
    type('12/4=');
    expect(calc.showsResult, isTrue);
    expect(calc.primaryText, '3');
    expect(calc.secondaryText, '12 ÷ 4 =');
    expect(calc.history.single.expression, '12 ÷ 4');
    expect(calc.history.single.value, 3);
  });

  test('an operator after = continues from the result', () {
    type('2+3=*10=');
    expect(calc.primaryText, '50');
    expect(calc.history.map((e) => e.expression), ['5 × 10', '2 + 3']);
  });

  test('a digit after = starts a new calculation', () {
    type('2+3=7');
    expect(calc.primaryText, '7');
    expect(calc.secondaryText, '');
  });

  test('= without an operation does nothing', () {
    type('42=');
    expect(calc.history, isEmpty);
    expect(calc.showsResult, isFalse);
  });

  test('division by zero shows an error that the next key clears', () {
    type('8/0=');
    expect(calc.error, EvaluationError.divisionByZero);
    expect(calc.primaryText, 'Error');
    expect(calc.secondaryText, 'No se puede dividir entre 0');
    type('5');
    expect(calc.error, isNull);
    expect(calc.primaryText, '5');
  });

  test('an operator on an empty screen reuses the last result', () {
    type('6*7=C+1');
    expect(calc.primaryText, '42 + 1');
  });

  test('AC clears the expression but keeps the history', () {
    type('1+1=C');
    expect(calc.primaryText, '0');
    expect(calc.history, hasLength(1));
  });

  test('backspace after a result clears the screen', () {
    type('1+1=<');
    expect(calc.primaryText, '0');
  });

  test('recall loads a previous result', () {
    type('9*9=C');
    calc.recall(calc.history.first);
    type('+1=');
    expect(calc.primaryText, '82');
  });

  test('history keeps only the most recent entries', () {
    calc = CalculatorController(historyLimit: 2);
    type('1+1=2+2=3+3=');
    expect(calc.history.map((e) => e.formattedValue), ['6', '4']);
    calc.clearHistory();
    expect(calc.history, isEmpty);
  });

  test('fromCharacter maps keyboard characters', () {
    expect(CalcKey.fromCharacter('x'), CalcKey.multiply);
    expect(CalcKey.fromCharacter('-'), CalcKey.subtract);
    expect(CalcKey.fromCharacter(','), CalcKey.decimal);
    expect(CalcKey.fromCharacter('a'), isNull);
  });

  test('keypad has four keys per row', () {
    expect(CalcKey.layout.length % 4, 0);
  });
}
