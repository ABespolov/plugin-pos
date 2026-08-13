# POS

Two Flutter apps backed by Firebase:

- `apps/manager` edits the menu;
- `apps/pos` displays the live menu and builds orders.

Manager changes reach POS through a Firestore stream without restarting it.

## Run

Requirements: Flutter 3.44.9 via FVM, Firebase CLI and JDK 21+.

From the repository root:

```bash
fvm flutter pub get
firebase emulators:start --import=./firebase/seed
```

In two other terminals:

```bash
cd apps/pos && fvm flutter run -d chrome
cd apps/manager && fvm flutter run -d chrome
```

## Test

```bash
fvm flutter analyze
fvm flutter test packages/core/test
fvm flutter test packages/design/test
fvm flutter test apps/pos/test
fvm flutter test apps/manager/test
```

## Structure

```text
packages/core     shared menu data, domain rules, money and Firebase setup
packages/design   shared tokens, theme and UI atoms
apps/pos          live menu, order ticket and total
apps/manager      menu CRUD and availability
firebase/         Firestore rules and emulator seed
```

## Architecture

The project uses one Dart pub workspace with four packages. Apps depend on
`core` and `design`; those packages do not depend on either app.

Code is organised by feature:

```text
Widget → provider/notifier → repository → Firestore
```

- `core` owns the menu because both apps use it.
- The order ticket stays in `apps/pos` because Manager does not use it.
- `design` contains only domain-free widgets and shared visual tokens.
- Domain logic stays in pure Dart where possible.
- A model or service is shared only when there is a second consumer.
- There are no interfaces, use-case classes or data-source wrappers without a
  concrete need for them.
- Menu items come from a Firestore stream. Order lines keep the name and price
  from the moment they were added, so later menu edits do not change an open
  order.

The UI is based on the prototype in
[plugin-pos-design](https://github.com/ABespolov/plugin-pos-design), checked out
next to this repository as `../plugin-design`. It defines the screens, states and
design tokens; Flutter implements them.

More detail: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and
[docs/FIRESTORE.md](docs/FIRESTORE.md).

## Next

- real roles instead of anonymous auth;
- conflict handling for concurrent menu edits;
- persisted orders and payment;
- explicit menu ordering for larger menus;
- CI, Firestore rules tests and crash reporting.

## AI tools

I used Claude Code for implementation, tests and review. Separate review agents
checked the specs before implementation and the diffs afterwards. The Dart MCP
server was used for analyzer output, runtime errors and widget inspection.