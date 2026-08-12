import 'package:core/src/menu/domain/menu_category.dart';
import 'package:core/src/menu/domain/menu_item.dart';
import 'package:core/src/menu/domain/menu_sort.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'menu_board.freezed.dart';

@freezed
abstract class MenuGroup with _$MenuGroup {
  const factory MenuGroup({
    required MenuCategory category,
    required List<MenuItem> items,
  }) = _MenuGroup;
}

@freezed
abstract class MenuBoard with _$MenuBoard {
  const factory MenuBoard({
    required List<MenuGroup> groups,
    required int itemCount,
    required int soldOutCount,
  }) = _MenuBoard;

  const MenuBoard._();

  factory MenuBoard.of(List<MenuItem> items) {
    final sorted = sortedMenu(items);
    return MenuBoard(
      groups: [
        for (final category in MenuCategory.values)
          if (sorted.where((item) => item.category == category).toList()
              case final inCategory when inCategory.isNotEmpty)
            MenuGroup(category: category, items: inCategory),
      ],
      itemCount: sorted.length,
      soldOutCount: sorted.where((item) => !item.available).length,
    );
  }

  bool get isEmpty => itemCount == 0;
}
