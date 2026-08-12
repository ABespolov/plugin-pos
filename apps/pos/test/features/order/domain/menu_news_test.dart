import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/features/order/domain/menu_news.dart';

MenuItem _item(
  String id, {
  String name = 'Latte',
  int price = 400,
  bool available = true,
  MenuCategory category = MenuCategory.coffee,
}) => MenuItem(
  id: id,
  name: name,
  price: price,
  category: category,
  available: available,
);

void main() {
  group('diffMenu', () {
    test('the same snapshot twice is not news', () {
      expect(diffMenu([_item('a')], [_item('a')]), isEmpty);
    });

    test('each edit the manager can make arrives as one change', () {
      // Only arrival is told apart: it is the one the tile animates. The rest
      // are the same cyan edge, and a deleted item has no tile to carry one.
      expect(
        diffMenu([_item('a')], [_item('a'), _item('b')]).single.isNew,
        isTrue,
      );
      for (final after in [
        [_item('a', price: 525)],
        [_item('a', available: false)],
        const <MenuItem>[],
      ]) {
        expect(diffMenu([_item('a')], after).single.isNew, isFalse);
      }
      expect(
        diffMenu([_item('a', available: false)], [_item('a')]),
        hasLength(1),
      );
    });

    test('a deleted item is news in the category it used to be in', () {
      // The only place that category still exists is the snapshot before.
      final change = diffMenu([
        _item('a', category: MenuCategory.pastry),
      ], const <MenuItem>[]).single;

      expect(change.category, MenuCategory.pastry);
    });

    test('an item moved between categories is news where it landed', () {
      // The manager can re-file an item, and it then leaves one tab and turns
      // up in another. The dot goes where there is something to look at.
      final change = diffMenu(
        [_item('a')],
        [_item('a', category: MenuCategory.tea)],
      ).single;

      expect(change.category, MenuCategory.tea);
      expect(change.isNew, isFalse);
    });

    test('a rename alone is not news — neither screen draws it', () {
      expect(diffMenu([_item('a')], [_item('a', name: 'Latte ')]), isEmpty);
    });

    test('an item both sold out and re-priced carries one change', () {
      // A tile has one edge either way.
      expect(
        diffMenu([_item('a')], [_item('a', price: 525, available: false)]),
        hasLength(1),
      );
    });
  });

  group('MenuNews', () {
    test('a change marks its own item and its own category', () {
      final news = const MenuNews().plus([
        const MenuChange(itemId: 'a', category: MenuCategory.tea, isNew: false),
      ]);

      expect(news.changeFor('a'), isNotNull);
      expect(news.hasNewsIn(MenuCategory.tea), isTrue);
      expect(news.hasNewsIn(MenuCategory.coffee), isFalse);
    });

    test('looking at a category clears its dot, and nothing else', () {
      final news = const MenuNews()
          .plus([
            const MenuChange(
              itemId: 'a',
              category: MenuCategory.tea,
              isNew: true,
            ),
            const MenuChange(
              itemId: 'b',
              category: MenuCategory.cold,
              isNew: true,
            ),
          ])
          .markSeen(MenuCategory.tea);

      expect(news.hasNewsIn(MenuCategory.tea), isFalse);
      expect(news.hasNewsIn(MenuCategory.cold), isTrue);
      // The edge on the tile itself is not the dot, and does not clear with it.
      expect(news.changeFor('a'), isNotNull);
    });
  });
}
