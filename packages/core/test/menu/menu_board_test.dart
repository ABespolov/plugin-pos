import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

MenuItem _item(
  String id, {
  String? name,
  MenuCategory category = MenuCategory.coffee,
  DateTime? createdAt,
  bool available = true,
}) => MenuItem(
  id: id,
  name: name ?? id,
  price: 400,
  category: category,
  available: available,
  createdAt: createdAt,
);

void main() {
  group('sortedMenu', () {
    test('orders by creation, so a new item lands at the end', () {
      final menu = sortedMenu([
        _item('b', createdAt: DateTime.utc(2026, 8, 2)),
        _item('a', createdAt: DateTime.utc(2026, 8, 1)),
      ]);

      expect(menu.map((item) => item.id), ['a', 'b']);
    });

    test('an item with no createdAt is still there, and is last', () {
      final menu = sortedMenu([
        _item('pending'),
        _item('old', createdAt: DateTime.utc(2026, 8, 1)),
      ]);

      expect(menu.map((item) => item.id), ['old', 'pending']);
    });

    test('two items sharing a timestamp sort stably by name then id', () {
      final sameMoment = DateTime.utc(2026, 8, 1);
      final menu = sortedMenu([
        _item('2', name: 'Latte', createdAt: sameMoment),
        _item('1', name: 'Latte', createdAt: sameMoment),
        _item('3', name: 'Americano', createdAt: sameMoment),
      ]);

      expect(menu.map((item) => item.id), ['3', '1', '2']);
    });

    test('the input is left alone', () {
      final input = [_item('b'), _item('a')];
      sortedMenu(input);

      expect(input.map((item) => item.id), ['b', 'a']);
    });
  });

  group('MenuBoard.of', () {
    test('groups in serving order and drops the empty categories', () {
      final board = MenuBoard.of([
        _item('water', category: MenuCategory.cold),
        _item('latte'),
        _item('sencha', category: MenuCategory.tea),
      ]);

      expect(board.groups.map((group) => group.category), [
        MenuCategory.coffee,
        MenuCategory.tea,
        MenuCategory.cold,
      ]);
    });

    test('a group carries its items in menu order', () {
      final board = MenuBoard.of([
        _item('second', createdAt: DateTime.utc(2026, 8, 2)),
        _item('first', createdAt: DateTime.utc(2026, 8, 1)),
      ]);

      expect(board.groups.single.items.map((item) => item.id), [
        'first',
        'second',
      ]);
    });

    test('counts every item, and the sold-out ones separately', () {
      final board = MenuBoard.of([
        _item('latte'),
        _item('mocha', available: false),
        _item('sencha', category: MenuCategory.tea, available: false),
      ]);

      expect((board.itemCount, board.soldOutCount), (3, 2));
    });

    test('an empty menu has no groups and knows it is empty', () {
      final board = MenuBoard.of([]);

      expect(board.groups, isEmpty);
      expect(board.isEmpty, isTrue);
    });

    test('two boards over equal menus are equal', () {
      // Riverpod deduplicates by ==, so a re-emitted snapshot must not rebuild
      // the list.
      final items = [
        _item('latte'),
        _item('sencha', category: MenuCategory.tea),
      ];

      expect(MenuBoard.of(items), MenuBoard.of([...items]));
    });
  });
}
