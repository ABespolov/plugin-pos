import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/src/menu/domain/menu_category.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'menu_item.freezed.dart';

@freezed
abstract class MenuItem with _$MenuItem {
  const factory MenuItem({
    required String id,
    required String name,
    required int price,
    required MenuCategory category,
    required bool available,
    DateTime? createdAt,
  }) = _MenuItem;

  const MenuItem._();

  /// `createdAt` is null in the writer's own snapshot until the server resolves
  /// the sentinel — docs/FIRESTORE.md.
  factory MenuItem.fromMap(String id, Map<String, dynamic> data) => MenuItem(
    id: id,
    name: data['name'] as String? ?? '',
    price: (data['price'] as num?)?.toInt() ?? 0,
    category: MenuCategory.fromWire(data['category'] as String? ?? ''),
    available: data['available'] as bool? ?? true,
    createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
  );
}
