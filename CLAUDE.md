# POS monorepo

Flutter workspace, two apps on one Firebase backend. The SDK is pinned to **3.44.9
via FVM** ([.fvm/fvm_config.json](.fvm/fvm_config.json)) — run every Flutter and
Dart command as `fvm flutter …` / `fvm dart …`, or you get the machine's global
3.35.3 and a different dependency resolution.

```
packages/core   the menu feature's data and domain, money, SDK start-up — what both apps share
packages/design tokens, typefaces, theme, and the domain-free widget atoms
apps/pos        tablet/web: the order feature — live menu, ticket, running total
apps/manager    phone/web: the menu feature's screens — CRUD, availability toggle
firebase/       firestore.rules
```

Manager edits must reach the POS **live, without a restart**. That is the product
requirement the whole design serves.

## The design — every screen is already drawn

Both apps exist as a working prototype in the sibling repo **`../plugin-design`**,
and it is not a mood board: it is the specification. **Open it before writing UI
for a feature, and build what it shows.**

```bash
cd ../plugin-design && python3 serve.py   # http://localhost:8001/index.html
```

`index.html` is the canvas — the two screens, interactive, plus a still for each
state they pass through. `_live.html?s=POSOrder&d=tablet&state=open` renders one
screen on its own, which is the fast way to look at a single state.

| There | Is |
|---|---|
| `screens.jsx` | `POSOrder`, `ManagerMenu`, `ManagerItemSheet` — the screens, with a `state` prop per drawn state |
| `ui.jsx` | the component contracts: `Btn`, `Card`, `Slab`, `Money`, `Toggle`, `MenuTile`, `OrderLine`, `ItemRow`, `Field`, `Sheet`, … |
| `STYLE_GUIDE.md` | the *why* — reference lock and a decision ledger, one row per decision |
| `tokens.css` | the machine-readable half, mirrored by [packages/design/lib/src/tokens.dart](packages/design/lib/src/tokens.dart) |

**The edge cases are answered there, not open questions.** Before the first
snapshot, an empty menu, an item going sold out under the cashier's thumb, a price
changing beneath an open ticket, an item leaving the menu mid-order, a change in a
category nobody is watching, saving a form with nothing filled in, the delete
confirm — each is a drawn artboard. Implementing a feature and *then* asking what
the empty state should look like means the answer was on screen the whole time.

Two standing rules follow:

- **A visual value that isn't in `tokens.css` doesn't get invented in Dart.** It
  gets added there first, then mirrored. Tokens are the *shared* vocabulary,
  though — colours, the spacing scale, radii, type, motion, control heights. A
  dimension only one component has (a toggle's track, a sheet's grab bar) stays a
  private constant beside that widget, exactly where `ui.jsx` keeps it: promoting
  it would put a value nobody else reads into the file everybody does.
- **Where the Flutter build and the prototype disagree, say so and fix one of
  them in the same change.** The prototype is the source of truth for what a
  screen is; the Flutter code is the source of truth for what is technically
  possible. When those collide — as they did over tabular figures — the design
  repo gets the correction too, with the reason.

## The docs

Feature work starts at the prototype above, then a spec in
[specs/](specs/README.md) — written before the code and committed with it, one
ticket per commit. The rest of these are standing rules.

| | |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Feature slices, the package boundary, Riverpod layering, where a new file goes |
| [docs/FIRESTORE.md](docs/FIRESTORE.md) | Realtime path, data model, security rules — and the traps specific to this app |
| [docs/CODE_STYLE.md](docs/CODE_STYLE.md) | Flutter practices, naming, KISS/DRY, the comment budget |
| [docs/AI_SLOP.md](docs/AI_SLOP.md) | What this codebase's own process gets wrong, and how to catch it |
| [docs/TESTING.md](docs/TESTING.md) | Which tests are worth writing, and how to run them |
| [docs/WORKFLOW.md](docs/WORKFLOW.md) | The prototype-first loop, the plan gate, the critic/reviewer pair, verifying library APIs |
| [docs/WORKTREES.md](docs/WORKTREES.md) | One worktree per feature, and the SDK symlink a fresh one lacks |

Read ARCHITECTURE and FIRESTORE before any non-trivial change; the rest apply on
every change.

**Where a doc contradicts the code, the code wins — and the doc gets fixed in the
same change.** A rule nobody follows is worse than no rule: it trains the next
reader to skim past all of them.

## Commands

```bash
fvm flutter pub get              # from the repo root — resolves all four packages
fvm flutter test packages/core/test  # name test/, or it runs Firebase's own vendored suites
fvm flutter analyze              # whole workspace
fvm flutter run -d chrome        # from apps/pos or apps/manager
firebase deploy --only firestore:rules

# only after editing a model — generated files are committed
cd packages/core && fvm dart run build_runner build --delete-conflicting-outputs
```

## The MCP server

[.mcp.json](.mcp.json) registers the SDK's Dart MCP server: the analyzer, the
widget inspector, runtime errors and hot reload against a **running** app. That
last part is why it earns its place here — the live-update requirement above is
otherwise only ever checked by a human watching two screens.

It runs as `fvm dart`, for the same reason every other command does, plus one:
MCP servers start before any command in the session, so the gitignored
`.fvm/flutter_sdk` symlink may not exist yet — in a fresh worktree it never does.
`fvm` reads the committed pin and recreates it; a path through the symlink would
fail on exactly the checkout you work in.

The Flutter tools need a live connection: `dtd` with command `connect` first, or
`widget_inspector` replies with nothing but that instruction. Both apps running at
once is the normal case here, so pass `appUri` to say which one you mean, and
`summaryOnly: true` to cut the tree down to widgets our own code created.

The flags in `.mcp.json` are not cosmetic. `run_tests` and the app-lifecycle tools
ship **disabled** in server 0.1.4 — the `--help` text claiming every feature is on
by default is wrong — so they are switched back on by name. `flutter_driver` is
switched off because nothing wires it up: no dependency, no
`enableFlutterDriverExtension()` in either `main.dart`. Adding it buys screenshots
and taps on a native target; it stays useless under `-d chrome`, which
flutter_driver does not support.
