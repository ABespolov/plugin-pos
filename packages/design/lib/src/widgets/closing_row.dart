import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';

class ClosingRow extends StatelessWidget {
  const ClosingRow({
    required this.child,
    required this.isLeaving,
    super.key,
  });

  final Widget child;
  /// The caller keeps the row mounted for [AppMotion.ui], then drops it.
  final bool isLeaving;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.ui,
      curve: AppMotion.easeOut,
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        duration: AppMotion.ui,
        curve: AppMotion.easeOut,
        opacity: isLeaving ? 0 : 1,
        child: isLeaving
            ? const SizedBox(width: double.infinity)
            : child,
      ),
    );
  }
}
