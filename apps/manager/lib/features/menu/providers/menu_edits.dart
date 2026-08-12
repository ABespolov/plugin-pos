import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final menuEditsProvider = NotifierProvider<MenuEdits, void>(MenuEdits.new);

class MenuEdits extends Notifier<void> {
  @override
  void build() {}

  /// Reports rather than rethrows: the row calls this unawaited, and Firestore
  /// rolling the local write back is what the manager sees.
  Future<void> setAvailability(MenuItem item) => _write(
    'toggling availability of ${item.id}',
    () => ref
        .read(menuRepositoryProvider)
        .setAvailability(id: item.id, available: !item.available),
  );

  Future<void> submit({
    String? id,
    required String name,
    required int price,
    required MenuCategory category,
  }) {
    final repository = ref.read(menuRepositoryProvider);
    if (id == null) {
      return _write(
        'adding $name',
        () => repository.addItem(name: name, price: price, category: category),
      );
    }
    return _write(
      'editing $id',
      () => repository.editItem(
        id: id,
        name: name,
        price: price,
        category: category,
      ),
    );
  }

  Future<void> remove(String id) => _write(
    'deleting $id',
    () => ref.read(menuRepositoryProvider).removeItem(id),
  );

  Future<void> _write(String what, Future<void> Function() write) async {
    try {
      await write();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'manager',
          context: ErrorDescription(what),
        ),
      );
    }
  }
}
