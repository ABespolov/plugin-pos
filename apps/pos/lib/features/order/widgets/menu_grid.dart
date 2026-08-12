import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MenuGrid extends StatelessWidget {
  const MenuGrid({required this.tiles, super.key, this.padding});

  static const int _columns = 3;
  static const double _tileHeight = 84;

  final List<Widget> tiles;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      itemCount: tiles.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columns,
        mainAxisSpacing: AppSpacing.s12.r,
        crossAxisSpacing: AppSpacing.s12.r,
        mainAxisExtent: _tileHeight.r,
      ),
      itemBuilder: (context, index) => tiles[index],
    );
  }
}
