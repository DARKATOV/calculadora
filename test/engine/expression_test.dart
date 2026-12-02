import 'package:calculadora/src/engine/expression.dart';
import 'package:calculadora/src/engine/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

import 'evaluator_test.dart' show parse;

void main() {
  group('Expression', () {
    test('formats with Spanish separators and operator symbols', () {
      expect(parse('1234.5+3*2').format(), '1.234,5 + 3 × 2');
      expect(parse('8/2-1').format(), '8 ÷ 2 − 1');
    });

    test('ignores leading zeros', () {
      expect(parse('007').format(), '7');
    });

    test('allows a single decimal separator per number', () {
      expect(parse('1.2.3').format(), '1,23');
      expect(parse('.5').format(), '0,5');
      expect(parse('2+.').format(), '2 + 0,');
    });

    test('replaces consecutive operators', () {
      expect(parse('5+*-2').format(), '5 − 2');
    });

    test('ignores an operator at the start', () {
      expect(parse('+3').format(), '3');
    });

    test('drops a dangling decimal separator before an operator', () {
      expect(parse('5.+1').format(), '5 + 1');
    });

    test('limits typed numbers to 15 digits', () {
      expect(
        parse('1' * 20).tokens.single,
        const NumberToken('111111111111111'),
      );
    });

    test('toggles the sign of the current number', () {
      expect(parse('5n').format(), '−5');
      expect(parse('5nn').format(), '5');
      expect(parse('3*n4').format(), '3 × −4');
      expect(parse('10%n').format(), '−10%');
    });

    test('backspace removes characters, then tokens', () {
      var e = parse('12+34');
      e = e.backspace();
      expect(e.format(), '12 + 3');
      e = e.backspace().backspace();
      expect(e.format(), '12');
      expect(Expression.empty.backspace(), Expression.empty);
    });

    test('percent only follows a number', () {
      expect(parse('%').isEmpty, isTrue);
      expect(parse('5+%').format(), '5 +');
      expect(parse('5%%').format(), '5%');
    });

    test('evaluable drops a trailing operator', () {
      expect(parse('5+3*').evaluable.format(), '5 + 3');
      expect(parse('5+3*').isComplete, isFalse);
      expect(parse('5+3').isComplete, isTrue);
    });

    test('digits after a result start a new number', () {
      final fromResult = Expression([NumberToken.fromValue(42)]);
      expect(fromResult.appendDigit('7').format(), '7');
      expect(fromResult.appendOperator(Operator.add).format(), '42 +');
    });
  });

  group('toPlainDecimal', () {
    test('removes floating point noise', () {
      expect(toPlainDecimal(0.1 + 0.2), '0.3');
    });

    test('expands exponents', () {
      expect(toPlainDecimal(1e-7), '0.0000001');
      expect(toPlainDecimal(1.5e16), '15000000000000000');
      expect(toPlainDecimal(123.456), '123.456');
      expect(toPlainDecimal(0), '0');
    });
  });
}
