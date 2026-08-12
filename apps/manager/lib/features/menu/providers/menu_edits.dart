import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final menuEditsProvider = NotifierProvider<MenuEdits, void>(MenuEdits.new);

class MenuEdits extends Notifier<void> {
  @override
  void build() {}

  /// Reports rather than rethrows: the row calls this unawaited, and Firestore
  /// rolling the local write back is what the manager sees.
  Future<void> setAvailability(MenuItem item) async {
    try {
      await ref
          .read(menuRepositoryProvider)
          .setAvailability(id: item.id, available: !item.available);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'manager',
          context: ErrorDescription('toggling availability of ${item.id}'),
        ),
      );
    }
  }
}
