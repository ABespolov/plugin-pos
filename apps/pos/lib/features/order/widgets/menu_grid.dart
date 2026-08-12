import 'package:design/design.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pos/features/order/widgets/menu_tile.dart';

class MenuGrid extends StatelessWidget {
  const MenuGrid({required this.tiles, super.key});

  static const int _columns = 3;

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenTablet.r),
      itemCount: tiles.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columns,
        mainAxisSpacing: AppSpacing.s12.r,
        crossAxisSpacing: AppSpacing.s12.r,
        mainAxisExtent: MenuTile.height.r,
      ),
      itemBuilder: (context, index) => tiles[index],
    );
  }
}
