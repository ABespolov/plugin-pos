import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderLine extends StatefulWidget {
  const OrderLine({
    required this.name,
    required this.quantity,
    required this.lineTotal,
    super.key,
    this.note,
    this.noteTone = TagTone.blocked,
    this.isStopped = false,
    this.hasLiveEdge = false,
    this.isLeaving = false,
    this.emphasisCount = 0,
    this.removeLabel = 'Remove',
    this.onDecrement,
    this.onIncrement,
    this.onRemove,
  });

  static const double _moneyColumn = 88;

  final String name;
  final int quantity;
  final String lineTotal;
  final String? note;
  final TagTone noteTone;
  final bool isStopped;
  final bool hasLiveEdge;
  final bool isLeaving;

  /// A counter, not a flag: a repeat tap must read as a second event.
  final int emphasisCount;

  final String removeLabel;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final VoidCallback? onRemove;

  @override
  State<OrderLine> createState() => _OrderLineState();
}

class _OrderLineState extends State<OrderLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _emphasis = AnimationController(
    vsync: this,
    duration: AppMotion.emphasis,
    value: 1,
  );

  @override
  void didUpdateWidget(OrderLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.emphasisCount != oldWidget.emphasisCount) {
      _emphasis.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _emphasis.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClosingRow(
      isLeaving: widget.isLeaving,
      child: SizedBox(
        height: AppSizes.orderRow.r,
        child: Stack(
          children: [
            FadeTransition(
              opacity: Tween<double>(begin: 1, end: 0).animate(_emphasis),
              child: const ColoredBox(
                color: AppColors.onSlabHover,
                child: SizedBox.expand(),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenTablet.r,
              ),
              child: Row(
                children: [
                  Expanded(child: _nameAndNote()),
                  SizedBox(width: AppSpacing.s16.r),
                  if (widget.isStopped)
                    Button(
                      label: widget.removeLabel,
                      kind: ButtonKind.onSlab,
                      onPressed: widget.onRemove,
                    )
                  else
                    AppStepper(
                      value: widget.quantity,
                      isOnSlab: true,
                      semanticLabel: widget.name,
                      onDecrement: widget.onDecrement,
                      onIncrement: widget.onIncrement,
                    ),
                  SizedBox(width: AppSpacing.s16.r),
                  Money(
                    widget.lineTotal,
                    color: AppColors.onSlab,
                    width: OrderLine._moneyColumn.r,
                  ),
                ],
              ),
            ),
            if (widget.hasLiveEdge) const LiveEdge(),
          ],
        ),
      ),
    );
  }

  Widget _nameAndNote() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.rowTitle.r.copyWith(color: AppColors.onSlab),
        ),
        if (widget.note case final text?) ...[
          SizedBox(height: AppSpacing.s4.r),
          Tag(text, tone: widget.noteTone),
        ],
      ],
    );
  }
}
