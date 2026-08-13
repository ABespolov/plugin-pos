import 'dart:async';

import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:manager/features/menu/item_sheet.dart';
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
        // The 40 under the button is already the home indicator's room — the
        // prototype draws the indicator over the screen, not above it.
        bottom: false,
        child: ref
            .watch(menuProvider)
            .when(
              // A provider Riverpod is retrying is loading and holds its error;
              // without this the dead listener renders as a screen that loads.
              skipLoadingOnReload: true,
              loading: () => const SizedBox.expand(),
              error: (error, stack) =>
                  _LoadFailed(onRetry: () => ref.invalidate(uidProvider)),
              data: (items) => _Menu(items: items),
            ),
      ),
    );
  }
}

class _Menu extends ConsumerStatefulWidget {
  const _Menu({required this.items});

  final List<MenuItem> items;

  @override
  ConsumerState<_Menu> createState() => _MenuState();
}

class _MenuState extends ConsumerState<_Menu> {
  final Set<String> _leaving = {};

  // Not in build(), which runs again on every step of a delete.
  late MenuBoard _board;

  @override
  void initState() {
    super.initState();
    _board = MenuBoard.of(widget.items);
  }

  @override
  void didUpdateWidget(_Menu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items != oldWidget.items) {
      _board = MenuBoard.of(widget.items);
    }
  }

  Future<void> _openSheet(MenuItem? item) async {
    // Read before the sheet, not after: this screen can be gone by the time it
    // closes, and a confirmed delete still has to be written.
    final edits = ref.read(menuEditsProvider.notifier);
    final result = await Sheet.show<ItemSheetResult>(
      context,
      builder: (context) => ItemSheet(menu: widget.items, item: item),
    );

    switch (result) {
      case SaveItem(:final id, :final name, :final price, :final category):
        unawaited(
          edits.submit(id: id, name: name, price: price, category: category),
        );
      case DeleteItem():
        if (item case final existing?) {
          await _closeRowThenDelete(edits, existing.id);
        }
      case null:
        break;
    }
  }

  /// The sheet leaves, then the row closes, then the delete goes — a row that
  /// left before the write would come back when the snapshot did.
  Future<void> _closeRowThenDelete(MenuEdits edits, String id) async {
    await Future<void>.delayed(AppMotion.ui);
    if (mounted) setState(() => _leaving.add(id));
    await Future<void>.delayed(AppMotion.ui);

    await edits.remove(id);
    if (!mounted) return;
    setState(() => _leaving.remove(id));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(board: _board),
        Expanded(
          child: _board.isEmpty
              ? const _EmptyMenu()
              : _Groups(
                  groups: _board.groups,
                  leaving: _leaving,
                  onOpen: _openSheet,
                ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenPhone.r,
            AppSpacing.s16.r,
            AppSpacing.screenPhone.r,
            AppSpacing.s40.r,
          ),
          child: Button(
            label: t.manager.newItem,
            icon: LucideIcons.plus,
            isFullWidth: true,
            onPressed: () => unawaited(_openSheet(null)),
          ),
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
  const _Groups({
    required this.groups,
    required this.leaving,
    required this.onOpen,
  });

  final List<MenuGroup> groups;
  final Set<String> leaving;
  final ValueChanged<MenuItem> onOpen;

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
                  isLeaving: leaving.contains(item.id),
                  onOpen: () => onOpen(item),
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
