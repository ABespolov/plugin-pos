import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scaled.dart';

const String message = 'Enter a price, like 4.50.';

Future<void> pumpField(WidgetTester tester, {String? errorText}) {
  return tester.pumpWidget(
    scaled(
      Field(
        label: 'Price',
        controller: TextEditingController(),
        errorText: errorText,
      ),
    ),
  );
}

Color borderColorOf(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.byType(AnimatedContainer),
  );
  final decoration = container.decoration! as BoxDecoration;

  return decoration.border!.top.color;
}

void main() {
  testWidgets('says nothing until it is given something to say', (tester) async {
    await pumpField(tester);

    expect(find.text(message), findsNothing);
    expect(borderColorOf(tester), AppColors.lineStrong);
  });

  testWidgets('shows the sentence under a blocked border', (tester) async {
    await pumpField(tester, errorText: message);

    expect(find.text(message), findsOneWidget);
    expect(borderColorOf(tester), AppColors.blocked);
  });
}
