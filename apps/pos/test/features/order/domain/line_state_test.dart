import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/features/order/domain/line_state.dart';
import 'package:pos/features/order/domain/ticket.dart';

const _line = TicketLine(
  itemId: 'latte',
  name: 'Latte',
  unitPrice: 400,
  quantity: 2,
);

MenuItem _item({int price = 400, bool available = true}) => MenuItem(
  id: 'latte',
  name: 'Latte',
  price: price,
  category: MenuCategory.coffee,
  available: available,
);

void main() {
  test('a line whose item matches the menu says nothing', () {
    expect(noteFor(_line, {'latte': _item()}), isNull);
  });

  test('an item gone from the menu leaves its line on the ticket', () {
    expect(noteFor(_line, const {}), LineNote.offMenu);
    expect(LineNote.offMenu.isStopped, isTrue);
  });

  test('an item sold out stops its line', () {
    expect(
      noteFor(_line, {'latte': _item(available: false)}),
      LineNote.soldOut,
    );
    expect(LineNote.soldOut.isStopped, isTrue);
  });

  test('a price that moved under the ticket is news, not a stop', () {
    // The line keeps selling at the price it was rung up at; the note says the
    // number beside it is not the number the menu lists now.
    expect(noteFor(_line, {'latte': _item(price: 525)}), LineNote.newPrice);
    expect(LineNote.newPrice.isStopped, isFalse);
  });

  test(
    'sold out outranks a price change — the line cannot be sold either way',
    () {
      expect(
        noteFor(_line, {'latte': _item(price: 525, available: false)}),
        LineNote.soldOut,
      );
    },
  );
}
