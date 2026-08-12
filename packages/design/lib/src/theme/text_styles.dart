import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

extension AppTextStyleScale on TextStyle {
  TextStyle get r => copyWith(fontSize: fontSize?.r);
}

abstract final class AppTextStyles {
  static const double _trackTag = 0.01;

  static const TextStyle headingLarge = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.headingLarge,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: AppType.headingLarge * AppType.trackTight,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.heading,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: AppType.heading * AppType.trackTight,
  );

  static const TextStyle subheading = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.sub,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: AppType.sub * AppType.trackTight,
  );

  static const TextStyle tileTitle = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.bodyLarge,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.bodyLarge,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.body,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle rowTitle = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.body,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.body,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.bodySmall,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle button = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.body,
    fontWeight: FontWeight.w600,
    height: 1,
  );

  static const TextStyle chip = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.bodySmall,
    fontWeight: FontWeight.w600,
    height: 1,
  );

  static const TextStyle meta = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.meta,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.caption,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle label = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.caption,
    fontWeight: FontWeight.w700,
    letterSpacing: AppType.caption * AppType.trackLabel,
  );

  static const TextStyle tag = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.caption,
    fontWeight: FontWeight.w700,
    height: 1.4,
    letterSpacing: AppType.caption * _trackTag,
  );

  /// DM Sans ships no `tnum` — money in the UI face does not align.
  static const TextStyle money = TextStyle(
    fontFamily: AppType.numericFamily,
    package: AppType.package,
    fontSize: AppType.body,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle moneySmall = TextStyle(
    fontFamily: AppType.numericFamily,
    package: AppType.package,
    fontSize: AppType.bodySmall,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle moneyDisplay = TextStyle(
    fontFamily: AppType.numericFamily,
    package: AppType.package,
    fontSize: AppType.display,
    fontWeight: FontWeight.w600,
    letterSpacing: AppType.display * AppType.trackTight,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
