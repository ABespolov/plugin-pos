import 'package:design/src/theme/tokens.dart';
import 'package:design/src/widgets/button.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SheetHead extends StatelessWidget {
  const SheetHead({
    required this.action,
    super.key,
    this.onCancel,
    this.cancelLabel = 'Cancel',
  });

  final Widget action;
  final VoidCallback? onCancel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.controlMedium.r,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPhone.r),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Button(
            label: cancelLabel,
            kind: ButtonKind.ghost,
            size: ButtonSize.small,
            onPressed: onCancel,
          ),
          action,
        ],
      ),
    );
  }
}
