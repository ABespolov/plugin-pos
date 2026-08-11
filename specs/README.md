# Specs

One spec per ticket, written and committed **before** its implementation, so the
history shows a decision taken up front rather than reconstructed afterwards.
Copy [TEMPLATE.md](TEMPLATE.md) to start one.

```
spec → critic → fold findings → commit the spec → implement → reviewer → commit
```

The critic runs on **every** spec, with no judgement call about whether this one
needs it. If reality contradicts the spec, the code wins and the spec is corrected
in the same change — a spec quietly rewritten to match what got built proves
nothing.

Branch and commit both carry the ticket: `feat/POS-003-…`, `POS-003: …`.

Planned order — models, order logic, Firebase, repository, manager app, POS app,
README. Which of them exist is `ls`, and which are done is `git log`; neither is
tracked here.

Two orderings are decisions rather than convenience. The manager app comes
**before** the POS: it is how data gets into the menu, and there is no seed script
by design, so until it exists the POS has nothing to render. Firebase comes
**after** the pure logic, so the parts that are worth testing are testable before
anything needs an emulator running.
