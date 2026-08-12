// A strict mirror of `../plugin-design/tokens.css`, which is the source of
// truth. Nothing here is invented, and nothing in a widget hardcodes a value.

import 'package:flutter/widgets.dart';

abstract final class AppColors {
  static const Color paper = Color(0xFFF7F7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFF0EFED);
  static const Color slab = Color(0xFF0A0A0A);

  static const Color ink = Color(0xFF0A0A0A);
  static const Color inkSoft = Color(0xFF6B6B6B);

  /// Decorative only — icons, disabled, rules. Never readable copy.
  static const Color inkFaint = Color(0xFFA2A29E);
  static const Color line = Color(0xFFE2E2E0);
  static const Color lineStrong = Color(0xFFCFCFCB);

  static const Color onSlab = Color(0xFFFFFFFF);
  static const Color onSlabSoft = Color(0xA3FFFFFF);
  static const Color onSlabLine = Color(0x24FFFFFF);

  static const Color action = ink;
  static const Color actionPress = Color(0xFF333333);
  static const Color onAction = Color(0xFFFFFFFF);

  /// 12.9:1 on the slab and 1.4:1 on paper: only on ink, only for "this just
  /// changed", and on paper only as a non-text mark.
  static const Color live = Color(0xFF1DE6F1);
  static const Color onLive = ink;

  static const Color blocked = Color(0xFFC22B10);
  static const Color blockedSoft = Color(0xFFF4E4E0);

  static const Color focus = ink;
  static const Color scrim = Color(0x700A0A0A);

  static const Color surfaceHover = paper;
  static const Color onSlabHover = Color(0x14FFFFFF);
}

abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;

  /// Screen margins. One per device — a 56-px total needs optical room a phone
  /// list inset would eat.
  static const double padTablet = 32;
  static const double padPhone = 16;
  static const double padCard = 16;
  static const double gapRow = 12;
}

abstract final class AppRadii {
  static const double small = 6;
  static const double medium = 10;
  static const double large = 14;
  static const double extraLarge = 20;
  static const double pill = 999;
}

abstract final class AppSizes {
  static const double controlSmall = 36;
  static const double controlMedium = 48;
  static const double controlLarge = 60;

  /// Every container that holds order lines is a multiple of this, so a row can
  /// never come to rest sliced in half.
  static const double orderRow = 64;
}

/// Hierarchy is a hairline or an inverted surface. The one exception is a sheet
/// floating over the screen.
abstract final class AppShadows {
  static const List<BoxShadow> sheet = [
    BoxShadow(
      color: Color(0x290A0A0A),
      offset: Offset(0, -8),
      blurRadius: 40,
    ),
  ];
}

abstract final class AppMotion {
  static const Cubic easeOut = Cubic(0.22, 0.7, 0.25, 1);

  static const Duration ui = Duration(milliseconds: 180);
  static const Duration emphasis = Duration(milliseconds: 320);
  static const Duration sheet = Duration(milliseconds: 280);
  static const Duration live = Duration(seconds: 2);

  static const double pressScale = 0.985;
}

abstract final class AppOpacities {
  static const double disabled = 0.38;
}

/// Raw numbers only — composed styles live in [AppTextStyles].
abstract final class AppType {
  static const String family = 'DM Sans';

  /// Money only. DM Sans ships no `tnum` and proportional digits, so a price
  /// column set in it does not align; this face is the reason money aligns.
  static const String numericFamily = 'Instrument Sans';

  /// Both faces ship inside this package, so every style needs the prefix.
  static const String package = 'design';

  static const double caption = 12;
  static const double meta = 13;
  static const double bodySmall = 14;

  /// 16, not 15 — the POS is read at arm's length.
  static const double body = 16;
  static const double bodyLarge = 18;
  static const double sub = 22;
  static const double heading = 28;
  static const double headingLarge = 36;
  static const double display = 56;

  /// Tracking in em, multiplied by the size at the point of use.
  static const double trackTight = -0.02;
  static const double trackLabel = 0.18;
}
