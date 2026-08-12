import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderSlab extends StatelessWidget {
  const OrderSlab({
    required this.rows,
    required this.lineCount,
    required this.total,
    required this.isExpanded,
    required this.visibleRows,
    super.key,
    this.hasHiddenNews = false,
    this.onToggleExpanded,
    this.onClear,
  });

  static const int restingRows = 3;

  // Thirteen, not the prototype's fourteen: fourteen was measured against a
  // canvas with no status bar, and on a real tablet it covers the chips.
  static const int maxOpenRows = 13;

  static const double _headHeight = 68;
  static const double _totalHeight = 108;
  static const double _iconSize = 20;

  // The list is a whole number of rows, or the scroll rests with one sliced in
  // half. The `+ 1` is the Rule, unscaled because `rule.dart` writes a raw 1.
  static double heightFor(int rows) =>
      _headHeight.r + AppSizes.orderRow.r * rows + 1 + _totalHeight.r;

  final List<Widget> rows;
  final int lineCount;
  final String total;
  final bool isExpanded;
  final int visibleRows;
  final bool hasHiddenNews;

  /// Null while every line is visible: the chevron is its own information scent.
  final VoidCallback? onToggleExpanded;

  /// Null while the ticket is empty. The head holds its height either way.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: Radius.circular(AppRadii.extraLarge.r),
    );

    return AnimatedContainer(
      duration: AppMotion.sheet,
      curve: AppMotion.easeOut,
      height: heightFor(visibleRows),
      decoration: BoxDecoration(
        borderRadius: radius,
        // The one shadow the system allows, and only while this is a sheet over
        // the menu rather than a panel beneath it.
        boxShadow: isExpanded ? AppShadows.sheet : null,
      ),
      child: Slab(
        isPadded: false,
        borderRadius: radius,
        child: ClipRRect(
          borderRadius: radius,
          child: Column(
            children: [
              _head(),
              Expanded(child: _lines()),
              const Rule(isOnSlab: true),
              _total(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _head() {
    return SizedBox(
      height: _headHeight.r,
      child: Row(
        children: [
          Expanded(child: onToggleExpanded == null ? _title() : _expander()),
          if (onClear != null)
            Padding(
              padding: EdgeInsets.only(right: AppSpacing.screenTablet.r),
              child: Button(
                label: t.pos.clear,
                kind: ButtonKind.onSlab,
                size: ButtonSize.small,
                onPressed: onClear,
              ),
            ),
        ],
      ),
    );
  }

  Widget _title() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenTablet.r),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Label(t.pos.title, tone: LabelTone.onSlab),
      ),
    );
  }

  Widget _expander() {
    return Pressable(
      borderRadius: BorderRadius.zero,
      onPressed: onToggleExpanded,
      semanticLabel: t.pos.title,
      builder: (context, isHovered) => AnimatedContainer(
        duration: AppMotion.ui,
        curve: AppMotion.easeOut,
        color: isHovered ? AppColors.onSlabHover : null,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenTablet.r),
        child: Row(
          children: [
            Label(t.pos.title, tone: LabelTone.onSlab),
            SizedBox(width: AppSpacing.s12.r),
            Text(
              '$lineCount',
              style: AppTextStyles.chip.r.copyWith(color: AppColors.onSlabSoft),
            ),
            SizedBox(width: AppSpacing.s12.r),
            Icon(
              isExpanded ? LucideIcons.chevron_down : LucideIcons.chevron_up,
              size: _iconSize.r,
              color: AppColors.onSlab,
            ),
            if (hasHiddenNews) ...[
              SizedBox(width: AppSpacing.s8.r),
              const LiveDot(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _lines() {
    if (rows.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenTablet.r),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            t.pos.orderEmpty,
            style: AppTextStyles.body.r.copyWith(color: AppColors.onSlabSoft),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: isExpanded
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      child: Column(children: rows),
    );
  }

  Widget _total() {
    return Container(
      height: _totalHeight.r,
      // Baseline alignment parks the group at the top of the block; the padding
      // is what centres it.
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.screenTablet.r,
        vertical: AppSpacing.s20.r,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Label(t.pos.total, tone: LabelTone.onSlab),
          Money(total, size: MoneySize.display, color: AppColors.onSlab),
        ],
      ),
    );
  }
}
