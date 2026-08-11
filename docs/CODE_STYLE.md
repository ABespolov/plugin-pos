# Code style

**Readability first.** The reader is a teammate skimming this once. Clever, dense,
or only-obvious-in-context is wrong even when correct.

## Flutter

- **`build()` is render-only.** Derived values — filtering, grouping, a total —
  compute in the notifier when state changes. A method call returning a derived
  collection inside `build()` is the smell.
- `const` wherever possible. Dynamic lists only via `ListView.builder`.
- **Everything that subscribes, unsubscribes** — `StreamSubscription`, every
  controller, every `Timer`. A listener outliving its `State` fires after teardown.
- After an `await` in a `State`: `if (!mounted) return;`. Fire-and-forget gets an
  explicit `unawaited(...)`.
- No work started in `build`. Initialization goes in `initState`, a notifier, or a
  provider.

## Naming

Full English words for **every** identifier, locals included: `h` → `height`,
`pad` → `padding`, `btn` → `button`. Initialisms stay (`URL`, `ID`, `API`,
`JSON`). Loop `i`, `ref` and unused `_` are fine; `context` is never `ctx`.
Constants are `lowerCamelCase` — no `k` prefix.

## Models

**Every model is a `freezed` class.** Not cosmetic: the generated `==` covers
every field, and Riverpod deduplicates emissions by `==` — without it a stream
re-emitting an equivalent list rebuilds the whole menu on every snapshot. `Set` /
`Map` keys and test expectations fall back to reference identity too. Hand-writing
that equality means one forgotten field becomes a silent bug, which is exactly
what codegen is for.

**Firestore mapping is hand-written** — `fromMap` / `toMap` in the class body, not
`json_serializable`. `Timestamp` is not a JSON type, and a converter for it costs
more than the two methods it would save.

Mapping is called only from a repository.

## Put logic on the type

Data about an enum belongs on the enum. If you would write
`double _heightOf(Size s) => switch (s) {…}`, make it a getter on `Size`.

Model finite state as a `sealed` class with an exhaustive `switch` — no `default`,
so the compiler flags the case you add later. Async state stays `AsyncValue.when`.

## Structure

- **300 lines per file, 50 per method.** Exceeded → refactor now.
- One public widget per file, its private parts beside it.
- **No top-level pure helpers in a widget file.** If it needs no `BuildContext` or
  `WidgetRef`, it belongs in `packages/core`. Test: *can I test this without
  `pumpWidget`?*
- In a `State`, declarations run in lifetime order: fields → lifecycle → private
  handlers → `build()` last.

## Control flow

- **No nested or chained ternaries.** Three outcomes → a `switch` expression or a
  method on the enum.
- Early return over nested `if/else`. Four indent levels → rewrite.
- **No `catch (_) {}` and no `catch (e) { print(e); }`.** Catch at boundaries and
  surface through state, never from a `catch` inside a widget.
- **The UI never renders a raw exception.** `toString()` is for the log.
- `if (value case final v?)`, never `value!`.

## Edge cases

Reason past the happy path: zero items, one item, an empty menu, a very long name,
a tap that lands twice, navigation during an `await`. Every `error:` branch shows
something actionable — a blank screen there is how a dead stream hides.

## KISS

Simplest linear form first. No "just in case" abstractions, no flags for
hypothetical needs, no wrapping stdlib "for readability". Eighty linear lines beat
eight files of ten.

When a change adds complexity the task didn't require, **say so in the summary**:
what you added, the simpler option rejected, and why.

## No premature abstraction

**No abstract interface until there are two implementations, or a test that
genuinely cannot be written otherwise.** `abstract class MenuRepository` beside a
lone `FirestoreMenuRepository` is the shape to refuse. Extracting an interface
later is a five-minute mechanical refactor; carrying it early taxes every reader.
Riverpod's `overrideWith` fakes a concrete class in tests — while that works, an
interface buys nothing.

**A layer needs a trigger, not symmetry.** Service tier, use-case class, DTO split,
`Result<T,E>` everywhere — all omitted deliberately. "The book says" is not a
trigger. Adding a layer later is mechanical; maintaining an unearned one taxes
every change.

## DRY, where it matters

Duplicate until the third occurrence — two similar things can diverge, three is a
pattern. DRY is about **knowledge**: two widgets using `EdgeInsets.all(16)` is
coincidence; two places computing an order total is duplication. An extraction
needing five parameters and a `bool` to branch is a bad extraction.

The exception is the package boundary — anything both apps need moves to
`packages/core` at the *second* consumer. See [ARCHITECTURE.md](ARCHITECTURE.md).

**Grep before creating any widget, helper or repository.** One concept, one home.

## Analyzer

`fvm flutter analyze` must be clean. A warning is an error.

## Comments — the default is none

Finish this sentence before writing one:

> "Without this, a reader would do ______, which breaks ______."

Both blanks need something concrete. "Wouldn't understand the design" is a **fail:
delete it.** Understanding is not the bar; a prevented wrong edit is.

**Budget: one line. No file headers.** If it needs more room it is not a comment —
carry it in a name, a type, or a test.

**Only these four survive:**

1. A platform or third-party quirk the code cannot express.
2. A trap where the obvious edit is silently wrong.
3. An invariant enforced in a *different* file.
4. A magic number tuned against something named elsewhere.

Everything else goes — restatement of the identifier, narration of the line below,
section banners, a visible default, an explanation of a well-known API, a list of
call sites. A `///` earns its line only when the contract is not visible from the
signature.

**A rule belongs in `docs/`, not in every file that obeys it.** At most, name the
doc.

**Archaeology gets deleted, not updated** — "predates", "used to", "the former X".
`git log -S` is exact. When such a comment apologises for an identifier, the fix
is the rename.

**A repair gets no commentary.** Write what the code would have carried had it
been right the first time. Why a bug is gone belongs in the commit message and the
test name.

Past ~10% of added lines being comments, cut before handing back.
