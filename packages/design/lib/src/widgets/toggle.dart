import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Toggle extends StatelessWidget {
  const Toggle({
    required this.isOn,
    super.key,
    this.isBlockedWhenOff = false,
    this.onChanged,
    this.semanticLabel,
  });

  static const double _width = 52;
  static const double _height = 32;
  static const double _knob = 26;
  static const double _inset = 3;

  final bool isOn;
  final bool isBlockedWhenOff;
  final VoidCallback? onChanged;
  final String? semanticLabel;

  Color get _trackColor => switch ((isOn, isBlockedWhenOff)) {
    (true, true) => AppColors.inkFaint,
    (true, false) => AppColors.ink,
    (false, true) => AppColors.blocked,
    (false, false) => AppColors.lineStrong,
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: isOn,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged,
        child: AnimatedContainer(
          duration: AppMotion.ui,
          curve: AppMotion.easeOut,
          width: _width.r,
          height: _height.r,
          padding: EdgeInsets.all(_inset.r),
          decoration: BoxDecoration(
            color: _trackColor,
            borderRadius: BorderRadius.circular(AppRadii.pill.r),
          ),
          child: AnimatedAlign(
            duration: AppMotion.ui,
            curve: AppMotion.easeOut,
            alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: _knob.r,
              height: _knob.r,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
