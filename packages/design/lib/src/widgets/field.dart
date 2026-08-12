import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:design/src/widgets/label.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Field extends StatelessWidget {
  const Field({
    required this.label,
    required this.controller,
    super.key,
    this.focusNode,
    this.hintText,
    this.prefix,
    this.keyboardType,
    this.inputFormatters,
    this.errorText,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hintText;

  final String? prefix;

  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Label(label),
        SizedBox(height: AppSpacing.s8.r),
        AnimatedContainer(
          duration: AppMotion.ui,
          curve: AppMotion.easeOut,
          height: AppSizes.controlMedium.r,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.insetSurface.r),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.medium.r),
            border: Border.all(
              color: hasError ? AppColors.blocked : AppColors.lineStrong,
            ),
          ),
          child: Row(
            children: [
              if (prefix case final currency?) ...[
                Text(
                  currency,
                  style: AppTextStyles.body.r.copyWith(
                    color: AppColors.inkSoft,
                  ),
                ),
                SizedBox(width: AppSpacing.s4.r),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: keyboardType,
                  inputFormatters: inputFormatters,
                  onChanged: onChanged,
                  autocorrect: false,
                  cursorColor: AppColors.ink,
                  style: AppTextStyles.body.r.copyWith(color: AppColors.ink),
                  decoration: InputDecoration.collapsed(
                    hintText: hintText,
                    hintStyle: AppTextStyles.body.r.copyWith(
                      color: AppColors.inkFaint,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (errorText case final message?) ...[
          SizedBox(height: AppSpacing.s8.r),
          Text(
            message,
            style: AppTextStyles.bodySmall.r.copyWith(color: AppColors.blocked),
          ),
        ],
      ],
    );
  }
}
