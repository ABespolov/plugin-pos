import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

class _StubRepository implements FirestoreMenuRepository {
  @override
  Stream<List<MenuItem>> watchMenu() => Stream.value(const [
    MenuItem(
      id: 'espresso',
      name: 'Espresso',
      price: 300,
      category: MenuCategory.coffee,
      available: true,
    ),
  ]);

  @override
  Future<void> setAvailability({
    required String id,
    required bool available,
  }) async {}

  @override
  Future<void> addItem({
    required String name,
    required int price,
    required MenuCategory category,
  }) async {}

  @override
  Future<void> editItem({
    required String id,
    required String name,
    required int price,
    required MenuCategory category,
  }) async {}

  @override
  Future<void> removeItem(String id) async {}
}

ProviderContainer _container(Stream<String?> uid) {
  final container = ProviderContainer(
    overrides: [
      uidProvider.overrideWith((ref) => uid),
      menuRepositoryProvider.overrideWithValue(_StubRepository()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('before the first uid the menu is loading, not empty', () async {
    final container = _container(const Stream.empty());
    final sub = container.listen(menuProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(sub.read().isLoading, isTrue);
    expect(sub.read().hasError, isFalse);
    expect(sub.read().hasValue, isFalse);
  });

  test('a uid that resolves to null is an error, not a wait', () async {
    // The failure this pins: returning an empty stream for any absent uid
    // leaves a failed sign-in as a screen that loads for ever.
    final container = _container(Stream.value(null));
    final sub = container.listen(menuProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(sub.read().error, isA<NotSignedIn>());
  });

  test('a signed-in session streams the menu', () async {
    final container = _container(Stream.value('uid'));
    final sub = container.listen(menuProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(sub.read().value?.single.name, 'Espresso');
  });

  test('a session that dies mid-shift takes the menu with it', () async {
    final uid = StreamController<String?>();
    addTearDown(uid.close);
    final container = _container(uid.stream);
    final sub = container.listen(menuProvider, (_, _) {});

    uid.add('uid');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(sub.read().hasValue, isTrue);

    uid.add(null);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(sub.read().error, isA<NotSignedIn>());
  });
}
