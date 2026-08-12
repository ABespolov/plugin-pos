import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LiveEdge extends StatefulWidget {
  const LiveEdge({super.key});

  static const double _width = 3;
  static const double _holdFraction = 0.7;

  @override
  State<LiveEdge> createState() => _LiveEdgeState();
}

class _LiveEdgeState extends State<LiveEdge> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.live,
  );

  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(
      tween: ConstantTween<double>(1),
      weight: LiveEdge._holdFraction,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 0,
      ).chain(CurveTween(curve: AppMotion.easeOut)),
      weight: 1 - LiveEdge._holdFraction,
    ),
  ]).animate(_controller);

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edge = Container(width: LiveEdge._width.r, color: AppColors.live);

    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      // Held lit under reduced motion: a collapsed duration ends past the fade.
      child: MediaQuery.disableAnimationsOf(context)
          ? edge
          : FadeTransition(opacity: _opacity, child: edge),
    );
  }
}
