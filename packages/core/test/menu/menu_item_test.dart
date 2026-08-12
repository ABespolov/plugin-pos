import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MenuItem.fromMap', () {
    test('a category nobody knows still lands in a group', () {
      final item = MenuItem.fromMap('id', const {
        'name': 'Sencha',
        'price': 350,
        'category': 'seasonal',
        'available': true,
      });

      expect(item.category, MenuCategory.coffee);
    });

    test('an absent createdAt parses as null, not as an error', () {
      // The writing device's own snapshot, before the server resolves the
      // sentinel: a non-nullable parse would throw here on every write.
      final item = MenuItem.fromMap('id', const {
        'name': 'Cortado',
        'price': 400,
        'category': 'coffee',
        'available': true,
      });

      expect(item.createdAt, isNull);
    });

    test('a Timestamp becomes a DateTime', () {
      final written = DateTime.utc(2026, 8, 12, 9, 30);
      final item = MenuItem.fromMap('id', {
        'name': 'Cortado',
        'price': 400,
        'category': 'coffee',
        'available': true,
        'createdAt': Timestamp.fromDate(written),
      });

      // Timestamp.toDate() answers in local time — the instant is what matters.
      expect(item.createdAt?.toUtc(), written);
    });

    test('a wrong-typed price still throws', () {
      // The defaults are for fields an older build never wrote, not for data
      // that is broken. A menu that fails loudly beats one that reads $0.00.
      expect(
        () => MenuItem.fromMap('id', const {
          'name': 'Cortado',
          'price': 'four dollars',
          'category': 'coffee',
          'available': true,
        }),
        throwsA(isA<TypeError>()),
      );
    });
  });

  test('two items with the same fields are equal', () {
    // Riverpod deduplicates by ==, so without this a re-emitted snapshot
    // rebuilds the whole list.
    const one = MenuItem(
      id: 'id',
      name: 'Cortado',
      price: 400,
      category: MenuCategory.coffee,
      available: true,
    );
    const two = MenuItem(
      id: 'id',
      name: 'Cortado',
      price: 400,
      category: MenuCategory.coffee,
      available: true,
    );

    expect(one, two);
  });
}
