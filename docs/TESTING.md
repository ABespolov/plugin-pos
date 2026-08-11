# Testing

```bash
fvm flutter test packages/core     # the shared logic
fvm flutter test apps/pos/test     # the boot smoke test
```

Two traps in that command, both of which look like your tests are broken:

- A bare `fvm flutter test` at the root reports `Test directory "test" not found`
  — the root package holds no code. Always name the package.
- Name the **`test/` directory**, not the app. `fvm flutter test apps/pos` walks
  into `apps/pos/build/ios/SourcePackages/` and tries to run the vendored Firebase
  packages' own test suites. The analyzer's `exclude` does not apply to the test
  runner.

## Only the tests that catch something

Coverage is not a goal. A test proves a non-trivial invariant, catches a class of
regressions, or documents intended behaviour. One that restates the implementation
has **negative** value — it slows refactors and lies about safety.

**Write them for:**

- **The pure logic in `packages/core`** — order building, totals, grouping and
  sorting, the divergence between an open order and the live menu. A new rule
  means a new test in the same change.
- **Repository parsing and mapping** — the work the code does, not the I/O.
- **Notifiers with real state-machine logic** — transitions, derived state,
  idempotency guards. Not setters.

**Skip:** widget rendering when nothing is at stake; trivial setters and
forwarders; thin wrappers around Firebase (you'd be testing the mock); anything
mirroring the implementation one-to-one.

**Smell:** the test is longer than the function; you'd rewrite it on every
refactor; you can't name the regression it catches in one sentence.

## Tests that pin a trap

Several behaviours in [FIRESTORE.md](FIRESTORE.md) fail silently — nothing throws,
the result is just wrong. Where a test can hold one down it is worth more than the
rule: *an item with no `sortOrder` still appears in the menu* is one line that
pins a bug which would otherwise reach a live demo.

When a review finding can be expressed as a test, **write the failing test first**,
watch it fail, then fix. The fix is new, unreviewed code — that is where the next
round's findings come from.
