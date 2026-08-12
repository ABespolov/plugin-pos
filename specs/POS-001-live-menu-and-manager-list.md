# POS-001 — The live menu, and the manager's list over it

## Goal

The menu stops being a fixture and becomes a Firestore collection: one document
per item, one `snapshots()` stream, and the manager's phone rendering it — with
the one write that needs no form behind it, the sold-out switch. Serves the
brief's first line (the POS's data source exists), its fourth (create/edit/delete
is next, availability is here), and lays the whole live path the third line rests
on. After this ticket the two app tickets are rendering, not wiring.

## Scope

**In:** `MenuCategory`, `MenuItem` and its Firestore mapping, the menu's sort and
grouping, `formatMoney`; the Firebase bootstrap, options and emulator config with
a committed seed export; `FirestoreMenuRepository` with the two calls this ticket
makes — `watchMenu` and `setAvailability` — and the providers over it;
`firebase/firestore.rules` for exactly those two; the manager's menu screen
assembled from the already-ported `ItemRow` / `ItemGroup` (97bab2a); the copy
those screens use; tests for the pure logic.

The data half was written once before, under the layer-shaped specs deleted in
`64b8a5b`, and went with them. This ticket rebuilds it in the feature layout,
keeping what those specs decided and correcting three things they got wrong —
each marked below.

**Out:**

- **The item sheet, and with it `New item`, create, update, delete,
  `parseMoney`.** POS-002. The `New item` button is not rendered here rather than
  rendered dead: a full-width slab CTA that does nothing is a worse first
  impression than a screen that does not claim it yet. The rules deny create and
  delete for the same reason — **a rules change ships with the client code it
  governs** (`FIRESTORE.md`), so the rule permitting a write lands in the ticket
  that makes it.
- **Everything on the POS**, including `Order` / `OrderLine` and the
  reconciliation between an open ticket and a changing menu. POS-003. The order
  lives in `apps/pos`, not in core (`ARCHITECTURE.md`), so no part of it belongs
  to a core ticket. `apps/pos/lib/main.dart` gains the bootstrap `await` and
  keeps its placeholder; `pos.title` and `pos.checkout` are POS-003's to settle.
- **A cloud project.** The emulator is the backend: `firebase_options.dart`
  carries the project id `demo-plugin-pos`, and the `demo-` prefix is Firebase's
  own guarantee — the emulator serves such a project without credentials and it
  cannot reach production. Moving to a real project is `flutterfire configure`
  plus one build flag. Nothing in this ticket makes an outward-facing call.
- **A seed *script*.** `specs/README.md` rules one out: the manager app is how
  data gets into the menu. What ships instead is an emulator **export** — fixture
  data belonging to the local backend, not a code path in either app. See below;
  the distinction is load-bearing.
- **Roles.** The rules gate on being signed in, not on being a manager — see
  below, where `docs/FIRESTORE.md` is corrected.
- **Order persistence, payment, offline/connection UI, sign-in.**
  `STYLE_GUIDE.md` lists all four under *deliberately not designed*.

## Design

**Artboards.** `Manager · menu list & item sheet — INTERACTIVE` (the list half of
it; the sheet is POS-002) and `Manager · empty menu`. The rows themselves are
`ItemRow` and `ItemGroup`, ported in `97bab2a` — this ticket supplies their data
and their screen, and changes `ItemRow` in one narrow way named below.

Three states have **no artboard**, and are settled under *The undrawn states*
rather than decided in passing.

### The collection

`menu/{itemId}`, one document per item. `FIRESTORE.md`'s *one document, one
writer, roughly one write per second* is what rules out the whole-menu-in-one-
document shape that would otherwise hand the POS a single snapshot.

The query is the **entire collection, with no `where`**. The POS renders sold-out
items (`Sold out` in the price's place) and the manager renders them with the
switch off, so neither app wants a filter — and a rule gated on `available` would
kill `collection('menu').snapshots()` outright, because Firestore evaluates a
query against the set it *could* return. The rules therefore gate on nothing a
query would have to mirror.

### `MenuCategory` — `packages/core/lib/src/menu/domain/menu_category.dart`

As it was:

```dart
enum MenuCategory {
  coffee, tea, pastry, cold;

  String get label;                                 // 'Coffee' — the group heading
  String get wire => name;                          // 'coffee' — the stored value
  static MenuCategory fromWire(String value);       // unknown → .coffee
}
```

Four members in **serving order, not A–Z** — `CATEGORIES` at `screens.jsx:69`,
and two ledger rows in `STYLE_GUIDE.md` say the same: coffee first, because that
is what the queue is here for. It is the order of the manager's groups here and
of the POS chips in POS-003.

An enum rather than the free string the fixture uses: the manager can only ever
pick one of four (ledger row *Category is one field*), so a string buys four
spellings of one word. `fromWire` falls back to `.coffee` because `FIRESTORE.md`
requires an unknown stored value to map to a **defined member** — an item filed
under the wrong heading is still sellable, an item filtered out of every group is
a customer's order nobody can ring up.

`label` lives on the enum, not in slang: it is a stored value's display form, and
a translated label would have to round-trip back to the same wire value.

### `MenuItem` — `packages/core/lib/src/menu/domain/menu_item.dart`

As it was, except that `sortedMenu` moves out to its own file (below):

```dart
@freezed
abstract class MenuItem with _$MenuItem {
  const factory MenuItem({
    required String id,          // the Firestore document id
    required String name,
    required int price,          // minor units — never a double
    required MenuCategory category,
    required bool available,
    DateTime? createdAt,         // null until the server resolves the sentinel
  }) = _MenuItem;

  const MenuItem._();

  factory MenuItem.fromMap(String id, Map<String, dynamic> data);
}
```

There is no `toMap`. The reader's half is what this ticket uses; the writer's half
has no caller until the sheet creates an item, and shipping it now is the public
function with no caller this spec refuses `parseMoney` for.

| Field | Read | Written (POS-002) |
|---|---|---|
| `name` | `data['name'] as String? ?? ''` | as given |
| `price` | `(data['price'] as num?)?.toInt() ?? 0` | `int` |
| `category` | `MenuCategory.fromWire(data['category'] as String? ?? '')` | `category.wire` |
| `available` | `data['available'] as bool? ?? true` | as given |
| `createdAt` | `(data['createdAt'] as Timestamp?)?.toDate()` | POS-002's, with the sentinel |

`createdAt` is nullable and read through `Timestamp?` because `serverTimestamp()`
is null in the writer's own snapshot — latency compensation emits locally before
the server resolves the sentinel, so a non-nullable parse throws on the writing
device on **every** write (`FIRESTORE.md`).

The defaults are the version-skew concession `FIRESTORE.md` names, deliberately
narrow: an absent field reads as the state that keeps the item sellable, and a
*wrong type* still throws. Nothing here converts a failure into default data.

**Two documents are corrected in this change, both because the mapping lives in
the class body** — which is `CODE_STYLE.md`'s own rule:

- `ARCHITECTURE.md` says `domain/` is pure Dart. It gains the one exception:
  `cloud_firestore` is imported for `Timestamp` alone, in `fromMap`. The
  alternative is a second mapping layer whose whole job is unwrapping one class.
- `FIRESTORE.md` opens with *raw maps and string field keys never leave `data/`*.
  They also live in `MenuItem`'s own mapping, and nowhere else. The
  sentence is corrected to say so rather than being quietly widened in an
  acceptance line.

### Sort and grouping — `menu_sort.dart` and `menu_board.dart`

```dart
List<MenuItem> sortedMenu(List<MenuItem> items);   // createdAt ↑, nulls last, then name, then id

@freezed
abstract class MenuGroup { MenuCategory category; List<MenuItem> items; }

@freezed
abstract class MenuBoard {
  List<MenuGroup> groups;   // serving order, empty categories dropped, each sorted
  int itemCount;
  int soldOutCount;
  bool get isEmpty;
  factory MenuBoard.of(List<MenuItem> items);
}
```

The sort is the one decision here with no artboard behind it, because the drawn
order is an authored array and Firestore has no such thing. The two orders
actually reachable are alphabetical and by creation; creation wins on the loudest
rule in `STYLE_GUIDE.md` — **targets do not move**. A new item lands at the end of
its group, where the prototype's `new` event puts it (`screens.jsx:106`);
alphabetically it would land in the middle and shift every row after it, under a
thumb.

Sorting is client-side, never an `orderBy`: `orderBy` also filters for the
field's existence, so an item written without `createdAt` would not sort last — it
would vanish from the query. Nulls sort last for the same reason they are null: a
pending local write is the newest thing there is. `name` then `id` break the tie,
so the list is stable across two snapshots sharing a timestamp and Riverpod's `==`
deduplication is not defeated by a wobbling order.

`MenuBoard.of` is `catsOf` at `screens.jsx:78` and the `filter` beside it, done
once: the fixed four minus the ones holding nothing, each carrying its own items,
plus the two numbers the header reads. The screen then renders a prepared
structure instead of filtering four times and counting twice inside `build` —
the smell `CODE_STYLE.md` opens with. Freezed rather than a record, because
`CODE_STYLE.md` allows records only for a local multi-return, and this crosses
the package boundary.

It is derived in the screen's `data` branch rather than in a `Provider` over
`menuProvider`, which is the shape that would move the work out of `build`
entirely. `AsyncValue.whenData` **drops the error a retrying provider carries** —
verified, `hasError` goes false — so that provider would rebuild the
loads-for-ever bug this ticket exists to remove, and a second `StreamProvider`
over the same collection would open a second Firestore listener and bill for it.
One call in a callback is the cheaper of the three.

### Money — `packages/core/lib/src/money/money.dart`

```dart
String formatMoney(int minorUnits);   // 1250 → '$12.50', 0 → '$0.00', -50 → '-$0.50'
```

The only place a price becomes text: `$` and two decimals,
as every artboard draws it. USD is hard-coded — there is no currency field in the
model and no second one drawn, and a `Currency` type with one member is the
abstraction `CODE_STYLE.md` says to refuse.

It handles a negative amount although the product cannot produce one, because
Dart's non-negative `%` renders `-50` as `$0.50` otherwise: the choice is between
a total function and one that is silently wrong off its domain, not between a
total function and a smaller one.

`parseMoney` is deliberately **not** written here. It is the
price field’s inverse, the field is POS-002’s, and shipping it now is a public
function with no caller.

### Bootstrap — `packages/core/lib/src/firebase/`

```dart
// bootstrap.dart
Future<void> initialiseFirebase();      // awaited in both main()s — never throws
final uidProvider = StreamProvider<String?>(…);   // starts the SDK, then listens
const useFirebaseEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR', defaultValue: true);

// firebase_options.dart — one const FirebaseOptions, project id `demo-plugin-pos`
```

It initialises with `DefaultFirebaseOptions.currentPlatform`, points Firestore
and Auth at `localhost` (8080 / 9099) when `useFirebaseEmulator` is set, and
**awaits an anonymous sign-in before returning**. That ordering is the trap in
`FIRESTORE.md`: a listener the rules reject is never retried, so a subscription
opened before sign-in completes sits in error until the app is restarted.

Three properties, each earning its lines:

- **It never throws, and `runApp` is unconditional.** The emulator not running is
  the single most likely failure during development and at demo time; a bootstrap
  that throws before `runApp` is a white window with an error only the console
  sees. It catches at that boundary and reports through `FlutterError.reportError`
  — not swallowed (`CODE_STYLE.md` forbids that), just not fatal. What the user
  sees is the screen's own error state, below.
- **It is idempotent.** Hot restart re-runs `main`, and this repo's loop is built
  on it (`.mcp.json` enables `hot_restart`): `Firebase.initializeApp` is guarded
  on `Firebase.apps.isEmpty`, the emulator wiring on a file-private flag —
  `useFirestoreEmulator` after the first Firestore use throws on native — and
  sign-in on `currentUser == null`, so a restart does not mint a fresh anonymous
  user each time.
- **`currentPlatform` is one constant for every platform.** A `demo-` project has
  nothing platform-specific to say, and a switch that throws `UnsupportedError`
  off web would break the manager on the phone it is designed for
  (`apps/manager/android/`, `apps/manager/ios/` are both scaffolded).

`firebase.json` configures the Firestore, Auth and UI emulators (8080 / 9099 /
4000) with `singleProjectMode: true` and points at the rules file; `.firebaserc`
names `demo-plugin-pos`.

### The seed — `firebase/seed/`

A committed emulator export, started with:

```bash
firebase emulators:start --import=./firebase/seed --export-on-exit
```

The emulator needs **JDK 21 or newer** — `firebase-tools` refuses to start on
anything older, and this machine's default `java` is 15. That belongs in the
README (POS-004); it is written here because it is the first thing that stops
someone running this ticket's build.

This is not the seed *script* `specs/README.md` refuses. That rule is about the
apps: the manager is how items get into the menu, and an empty menu is a drawn
state on both screens. This is the local backend's fixture data — no code path in
either app touches it, and pointing at a real project ignores it entirely.

It earns its place on two counts. The emulator keeps nothing between runs without
`--import`, so without it every restart empties the menu and someone re-types
items by hand — for this ticket *and* POS-002, since create arrives only in the
latter. And hand-typed documents carry no `createdAt`, which collapses
`sortedMenu` to its name tiebreak: **the ticket's headline decision would be
unobservable in the build that ships it.** The export carries real timestamps, so
the drawn creation order is what the screen actually shows.

Its contents are the prototype's fixture (`screens.jsx:22`) — 39 items across the
four categories, two of them sold out. Sized like a real café on purpose: a
category holding six items makes any layout look right.

### `firebase/firestore.rules`

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function signedIn() { return request.auth != null; }

    match /menu/{itemId} {
      allow read: if signedIn();

      // The only write this build makes. Create, delete and an edit of the other
      // fields arrive with the item sheet that makes them (POS-002); unlisted is
      // already denied, so nothing has to say so.
      allow update: if signedIn()
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['available'])
        && request.resource.data.available is bool;
    }
  }
}
```

The update rule constrains the **affected keys**, which says the one thing that
matters in one line: this write may touch `available` and nothing else — so it
cannot rewrite `createdAt` and move the row it is sitting on. `request.resource.data`
on an update is the *merged* document, so `available is bool` always resolves.
There is no catch-all `match /{document=**}` denying everything: unlisted is
already denied, and a rule restating the default is a line that has to be read and
proves nothing.

An `isMenuItem` shape check is not written yet — it would validate the fields only the
sheet writes, so it lands with the sheet.

**No role check, and that is a correction to `docs/FIRESTORE.md`**, which today
says menu writes are gated on the manager role. Neither app has a sign-in screen —
`STYLE_GUIDE.md` lists sign-in and roles under deliberately not designed — so a
role would have to be granted by a mechanism nobody has designed, and a rule no
build can satisfy is a rule that gets loosened in a panic later. What the rules
enforce instead is shape, which is the part that protects this collection today.
The trigger for restoring the role is **the first deploy against a project whose
id does not start with `demo-`**, not the first sign-in screen: both apps sign in
anonymously and are indistinguishable to the backend, which is acceptable against
an emulator anyone with the repo can run and not acceptable against a real
project.

### `FirestoreMenuRepository` — `packages/core/lib/src/menu/data/menu_repository.dart`

As it was, minus the three writes the sheet makes:

```dart
class FirestoreMenuRepository {
  FirestoreMenuRepository(this._firestore);

  Stream<List<MenuItem>> watchMenu();                                        // snapshots() → fromMap → sortedMenu
  Future<void> setAvailability({required String id, required bool available});
}

final firestoreProvider      = Provider<FirebaseFirestore>(…);
final menuRepositoryProvider = Provider<FirestoreMenuRepository>(…);
final menuProvider           = StreamProvider<List<MenuItem>>(…);
```

- `watchMenu` is `snapshots()` end to end. There is **no `.get()` anywhere on
  this path** — the rule in `FIRESTORE.md` with no exceptions.
- `setAvailability` writes through `.update()` with the single field. `.set()`
  would replace the document, take `createdAt` with it, and — since nulls sort
  last — quietly move every toggled item to the end of its group on the next
  snapshot. Nothing throws; the menu just reorders itself.
- Raw maps and string field keys stop in this file and `MenuItem`'s mapping.
- No `abstract class MenuRepository` beside one implementation: `CODE_STYLE.md`
  says refuse it, and `overrideWith` fakes a concrete class in a test.
- The providers live in this file, per `ARCHITECTURE.md`'s *data lives inside the
  feature that uses it*, and `core.dart` exports it. A `providers.dart` at core's
  root — where the first attempt put them — is exactly the layer folder `64b8a5b`
  deleted.

`menuProvider` **watches `uidProvider`**, and the three cases are not collapsed:

| `uidProvider` | `menuProvider` |
|---|---|
| loading — auth has not answered | `Stream.empty()`, so the screen is loading too |
| data, a uid | `watchMenu()` |
| data, **null** — signed out, or the bootstrap failed | a stream in **error** |
| error — Firebase never started | that error, forwarded |

The null case is the one that matters, and the one the earlier attempt got wrong: it
returned `Stream.empty()` for *any* absent uid, so a failed bootstrap left the
screen loading forever with nothing on it. That is exactly the silent dead
listener `FIRESTORE.md` exists to prevent, rebuilt out of two reasonable-looking
lines. Watching the uid at all is for the *second* uid — a session lost overnight
on a tablet that never restarts; without it that device keeps a stream the rules
killed and shows a menu that stopped updating.

### The manager's screen — `apps/manager/lib/features/menu/`

```
menu_screen.dart              the screen: header, list, groups, empty, loading, error
providers/menu_edits.dart     the manager's write intents — today, one
widgets/item_row.dart         one change, below
widgets/item_group.dart       unchanged
```

`main.dart` drops its placeholder for `const MenuScreen()` and awaits
`initialiseFirebase()` before `runApp`.

**The header is a status, not a title** (`screens.jsx:493`): `12 items` in
`AppTextStyles.bodyStrong`, or `No items yet`; beside it, when any are, a
`Tag(tone: blocked)` reading `3 sold out`; under it, only when the menu is
non-empty, `AppTextStyles.bodySmall` in `AppColors.inkSoft` reading
`Changes show on the POS immediately.` — the one thing the manager cannot see for
themselves, and pointless above an empty menu that already promises it.
`manager.title` (`'Menu'`) leaves `en.json` with the placeholder screen it was
scaffolded for: a word naming the screen you are looking at says nothing.

The prototype's `60px` top padding is the status bar plus `--s-16` faked in a
browser; here that is `SafeArea` plus `AppSpacing.screenPhone`. Same intent,
native mechanism — no off-grid token is invented for it and the design repo needs
no correction.

**The list** is a `ListView` over `board.groups`, one `ItemGroup` per group,
each holding its items as `ItemRow`s — `name`, `formatMoney(price)`,
`isAvailable`, `onToggleAvailability`. `CODE_STYLE.md`'s *dynamic lists go through
`ListView.builder`* does not bite at four groups, and `ItemGroup` takes an eager
`List<Widget>` anyway; the rows inside a group are what could grow, and they are
one `AppCard` by construction.

**`ItemRow` gains one branch:** with `onOpen` null it renders neither the chevron
nor the `Pressable` around it. Without that, this screen ships greyed out —
`Pressable` reads `onPressed == null` as disabled and wraps its child in
`Opacity(0.38)` (`pressable.dart:69`, `tokens.dart:94`), while the switch inside
still works. A row at 38% that responds to touch looks broken and is.

The hover highlight goes with them, for the same reason: a row that lights up
under the cursor and does nothing when clicked is the same lie the chevron would
tell. The prototype hovers every row (`tokens.css`'s `[data-row]:hover`) because
every row there opens the sheet. The
ledger's reason for the chevron (*without it the switch is the only thing that
looks live, and editing is a feature you have to guess at*) is about advertising
editing, and there is no editing to advertise in this build. That is the same
argument that deletes the `New item` button, applied to the same screen. **POS-002
deletes the branch** by making `onOpen` required once every call site has one.

**The empty state** keeps the scroll region's shape and centres one ink-soft line
— `Add your first item and it appears on the counter straight away.`
(`screens.jsx:524`). Its `--s-48` bottom padding was tuned against a region
bounded by the `New item` footer; with the footer gone the padding is re-checked
by eye here and again in POS-002 when it returns.

**The toggle** goes through `menu_edits.dart`, because a widget never calls a
repository (`ARCHITECTURE.md`):

```dart
final menuEditsProvider = NotifierProvider<MenuEdits, void>(MenuEdits.new);

class MenuEdits extends Notifier<void> {
  @override void build() {}
  Future<void> setAvailability(MenuItem item);   // → repository, with !item.available
}
```

The row calls it through `unawaited(...)` (`CODE_STYLE.md` requires the call to
be explicit) and shows no spinner: the local snapshot re-renders the switch
instantly, and `FIRESTORE.md` says not to block the UI on a round-trip that will
succeed. The notifier catches the rejection and reports it through
`FlutterError.reportError`; the state stays `void` because nothing on this screen
reads it. `ARCHITECTURE.md`'s manager tree lists only `providers/menu_editor.dart`
— the sheet's draft — and gains a row for this file in the same change.

### The undrawn states

Three states this screen can be in that no artboard covers, settled here:

1. **Before the first snapshot.** The POS has `POS · before the first snapshot`
   with tile skeletons; the manager has nothing drawn. The header shows no count
   and the list region is blank paper — no skeleton, no spinner. The window is a
   local round-trip after `runApp`, and rows that appear ~80ms later are a flash,
   not information.
2. **The stream in error** — including a bootstrap that failed, which now arrives
   here rather than as a white window. The centred region of the empty state,
   reading `Couldn't load the menu.` above a `Try again` that invalidates
   `uidProvider` — which re-runs `initialiseFirebase()` before it listens, so the
   button retries the whole start-up rather than re-subscribing to a session that
   never arrived. That is why the bootstrap is idempotent. `common.retry` is already in `en.json`, scaffolded for exactly this. This
   is the one place a listener the rules killed becomes visible rather than
   silent, so it earns its lines.

   Reaching it takes one flag, found by writing the test for it: **Riverpod 3
   retries a failed provider**, and while it retries the state is `AsyncLoading`
   *carrying* the error, so a plain `when` renders the loading branch for as long
   as the failure lasts — a screen that loads for ever, which is the exact
   failure this state exists to prevent. `when(skipLoadingOnReload: true)` is the
   flag; a first load with no state behind it still shows loading, because
   `isReloading` is false until there is. `docs/ARCHITECTURE.md`'s Riverpod
   section gains the rule.
3. **A rejected write.** The toggle is fire-and-forget; if the server rejects it,
   Firestore rolls the local write back and the switch snaps to its old position
   on its own. That rollback **is** the feedback — no snackbar, no toast, none of
   which are drawn anywhere in this design. POS-002's Save is the first write that
   must block and confirm, per `FIRESTORE.md`'s exception, and the state to hold
   that arrives with it.

### Copy — `packages/core/assets/translations/en.json`

The manager section is rewritten to the drawn copy: `itemCount`, `noItems`,
`soldOutCount`, `livePromise`, `emptyHint`, `loadFailed`. `itemCount` is a slang
plural (`one: '1 item'`, `other: '{count} items'`) — the prototype hard-codes
`${items.length} items` and would read `1 items`, which is a grammar bug in a
browser mock, not a design decision. `soldOutCount` needs no plural: `1 sold out`
is already right. The scaffolded `manager.title` is deleted with the placeholder
that used it. Regenerating is `fvm dart run slang` in `packages/core`; the output
is committed.

### Tests — `packages/core/test/`

Per `TESTING.md`, each names a regression rather than covering a line:

`menu/menu_item_test.dart`
- an item whose stored `category` is not one of the four still parses, and lands
  in a group rather than nowhere;
- an item whose `createdAt` is absent parses with `createdAt == null` — the
  server-timestamp trap, on the writer's own snapshot;
- a wrong-typed `price` still throws — the defaults are for absent fields, not
  for broken ones.

`menu/menu_board_test.dart`
- an item with no `createdAt` still appears in `sortedMenu`, and appears last;
- two items sharing a `createdAt` sort stably by name then id;
- `MenuBoard.of` returns serving order, drops empty categories, sorts within a
  group, counts both totals, and is `==` across two equal menus.

`menu/menu_provider_test.dart` — the three uid cases, with `uidProvider`
overridden and no emulator in sight:
- an unresolved uid leaves the menu loading;
- a uid that resolves to null puts it in **error**, which is the branch the first
  attempt got wrong;
- a session that dies mid-shift takes the menu with it.

`money/money_test.dart`
- 0 → `$0.00`, `1205` → `$12.05`, a sub-dollar amount, and a negative.

The manager's own tests cover the header's singular, the sold-out tag, the empty
state, the error state, the absent chevron, and the switch writing the opposite
of what the row shows. No test for the repository itself: `TESTING.md` says to skip thin wrappers
around Firebase, and the behaviour worth pinning here (a listener opened before
sign-in) needs the emulator running, which makes it an integration test rather
than a unit one. It is named here instead of faked.

## Acceptance

- [x] `MenuItem` is a `freezed` class with `id`, `name`, `price` (`int`),
      `category`, `available`, `createdAt` (`DateTime?`); its `.freezed.dart` is
      committed.
- [x] `MenuItem.fromMap` is hand-written in the class body and reads `createdAt`
      through `Timestamp?`; there is no `toMap` until something writes.
- [x] `MenuCategory` has four members in serving order with `label` and `wire`;
      `fromWire` returns `.coffee` for an unknown value.
- [x] `sortedMenu` orders by `createdAt` ascending with nulls last, then `name`,
      then `id`; no `orderBy` appears in the repository.
- [x] `MenuBoard.of` returns the fixed four in serving order minus the empty
      ones, each group sorted by `sortedMenu`, plus both counts; `MenuGroup` and
      `MenuBoard` are freezed, not records.
- [x] `formatMoney` is the only money formatting in the repo; `parseMoney` does
      not exist yet.
- [x] `core.dart` exports the model, the sort, money, the bootstrap and the
      repository file; neither app imports anything under `package:core/src/`.
- [x] `initialiseFirebase()` awaits an anonymous sign-in, never throws, and is
      safe to call twice; both `main()`s await it and call `runApp`
      unconditionally.
- [x] Killing the emulator and launching the manager shows the error state, not a
      white window.
- [x] `firebase_options.dart` has one `FirebaseOptions` for every platform and no
      `UnsupportedError`.
- [x] `firebase.json` and `.firebaserc` configure the emulators for
      `demo-plugin-pos` with `singleProjectMode`.
- [x] `firebase/seed/` is a committed emulator export of the prototype's 39-item
      fixture whose documents carry `createdAt`, and
      `emulators:start --import=./firebase/seed --export-on-exit` restores it.
- [x] `firestore.rules` allows read and an `available`-only update to a signed-in
      client, and permits no create, no delete and no other update — checked from
      the running app or the rules playground, **never over the emulator's REST
      endpoint**, which is the admin path and bypasses rules entirely. (That is
      also why the Emulator UI can seed a collection this build may not create.)
- [x] No rule condition mentions `available` as a read filter, and the menu query
      carries no `where`.
- [x] `FirestoreMenuRepository` exposes `watchMenu` and `setAvailability` only,
      contains no `.get()`, and writes through `.update()`.
- [x] `menuProvider` is loading while the uid is unresolved, in error when it
      resolves to null, and streaming otherwise — all three under test.
- [x] No `Map<String, dynamic>` and no Firestore field-key string appears outside
      `menu/data/` and `MenuItem`'s own mapping.
- [x] The manager's header renders the item count with a correct singular, the
      sold-out `Tag` only when one exists, and the live-promise line only when the
      menu is non-empty.
- [x] The manager's list groups by `MenuBoard.of` in serving order and renders
      each group's items in `sortedMenu` order.
- [x] Every row renders at full opacity, with no chevron and no hover highlight —
      an inert row advertises nothing — and no `New item` button exists in this
      build.
- [x] The empty menu renders the drawn centred line.
- [x] Before the first snapshot the header renders no count and the list region
      renders nothing.
- [x] A stream error renders `Couldn't load the menu.` with `Try again` wired to
      invalidating `uidProvider`, which re-runs the whole start-up.
- [x] No spinner, snackbar or toast exists anywhere in the manager build.
- [x] Toggling a row writes `available` to Firestore, is called through
      `unawaited(...)`, and the row re-renders from the resulting snapshot.
- [x] **Two manager windows on one emulator: a toggle in the first flips the
      switch in the second, with no restart.** The product requirement, checkable
      today.
- [x] Every user-facing string comes from slang; the regenerated
      `translations.g.dart` is committed; `manager.title` is gone and the POS's
      strings are untouched.
- [x] `fvm flutter analyze` is clean; `fvm flutter test packages/core/test`
      passes and covers every case listed above.
- [x] `docs/FIRESTORE.md`'s rules section says reads and writes are gated on being
      signed in, names the missing role as a deliberate gap, and names the trigger
      that restores it; its opening line accounts for the mapping living in the
      model.
- [x] `docs/ARCHITECTURE.md` names the one Firestore import allowed in `domain/`
      and has a row for `providers/menu_edits.dart`.
