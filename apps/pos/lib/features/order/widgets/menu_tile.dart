import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MenuTile extends StatelessWidget {
  const MenuTile({
    required this.name,
    required this.price,
    required this.isAvailable,
    super.key,
    this.hasLiveEdge = false,
    this.isArriving = false,
    this.soldOutLabel = 'Sold out',
    this.onPressed,
  });

  static const double height = 84;
  static const int _nameLines = 2;
  static const double _arrivalRise = 4;

  final String name;
  final String price;
  final bool isAvailable;
  final bool hasLiveEdge;

  /// An item the manager just created rises into place instead of blinking
  /// into existence.
  final bool isArriving;

  final String soldOutLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: isArriving ? 0 : 1, end: 1),
      duration: AppMotion.ui,
      curve: AppMotion.easeOut,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, (1 - progress) * _arrivalRise.r),
          child: child,
        ),
      ),
      child: _tile(),
    );
  }

  Widget _tile() {
    final radius = BorderRadius.circular(AppRadii.large.r);

    return Pressable(
      borderRadius: radius,
      onPressed: isAvailable ? onPressed : null,
      semanticLabel: name,
      builder: (context, isHovered) => ClipRRect(
        borderRadius: radius,
        child: AnimatedContainer(
          duration: AppMotion.ui,
          curve: AppMotion.easeOut,
          height: height.r,
          padding: EdgeInsets.all(AppSpacing.insetSurface.r),
          decoration: BoxDecoration(
            color: switch ((isAvailable, isHovered)) {
              (false, _) => AppColors.surfaceTint,
              (true, true) => AppColors.surfaceHover,
              (true, false) => AppColors.surface,
            },
            borderRadius: radius,
            border: Border.all(color: AppColors.line),
          ),
          child: Stack(
            children: [
              Center(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: _nameLines,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.tileTitle.r.copyWith(
                          color: isAvailable
                              ? AppColors.ink
                              : AppColors.inkSoft,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.s12.r),
                    if (isAvailable)
                      Money(
                        price,
                        size: MoneySize.small,
                        color: AppColors.inkSoft,
                      )
                    else
                      Tag(soldOutLabel, tone: TagTone.blocked),
                  ],
                ),
              ),
              if (hasLiveEdge) const LiveEdge(),
            ],
          ),
        ),
      ),
    );
  }
}
