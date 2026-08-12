import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scaled.dart';

Widget host({required bool disableAnimations}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: scaled(const Stack(children: [LiveEdge()])),
  );
}

// MaterialApp brings its own route transitions, so the finder is scoped.
final Finder edgeFade = find.descendant(
  of: find.byType(LiveEdge),
  matching: find.byType(FadeTransition),
);

void main() {
  testWidgets('fades once it has been seen', (tester) async {
    await tester.pumpWidget(host(disableAnimations: false));
    await tester.pump(AppMotion.live);

    expect(tester.widget<FadeTransition>(edgeFade).opacity.value, 0);
  });

  testWidgets('stays lit when the platform asks for reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(host(disableAnimations: true));
    await tester.pump(AppMotion.live * 2);

    expect(edgeFade, findsNothing);
    expect(find.byType(LiveEdge), findsOneWidget);
  });
}
