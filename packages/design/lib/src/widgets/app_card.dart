import 'package:design/src/theme/tokens.dart';
import 'package:design/src/widgets/live_edge.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.isPadded = true,
    this.hasLiveEdge = false,
  });

  final Widget child;
  final bool isPadded;

  final bool hasLiveEdge;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.large.r);

    return ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: radius,
          border: Border.all(color: AppColors.line),
        ),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(isPadded ? AppSpacing.insetSurface.r : 0),
              child: child,
            ),
            if (hasLiveEdge) const LiveEdge(),
          ],
        ),
      ),
    );
  }
}
