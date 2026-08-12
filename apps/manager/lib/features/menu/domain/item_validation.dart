import 'package:core/core.dart';

enum ItemError { nameMissing, nameTaken, priceInvalid }

ItemError? nameError(
  String name, {
  required List<MenuItem> menu,
  String? editingId,
}) {
  final trimmed = name.trim().toLowerCase();
  if (trimmed.isEmpty) return ItemError.nameMissing;

  final isTaken = menu.any(
    (item) => item.id != editingId && item.name.trim().toLowerCase() == trimmed,
  );
  return isTaken ? ItemError.nameTaken : null;
}

ItemError? priceError(String price) =>
    parseMoney(price) == null ? ItemError.priceInvalid : null;
