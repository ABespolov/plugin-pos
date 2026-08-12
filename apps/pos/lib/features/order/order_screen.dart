import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/order/domain/line_state.dart';
import 'package:pos/features/order/domain/menu_news.dart';
import 'package:pos/features/order/domain/ticket.dart';
import 'package:pos/features/order/providers/ticket_notifier.dart';
import 'package:pos/features/order/widgets/category_chips.dart';
import 'package:pos/features/order/widgets/menu_grid.dart';
import 'package:pos/features/order/widgets/menu_states.dart';
import 'package:pos/features/order/widgets/menu_tile.dart';
import 'package:pos/features/order/widgets/menu_tile_skeleton.dart';
import 'package:pos/features/order/widgets/order_line.dart';
import 'package:pos/features/order/widgets/order_slab.dart';

class OrderScreen extends ConsumerWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: ref
            .watch(menuProvider)
            .when(
              // A provider Riverpod is retrying is loading and holds its error;
              // without this the dead listener renders as a screen that loads.
              skipLoadingOnReload: true,
              loading: () => const _Order(),
              error: (error, stack) =>
                  MenuLoadFailed(onRetry: () => ref.invalidate(uidProvider)),
              data: (items) => _Order(items: items),
            ),
      ),
    );
  }
}

class _Order extends ConsumerStatefulWidget {
  const _Order({this.items});

  /// Null until the first snapshot lands.
  final List<MenuItem>? items;

  @override
  ConsumerState<_Order> createState() => _OrderState();
}

class _OrderState extends ConsumerState<_Order> {
  static const int _skeletons = 9;

  MenuNews _news = const MenuNews();
  Timer? _edges;

  /// A line still collapsing, holding the timer that takes it off the ticket —
  /// so ringing it up again is just cancelling that timer.
  final Map<String, Timer> _closing = {};
  final Map<String, int> _emphasis = {};

  late MenuBoard _board;
  late Map<String, MenuItem> _byId;

  MenuCategory? _selected;

  /// The rows captured when the sheet opened, and null while it is closed.
  int? _openRows;

  @override
  void initState() {
    super.initState();
    _derive();
  }

  @override
  void dispose() {
    for (final timer in _closing.values) {
      timer.cancel();
    }
    _edges?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(_Order oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items == oldWidget.items) return;

    _derive();
    _absorb(oldWidget.items);

    // A category that empties out loses the selection with it. Keeping it would
    // pull the screen back the moment the manager refills that category —
    // under the cashier's hand, mid-order.
    if (_board.groups.every((group) => group.category != _selected)) {
      _selected = _board.groups.firstOrNull?.category;
    }
  }

  /// The first snapshot is the shift starting, not news — otherwise a cold
  /// start lights up every tile in the café.
  void _absorb(List<MenuItem>? before) {
    final items = widget.items;
    if (before == null || items == null) return;

    final changes = diffMenu(before, items);
    if (changes.isEmpty) return;

    _news = _news.plus(changes);
    if (_openGroup?.category case final open?) _news = _news.markSeen(open);

    // Two seconds of quiet, or a tile remounted by a category switch replays
    // news from an hour ago: the edge fades from the frame it is built on.
    _edges?.cancel();
    _edges = Timer(
      AppMotion.live,
      () => setState(() => _news = _news.withoutEdges()),
    );
  }

  void _derive() {
    final items = widget.items ?? const <MenuItem>[];
    _board = MenuBoard.of(items);
    _byId = {for (final item in items) item.id: item};
  }

  MenuGroup? get _openGroup {
    for (final group in _board.groups) {
      if (group.category == _selected) return group;
    }
    return _board.groups.firstOrNull;
  }

  void _select(MenuCategory category) {
    setState(() {
      _selected = category;
      _news = _news.markSeen(category);
    });
  }

  void _add(MenuItem item) {
    final wasOnTicket = ref.read(ticketProvider).lineFor(item.id) != null;
    setState(() {
      _closing.remove(item.id)?.cancel();
      if (wasOnTicket) _emphasis[item.id] = (_emphasis[item.id] ?? 0) + 1;
    });
    ref.read(ticketProvider.notifier).add(item);
  }

  void _bump(TicketLine line, int delta) {
    if (line.quantity + delta < 1) {
      _close([line.itemId]);
      return;
    }
    ref.read(ticketProvider.notifier).bump(line.itemId, delta);
  }

  void _close(Iterable<String> itemIds) {
    setState(() {
      for (final itemId in itemIds) {
        _closing.remove(itemId)?.cancel();
        _closing[itemId] = Timer(AppMotion.ui, () => _drop(itemId));
      }
    });
  }

  void _drop(String itemId) {
    ref.read(ticketProvider.notifier).remove(itemId);
    setState(() {
      _closing.remove(itemId);
      _emphasis.remove(itemId);
      // Or a ticket that shrinks and grows back re-opens the sheet by itself.
      if (ref.read(ticketProvider).lines.length <= OrderSlab.restingRows) {
        _openRows = null;
      }
    });
  }

  void _toggleExpanded() {
    final lines = ref.read(ticketProvider).lines.length;
    setState(
      () => _openRows = _openRows == null
          ? min(lines, OrderSlab.maxOpenRows)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = _openGroup;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CategoryChips(
          categories: [for (final each in _board.groups) each.category],
          selected: group?.category,
          unread: _news.unseen,
          onSelect: _select,
        ),
        Expanded(child: _menu(group)),
        _slab(),
      ],
    );
  }

  Widget _menu(MenuGroup? group) {
    if (widget.items == null) {
      return MenuGrid(tiles: List.filled(_skeletons, const MenuTileSkeleton()));
    }
    if (group == null) return const EmptyMenu();

    return MenuGrid(
      tiles: [
        for (final item in group.items)
          MenuTile(
            key: ValueKey(item.id),
            name: item.name,
            price: formatMoney(item.price),
            isAvailable: item.available,
            hasLiveEdge: _news.changeFor(item.id) != null,
            isArriving: _news.changeFor(item.id)?.isNew ?? false,
            soldOutLabel: t.common.soldOut,
            onPressed: () => _add(item),
          ),
      ],
    );
  }

  Widget _slab() {
    final ticket = ref.watch(ticketProvider);
    final canExpand = ticket.lines.length > OrderSlab.restingRows;
    final openRows = canExpand ? _openRows : null;
    final shown = openRows == null
        ? ticket.lines.take(OrderSlab.restingRows).toList()
        : ticket.lines;

    return OrderSlab(
      lineCount: ticket.lines.length,
      total: formatMoney(ticket.total),
      isExpanded: openRows != null,
      visibleRows: openRows ?? OrderSlab.restingRows,
      hasHiddenNews:
          openRows == null &&
          ticket.lines
              .skip(OrderSlab.restingRows)
              .any((line) => noteFor(line, _byId) != null),
      onToggleExpanded: canExpand ? _toggleExpanded : null,
      onClear: ticket.isEmpty
          ? null
          : () => _close([for (final line in ticket.lines) line.itemId]),
      rows: [for (final line in shown) _line(line)],
    );
  }

  Widget _line(TicketLine line) {
    final note = noteFor(line, _byId);

    return OrderLine(
      key: ValueKey(line.itemId),
      name: line.name,
      quantity: line.quantity,
      lineTotal: formatMoney(line.total),
      note: switch (note) {
        null => null,
        .soldOut => t.common.soldOut,
        .offMenu => t.pos.lineOffMenu,
        .newPrice => t.pos.lineNewPrice,
      },
      noteTone: note == LineNote.newPrice ? TagTone.live : TagTone.blocked,
      isStopped: note?.isStopped ?? false,
      hasLiveEdge: _news.changeFor(line.itemId) != null,
      isLeaving: _closing.containsKey(line.itemId),
      emphasisCount: _emphasis[line.itemId] ?? 0,
      removeLabel: t.pos.removeLine,
      onDecrement: () => _bump(line, -1),
      onIncrement: () => _bump(line, 1),
      onRemove: () => _close([line.itemId]),
    );
  }
}
