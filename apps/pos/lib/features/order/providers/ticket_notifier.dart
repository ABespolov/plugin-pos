import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/order/domain/ticket.dart';

final ticketProvider = NotifierProvider<TicketNotifier, Ticket>(
  TicketNotifier.new,
);

class TicketNotifier extends Notifier<Ticket> {
  @override
  Ticket build() => Ticket.empty;

  void add(MenuItem item) => state = state.add(item);

  void bump(String itemId, int delta) => state = state.bump(itemId, delta);

  void remove(String itemId) => state = state.withoutLine(itemId);
}
