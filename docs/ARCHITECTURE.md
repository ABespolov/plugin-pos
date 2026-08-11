# Architecture

The four packages are one pub workspace: `workspace:` in the root
`pubspec.yaml`, `resolution: workspace` in each member. One `fvm flutter pub get` at
the root resolves all four — a single `pubspec.lock`, a single `.dart_tool`. No
Melos, nothing for a reviewer to install.

## The boundary

- **Dependencies point apps → core and apps → design. Never the other way, and
  never between core and design.** A `package:pos/…` import inside a package is a
  defect.
- **Core holds no UI** — no widgets, no `BuildContext`, no navigation. Everything
  in it must be unit-testable without a widget tree.
- **Design holds no logic and no data** — no repositories, no Firestore, no
  models. It is tokens, the theme and widgets that take everything they render as
  arguments. Its only dependency is `flutter`; `flutter_screenutil` deliberately
  is not one, because scaling is `.sp` at a call site inside a layout the app
  already chose.
- **Nothing exists twice.** Grep the other app, core and design before writing any
  type, helper or widget. If both apps need it, it belongs in the package — move
  it when the second consumer appears, never later. Postponed promotion guarantees
  drift.
- Both apps import `package:core/core.dart` and `package:design/design.dart`, and
  nothing under either package's `lib/src/`.

## Riverpod — hand-written providers

Riverpod **3.4.2**. No `riverpod_generator`, and the reason is a hard one rather
than taste: `freezed` holds `analyzer` below 13, `riverpod_generator` 4 requires
13 or newer, so the two cannot resolve together today. Between the two, freezed
earns its place (see below) and provider codegen would save a line each across
about six providers.

Core depends on `riverpod`, not `flutter_riverpod`: it defines providers but never
touches a widget. The apps depend on `flutter_riverpod`, which re-exports the same
types.

Use `Notifier` / `AsyncNotifier` / `StreamProvider`. `StateProvider` and friends
moved to `legacy.dart` in Riverpod 3 — no reason to reach for them here.

**Layers, one direction:** `Widget → Notifier → Repository → Firestore`.

- Widgets never call a repository directly. Repositories are plain classes that
  know nothing about Riverpod, injected through a provider.
- `ref.watch` in `build` / `Notifier.build` only. `ref.read` in callbacks only.
  `ref.listen` for UI side effects — **never** navigate or show a snackbar from a
  notifier.
- **`AsyncValue.when(data:, loading:, error:)` is the only way to read async
  state.** No `isLoading` ladders, no `state.value!`.
- **Notifier methods are intents, not setters** — `submit()`, `addItem(x)`, not
  `setLoading(true)`.
- `select` when you observe rebuilds a widget doesn't need — not preemptively.
- No global singletons or `static` storage; everything through providers so tests
  can `overrideWith`.

## Codegen — freezed only, and its output is committed

Models are `freezed` classes; nothing else is generated. `freezed` earns its
toolchain by generating `==` / `hashCode` over every field — see the equality rule
in [CODE_STYLE.md](CODE_STYLE.md), which is load-bearing and easy to get subtly
wrong by hand.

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

## Where a new file goes

| It is… | It lives in |
|---|---|
| A model, or logic testable without a widget tree | `packages/core/lib/src/` + an export from `core.dart` |
| Firestore access of any kind | `packages/core/lib/src/repositories/` |
| A provider both apps read | `packages/core/lib/src/` |
| A colour, size, radius, duration or text style | `packages/design/lib/src/tokens.dart` — and in `../plugin-design/tokens.css` first |
| An atom from `../plugin-design/ui.jsx` — `Btn`, `Card`, `Slab`, `Money`, `Field`, `Sheet`, … | `packages/design/lib/src/widgets/` + an export from `design.dart` |
| A screen, or a widget that reads a provider | that app's `lib/` — never core, never design |

Two deciding questions: *can I test this without `pumpWidget`?* If yes, it belongs
in core. *Does it exist in the prototype's `ui.jsx`, and would the other app use
it?* If yes, it belongs in design — everything it renders arrives as an argument,
so it never reaches for a provider or a repository.
