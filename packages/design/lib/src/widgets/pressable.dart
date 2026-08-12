import 'package:design/src/theme/tokens.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef PressableBuilder = Widget Function(BuildContext context, bool isHovered);

class Pressable extends StatefulWidget {
  const Pressable({
    required this.builder,
    required this.borderRadius,
    super.key,
    this.onPressed,
    this.semanticLabel,
  });

  final PressableBuilder builder;
  final BorderRadius borderRadius;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _isHovered = false;
  bool _isPressed = false;
  bool _isFocused = false;

  void _setPressed(bool value) {
    if (_isPressed != value) setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: isEnabled,
        mouseCursor: isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (value) => setState(() => _isHovered = value),
        onShowFocusHighlight: (value) => setState(() => _isFocused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          onTapDown: isEnabled ? (_) => _setPressed(true) : null,
          onTapUp: isEnabled ? (_) => _setPressed(false) : null,
          onTapCancel: isEnabled ? () => _setPressed(false) : null,
          child: AnimatedScale(
            scale: _isPressed ? AppMotion.pressScale : 1,
            duration: AppMotion.ui,
            curve: AppMotion.easeOut,
            child: CustomPaint(
              foregroundPainter: _isFocused
                  ? _FocusRing(borderRadius: widget.borderRadius)
                  : null,
              child: Opacity(
                opacity: isEnabled ? 1 : AppOpacities.disabled,
                child: widget.builder(context, _isHovered && isEnabled),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints outside its bounds — an ancestor clip removes the ring, not trims it.
class _FocusRing extends CustomPainter {
  const _FocusRing({required this.borderRadius});

  static const double _width = 2;
  static const double _offset = 2;

  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      borderRadius.toRRect(Offset.zero & size).inflate(_offset.r + _width.r / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _width.r
        ..color = AppColors.focus,
    );
  }

  @override
  bool shouldRepaint(_FocusRing oldDelegate) =>
      oldDelegate.borderRadius != borderRadius;
}
