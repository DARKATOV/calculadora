import 'package:calculadora/src/engine/evaluator.dart';
import 'package:calculadora/src/engine/expression.dart';
import 'package:calculadora/src/engine/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds an expression from a compact string such as `2+3*4` or `200+10%`.
Expression parse(String input) {
  var e = Expression.empty;
  for (final char in input.split('')) {
    e = switch (char) {
      '+' => e.appendOperator(Operator.add),
      '-' => e.appendOperator(Operator.subtract),
      '*' => e.appendOperator(Operator.multiply),
      '/' => e.appendOperator(Operator.divide),
      '%' => e.appendPercent(),
      '.' => e.appendDecimal(),
      'n' => e.toggleSign(),
      _ => e.appendDigit(char),
    };
  }
  return e;
}

double calc(String input) => evaluate(parse(input).evaluable.tokens);

void main() {
  group('evaluate', () {
    test('empty expression is zero', () => expect(evaluate(const []), 0));

    test('respects operator precedence', () {
      expect(calc('2+3*4'), 14);
      expect(calc('10-6/2'), 7);
      expect(calc('2*3+4*5'), 26);
    });

    test('evaluates left to right within the same precedence', () {
      expect(calc('10-3-2'), 5);
      expect(calc('100/10/5'), 2);
    });

    test('handles decimals', () {
      expect(calc('1.5*4'), 6);
      expect(calc('7/2'), 3.5);
    });

    test('handles negative numbers', () {
      expect(calc('5n*3'), -15);
      expect(calc('4-n2'), 6);
    });

    test('percent after + or − is relative to the left value', () {
      expect(calc('200+10%'), 220);
      expect(calc('80-25%'), 60);
      expect(calc('2*50+10%'), 110);
    });

    test('percent elsewhere divides by one hundred', () {
      expect(calc('50*10%'), 5);
      expect(calc('8%'), 0.08);
      expect(calc('200+10%*2'), closeTo(200.2, 1e-9));
    });

    test('division by zero is reported', () {
      expect(
        () => calc('5/0'),
        throwsA(
          isA<EvaluationException>().having(
            (e) => e.error,
            'error',
            EvaluationError.divisionByZero,
          ),
        ),
      );
    });

    test('overflow is reported', () {
      final huge = '9' * 15;
      expect(
        () => calc(
          '$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge*$huge',
        ),
        throwsA(
          isA<EvaluationException>().having(
            (e) => e.error,
            'error',
            EvaluationError.overflow,
          ),
        ),
      );
    });

    test('malformed input is reported', () {
      expect(
        () => evaluate(const [OperatorToken(Operator.add)]),
        throwsA(isA<EvaluationException>()),
      );
    });

    test('never returns negative zero', () {
      expect(calc('0*5n').isNegative, isFalse);
    });
  });
}
