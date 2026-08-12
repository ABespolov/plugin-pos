# Specs

One spec per ticket, written **before** its implementation and committed with it,
so one commit carries a decision and its consequence together. Copy
[TEMPLATE.md](TEMPLATE.md) to start one.

```
prototype → spec → critic → fold findings → implement → reviewer → one commit
```

A UI ticket is written against the drawn screen, not from scratch: open
`../plugin-design` first and list the artboards it covers. See
[docs/WORKFLOW.md](../docs/WORKFLOW.md).

The critic runs on **every** spec, with no judgement call about whether this one
needs it. If reality contradicts the spec, the code wins and the spec is corrected
in the same change — a spec quietly rewritten to match what got built proves
nothing.

Branch and commit both carry the ticket: `feat/POS-003-…`, `POS-003: …`.

**A ticket is a feature, not a layer** — it ends with something that runs. See
[docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md), which organises the code the same
way. Which specs exist is `ls`, and which are done is `git log`; neither is
tracked here.

Planned order — the design system's atoms, the menu feature's shared half (model,
rules, Firestore), the manager's screens over it, the order feature on the POS,
then the README.

Two orderings are decisions rather than convenience. The **menu comes before the
order**: it is how data gets into the system, there is no seed script by design,
so until the manager can write one the POS has nothing to render. The **atoms come
first** because both screens are assembled from them, and building them twice —
once per app, under deadline — is how two design systems are born.
