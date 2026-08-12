# Firestore

All Firestore access lives in its feature's `data/` folder — for the menu, that is
`packages/core/lib/src/menu/data/`, because both apps read the same collection
(see [ARCHITECTURE.md](ARCHITECTURE.md)). Raw `Map<String, dynamic>` and string
field keys live there and in the model's own `fromMap` / `toMap`, which
[CODE_STYLE.md](CODE_STYLE.md) keeps in the class body — and nowhere else. Two
places, both named; a third is a defect.

## The realtime path

**Anything the POS must see change is a stream.** `snapshots()` end to end.

A `.get()` on a live path looks correct on first paint, then quietly goes stale
with no error shown — invisible until someone notices the menu is wrong. There is
no acceptable `.get()` on the menu path.

## Traps

Each produces a *silent* wrong result, not an exception. That is why they are
written down instead of discovered twice.

- **Rules are not filters — a query must prove its own permission.** Firestore
  evaluates a query against the set it *could* return, not against the documents
  that exist. A read rule gated on `available == true` fails
  `collection('menu').snapshots()` outright, even when every stored item is
  available. The `where` in core mirrors the condition in the rules, or the query
  is dead. Fetching a single document by ID is the exception — that one is checked
  against the actual fields.
- **Never `orderBy` a field that may be absent.** `orderBy` also filters for the
  field's existence: an item written without `sortOrder` doesn't sort last, it
  disappears from the query. Sort client-side, in core.
- **`serverTimestamp()` is null in the writer's own snapshot.** Latency
  compensation emits locally before the server resolves the sentinel, so a
  non-nullable `Timestamp` parse throws on the writing device on every write. Use
  `(data['updatedAt'] as Timestamp?)?.toDate()`.
- **A local write is acked before it lands.** On a flaky network the manager sees
  the new state and the POS never does. `metadata.hasPendingWrites` is the signal.
- **A listener rejected by the rules is not retried.** Whatever the cause — the
  query mismatch above, or a subscription starting before sign-in completes — the
  stream is terminated and never re-established; it sits in error until restart.
  Settle auth before the first listen, and have menu providers watch the uid so a
  change rebuilds the listener.
- **The offline cache answers a `get()` without saying so.** Persistence is on by
  default on mobile and not on web, so the same call returns fresh data on one
  device and yesterday's on another, with no error on either. A read that must be
  authoritative passes `Source.server`; on the menu path there is no `get()` to
  fix.

## Cost and latency

- **A listener bills a read per changed document — and a reconnect can bill the
  whole query again.** With persistence on, a listener offline for more than 30
  minutes re-bills as a fresh query when it comes back; without persistence, every
  reconnect does. A tablet that sleeps overnight re-reads the entire menu each
  morning. Open a listener only where streaming is the point — the menu. An order
  history or a one-off lookup is a `get()` on entry.
- **Don't block the UI on a round-trip that will succeed.** A sold-out toggle
  re-renders instantly from the snapshot it triggers; a spinner there is waste.
  The exception is a write the server can legitimately **reject** — block and
  confirm, so the user never sees a success that reverts a beat later.

## Data model

- **Money is `int` minor units everywhere.** Never a `double`, never summed in a
  widget. Formatting happens once, in core.
- **Category is a field on the item**, not its own collection — no second stream
  to join, and no empty-catalogue dead end where nothing can be created because no
  category exists yet.
- **Each app reads documents the other app's build has never seen.** They deploy
  separately and a floor tablet can run a months-old POS, so parsing ignores an
  unknown field and maps an unknown enum value to a defined member instead of
  throwing. That is a named concession to version skew, not licence to convert
  failures into default data. A meaning that changes takes a new field name — old
  builds keep reading the old one, and nothing has to be migrated.
- **One document, one writer, roughly one write per second.** Sustained writes
  above that to a single document return contention errors, which rules out the
  tempting "whole menu in one document, so the POS gets one snapshot" shape. An
  item is a document.
- **No binary data in a document.** A photo goes to Cloud Storage, its URL into
  Firestore. Documents cap at 1 MiB and an image is how that ceiling gets hit.
- **An order line copies name and price at the moment it is added** and does not
  follow later menu edits — a quoted price must not change under an open order.
  The divergence is surfaced to the cashier, never applied silently.

## Security rules

`firebase/firestore.rules`, deployed with
`firebase deploy --only firestore:rules`.

- **A rules change ships with the client code it governs** — the write *and* the
  read. A client writing a field the rules reject, rules permitting a write only
  one role should have, or a tightened read condition no query filters on, is a
  defect in the same change.
- **Reads and writes are gated on being signed in, and on nothing else — there is
  no manager role.** Neither app has a sign-in screen (`../plugin-design/STYLE_GUIDE.md`
  lists sign-in and roles under *deliberately not designed*), so both sign in
  anonymously and are indistinguishable to the backend: the counter tablet holds
  the same delete privilege as the manager's phone. A rule no build can satisfy is
  a rule that gets loosened in a panic later, so the rules enforce the item's
  *shape* instead, which is what protects this collection today. **The trigger to
  restore the role is the first deploy against a project whose id does not start
  with `demo-`** — the build flag that moves between them can arrive long before
  any sign-in UI does.
- **The rules permit what the current build writes, and not what it might.**
  A write the client cannot yet make has no rule; the rule lands in the ticket
  that makes the write, per the line above.
- **Only a client SDK is subject to the rules.** The emulator's REST endpoint
  (`/v1/projects/…`) is the admin path and bypasses them entirely — which is why
  the Emulator UI can seed a collection the app may not create, and why a rules
  change is verified from the app or the rules playground, never with `curl`.
- `get()` inside a rule costs a read and is privileged — it is not subject to the
  collection's own read rule. Don't "fix" a rule by loosening the document it
  reads.
- **Availability is enforced, not just displayed.** A sold-out item is not
  addable, and an open order holding one says so.
