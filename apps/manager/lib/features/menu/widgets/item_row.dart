import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ItemRow extends StatelessWidget {
  const ItemRow({
    required this.name,
    required this.price,
    required this.isAvailable,
    super.key,
    this.isLeaving = false,
    this.onOpen,
    this.onToggleAvailability,
  });

  static const double _priceColumn = 64;
  static const double _chevronSize = 18;

  final String name;
  final String price;
  final bool isAvailable;
  final bool isLeaving;
  final VoidCallback? onOpen;
  final VoidCallback? onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    // Pressable reads a null callback as disabled and greys its child; a row
    // with nowhere to open is inert, not disabled. POS-002 deletes this branch.
    return ClosingRow(
      isLeaving: isLeaving,
      child: onOpen == null
          ? _row(isHovered: false)
          : Pressable(
              borderRadius: BorderRadius.zero,
              onPressed: isLeaving ? null : onOpen,
              semanticLabel: name,
              builder: (context, isHovered) => _row(isHovered: isHovered),
            ),
    );
  }

  Widget _row({required bool isHovered}) => AnimatedContainer(
    duration: AppMotion.ui,
    curve: AppMotion.easeOut,
    height: AppSizes.orderRow.r,
    padding: EdgeInsets.symmetric(horizontal: AppSpacing.insetSurface.r),
    color: isHovered ? AppColors.surfaceHover : AppColors.surface,
    child: Row(
      children: [
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.rowTitle.r.copyWith(color: AppColors.ink),
          ),
        ),
        SizedBox(width: AppSpacing.s12.r),
        Money(
          price,
          size: MoneySize.small,
          color: AppColors.inkSoft,
          width: _priceColumn.r,
        ),
        SizedBox(width: AppSpacing.s12.r),
        Toggle(
          isOn: isAvailable,
          isBlockedWhenOff: true,
          onChanged: onToggleAvailability,
          semanticLabel: '$name available',
        ),
        if (onOpen != null) ...[
          SizedBox(width: AppSpacing.s12.r),
          Icon(
            LucideIcons.chevron_right,
            size: _chevronSize.r,
            color: AppColors.inkFaint,
          ),
        ],
      ],
    ),
  );
}
