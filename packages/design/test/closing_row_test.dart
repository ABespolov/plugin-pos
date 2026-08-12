import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scaled.dart';

Widget host({required bool isLeaving}) => scaled(
  Align(
    alignment: Alignment.topCenter,
    child: ClosingRow(
      isLeaving: isLeaving,
      child: const SizedBox(height: 64, child: Text('Scone')),
    ),
  ),
);

double rowHeight(WidgetTester tester) =>
    tester.getSize(find.byType(ClosingRow)).height;

void main() {
  testWidgets('a row that is not leaving is its whole self', (tester) async {
    await tester.pumpWidget(host(isLeaving: false));

    expect(rowHeight(tester), 64);
  });

  testWidgets('a leaving row keeps its content while it collapses', (
    tester,
  ) async {
    // The row used to be swapped for a blank box on the frame it left, so what
    // animated away was emptiness and the content vanished on one frame.
    await tester.pumpWidget(host(isLeaving: false));
    await tester.pumpWidget(host(isLeaving: true));
    await tester.pump(AppMotion.ui ~/ 2);

    expect(find.text('Scone'), findsOneWidget);
    expect(rowHeight(tester), greaterThan(0));
    expect(rowHeight(tester), lessThan(64));

    await tester.pumpAndSettle();
    expect(rowHeight(tester), 0);
  });

  testWidgets('a leaving row takes no more taps', (tester) async {
    // So the row it wraps never nulls its own callback to stop one.
    var taps = 0;
    Widget host({required bool isLeaving}) => scaled(
      Align(
        alignment: Alignment.topCenter,
        child: ClosingRow(
          isLeaving: isLeaving,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: const SizedBox(height: 64, width: 200),
          ),
        ),
      ),
    );

    await tester.pumpWidget(host(isLeaving: false));
    final centre = tester.getCenter(find.byType(ClosingRow));
    await tester.tapAt(centre);
    expect(taps, 1);

    await tester.pumpWidget(host(isLeaving: true));
    await tester.tapAt(centre);
    expect(taps, 1);
  });
}
