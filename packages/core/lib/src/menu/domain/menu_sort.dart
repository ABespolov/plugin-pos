import 'package:core/src/menu/domain/menu_item.dart';

/// Client-side because `orderBy` also filters for the field's existence: an item
/// written without `createdAt` would vanish from the query rather than sort last.
List<MenuItem> sortedMenu(List<MenuItem> items) {
  final sorted = [...items];
  sorted.sort((a, b) {
    final byCreation = _compareCreatedAt(a.createdAt, b.createdAt);
    if (byCreation != 0) return byCreation;
    final byName = a.name.compareTo(b.name);
    return byName != 0 ? byName : a.id.compareTo(b.id);
  });
  return sorted;
}

int _compareCreatedAt(DateTime? a, DateTime? b) {
  if (a == null) return b == null ? 0 : 1;
  if (b == null) return -1;
  return a.compareTo(b);
}
