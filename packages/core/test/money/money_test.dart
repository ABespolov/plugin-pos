import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatMoney', () {
    test('an empty total is zero, spelled out in full', () {
      expect(formatMoney(0), r'$0.00');
    });

    test('a sub-dollar amount keeps its leading zero', () {
      expect(formatMoney(75), r'$0.75');
    });

    test('a minor unit under ten is padded', () {
      expect(formatMoney(1205), r'$12.05');
    });

    test('a negative amount keeps its sign and its magnitude', () {
      // Dart's `%` is non-negative, so the naive version renders this $0.50.
      expect(formatMoney(-50), r'-$0.50');
    });
  });

  group('parseMoney', () {
    test('a price is read the way it is typed', () {
      expect(parseMoney('4.50'), 450);
      expect(parseMoney('4,50'), 450);
      expect(parseMoney(' 4.50 '), 450);
      expect(parseMoney('4'), 400);
    });

    test('one decimal is tens, not units', () {
      // Unpadded, the fraction parses as 5 and this stores $4.05.
      expect(parseMoney('4.5'), 450);
    });

    test('a price no double can hold is exact', () {
      // 4.35 * 100 is 434.99999999999994, which truncates to $4.34.
      expect(parseMoney('4.35'), 435);
    });

    test('what is not a price is null', () {
      for (final input in [
        '',
        'abc',
        '0',
        '0.00',
        '-1',
        '4.567',
        '4.',
        '1e3',
        '1234567',
      ]) {
        expect(parseMoney(input), isNull, reason: input);
      }
    });

    test('the field round-trips through the amount, not the money', () {
      expect(parseMoney(formatAmount(1205)), 1205);
      expect(parseMoney(formatMoney(1205)), isNull);
    });
  });
}
