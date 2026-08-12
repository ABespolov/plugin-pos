# Workflow

## The loop

Feature work runs one ticket at a time:

```
prototype → spec → critic → fold findings → implement → reviewer → one commit
```

**A ticket that touches UI starts in `../plugin-design`, not in an editor.** Run
its `serve.py` and look at the screen and every state of it that is drawn, then
read the decision-ledger rows that cover them. The prototype has already answered
what the screen contains, in what order, and how it behaves empty, loading and
mid-change — a spec that re-decides any of that is re-deciding it *worse*, with
less in front of it. Write the spec against what you saw, and where you disagree
with a drawn decision, say which artboard and why. See **The design** in
[CLAUDE.md](../CLAUDE.md).

The remaining steps are not conditional either. **The critic runs on every spec** —
no judgement about whether this one has holes worth finding, because that
judgement is exactly what the critic exists to distrust. On a spec that only
transcribes decisions already in `docs/` it comes back in a couple of minutes with
nothing; the cost is in reading findings, and there are none to read.

**One ticket is one commit** — the spec and the code it produced, together. The
order that matters is the order of *work*: the spec is written and critiqued
before a line is implemented, and the reviewer runs before anything is committed.
Splitting that into two commits buys nothing a reader wants — it makes them open
one commit for the decision and another for its consequence — and it makes the
first commit a state the tests never passed in.

**A ticket is a feature, not a layer.** It ends with something that runs: a model
committed in one ticket and the screen over it three tickets later is two
half-features and no working software. `docs/ARCHITECTURE.md` organises the code
the same way, and the tickets follow it.

Branch and commit carry the ticket: `feat/POS-003-…`, `POS-003: …`.

Finishing a change means reading your own **Acceptance** list and closing what is
open — that is how you hand work over, not a step in its own right. The reviewer
then checks the same list independently. Where the code contradicts the spec, the
code wins and the spec is corrected in the same change: a spec edited to match
what got built proves nothing.

One go-ahead on the spec covers the whole ticket. Execute it end to end **without
pausing for per-step confirmation** — batch related edits, run independent work in
parallel. Stop mid-execution **only** at a genuine fork, or before something hard
to reverse or outward-facing: a deploy, a push, a delete, a billed run. **Approving
a spec is not approval to deploy.**

Trivial edits (a rename, a one-line fix, a follow-up already asked for) need no
spec. Read-only exploration never needs confirmation. A trivial edit to a widget
still gets a look at the artboard it came from — that is thirty seconds, and it is
the whole difference between a fix and a drift.

**Never invent when something looks missing — ask.** For anything visual, look in
`../plugin-design` first: the state you think is undesigned is usually an
artboard, and the rule you think is missing is usually a decision-ledger row.
Search the code too; if it still isn't there, surface the gap and wait. A guess
gets rewritten against the real thing.

## Worktrees

Only when two sessions would otherwise edit the same files at once. Sequential
work on one ticket at a time stays on the main checkout — a worktree there is
ceremony. See [WORKTREES.md](WORKTREES.md).

## The critic and the reviewer

Two fresh-context agents in [.claude/agents/](../.claude/agents/). They catch what
*this* conversation rationalised.

**Every spec, before it is committed** → `spec-critic`, given the spec's path.

**After the change** → `code-reviewer`, before calling it done. **Pass
the explicit list of files touched** — never let it diff the whole tree, which
buries real findings in unrelated noise. The list spans every language the change
spans: `.dart`, `firestore.rules`, `pubspec.yaml`, native config.

**Brief both neutrally.** Never pre-declare part of a change "deliberate" or "not
a bug" — that blinds the reviewer to exactly that class of finding. If a choice
really is intentional, ask it to *verify the intent still holds*, not to skip it.

**Verify every finding against the code yourself.** Both agents false-positive;
relaying blindly is worse than not running them. Fold in the real ones, drop the
rest, say in one line what changed.

**One round, usually.** A second pass is due only when you folded in a *blocking*
finding — correctness, security, data loss, contract breakage. Nits get one pass
and no more. Keep a ledger of what you judged wrong, so a fresh context can't
re-raise it and stall the loop. Take what's left — taste, trade-offs — to the
user rather than looping on it.

"Go" / "do all of it" sets direction. It removes the per-step gate, not this loop.

## Verify library APIs against current docs

Firebase, Riverpod and the Flutter SDK change APIs between majors and sometimes
minors. **Do not write integration code from memory.**

1. Fetch the canonical page (`firebase.google.com/docs/…`,
   `pub.dev/packages/<pkg>`) and quote its example.
2. If it's gated, stubbed or absent — say so and ask. Do not guess.
3. On an unexpected error in third-party code, re-check the doc before adding a
   workaround: the call itself may be wrong.

Same for versions: `curl -s https://pub.dev/api/packages/<pkg> | jq -r .latest.version`.
The newest release may need a newer SDK than this project runs — Riverpod 3.4
does. Pin only for a real reason, recorded beside the constraint in
`pubspec.yaml`.
