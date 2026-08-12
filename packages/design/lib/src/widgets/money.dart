import 'package:design/src/theme/text_styles.dart';
import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';

enum MoneySize {
  small,
  body,
  display;

  TextStyle get textStyle => switch (this) {
    .small => AppTextStyles.moneySmall.r,
    .body => AppTextStyles.money.r,
    .display => AppTextStyles.moneyDisplay.r,
  };
}

class Money extends StatelessWidget {
  const Money(
    this.value, {
    super.key,
    this.size = MoneySize.body,
    this.color,
    this.width,
  });

  final String value;
  final MoneySize size;
  final Color? color;

  final double? width;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      value,
      maxLines: 1,
      textAlign: width == null ? null : TextAlign.right,
      style: size.textStyle.copyWith(color: color ?? AppColors.ink),
    );

    return width == null ? text : SizedBox(width: width, child: text);
  }
}
