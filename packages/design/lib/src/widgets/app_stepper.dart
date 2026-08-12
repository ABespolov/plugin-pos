import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:design/src/widgets/pressable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppStepper extends StatelessWidget {
  const AppStepper({
    required this.value,
    super.key,
    this.onDecrement,
    this.onIncrement,
    this.isOnSlab = false,
    this.semanticLabel = 'quantity',
  });

  static const double _valueWidth = 28;
  static const double _iconSize = 20;

  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final bool isOnSlab;
  final String semanticLabel;

  Color get _foreground => isOnSlab ? AppColors.onSlab : AppColors.ink;
  Color get _borderColor => isOnSlab ? AppColors.onSlabLine : AppColors.lineStrong;

  Color? _hoverColor({required bool isHovered}) => switch ((isHovered, isOnSlab)) {
    (false, _) => null,
    (true, true) => AppColors.onSlabHover,
    (true, false) => AppColors.surfaceHover,
  };

  Widget _step(IconData icon, VoidCallback? onPressed, String action) {
    final radius = BorderRadius.circular(AppRadii.medium.r);

    return Pressable(
      borderRadius: radius,
      onPressed: onPressed,
      semanticLabel: '$action $semanticLabel',
      builder: (context, isHovered) => AnimatedContainer(
        duration: AppMotion.ui,
        curve: AppMotion.easeOut,
        width: AppSizes.controlMedium.r,
        height: AppSizes.controlMedium.r,
        decoration: BoxDecoration(
          color: _hoverColor(isHovered: isHovered),
          borderRadius: radius,
          border: Border.all(color: _borderColor),
        ),
        child: Icon(icon, size: _iconSize.r, color: _foreground),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _step(LucideIcons.minus, onDecrement, 'Decrease'),
        SizedBox(width: AppSpacing.s8.r),
        SizedBox(
          width: _valueWidth.r,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyStrong.r.copyWith(color: _foreground),
          ),
        ),
        SizedBox(width: AppSpacing.s8.r),
        _step(LucideIcons.plus, onIncrement, 'Increase'),
      ],
    );
  }
}
