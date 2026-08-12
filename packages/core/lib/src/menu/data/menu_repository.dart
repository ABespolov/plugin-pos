import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/src/firebase/bootstrap.dart';
import 'package:core/src/menu/domain/menu_category.dart';
import 'package:core/src/menu/domain/menu_item.dart';
import 'package:core/src/menu/domain/menu_sort.dart';
import 'package:riverpod/riverpod.dart';

class NotSignedIn implements Exception {
  const NotSignedIn();

  @override
  String toString() => 'NotSignedIn: the menu needs a signed-in session';
}

class FirestoreMenuRepository {
  FirestoreMenuRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _menu =>
      _firestore.collection('menu');

  Stream<List<MenuItem>> watchMenu() => _menu.snapshots().map(
    (snapshot) => sortedMenu([
      for (final document in snapshot.docs)
        MenuItem.fromMap(document.id, document.data()),
    ]),
  );

  /// `.update()`, not `.set()`: a full write drops `createdAt`, and nulls sort
  /// last, so every toggled item would move to the end of its group.
  Future<void> setAvailability({required String id, required bool available}) =>
      _menu.doc(id).update({'available': available});

  Future<void> addItem({
    required String name,
    required int price,
    required MenuCategory category,
  }) => _menu.add({
    'name': name,
    'price': price,
    'category': category.wire,
    'available': true,
    'createdAt': FieldValue.serverTimestamp(),
  });

  /// `.set()` here would recreate an item deleted from another device while
  /// this sheet was open.
  Future<void> editItem({
    required String id,
    required String name,
    required int price,
    required MenuCategory category,
  }) => _menu.doc(id).update({
    'name': name,
    'price': price,
    'category': category.wire,
  });

  Future<void> removeItem(String id) => _menu.doc(id).delete();
}

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final menuRepositoryProvider = Provider<FirestoreMenuRepository>(
  (ref) => FirestoreMenuRepository(ref.watch(firestoreProvider)),
);

/// A uid that resolved to null throws rather than waiting: the apps sign in
/// before `runApp`, so an absent session is a failure and not a pending one.
final menuProvider = StreamProvider<List<MenuItem>>((ref) {
  return ref
      .watch(uidProvider)
      .when(
        data: (uid) => uid == null
            ? throw const NotSignedIn()
            : ref.watch(menuRepositoryProvider).watchMenu(),
        loading: () => const Stream<List<MenuItem>>.empty(),
        error: Error.throwWithStackTrace,
      );
});
