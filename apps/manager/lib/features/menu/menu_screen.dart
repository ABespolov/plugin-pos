import 'dart:async';

import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:manager/features/menu/providers/menu_edits.dart';
import 'package:manager/features/menu/widgets/item_group.dart';
import 'package:manager/features/menu/widgets/item_row.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: ref
            .watch(menuProvider)
            .when(
              // A provider Riverpod is retrying is loading and holds its error;
              // without this the dead listener renders as a screen that loads.
              skipLoadingOnReload: true,
              loading: () => const SizedBox.expand(),
              error: (error, stack) =>
                  _LoadFailed(onRetry: () => ref.invalidate(uidProvider)),
              // Derived here rather than in a provider over menuProvider:
              // AsyncValue.whenData drops the error a retrying provider carries.
              data: (items) => _Menu(board: MenuBoard.of(items)),
            ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.board});

  final MenuBoard board;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(board: board),
        Expanded(
          child: board.isEmpty
              ? const _EmptyMenu()
              : _Groups(groups: board.groups),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.board});

  final MenuBoard board;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPhone.r,
        vertical: AppSpacing.s16.r,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                board.isEmpty
                    ? t.manager.noItems
                    : t.manager.itemCount(n: board.itemCount),
                style: AppTextStyles.bodyStrong.r.copyWith(
                  color: AppColors.ink,
                ),
              ),
              if (board.soldOutCount > 0) ...[
                SizedBox(width: AppSpacing.s8.r),
                Tag(
                  t.manager.soldOutCount(count: board.soldOutCount),
                  tone: TagTone.blocked,
                ),
              ],
            ],
          ),
          if (!board.isEmpty) ...[
            SizedBox(height: AppSpacing.s4.r),
            Text(
              t.manager.livePromise,
              style: AppTextStyles.bodySmall.r.copyWith(
                color: AppColors.inkSoft,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Groups extends ConsumerWidget {
  const _Groups({required this.groups});

  final List<MenuGroup> groups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPhone.r),
      children: [
        for (final group in groups)
          ItemGroup(
            category: group.category.label,
            rows: [
              for (final item in group.items)
                ItemRow(
                  key: ValueKey(item.id),
                  name: item.name,
                  price: formatMoney(item.price),
                  isAvailable: item.available,
                  onToggleAvailability: () => unawaited(
                    ref.read(menuEditsProvider.notifier).setAvailability(item),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _EmptyMenu extends StatelessWidget {
  const _EmptyMenu();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenPhone.r,
          0,
          AppSpacing.screenPhone.r,
          AppSpacing.s48.r,
        ),
        child: Text(
          t.manager.emptyHint,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.r.copyWith(
            color: AppColors.inkSoft,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            t.manager.loadFailed,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.r.copyWith(color: AppColors.inkSoft),
          ),
          SizedBox(height: AppSpacing.s16.r),
          Button(
            label: t.common.retry,
            kind: ButtonKind.ghost,
            size: ButtonSize.small,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
