import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveDot extends StatelessWidget {
  const LiveDot({super.key, this.hasRing = false});

  static const double _size = 8;

  final bool hasRing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size.r,
      height: _size.r,
      decoration: BoxDecoration(
        color: AppColors.live,
        shape: BoxShape.circle,
        border: hasRing ? Border.all(color: AppColors.ink) : null,
      ),
    );
  }
}
