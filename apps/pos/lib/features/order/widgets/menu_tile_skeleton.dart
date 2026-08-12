import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pos/features/order/widgets/menu_tile.dart';

class MenuTileSkeleton extends StatelessWidget {
  const MenuTileSkeleton({super.key});

  static const double _barHeight = 12;

  Widget _bar(int flex) {
    return Expanded(
      flex: flex,
      child: Container(
        height: _barHeight.r,
        decoration: BoxDecoration(
          color: AppColors.surfaceTint,
          borderRadius: BorderRadius.circular(AppRadii.small.r),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MenuTile.height.r,
      padding: EdgeInsets.all(AppSpacing.insetSurface.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.large.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          _bar(3),
          SizedBox(width: AppSpacing.s12.r),
          _bar(1),
        ],
      ),
    );
  }
}
