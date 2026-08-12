import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scaled.dart';

Future<Color> trackColor(
  WidgetTester tester, {
  required bool isOn,
  required bool isBlockedWhenOff,
}) async {
  await tester.pumpWidget(
    scaled(Toggle(isOn: isOn, isBlockedWhenOff: isBlockedWhenOff)),
  );
  final container = tester.widget<AnimatedContainer>(
    find.byType(AnimatedContainer),
  );

  return (container.decoration! as BoxDecoration).color!;
}

void main() {
  testWidgets('off is blocked, not a neutral grey', (tester) async {
    expect(
      await trackColor(tester, isOn: false, isBlockedWhenOff: true),
      AppColors.blocked,
    );
  });

  testWidgets('on goes quiet, so the majority state does not shout', (
    tester,
  ) async {
    expect(
      await trackColor(tester, isOn: true, isBlockedWhenOff: true),
      AppColors.inkFaint,
    );
  });

  testWidgets('without the blocked meaning it is an ordinary switch', (
    tester,
  ) async {
    expect(
      await trackColor(tester, isOn: true, isBlockedWhenOff: false),
      AppColors.ink,
    );
    expect(
      await trackColor(tester, isOn: false, isBlockedWhenOff: false),
      AppColors.lineStrong,
    );
  });
}
