import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Every atom sizes itself with `.r`, which throws until ScreenUtil is
/// initialised — so a widget test hosts it the way an app does.
Widget scaled(Widget child, {Size designSize = const Size(390, 844)}) {
  return ScreenUtilInit(
    designSize: designSize,
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(home: Scaffold(body: child)),
  );
}
