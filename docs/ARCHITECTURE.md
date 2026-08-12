# Architecture

Single source of truth for structure. Where this contradicts the code, the code
wins and this file is corrected in the same change.

## The workspace

Four packages, one pub workspace: `workspace:` in the root `pubspec.yaml`,
`resolution: workspace` in each member. One `fvm flutter pub get` at the root
resolves all four — a single `pubspec.lock`, a single `.dart_tool`. No Melos,
nothing for a reviewer to install.

```
packages/core     what both apps share: the menu feature's data, shared domain, infra
packages/design   tokens, theme, and the domain-free widget atoms
apps/pos          tablet/web — the counter: live menu, order, running total
apps/manager      phone/web — menu CRUD and availability
firebase/         firestore.rules
```

**Dependencies point apps → core and apps → design. Never the other way, and
never between core and design.** A `package:pos/…` import inside a package is a
defect. Both apps import `package:core/core.dart` and
`package:design/design.dart`, and nothing under either package's `lib/src/`.

## A folder is a feature, not a layer

The unit of organisation is the **feature** — a domain noun with a screen behind
it. Everything that feature needs lives in one folder: its models, its
repository, its notifiers, its widgets. Top-level layer folders (`models/`,
`repositories/`, `providers/`) are what we do **not** do: they scatter one change
across four directories and answer the question nobody asks ("where do all the
repositories live?") instead of the one everybody does ("where do I go to change
the menu?").

```
packages/core/lib/src/
  menu/                          BOTH apps read the menu — so its data is shared
    data/menu_repository.dart      Firestore access + the providers over it
    domain/menu_item.dart          the entity
    domain/menu_category.dart
    domain/menu_sort.dart          pure rules over a list of items
    domain/menu_board.dart         the menu as a screen reads it: groups, counts
  money/money.dart               formatting and parsing minor units — both apps
  firebase/bootstrap.dart        SDK start-up: emulator, settling auth, the uid
  firebase/firebase_options.dart the demo project's options, hand-written
  i18n/                          slang output

packages/design/lib/src/
  theme/                         tokens.dart, text_styles.dart, app_theme.dart
  widgets/                       Btn, Card, Chip, Tag, Label, Money, Field, Sheet…

apps/manager/lib/
  features/menu/
    domain/item_validation.dart    the form's rules — only this app has a form
    providers/menu_edits.dart      every write this app makes
    widgets/item_row.dart          a row of THIS app's list
    widgets/item_group.dart
    menu_screen.dart
    item_sheet.dart
  main.dart

apps/pos/lib/
  features/order/
    domain/ticket.dart             the ticket: lines, quantities, total
    domain/line_state.dart         what a line says when the menu moves under it
    domain/menu_news.dart          one snapshot minus the one before it
    providers/ticket_notifier.dart
    widgets/category_chips.dart
    widgets/menu_grid.dart
    widgets/menu_states.dart
    widgets/menu_tile.dart
    widgets/order_line.dart
    widgets/order_slab.dart
    order_screen.dart
  main.dart
```

**Rules:**

- **`features/<f>/` is self-contained.** Its `data/`, `domain/`, `providers/` and
  `widgets/` are private to that feature. A feature never imports another
  feature's internals.
- **Data lives inside the feature that uses it.** It moves out only when a
  *second* consumer appears — at that moment, not before. The menu's repository
  starts in `packages/core` precisely because the second consumer exists on day
  one: the POS reads the same collection the manager writes.
- **The order lives in `apps/pos`, not in core.** Only the POS has a ticket. Core
  is what is *shared*, not what is *important*.
- **`domain/` is pure Dart** — no Flutter, no Firebase, no Riverpod. If it needs a
  widget tree to test, it is not domain. One exception, and it is the only one:
  a model imports `cloud_firestore` for `Timestamp`, inside its own `fromMap`.
  Mapping belongs in the class body (`CODE_STYLE.md`), and the alternative is a
  second mapping layer whose whole job is unwrapping one class.
- **A data class and its notifier are separate files.** `domain/ticket.dart`
  holds the class; `providers/ticket_notifier.dart` imports it. Putting the model
  and a notifier in one file drags Riverpod into everything that merely wants the
  data. Only `packages/core` runs a code generator, so a model outside it is
  hand-written — one class does not earn `build_runner` in an app.
- **Generated files (`*.freezed.dart`, slang's `*.g.dart`) are committed**, so
  `flutter pub get && flutter run` is the whole setup for someone running this
  cold.
- **Tests mirror the feature** — `packages/core/test/menu/…`,
  `apps/pos/test/features/order/…`.

## Which package a widget belongs to

`packages/design` holds the **domain-free** atoms — a button, a card, a chip, a
tag, a field, a sheet. They know nothing about menus or orders and take
everything they render as arguments.

A widget named after a domain noun — `MenuTile`, `OrderLine`, `ItemRow` — belongs
to **that domain's feature**, in the app that renders it, even though
`../plugin-design/ui.jsx` keeps them in one file. The prototype has one file
because a browser has one script; we have a rule instead: *if its name contains a
word from the data model, it is not an atom.*

`design` depends on `flutter`, `flutter_lucide` (the icon face the design names)
and `flutter_screenutil`. The last one is not optional here: an atom owns its own
dimensions, so the call site for a control's height *is* inside the atom. Every
size, radius and font size in this package is written `.r`.

## Layer order inside a feature

```
Widget → Notifier (providers/) → Repository (data/)
```

- **Widgets never call a repository.** They call notifiers, and render what a
  notifier gives them. A widget may watch a **read-only** provider directly —
  `menuProvider` is a `StreamProvider` over the collection, and wrapping it in a
  notifier that forwards a stream adds a layer with nothing in it. The notifier
  exists where there is state to change: the ticket, and the writes each app
  makes. **A form is not that state** — the item sheet's two controllers, its
  category and its three flags live for one route, and a notifier over them is a
  second copy of the same text to keep in step by hand.
- **Notifiers know nothing about the UI** — no `BuildContext`, no navigation, no
  snackbars. `ref.listen` in the widget is how a state change becomes a screen
  effect.
- **Repositories know nothing about Riverpod.** They are plain classes exposed
  through a provider in the same file.
- **Notifier methods are intents, not setters** — `addItem(x)`, `submit()`, never
  `setLoading(true)`.

Two layers other Flutter projects have are deliberately absent. Each has a
trigger; neither is added for symmetry:

| Layer | Why it is not here | Trigger to add it |
|---|---|---|
| **Data source** — a thin wrapper over one external system, `*_data_source.dart` | There is exactly one external system, the `menu` collection. A data source under a repository that wraps the same Firestore call is one file forwarding to another. | A second external system arrives: Cloud Storage for item photos, a callable, an HTTP menu import. The repository then composes sources instead of calling Firestore itself. |
| **Use case** — `domain/<verb>_<noun>.dart` | Every rule we have belongs to a type: the order's own methods, the menu's sort. None spans repositories. | A rule spans more than one repository, or grows more than one branch that turns on an app-level concept (a role, a flag, a tier). A use case wrapping one repository call is ceremony. |

## Riverpod — hand-written providers

Riverpod **3.4.2**. No `riverpod_generator`, and the reason is hard rather than
taste: `freezed` holds `analyzer` below 13, `riverpod_generator` 4 requires 13 or
newer, so the two cannot resolve together today. Between them freezed earns its
place (the generated `==` is load-bearing — see below), and provider codegen would
save one line each across about six providers.

Core depends on `riverpod`, not `flutter_riverpod`: it defines providers but never
touches a widget. The apps depend on `flutter_riverpod`, which re-exports the same
types.

- Use `Notifier` / `AsyncNotifier` / `StreamProvider`. `StateProvider` and friends
  moved to `legacy.dart` in Riverpod 3 — no reason to reach for them.
- `ref.watch` in `build` / `Notifier.build` only. `ref.read` in callbacks only.
- **`AsyncValue.when(data:, loading:, error:)` is the only way to read async
  state.** No `isLoading` ladders, no `state.value!`.
- **A screen that must show its error passes `skipLoadingOnReload: true`.**
  Riverpod 3 retries a provider that failed, and while it retries the state is
  `AsyncLoading` *carrying* the error — so a plain `when` renders the loading
  branch for as long as the failure lasts, which is a screen that loads for ever
  instead of saying what went wrong.
- `select` when you observe a rebuild a widget doesn't need — not preemptively.
- No global singletons or `static` storage; everything through providers, so a
  test can `overrideWith`.

## Models — freezed, and its output is committed

Models are `freezed` classes; nothing else is generated. Freezed earns its
toolchain by generating `==` / `hashCode` over every field, and that is
load-bearing: Riverpod deduplicates by `==`, so without it a stream re-emitting an
equivalent list rebuilds the whole menu on every snapshot.

Firestore mapping is **hand-written** — `fromMap` / `toMap` in the class body, not
`json_serializable`. `Timestamp` is not a JSON type, and a converter for it costs
more than the two methods it saves. Mapping is called only from a repository.

**`.freezed.dart` files are committed, not gitignored**, so `flutter pub get &&
flutter run` stays the whole setup for someone running this cold — no
`build_runner` step, and no FVM either. FVM pins **this machine** because its
global Flutter is 3.35.3; anyone on a current stable satisfies the workspace's
`sdk: ^3.12.0` and uses plain `flutter`. Regenerate only after editing a model:

```bash
cd packages/core && fvm dart run build_runner build --delete-conflicting-outputs
```

`analyzer` is an explicit dev dependency purely to steer the solver: left alone it
picks `source_gen` 3.x against `analyzer` 8.4, which resolves cleanly and then
fails to compile the build script (`getInvocation` was removed). Pinning
`analyzer: ^10.0.0` keeps that pair honest.

## No premature abstraction

**No abstract interface until there are two implementations, or a test that
genuinely cannot be written otherwise.** `abstract class MenuRepository` beside a
lone `FirestoreMenuRepository` is the shape to refuse — extracting an interface
later is a five-minute mechanical refactor, carrying it early taxes every reader.
Riverpod's `overrideWith` fakes a concrete class in tests; while that works, an
interface buys nothing.

The same applies to `Result<T, E>` everywhere, a service tier, and a DTO/entity
split. All omitted deliberately. "The book says" is not a trigger.

## Where a new file goes

| It is… | It lives in |
|---|---|
| A model, rule or repository **both apps** need | `packages/core/lib/src/<feature>/` + an export from `core.dart` |
| Firestore access of any kind | that feature's `data/` — raw maps and field-key strings never leave it |
| Starting the SDK — options, emulator, auth | `packages/core/lib/src/firebase/` — it reads no collection, so it is not a repository |
| A colour, size, radius, duration or text style **more than one component reads** | `packages/design/lib/src/theme/tokens.dart` — and in `../plugin-design/tokens.css` first |
| A dimension only one component has — a toggle's track, a sheet's handle | a private constant beside that widget, where `ui.jsx` keeps it too |
| A domain-free atom from `../plugin-design/ui.jsx` | `packages/design/lib/src/widgets/` + an export from `design.dart` |
| A widget named after a domain noun, or any screen | that app's `features/<f>/` — never core, never design |

Two deciding questions: *can I test this without `pumpWidget`?* If yes it is
domain or data, not a widget. *Does a second consumer exist today?* If no, it
stays inside the feature that has it.
