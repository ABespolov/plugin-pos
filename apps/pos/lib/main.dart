import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  LocaleSettings.useDeviceLocale();
  runApp(
    ProviderScope(
      child: TranslationProvider(
        child: DevicePreview(
          enabled: !kReleaseMode,
          builder: (context) => const PosApp(),
        ),
      ),
    ),
  );
}

class PosApp extends StatelessWidget {
  const PosApp({super.key});

  /// iPad Pro 11" (M4) portrait — the device `../plugin-design` draws against.
  /// Portrait because the POS lives on a counter stand, with the order slab
  /// anchored under the thumb. Sizes scale against this; layout structure still
  /// switches on real breakpoints.
  static const Size _designSize = Size(834, 1194);

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: _designSize,
      minTextAdapt: true,
      builder: (context, child) => MaterialApp(
        title: 'POS',
        debugShowCheckedModeBanner: false,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        theme: appTheme(),
        home: const _Placeholder(),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.pos.title)),
      body: Center(child: Text(t.pos.orderEmpty)),
    );
  }
}
