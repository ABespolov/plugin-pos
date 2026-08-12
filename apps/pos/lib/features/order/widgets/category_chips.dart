import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    required this.categories,
    required this.selected,
    required this.unread,
    required this.onSelect,
    super.key,
  });

  final List<MenuCategory> categories;
  final MenuCategory? selected;
  final Set<MenuCategory> unread;
  final ValueChanged<MenuCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenTablet.r,
        AppSpacing.s40.r,
        AppSpacing.screenTablet.r,
        AppSpacing.s16.r,
      ),
      child: SizedBox(
        height: AppSizes.controlMedium.r,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (context, index) =>
              SizedBox(width: AppSpacing.s8.r),
          itemBuilder: (context, index) {
            final category = categories[index];
            return AppChip(
              label: category.label,
              size: AppChipSize.large,
              isSelected: category == selected,
              hasLiveDot: category != selected && unread.contains(category),
              onPressed: () => onSelect(category),
            );
          },
        ),
      ),
    );
  }
}
