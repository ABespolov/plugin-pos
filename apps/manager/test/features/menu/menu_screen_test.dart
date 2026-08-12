import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/menu/menu_screen.dart';

MenuItem _item(String id, {bool available = true}) => MenuItem(
  id: id,
  name: id,
  price: 400,
  category: MenuCategory.coffee,
  available: available,
  createdAt: DateTime.utc(2026, 8, 1),
);

/// The screen, over a menu stream a test controls. `.r` throws until ScreenUtil
/// is initialised, so the harness hosts it the way the app does.
Future<void> _pump(WidgetTester tester, Stream<List<MenuItem>> menu) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [menuProvider.overrideWith((ref) => menu)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        builder: (context, _) => const MaterialApp(home: MenuScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('one item counts in the singular', (tester) async {
    // The prototype hard-codes `${items.length} items` and would read "1 items".
    await _pump(tester, Stream.value([_item('Latte')]));

    expect(find.text('1 item'), findsOneWidget);
  });

  testWidgets('the header counts what is sold out, and promises the POS', (
    tester,
  ) async {
    await _pump(
      tester,
      Stream.value([_item('Latte'), _item('Cortado', available: false)]),
    );

    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('1 sold out'), findsOneWidget);
    expect(find.text(t.manager.livePromise), findsOneWidget);
  });

  testWidgets('every row opens the sheet, and so does the button', (
    tester,
  ) async {
    await _pump(tester, Stream.value([_item('Latte')]));

    expect(find.byIcon(LucideIcons.chevron_right), findsOneWidget);
    expect(find.text(t.manager.newItem), findsOneWidget);

    await tester.tap(find.text('Latte'));
    await tester.pumpAndSettle();
    expect(find.text(t.manager.saveChanges), findsOneWidget);
  });

  testWidgets('an empty menu says what to do and still offers the way in', (
    tester,
  ) async {
    await _pump(tester, Stream.value(const []));

    expect(find.text(t.manager.noItems), findsOneWidget);
    expect(find.text(t.manager.emptyHint), findsOneWidget);
    expect(find.text(t.manager.livePromise), findsNothing);
    expect(find.text(t.manager.newItem), findsOneWidget);
  });

  testWidgets('a dead listener says so rather than loading forever', (
    tester,
  ) async {
    await _pump(tester, Stream.error(const NotSignedIn()));

    expect(find.text(t.manager.loadFailed), findsOneWidget);
    expect(find.text(t.common.retry), findsOneWidget);
    // Creating into a menu that failed to load is a write with nowhere to land.
    expect(find.text(t.manager.newItem), findsNothing);
  });

  testWidgets('before the first snapshot there is no count and no list', (
    tester,
  ) async {
    await _pump(tester, const Stream.empty());

    expect(find.text(t.manager.noItems), findsNothing);
    expect(find.byType(ListView), findsNothing);
    expect(find.text(t.manager.newItem), findsNothing);
  });
}
