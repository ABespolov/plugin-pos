import 'package:core/core.dart';
import 'package:pos/features/order/domain/ticket.dart';

enum LineNote {
  soldOut,
  offMenu,
  newPrice;

  bool get isStopped => this != LineNote.newPrice;
}

/// The line's own price never moves under it — `docs/FIRESTORE.md`.
LineNote? noteFor(TicketLine line, Map<String, MenuItem> menu) {
  final item = menu[line.itemId];
  if (item == null) return LineNote.offMenu;
  if (!item.available) return LineNote.soldOut;
  return item.price == line.unitPrice ? null : LineNote.newPrice;
}
