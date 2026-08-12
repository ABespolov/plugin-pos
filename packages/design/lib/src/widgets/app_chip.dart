import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:design/src/widgets/live_dot.dart';
import 'package:design/src/widgets/pressable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum AppChipSize {
  medium,
  large;

  double get height => switch (this) {
    .medium => AppSizes.controlSmall.r,
    .large => AppSizes.controlMedium.r,
  };
}

class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    super.key,
    this.isSelected = false,
    this.size = AppChipSize.medium,
    this.hasLiveDot = false,
    this.onPressed,
  });

  static const double _horizontalPadding = 20;

  final String label;
  final bool isSelected;
  final AppChipSize size;

  final bool hasLiveDot;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.pill.r);
    final foreground = isSelected ? AppColors.onAction : AppColors.ink;

    return Pressable(
      borderRadius: radius,
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, isHovered) => AnimatedContainer(
        duration: AppMotion.ui,
        curve: AppMotion.easeOut,
        height: size.height,
        padding: EdgeInsets.symmetric(horizontal: _horizontalPadding.r),
        decoration: BoxDecoration(
          color: switch ((isSelected, isHovered)) {
            (true, _) => AppColors.ink,
            (false, true) => AppColors.surfaceHover,
            (false, false) => AppColors.surfaceTint,
          },
          borderRadius: radius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              style: AppTextStyles.chip.r.copyWith(color: foreground),
            ),
            if (hasLiveDot) ...[
              SizedBox(width: AppSpacing.s4.r),
              LiveDot(hasRing: !isSelected),
            ],
          ],
        ),
      ),
    );
  }
}
