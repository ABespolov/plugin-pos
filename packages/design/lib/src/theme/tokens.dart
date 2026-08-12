
import 'package:flutter/widgets.dart';

abstract final class AppColors {
  static const Color paper = Color(0xFFF7F7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFF0EFED);
  static const Color slab = Color(0xFF0A0A0A);

  static const Color ink = Color(0xFF0A0A0A);
  static const Color inkSoft = Color(0xFF6B6B6B);

  /// Decorative only — never readable copy.
  static const Color inkFaint = Color(0xFFA2A29E);
  static const Color line = Color(0xFFE2E2E0);
  static const Color lineStrong = Color(0xFFCFCFCB);

  static const Color onSlab = Color(0xFFFFFFFF);
  static const Color onSlabSoft = Color(0xA3FFFFFF);
  static const Color onSlabLine = Color(0x24FFFFFF);

  static const Color action = ink;
  static const Color actionPress = Color(0xFF333333);
  static const Color onAction = Color(0xFFFFFFFF);

  /// 1.4:1 on paper — there it may only be a mark, never text.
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

  static const double screenTablet = 32;
  static const double screenPhone = 16;

  static const double insetSurface = 16;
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

  static const double orderRow = 64;
}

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

abstract final class AppType {
  static const String family = 'DM Sans';

  static const String numericFamily = 'Instrument Sans';

  static const String package = 'design';

  static const double caption = 12;
  static const double meta = 13;
  static const double bodySmall = 14;

  static const double body = 16;
  static const double bodyLarge = 18;
  static const double sub = 22;
  static const double heading = 28;
  static const double headingLarge = 36;
  static const double display = 56;

  static const double trackTight = -0.02;
  static const double trackLabel = 0.18;
}
