import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmptyMenu extends StatelessWidget {
  const EmptyMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenTablet.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.pos.menuEmpty,
              textAlign: TextAlign.center,
              style: AppTextStyles.tileTitle.r.copyWith(color: AppColors.ink),
            ),
            SizedBox(height: AppSpacing.s4.r),
            Text(
              t.pos.menuEmptyHint,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.r.copyWith(color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class MenuLoadFailed extends StatelessWidget {
  const MenuLoadFailed({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            t.pos.loadFailed,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.r.copyWith(color: AppColors.inkSoft),
          ),
          SizedBox(height: AppSpacing.s16.r),
          Button(
            label: t.common.retry,
            kind: ButtonKind.ghost,
            size: ButtonSize.small,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
