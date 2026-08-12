import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Slab extends StatelessWidget {
  const Slab({
    required this.child,
    super.key,
    this.isPadded = true,
    this.borderRadius,
  });

  final Widget child;
  final bool isPadded;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.slab,
        borderRadius: borderRadius ?? BorderRadius.circular(AppRadii.extraLarge.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(isPadded ? AppSpacing.s20.r : 0),
        child: child,
      ),
    );
  }
}
