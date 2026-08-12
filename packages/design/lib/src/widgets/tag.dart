import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum TagTone {
  quiet,
  ink,
  blocked,
  live;

  Color get background => switch (this) {
    .quiet => AppColors.surfaceTint,
    .ink => AppColors.ink,
    .blocked => AppColors.blockedSoft,
    .live => AppColors.live,
  };

  Color get foreground => switch (this) {
    .quiet => AppColors.inkSoft,
    .ink => AppColors.onAction,
    .blocked => AppColors.blocked,
    .live => AppColors.onLive,
  };
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.tone = TagTone.quiet});

  static const double _verticalPadding = 3;

  final String text;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.s8.r,
        vertical: _verticalPadding.r,
      ),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppRadii.pill.r),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: AppTextStyles.tag.r.copyWith(color: tone.foreground),
      ),
    );
  }
}
