# AI slop

This codebase is written in long AI-driven cycles, and that process has one
systematic bias: **it adds.** Each iteration appends a guard, an explanation, a
parallel list, a compatibility field; almost none subtract. The result reads as
thorough and is progressively less load-bearing.

Never excused by "it works", "it's harmless", or "it's just a comment". Prefer the
verdict **delete this** over *improve this*.

## Two questions that open the lens

> **What should this change have DELETED and didn't?**

> **Does every changed line trace directly to what was asked?**

When a change claims to remove or replace something, verify the concept is gone
from *all* of: the model, Firestore persistence, the rules, both apps' UI, enum
members, comments, docs, tests. A "removal" that only stops rendering the thing is
not a removal.

## The patterns, by cause

### It cannot see what already exists

- **Duplicate helper** — a second `formatPrice` under another name or file.
- **Parallel vocabulary** — a new enum or lookup map for a concept already
  defined. Grep a few of its members across core and both apps.
- **Copy-paste proliferation** — the same block with the nouns swapped. Asked for
  "the same, but for orders", that is the cheapest plausible answer.

### It does not know your invariants

- **Defensive code for impossible states** — `try/catch` around what cannot throw,
  a null guard on a non-nullable, an unreachable `?? fallback`.
- **Validate everywhere** — the same check at three layers instead of once at the
  boundary.
- **Universal fallback** — every failure converted to default data regardless of
  whether it was recoverable. This is how a broken menu renders as an empty one.
- **Retry without a budget** — no cap, no backoff.

### It never ran the code

**"Almost right" logic** — passes the happy path, fails at the edges: off-by-one
boundaries, an empty or single-element list, a total assuming at least one line,
money rounding, a stream's first frame, two taps landing at once.

Read this class **adversarially, hunting a specific failure**. Plausibility is
what the generator optimises for, so reading for it confirms nothing.

### It is rewarded for looking thorough

- **Narrative comment** — English restating the line below.
- **Needless abstraction** — an interface with one implementation, a factory for
  one service, a generic wrapper used once.
- **Speculative configuration** — a flag for a case nobody asked for.
- **Boolean blindness** — `buildRow(true, false, true)`. Named parameters or an
  enum.
- **Generic names** — `data`, `result`, `item`. A name that fits any codebase
  describes nothing in this one.

### It has no memory of what it wrote earlier

- **Dead output** — computed, persisted or plumbed, and nothing reads it.
- **Vestigial concept** — a field or enum member persisted but influencing
  nothing. Delete it, or it is a live constraint and must say so in one
  present-tense line.
- **Dead helper from an abandoned approach.**
- **Additive-only refactor** — the message says "simplify", the diff is
  net-positive with no deletions. State the discrepancy.
- **Doc inflation** — a paragraph in `docs/` restating a rule a section above.
  These load into every session; duplication costs more here than in code.

### It cannot tell a real package from a plausible one

Roughly a fifth of packages models recommend do not exist, and a method that reads
correctly may belong to a version we do not have. Verify against pub.dev and
current docs — see [WORKFLOW.md](WORKFLOW.md).

## Tests are not exempt

- **Test deletion as a fix.** A failing test is a bug report.
- **Tautological test** — reproduces the implementation in its own assertions.
- **Snapshot everything** — accepting a regenerated expectation unread.

## Surgical changes

**Touch only what the task requires.** Drive-by refactoring buries the real change
and makes the diff unreviewable.

This does not contradict "prefer delete this". The distinction is ownership:
**what your change orphaned, you delete; unrelated dead code you found, you
mention.**

## The litmus test

> Would a senior engineer call this overcomplicated?

If yes, simplify before handing it back — not after the review says so.

Review-time version with the reporting format:
[.claude/agents/code-reviewer.md](../.claude/agents/code-reviewer.md).
