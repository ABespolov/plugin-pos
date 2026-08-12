import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pos/features/order/order_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleSettings.useDeviceLocale();
  await initialiseFirebase();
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

  static const Size _designSize = Size(834, 1194);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS',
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
      home: const OrderScreen(),
    );
  }
}
