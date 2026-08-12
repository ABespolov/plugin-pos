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
}
