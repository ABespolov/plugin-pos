import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/menu/providers/menu_edits.dart';

class _RecordingRepository implements FirestoreMenuRepository {
  final List<String> calls = [];
  Object? failWith;

  @override
  Future<void> setAvailability({required String id, required bool available}) =>
      _record('available $id $available');

  @override
  Future<void> addItem({
    required String name,
    required int price,
    required MenuCategory category,
  }) => _record('add $name $price ${category.wire}');

  @override
  Future<void> editItem({
    required String id,
    required String name,
    required int price,
    required MenuCategory category,
  }) => _record('edit $id $name $price ${category.wire}');

  @override
  Future<void> removeItem(String id) => _record('remove $id');

  @override
  Stream<List<MenuItem>> watchMenu() => const Stream.empty();

  Future<void> _record(String call) {
    calls.add(call);
    return failWith == null
        ? Future<void>.value()
        : Future<void>.error(failWith!);
  }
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

    expect(repository.calls, [
      'available espresso true',
      'available espresso false',
    ]);
  });

  test('the id decides whether a submit adds or edits', () async {
    final repository = _RecordingRepository();
    final edits = _container(repository).read(menuEditsProvider.notifier);

    await edits.submit(
      name: 'Cortado',
      price: 400,
      category: MenuCategory.coffee,
    );
    await edits.submit(
      id: 'espresso',
      name: 'Espresso',
      price: 325,
      category: MenuCategory.tea,
    );
    await edits.remove('espresso');

    expect(repository.calls, [
      'add Cortado 400 coffee',
      'edit espresso Espresso 325 tea',
      'remove espresso',
    ]);
  });

  test('a rejected write is reported, not thrown at the caller', () async {
    // The row calls this through `unawaited`, so an escaping rejection would
    // land in the zone with nothing to catch it. Firestore rolling the local
    // write back is what the manager sees.
    final repository = _RecordingRepository()..failWith = StateError('denied');
    final edits = _container(repository).read(menuEditsProvider.notifier);

    final reported = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    addTearDown(() => FlutterError.onError = previous);

    await expectLater(edits.setAvailability(_item), completes);
    await expectLater(
      edits.submit(name: 'Cortado', price: 400, category: MenuCategory.coffee),
      completes,
    );
    await expectLater(edits.remove('espresso'), completes);

    expect(reported, hasLength(3));
  });
}
