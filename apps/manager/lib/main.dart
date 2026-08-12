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
          builder: (context) => const ManagerApp(),
        ),
      ),
    ),
  );
}

class ManagerApp extends StatelessWidget {
  const ManagerApp({super.key});

  static const Size _designSize = Size(390, 844);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Manager',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      theme: appTheme(),
      // ScreenUtilInit sits INSIDE appBuilder, or it scales against the host
      // window rather than the device being previewed.
      builder: (context, child) => DevicePreview.appBuilder(
        context,
        ScreenUtilInit(
          designSize: _designSize,
          minTextAdapt: true,
          builder: (context, _) => child!,
        ),
      ),
      home: const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.manager.title)),
      body: Center(child: Text(t.manager.newItem)),
    );
  }
}
