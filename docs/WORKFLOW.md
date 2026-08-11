# Workflow

## The plan gate

State the plan for non-trivial work and wait for **one** go-ahead. Then execute
end to end **without pausing for per-step confirmation** — batch related edits,
run independent work in parallel. The per-step gate is deliberately absent; the
plan gate is not.

Trivial edits (a rename, a one-line fix, a follow-up already asked for) need no
plan. Read-only exploration never needs confirmation.

Stop mid-execution **only** at a genuine fork, or before something hard to reverse
or outward-facing — a deploy, a push, a delete, a billed run. **Approving a plan
is not approval to deploy.**

**Never invent when something looks missing — ask.** Search for it first; if it
still isn't there, surface the gap and wait. A guess gets rewritten against the
real thing.

## One worktree per feature

Any new feature, refactor or non-trivial change starts in its own git worktree,
not on the shared checkout — two sessions in one directory overwrite each other's
edits to the same files. This is the default; do it without being asked. A
one-line fix, a rename or read-only exploration stays on the main checkout.

A fresh worktree in this repo needs no setup — FVM recreates its SDK symlink and
Flutter resolves the workspace on the first command. See
[WORKTREES.md](WORKTREES.md).

## The critic and the reviewer

Two fresh-context agents in [.claude/agents/](../.claude/agents/). They catch what
*this* conversation rationalised.

**Before a non-trivial plan** → `plan-critic`. Read "non-trivial" broadly: any
multi-file work, a new dependency or abstraction, a data-shape change, a
non-obvious naming or behaviour decision, anything hard to reverse. If you can
picture a hole in the plan, consult.

**After a non-trivial change** → `code-reviewer`, before calling it done. **Pass
the explicit list of files touched** — never let it diff the whole tree, which
buries real findings in unrelated noise. The list spans every language the change
spans: `.dart`, `firestore.rules`, `pubspec.yaml`, native config.

**Brief both neutrally.** Never pre-declare part of a change "deliberate" or "not
a bug" — that blinds the reviewer to exactly that class of finding. If a choice
really is intentional, ask it to *verify the intent still holds*, not to skip it.

**Verify every finding against the code yourself.** Both agents false-positive;
relaying blindly is worse than not running them. Fold in the real ones, drop the
rest, say in one line what changed.

**Loop, bounded.** Folding a *blocking* finding is a material revision, so another
pass is due. Loop only on blocking findings — correctness, security, data loss,
contract breakage; nits get one pass. Keep a ledger of what you judged wrong, so a
fresh context can't re-raise it and stall the loop. Stop after two clean
consecutive rounds or **three rounds**, whichever comes first. Take what's left —
taste, trade-offs — to the user.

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
