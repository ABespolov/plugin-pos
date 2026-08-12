import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/features/order/domain/ticket.dart';

MenuItem _item(String id, {int price = 400}) => MenuItem(
  id: id,
  name: id,
  price: price,
  category: MenuCategory.coffee,
  available: true,
);

void main() {
  test('a tap on an empty ticket is one of that item, at its price', () {
    final ticket = Ticket.empty.add(_item('latte', price: 475));

    expect(ticket.lines.single.name, 'latte');
    expect(ticket.lines.single.quantity, 1);
    expect(ticket.lines.single.unitPrice, 475);
    expect(ticket.total, 475);
  });

  test('a second tap is a quantity, not a second line', () {
    final ticket = Ticket.empty.add(_item('latte')).add(_item('latte'));

    expect(ticket.lines.single.quantity, 2);
    expect(ticket.total, 800);
  });

  test('a tap moves its line to the front', () {
    // So the collapsed ticket is always the last things rung up, and there is
    // never anything to scroll to.
    final ticket = Ticket.empty
        .add(_item('latte'))
        .add(_item('scone'))
        .add(_item('latte'));

    expect([for (final line in ticket.lines) line.itemId], ['latte', 'scone']);
  });

  test('ringing an item up again sells the whole line at the new price', () {
    final ticket = Ticket.empty
        .add(_item('latte', price: 400))
        .add(_item('latte', price: 500));

    expect(ticket.lines.single.unitPrice, 500);
    expect(ticket.total, 1000);
  });

  test('the stepper does not re-order the ticket', () {
    // A line must not move out from under the finger using it.
    final ticket = Ticket.empty
        .add(_item('latte'))
        .add(_item('scone'))
        .bump('latte', 1);

    expect([for (final line in ticket.lines) line.itemId], ['scone', 'latte']);
    expect(ticket.lineFor('latte')?.quantity, 2);
  });

  test(
    'a quantity never falls below one — dropping the line is a screen move',
    () {
      final ticket = Ticket.empty.add(_item('latte'));

      expect(ticket.bump('latte', -1).lines.single.quantity, 1);
      expect(ticket.bump('gone', 1).lines.single.quantity, 1);
    },
  );

  test('a removed line takes its money with it', () {
    final ticket = Ticket.empty
        .add(_item('latte'))
        .add(_item('scone'))
        .withoutLine('latte');

    expect(ticket.lines.single.itemId, 'scone');
    expect(ticket.total, 400);
  });
}
