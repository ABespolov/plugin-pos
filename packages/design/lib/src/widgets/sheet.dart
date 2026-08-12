import 'package:design/src/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Sheet extends StatelessWidget {
  const Sheet({
    required this.child,
    super.key,
    this.hasHandle = true,
    this.isPadded = true,
  });

  static const double _handleWidth = 36;
  static const double _handleHeight = 4;

  // A getter, not a field: `.r` has to be read per build, or it keeps the scale
  // the first sheet was opened at.
  static EdgeInsets get _bodyPadding => EdgeInsets.fromLTRB(
    AppSpacing.screenPhone.r,
    AppSpacing.s24.r,
    AppSpacing.screenPhone.r,
    AppSpacing.s40.r,
  );

  /// Barrier-less: the sheet paints its own scrim, Flutter's would be a second.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        opaque: false,
        barrierDismissible: false,
        transitionDuration: AppMotion.sheet,
        reverseTransitionDuration: AppMotion.ui,
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
      ),
    );
  }

  final Widget child;

  final bool hasHandle;

  final bool isPadded;

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)!;
    final curved = route.animation!.drive(CurveTween(curve: AppMotion.easeOut));

    return Stack(
      children: [
        FadeTransition(
          opacity: curved,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: hasHandle ? () => Navigator.of(context).maybePop() : null,
            child: const ColoredBox(
              color: AppColors.scrim,
              child: SizedBox.expand(),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SlideTransition(
            position: curved.drive(
              Tween(begin: const Offset(0, 1), end: Offset.zero),
            ),
            child: Padding(
              // A Scaffold consumes the keyboard's inset for its own subtree,
              // which this route is not part of.
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadii.extraLarge.r),
                  ),
                  boxShadow: AppShadows.sheet,
                ),
                // A route of its own, so the app's Scaffold is not above it and
                // a TextField in the body has no Material to sit on.
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasHandle)
                        Padding(
                          padding: EdgeInsets.only(
                            top: AppSpacing.s8.r,
                            bottom: AppSpacing.s4.r,
                          ),
                          child: Container(
                            width: _handleWidth.r,
                            height: _handleHeight.r,
                            decoration: BoxDecoration(
                              color: AppColors.lineStrong,
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill.r,
                              ),
                            ),
                          ),
                        ),
                      // Flexible, or the body is laid out against the unbounded
                      // height a Column hands a non-flex child and cannot scroll.
                      Flexible(
                        child: Padding(
                          padding: isPadded ? _bodyPadding : EdgeInsets.zero,
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
