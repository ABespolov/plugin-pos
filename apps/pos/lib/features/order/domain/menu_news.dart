import 'package:core/core.dart';

class MenuChange {
  const MenuChange({
    required this.itemId,
    required this.category,
    required this.isNew,
  });

  final String itemId;
  final MenuCategory category;
  final bool isNew;
}

class MenuNews {
  const MenuNews({this.byItem = const {}, this.unseen = const {}});

  final Map<String, MenuChange> byItem;
  final Set<MenuCategory> unseen;

  MenuChange? changeFor(String itemId) => byItem[itemId];

  bool hasNewsIn(MenuCategory category) => unseen.contains(category);

  MenuNews plus(List<MenuChange> changes) => MenuNews(
    byItem: {...byItem, for (final change in changes) change.itemId: change},
    unseen: {...unseen, for (final change in changes) change.category},
  );

  MenuNews markSeen(MenuCategory category) =>
      MenuNews(byItem: byItem, unseen: {...unseen}..remove(category));

  /// The edges go, the dots stay.
  MenuNews withoutEdges() => MenuNews(unseen: unseen);
}

List<MenuChange> diffMenu(List<MenuItem> before, List<MenuItem> after) {
  final was = {for (final item in before) item.id: item};
  final changes = <MenuChange>[];

  for (final item in after) {
    final previous = was.remove(item.id);
    // Category too: the manager can move an item, and it then leaves one tab
    // and appears in another with nothing said about it either side.
    final changed =
        previous == null ||
        previous.available != item.available ||
        previous.price != item.price ||
        previous.category != item.category;
    if (changed) {
      changes.add(
        MenuChange(
          itemId: item.id,
          category: item.category,
          isNew: previous == null,
        ),
      );
    }
  }

  // What is left never arrived, so its category exists only in the old snapshot.
  for (final item in was.values) {
    changes.add(
      MenuChange(itemId: item.id, category: item.category, isNew: false),
    );
  }
  return changes;
}
