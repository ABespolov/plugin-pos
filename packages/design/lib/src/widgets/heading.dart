import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';

enum HeadingSize {
  sub,
  heading;

  TextStyle get textStyle => switch (this) {
    .sub => AppTextStyles.subheading.r,
    .heading => AppTextStyles.heading.r,
  };
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.size = HeadingSize.heading});

  final String text;
  final HeadingSize size;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: size.textStyle.copyWith(color: AppColors.ink));
  }
}
