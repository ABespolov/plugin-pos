# Testing

```bash
fvm flutter test packages/core/test   # the shared logic
fvm flutter test apps/pos/test        # the POS's own feature tests
```

Two traps in that command, both of which look like your tests are broken:

- A bare `fvm flutter test` at the root reports `Test directory "test" not found`
  — the root package holds no code. Always name the package.
- Name the **`test/` directory**, never just the package. Naming the package walks
  into its `build/{ios,macos}/SourcePackages/` and runs the vendored Firebase
  packages' own suites — hundreds of them, a dozen of which fail to load. The
  analyzer's `exclude` does not apply to the test runner. This bites
  `packages/core` as much as the apps: it grew a `build/` of its own the moment it
  depended on `cloud_firestore`.

**Tests mirror the feature they cover** — `packages/core/test/menu/…`,
`apps/pos/test/features/order/…`. A test file that has to reach across two
features is telling you the code does too.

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
