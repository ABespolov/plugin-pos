# POS monorepo

Flutter workspace, two apps on one Firebase backend. The SDK is pinned to **3.44.9
via FVM** ([.fvm/fvm_config.json](.fvm/fvm_config.json)) — run every Flutter and
Dart command as `fvm flutter …` / `fvm dart …`, or you get the machine's global
3.35.3 and a different dependency resolution.

```
packages/core   models, repositories, business logic — shared by both apps
apps/pos        tablet/web: live menu, order building, running total
apps/manager    phone/web: menu CRUD, availability toggle
firebase/       firestore.rules
```

Manager edits must reach the POS **live, without a restart**. That is the product
requirement the whole design serves.

## The docs

Feature work starts with a spec in [specs/](specs/README.md), committed before its
implementation. The rest of these are standing rules.

| | |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Package boundary, Riverpod layering, where a new file goes |
| [docs/FIRESTORE.md](docs/FIRESTORE.md) | Realtime path, data model, security rules — and the traps specific to this app |
| [docs/CODE_STYLE.md](docs/CODE_STYLE.md) | Flutter practices, naming, KISS/DRY, the comment budget |
| [docs/AI_SLOP.md](docs/AI_SLOP.md) | What this codebase's own process gets wrong, and how to catch it |
| [docs/TESTING.md](docs/TESTING.md) | Which tests are worth writing, and how to run them |
| [docs/WORKFLOW.md](docs/WORKFLOW.md) | Plan gate, the critic/reviewer loop, verifying library APIs |
| [docs/WORKTREES.md](docs/WORKTREES.md) | One worktree per feature, and the SDK symlink a fresh one lacks |

Read ARCHITECTURE and FIRESTORE before any non-trivial change; the rest apply on
every change.

**Where a doc contradicts the code, the code wins — and the doc gets fixed in the
same change.** A rule nobody follows is worse than no rule: it trains the next
reader to skim past all of them.

## Commands

```bash
fvm flutter pub get              # from the repo root — resolves all three packages
fvm flutter test packages/core   # the shared logic (a bare `flutter test` here finds nothing)
fvm flutter analyze              # whole workspace
fvm flutter run -d chrome        # from apps/pos or apps/manager
firebase deploy --only firestore:rules

# only after editing a model — generated files are committed
cd packages/core && fvm dart run build_runner build --delete-conflicting-outputs
```
