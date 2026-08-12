import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/menu/item_sheet.dart';

const _scone = MenuItem(
  id: 'scone',
  name: 'Scone',
  price: 350,
  category: MenuCategory.pastry,
  available: true,
);

class _Opened {
  ItemSheetResult? result;
  bool isClosed = false;
}

/// The sheet on a route, the way the screen opens it — `Sheet` reads the route's
/// animation, and `.r` throws until ScreenUtil is initialised.
Future<_Opened> _open(
  WidgetTester tester, {
  MenuItem? item,
  List<MenuItem> menu = const [],
}) async {
  final opened = _Opened();

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                opened.result = await Sheet.show<ItemSheetResult>(
                  context,
                  builder: (context) => ItemSheet(menu: menu, item: item),
                );
                opened.isClosed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return opened;
}

void main() {
  testWidgets('nothing is wrong until the first attempt to save', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text(t.manager.nameMissing), findsNothing);
    expect(find.text(t.manager.priceInvalid), findsNothing);
  });

  testWidgets('saving an empty form says what is wrong and stays open', (
    tester,
  ) async {
    final opened = await _open(tester);

    await tester.tap(find.text(t.manager.addItem));
    await tester.pumpAndSettle();

    expect(find.text(t.manager.nameMissing), findsOneWidget);
    expect(find.text(t.manager.priceInvalid), findsOneWidget);
    expect(opened.isClosed, isFalse);
  });

  testWidgets('a name already on the menu is refused', (tester) async {
    final opened = await _open(tester, menu: const [_scone]);

    await tester.enterText(find.byType(TextField).first, 'scone');
    await tester.enterText(find.byType(TextField).last, '3.50');
    await tester.tap(find.text(t.manager.addItem));
    await tester.pumpAndSettle();

    expect(find.text(t.manager.nameTaken), findsOneWidget);
    expect(opened.isClosed, isFalse);
  });

  testWidgets('a valid form returns the trimmed name and the parsed price', (
    tester,
  ) async {
    final opened = await _open(tester);

    await tester.enterText(find.byType(TextField).first, '  Cortado ');
    await tester.enterText(find.byType(TextField).last, '4,25');
    await tester.tap(find.text(t.manager.addItem));
    await tester.pumpAndSettle();

    expect(
      opened.result,
      isA<SaveItem>()
          .having((result) => result.id, 'id', isNull)
          .having((result) => result.name, 'name', 'Cortado')
          .having((result) => result.price, 'price', 425)
          .having((result) => result.category, 'category', MenuCategory.coffee),
    );
  });

  testWidgets('an existing item opens on its own values', (tester) async {
    await _open(tester, item: _scone, menu: const [_scone]);

    expect(find.text(t.manager.saveChanges), findsOneWidget);
    expect(find.text('Scone'), findsOneWidget);
    expect(find.text('3.50'), findsOneWidget);
    expect(find.text(t.manager.deleteItem), findsOneWidget);
  });

  testWidgets('the confirmation replaces the form and holds the sheet', (
    tester,
  ) async {
    final opened = await _open(tester, item: _scone, menu: const [_scone]);

    await tester.tap(find.text(t.manager.deleteItem));
    await tester.pumpAndSettle();

    expect(find.text(t.manager.deleteConfirm(name: 'Scone')), findsOneWidget);
    expect(find.byType(Field), findsNothing);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(opened.isClosed, isFalse);

    await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await tester.pumpAndSettle();
    expect(find.byType(Field), findsNWidgets(2));
    expect(opened.isClosed, isFalse);
  });

  testWidgets('confirming the delete closes the sheet with it', (tester) async {
    final opened = await _open(tester, item: _scone, menu: const [_scone]);

    await tester.tap(find.text(t.manager.deleteItem));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.common.delete));
    await tester.pumpAndSettle();

    expect(opened.result, isA<DeleteItem>());
  });

  testWidgets('the keyboard covers neither the fields nor the commit', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.reset);

    await _open(tester, item: _scone, menu: const [_scone]);

    expect(find.byType(SheetHead), findsOneWidget);
    expect(find.byType(Field), findsNWidgets(2));
    expect(find.text(t.manager.saveChanges), findsOneWidget);
  });
}
