import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:flutter/material.dart';

/// Widgets read `AppColors.*` / `AppTextStyles.*` directly; this maps the same
/// tokens onto the Material widgets we don't own. Sizes stay raw — the theme is
/// built before ScreenUtil init, so `.sp` belongs at the use site.
ThemeData appTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    // AppColors.live is absent on purpose: at 1.4:1 on paper, any Material
    // widget that took it as a role colour would put it there.
    primary: AppColors.action,
    onPrimary: AppColors.onAction,
    primaryContainer: AppColors.surfaceTint,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.action,
    onSecondary: AppColors.onAction,
    secondaryContainer: AppColors.surfaceTint,
    onSecondaryContainer: AppColors.ink,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkSoft,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.paper,
    surfaceContainerHigh: AppColors.surfaceTint,
    surfaceContainerHighest: AppColors.surfaceTint,
    outline: AppColors.lineStrong,
    outlineVariant: AppColors.line,
    error: AppColors.blocked,
    onError: AppColors.onAction,
    errorContainer: AppColors.blockedSoft,
    onErrorContainer: AppColors.blocked,
    shadow: AppColors.ink,
    scrim: AppColors.ink,
    inverseSurface: AppColors.slab,
    onInverseSurface: AppColors.onSlab,
    inversePrimary: AppColors.onSlab,
  );

  final textTheme = TextTheme(
    displayLarge: AppTextStyles.display,
    displayMedium: AppTextStyles.headingLarge,
    displaySmall: AppTextStyles.heading,
    headlineLarge: AppTextStyles.headingLarge,
    headlineMedium: AppTextStyles.heading,
    headlineSmall: AppTextStyles.subheading,
    titleLarge: AppTextStyles.heading,
    titleMedium: AppTextStyles.subheading,
    titleSmall: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: AppTextStyles.bodyLarge,
    bodyMedium: AppTextStyles.body,
    bodySmall: AppTextStyles.bodySmall,
    labelLarge: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
    labelMedium: AppTextStyles.meta,
    labelSmall: AppTextStyles.caption,
  ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'packages/${AppType.package}/${AppType.family}',
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: AppColors.paper,
    canvasColor: AppColors.paper,

    // The press state is a named colour and a scale; a ripple over it is a
    // second answer to the same question.
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,

    // Material 3 tints every surface by elevation, which turns the flat tokens
    // into a gradient of near-whites.
    cardTheme: CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.large),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.subheading.copyWith(color: AppColors.ink),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalBarrierColor: AppColors.scrim,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.extraLarge),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      barrierColor: AppColors.scrim,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.extraLarge),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
  );
}
