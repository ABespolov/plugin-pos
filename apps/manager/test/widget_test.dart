import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/main.dart';

void main() {
  testWidgets('boots with the wiring intact', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ManagerApp()));
    await tester.pumpAndSettle();

    expect(find.text(t.manager.title), findsOneWidget);
  });
}
