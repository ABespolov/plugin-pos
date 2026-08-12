import 'package:core/core.dart';

class TicketLine {
  const TicketLine({
    required this.itemId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  final String itemId;
  final String name;
  final int unitPrice;
  final int quantity;

  int get total => unitPrice * quantity;

  TicketLine plus(int quantity) => TicketLine(
    itemId: itemId,
    name: name,
    unitPrice: unitPrice,
    quantity: this.quantity + quantity,
  );
}

class Ticket {
  const Ticket(this.lines);

  static const Ticket empty = Ticket([]);

  /// Newest first.
  final List<TicketLine> lines;

  bool get isEmpty => lines.isEmpty;

  int get total => lines.fold(0, (sum, line) => sum + line.total);

  TicketLine? lineFor(String itemId) =>
      lines.where((line) => line.itemId == itemId).firstOrNull;

  /// Re-prices the line it moves: ringing something up again sells the units
  /// already on it at today's price too.
  Ticket add(MenuItem item) => Ticket([
    TicketLine(
      itemId: item.id,
      name: item.name,
      unitPrice: item.price,
      quantity: (lineFor(item.id)?.quantity ?? 0) + 1,
    ),
    for (final line in lines)
      if (line.itemId != item.id) line,
  ]);

  /// Never below one and never re-ordered. Dropping a line is the screen's move,
  /// because the row has to close first.
  Ticket bump(String itemId, int delta) {
    final line = lineFor(itemId);
    if (line == null || line.quantity + delta < 1) return this;

    return Ticket([
      for (final each in lines)
        if (each.itemId == itemId) each.plus(delta) else each,
    ]);
  }

  Ticket withoutLine(String itemId) => Ticket([
    for (final line in lines)
      if (line.itemId != itemId) line,
  ]);
}
