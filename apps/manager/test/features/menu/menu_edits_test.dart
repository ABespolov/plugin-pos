import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/menu/providers/menu_edits.dart';

class _RecordingRepository implements FirestoreMenuRepository {
  final List<({String id, bool available})> writes = [];
  Object? failWith;

  @override
  Future<void> setAvailability({required String id, required bool available}) {
    writes.add((id: id, available: available));
    return failWith == null
        ? Future<void>.value()
        : Future<void>.error(failWith!);
  }

  @override
  Stream<List<MenuItem>> watchMenu() => const Stream.empty();
}

const _item = MenuItem(
  id: 'espresso',
  name: 'Espresso',
  price: 300,
  category: MenuCategory.coffee,
  available: true,
);

ProviderContainer _container(_RecordingRepository repository) {
  final container = ProviderContainer(
    overrides: [menuRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('the switch writes the opposite of what the row shows', () async {
    final repository = _RecordingRepository();
    final container = _container(repository);

    await container
        .read(menuEditsProvider.notifier)
        .setAvailability(_item.copyWith(available: false));
    await container.read(menuEditsProvider.notifier).setAvailability(_item);

    expect(repository.writes, [
      (id: 'espresso', available: true),
      (id: 'espresso', available: false),
    ]);
  });

  test('a rejected write is reported, not thrown at the row', () async {
    // The row calls this through `unawaited`, so an escaping rejection would
    // land in the zone with nothing to catch it. Firestore rolling the local
    // write back is what the manager sees.
    final repository = _RecordingRepository()..failWith = StateError('denied');
    final container = _container(repository);

    final reported = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    addTearDown(() => FlutterError.onError = previous);

    await expectLater(
      container.read(menuEditsProvider.notifier).setAvailability(_item),
      completes,
    );
    expect(reported, [isA<StateError>()]);
  });
}
