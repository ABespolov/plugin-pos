import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ItemGroup extends StatelessWidget {
  const ItemGroup({required this.category, required this.rows, super.key});

  final String category;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.s24.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.insetSurface.r,
              bottom: AppSpacing.s8.r,
            ),
            child: Label(category),
          ),
          AppCard(
            isPadded: false,
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0) Rule(indent: AppSpacing.insetSurface.r),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
