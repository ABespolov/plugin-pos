import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';

class ClosingRow extends StatelessWidget {
  const ClosingRow({required this.child, required this.isLeaving, super.key});

  final Widget child;

  /// The caller keeps the row mounted for [AppMotion.ui], then drops it.
  final bool isLeaving;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: isLeaving ? 0 : 1),
      duration: AppMotion.ui,
      curve: AppMotion.easeOut,
      child: child,
      builder: (context, factor, child) => ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: factor,
          child: Opacity(
            opacity: factor,
            child: IgnorePointer(ignoring: isLeaving, child: child),
          ),
        ),
      ),
    );
  }
}
