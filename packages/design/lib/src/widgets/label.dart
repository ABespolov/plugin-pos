import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';

enum LabelTone {
  soft,
  ink,
  onSlab;

  Color get color => switch (this) {
    .soft => AppColors.inkSoft,
    .ink => AppColors.ink,
    .onSlab => AppColors.onSlabSoft,
  };
}

class Label extends StatelessWidget {
  const Label(this.text, {super.key, this.tone = LabelTone.soft});

  final String text;
  final LabelTone tone;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.label.r.copyWith(color: tone.color),
    );
  }
}
