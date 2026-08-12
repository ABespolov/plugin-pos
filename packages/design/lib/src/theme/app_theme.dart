import 'package:design/src/theme/tokens.dart';
import 'package:flutter/material.dart';

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    fontFamily: 'packages/${AppType.package}/${AppType.family}',

    scaffoldBackgroundColor: AppColors.paper,

    colorScheme: const ColorScheme.light(
      primary: AppColors.action,
      onPrimary: AppColors.onAction,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.blocked,
      onError: AppColors.onAction,
    ),

    // Material derives the wash from `primary` — near-black here, so ink on ink.
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.ink,
      selectionColor: AppColors.surfaceTint,
      selectionHandleColor: AppColors.ink,
    ),
  );
}
