import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/menu/domain/item_validation.dart';

const _menu = [
  MenuItem(
    id: 'latte',
    name: 'Latte',
    price: 475,
    category: MenuCategory.coffee,
    available: true,
  ),
  MenuItem(
    id: 'scone',
    name: 'Scone',
    price: 350,
    category: MenuCategory.pastry,
    available: true,
  ),
];

void main() {
  group('nameError', () {
    test('a name that is only whitespace is a missing name', () {
      expect(nameError('', menu: _menu), ItemError.nameMissing);
      expect(nameError('   ', menu: _menu), ItemError.nameMissing);
    });

    test('a name already on the menu collides however it is typed', () {
      expect(nameError('Latte', menu: _menu), ItemError.nameTaken);
      expect(nameError('  latte ', menu: _menu), ItemError.nameTaken);
    });

    test('an item is not a collision with itself', () {
      // Otherwise saving an item whose name was never touched is impossible.
      expect(nameError('Latte', menu: _menu, editingId: 'latte'), isNull);
    });

    test('a free name is no error', () {
      expect(nameError('Cortado', menu: _menu), isNull);
    });
  });

  group('priceError', () {
    test('what parseMoney refuses is what the field reports', () {
      expect(priceError(''), ItemError.priceInvalid);
      expect(priceError('free'), ItemError.priceInvalid);
      expect(priceError('0'), ItemError.priceInvalid);
      expect(priceError('4.50'), isNull);
    });
  });
}
