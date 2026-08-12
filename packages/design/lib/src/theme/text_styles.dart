import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';

/// Colour and scaling belong at the call site: `copyWith(color: …)` and `.sp`.
///
/// Line height is set only where the design sets one; elsewhere both it and CSS
/// `line-height: normal` fall through to the font's own metrics.
abstract final class AppTextStyles {
  static const TextStyle display = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.display,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: AppType.display * AppType.trackTight,
  );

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

  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.bodySmall,
    fontWeight: FontWeight.w400,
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

  /// The tracking is tuned for uppercase — uppercase the string yourself.
  static const TextStyle label = TextStyle(
    fontFamily: AppType.family,
    package: AppType.package,
    fontSize: AppType.caption,
    fontWeight: FontWeight.w700,
    letterSpacing: AppType.caption * AppType.trackLabel,
  );

  static const TextStyle money = TextStyle(
    fontFamily: AppType.numericFamily,
    package: AppType.package,
    fontSize: AppType.body,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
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
