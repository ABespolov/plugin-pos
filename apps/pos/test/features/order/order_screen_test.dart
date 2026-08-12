import 'dart:async';

import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/features/order/order_screen.dart';
import 'package:pos/features/order/widgets/menu_tile.dart';
import 'package:pos/features/order/widgets/menu_tile_skeleton.dart';
import 'package:pos/features/order/widgets/order_line.dart';
import 'package:pos/features/order/widgets/order_slab.dart';

const Size _tablet = Size(834, 1194);

MenuItem _item(
  String name, {
  int price = 400,
  bool available = true,
  MenuCategory category = MenuCategory.coffee,
}) => MenuItem(
  id: name,
  name: name,
  price: price,
  category: category,
  available: available,
  createdAt: DateTime.utc(2026, 8, 1),
);

/// The screen over a menu the test pushes snapshots into, hosted the way the
/// app hosts it — `.r` throws until ScreenUtil is initialised, and a surface
/// smaller than the counter tablet overflows the slab.
Future<StreamController<List<MenuItem>>> _pump(WidgetTester tester) async {
  final menu = StreamController<List<MenuItem>>();
  addTearDown(menu.close);

  tester.view.physicalSize = _tablet;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [menuProvider.overrideWith((ref) => menu.stream)],
      child: ScreenUtilInit(
        designSize: _tablet,
        minTextAdapt: true,
        builder: (context, _) => const MaterialApp(home: OrderScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return menu;
}

Future<void> _snapshot(
  WidgetTester tester,
  StreamController<List<MenuItem>> menu,
  List<MenuItem> items,
) async {
  menu.add(items);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('before the first snapshot the grid is skeletons', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byType(MenuTileSkeleton), findsWidgets);
    expect(find.byType(MenuTile), findsNothing);
    // The ticket is already there, empty, at the height it will keep.
    expect(find.text(t.pos.orderEmpty), findsOneWidget);
  });

  testWidgets('an empty collection says where items come from', (tester) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, const []);

    expect(find.text(t.pos.menuEmpty), findsOneWidget);
    expect(find.text(t.pos.menuEmptyHint), findsOneWidget);
    expect(find.byType(MenuTileSkeleton), findsNothing);
  });

  testWidgets('a dead listener says so rather than loading forever', (
    tester,
  ) async {
    // A session that dies mid-shift, not one that never started.
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte')]);

    menu.addError(const NotSignedIn());
    await tester.pumpAndSettle();

    expect(find.text(t.pos.loadFailed), findsOneWidget);
    expect(find.text(t.common.retry), findsOneWidget);
  });

  testWidgets('tapping an item rings it up and moves the total', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte', price: 475)]);

    expect(find.text(r'$0.00'), findsOneWidget);

    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();

    expect(find.byType(OrderLine), findsOneWidget);
    expect(find.text(r'$4.75'), findsWidgets);
    expect(find.text(t.pos.orderEmpty), findsNothing);
  });

  testWidgets('a sold-out item takes no taps', (tester) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte', available: false)]);

    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();

    expect(find.byType(OrderLine), findsNothing);
    expect(find.text(t.common.soldOut), findsOneWidget);
  });

  testWidgets('stepping the last one off closes the row before dropping it', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte')]);
    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pump();
    await tester.pump(AppMotion.ui ~/ 2);
    // Still on the ticket, and visibly closing.
    expect(find.byType(OrderLine), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(OrderLine), findsNothing);
    expect(find.text(r'$0.00'), findsOneWidget);
  });

  testWidgets('Clear empties the ticket in one movement', (tester) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte'), _item('Scone')]);
    await tester.tap(find.text('Latte'));
    await tester.tap(find.text('Scone'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderLine), findsNWidgets(2));

    await tester.tap(find.text(t.pos.clear));
    await tester.pumpAndSettle();

    expect(find.byType(OrderLine), findsNothing);
    expect(find.text(t.pos.clear), findsNothing);
    expect(find.text(r'$0.00'), findsOneWidget);
  });

  testWidgets('the chevron appears only once a line is hidden', (tester) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [
      for (final name in ['A', 'B', 'C', 'D']) _item(name),
    ]);

    for (final name in ['A', 'B', 'C']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }
    expect(find.byIcon(LucideIcons.chevron_up), findsNothing);

    await tester.tap(find.text('D'));
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.chevron_up), findsOneWidget);
    // Collapsed, the fourth line is the one behind the chevron.
    expect(find.byType(OrderLine), findsNWidgets(3));

    await tester.tap(find.byIcon(LucideIcons.chevron_up));
    await tester.pumpAndSettle();
    expect(find.byType(OrderLine), findsNWidgets(4));
    expect(find.byIcon(LucideIcons.chevron_down), findsOneWidget);
  });

  testWidgets('an item going sold out stops its line but keeps the money', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte')]);
    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();

    await _snapshot(tester, menu, [_item('Latte', available: false)]);

    expect(find.text(t.pos.removeLine), findsOneWidget);
    expect(find.byIcon(LucideIcons.minus), findsNothing);
    expect(find.text(r'$4.00'), findsWidgets);
  });

  testWidgets('an item leaving the menu leaves its line on the ticket', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte'), _item('Scone')]);
    await tester.tap(find.text('Latte'));
    await tester.pumpAndSettle();

    await _snapshot(tester, menu, [_item('Scone')]);

    expect(find.byType(OrderLine), findsOneWidget);
    expect(find.text(t.pos.lineOffMenu), findsOneWidget);
    // The total still equals the lines above it.
    expect(find.text(r'$4.00'), findsWidgets);
  });

  testWidgets('a re-priced item notes its line and clears when rung up again', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte', price: 400)]);
    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();

    await _snapshot(tester, menu, [_item('Latte', price: 525)]);
    expect(find.text(t.pos.lineNewPrice), findsOneWidget);
    // A quoted price does not change under an open order — docs/FIRESTORE.md.
    // The note says so; the money stays where the cashier quoted it.
    expect(find.text(r'$4.00'), findsWidgets);
    expect(find.text(r'$5.25'), findsOneWidget);

    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();
    expect(find.text(t.pos.lineNewPrice), findsNothing);
    expect(find.text(r'$10.50'), findsWidgets);
  });

  testWidgets('news in a category nobody is watching dots its chip', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [
      _item('Latte'),
      _item('Earl Grey', category: MenuCategory.tea),
    ]);
    expect(find.byType(LiveDot), findsNothing);

    await _snapshot(tester, menu, [
      _item('Latte'),
      _item('Earl Grey', category: MenuCategory.tea, available: false),
    ]);
    expect(find.byType(LiveDot), findsOneWidget);

    await tester.tap(find.text(MenuCategory.tea.label));
    await tester.pumpAndSettle();
    expect(find.byType(LiveDot), findsNothing);
  });

  testWidgets('the first snapshot of a shift is not news', (tester) async {
    // A cold start would otherwise light up every tile in the café.
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [
      _item('Latte'),
      _item('Earl Grey', category: MenuCategory.tea),
    ]);

    expect(find.byType(LiveEdge), findsNothing);
    expect(find.byType(LiveDot), findsNothing);
  });

  testWidgets('a category that empties out does not take the screen back', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [
      _item('Latte'),
      _item('Earl Grey', category: MenuCategory.tea),
    ]);
    await tester.tap(find.text(MenuCategory.tea.label));
    await tester.pumpAndSettle();
    expect(find.text('Earl Grey'), findsOneWidget);

    await _snapshot(tester, menu, [_item('Latte')]);
    expect(find.text('Latte'), findsOneWidget);

    // Refilled from the other app, it must not pull the screen back mid-order.
    await _snapshot(tester, menu, [
      _item('Latte'),
      _item('Earl Grey', category: MenuCategory.tea),
    ]);
    expect(find.text('Latte'), findsOneWidget);
    expect(find.text('Earl Grey'), findsNothing);
  });

  testWidgets('a change in the open category is an edge, and it expires', (
    tester,
  ) async {
    // It is on screen, so the edge is the whole of that news — no dot. The
    // record goes after its two seconds, or a tile remounted by a category
    // switch would replay news from an hour ago.
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte')]);

    menu.add([_item('Latte', price: 525)]);
    await tester.pump();
    await tester.pump();
    expect(find.byType(LiveEdge), findsOneWidget);
    expect(find.byType(LiveDot), findsNothing);

    await tester.pump(AppMotion.live);
    await tester.pumpAndSettle();
    expect(find.byType(LiveEdge), findsNothing);
  });

  testWidgets('ringing an item up again cancels its row closing', (
    tester,
  ) async {
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [_item('Latte')]);
    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pump();
    await tester.pump(AppMotion.ui ~/ 2);
    // Put back mid-close: the timer that would take it away must not.
    await tester.tap(find.byType(MenuTile));
    await tester.pumpAndSettle();

    // Put back at quantity two: the tap that cancelled the closing is also a
    // tap that rings the item up.
    expect(find.byType(OrderLine), findsOneWidget);
    expect(find.text(r'$8.00'), findsNWidgets(2));
  });

  testWidgets('the collapsed ticket does not scroll', (tester) async {
    // A ledger decision: scrolling exists only in the expanded sheet.
    final menu = await _pump(tester);
    await _snapshot(tester, menu, [
      for (final name in ['A', 'B', 'C', 'D']) _item(name),
    ]);
    for (final name in ['A', 'B', 'C', 'D']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    final list = find.descendant(
      of: find.byType(OrderSlab),
      matching: find.byType(SingleChildScrollView),
    );
    expect(
      tester.widget<SingleChildScrollView>(list).physics,
      isA<NeverScrollableScrollPhysics>(),
    );
  });
}
