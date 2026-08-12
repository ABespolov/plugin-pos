import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:design/src/widgets/pressable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ButtonKind {
  slab,
  ghost,
  blocked,
  onSlab;

  Color? get background => switch (this) {
    .slab => AppColors.action,
    .ghost || .onSlab => null,
    .blocked => AppColors.blockedSoft,
  };

  Color get foreground => switch (this) {
    .slab => AppColors.onAction,
    .ghost => AppColors.inkSoft,
    .blocked => AppColors.blocked,
    .onSlab => AppColors.onSlab,
  };

  Color? get borderColor => switch (this) {
    .onSlab => AppColors.onSlabLine,
    .slab || .ghost || .blocked => null,
  };

  Color? get _hoverBackground => switch (this) {
    .slab => AppColors.actionPress,
    .onSlab => AppColors.onSlabHover,
    .ghost || .blocked => null,
  };

  Color? backgroundWhen({required bool isHovered}) {
    if (!isHovered) return background;
    return _hoverBackground ?? background;
  }
}

enum ButtonSize {
  small,
  medium;

  double get height => switch (this) {
    .small => AppSizes.controlSmall.r,
    .medium => AppSizes.controlMedium.r,
  };

  double get horizontalPadding => switch (this) {
    .small => 14,
    .medium => 20,
  };

  double get iconSize => switch (this) {
    .small => 18,
    .medium => 20,
  };

  TextStyle get textStyle => switch (this) {
    .small => AppTextStyles.chip.r,
    .medium => AppTextStyles.button.r,
  };
}

class Button extends StatelessWidget {
  const Button({
    required this.label,
    super.key,
    this.kind = ButtonKind.slab,
    this.size = ButtonSize.medium,
    this.icon,
    this.isFullWidth = false,
    this.onPressed,
  });

  final String label;
  final ButtonKind kind;
  final ButtonSize size;
  final IconData? icon;
  final bool isFullWidth;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.medium.r);
    final border = kind.borderColor;

    return Pressable(
      borderRadius: radius,
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, isHovered) => AnimatedContainer(
        duration: AppMotion.ui,
        curve: AppMotion.easeOut,
        height: size.height,
        width: isFullWidth ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
        decoration: BoxDecoration(
          color: kind.backgroundWhen(isHovered: isHovered),
          borderRadius: radius,
          border: border == null ? null : Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon case final glyph?) ...[
              Icon(glyph, size: size.iconSize, color: kind.foreground),
              SizedBox(width: AppSpacing.s8.r),
            ],
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: size.textStyle.copyWith(color: kind.foreground),
            ),
          ],
        ),
      ),
    );
  }
}
