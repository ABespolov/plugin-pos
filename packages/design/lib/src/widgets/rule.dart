import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';

class Rule extends StatelessWidget {
  const Rule({super.key, this.isOnSlab = false, this.indent = 0});

  final bool isOnSlab;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsets.only(left: indent),
      color: isOnSlab ? AppColors.onSlabLine : AppColors.line,
    );
  }
}
