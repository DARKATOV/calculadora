import 'package:calculadora/src/engine/number_format.dart';
import 'package:calculadora/src/engine/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NumberFormatter.format', () {
    test('groups thousands with dots and uses a decimal comma', () {
      expect(NumberFormatter.format(1234567.891), '1.234.567,891');
      expect(NumberFormatter.format(999), '999');
      expect(NumberFormatter.format(1000), '1.000');
    });

    test('uses a typographic minus sign', () {
      expect(NumberFormatter.format(-1500), '−1.500');
    });

    test('rounds away floating point noise', () {
      expect(NumberFormatter.format(0.1 + 0.2), '0,3');
      expect(NumberFormatter.format(1 / 3), '0,333333333333');
    });

    test('switches to scientific notation for extreme values', () {
      expect(NumberFormatter.format(1.25e18), '1,25e18');
      expect(NumberFormatter.format(3e-12), '3e-12');
    });

    test('handles zero and non finite values', () {
      expect(NumberFormatter.format(0), '0');
      expect(NumberFormatter.format(double.nan), 'Error');
      expect(NumberFormatter.format(double.infinity), '∞');
    });
  });

  group('NumberFormatter.formatToken', () {
    test('keeps what the user typed', () {
      expect(
        NumberFormatter.formatToken(const NumberToken('1000.50')),
        '1.000,50',
      );
      expect(NumberFormatter.formatToken(const NumberToken('7.')), '7,');
      expect(
        NumberFormatter.formatToken(const NumberToken('0', negative: true)),
        '−0',
      );
    });

    test('formats results as computed values', () {
      expect(
        NumberFormatter.formatToken(NumberToken.fromValue(2.5e20)),
        '2,5e20',
      );
    });
  });
}
