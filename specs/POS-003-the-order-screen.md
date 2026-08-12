# POS-003 — The order screen

## Goal

The counter's whole shift: the live menu as a grid of tiles, a ticket built by
tapping them, a running total, and every edit the manager makes arriving in both
— without a restart and without the cashier losing what they were doing. This is
the brief's second half ("the POS builds an order with a running total") and the
last screen the product needs.

It is also the first place the live-update requirement is *visible*: POS-001 made
the menu a stream, POS-002 made the manager write to it. Only here does a change
have somewhere to land while somebody is mid-task.

## Scope

**In:**

- `apps/pos/lib/features/order/` — the ticket model, the notifier over it,
  the order slab, and the screen that holds menu and slab together.
- Reconciling an open ticket against a menu that changes underneath it: sold out,
  re-priced, deleted, added.
- The news mechanism: a live edge on a tile that just changed, a dot on the
  category chip when the change landed where nobody is looking, a dot on the
  expander when it landed on a line that is hidden.
- The POS becomes the app's `home`; `_Placeholder` goes.
- POS copy in `en.json` aligned with the drawn screen, regenerated.

**Out:**

- **Taking payment.** There is a total and a Clear and no Charge. The brief ends
  at the running total; a commit action would need an `orders` collection, its
  rules, and a decision about what a receipt is — a product decision this ticket
  has no mandate for. `pos.checkout` is deleted rather than left as a promise.
- **Persisting the ticket.** It lives in memory for the life of the app. A
  reload clears it, which is the honest behaviour for a screen that never took
  money.
- **Multiple concurrent tickets, tabs, tables, a customer name.** Not drawn, not
  in the brief.
- **Landscape and phone widths.** The POS is a portrait tablet on a stand
  (`STYLE_GUIDE.md` § Reach). `designSize` is already 834×1194 and stays there.
- **A per-line note explaining a price change in numbers** ("was $4.50"). The
  drawn note is the two words `New price`; the number beside it is the new one
  and the line total moved with it.

## Design

### Artboards

Every state below is drawn. `../plugin-design`, screen `POSOrder`:

| Canvas | `_live.html?s=POSOrder&d=tablet&state=…` | What it fixes |
|---|---|---|
| the working prototype | *(no `state`)* | taps build the ticket, the timeline plays all five manager edits into it |
| POS · loading | `loading` | nine skeleton tiles, before the first snapshot |
| POS · blank menu | `blank` | the collection is empty |
| POS · empty order | `empty` | menu present, nothing rung up |
| POS · sold out live | `live` | a ticket line's item went unavailable |
| POS · new price | `price` | a ticket line's item was re-priced |
| POS · off the menu | `gone` | a ticket line's item was deleted |
| POS · change elsewhere | `elsewhere` | the change landed in a category not open |
| POS · order open | `open` | a ticket longer than fits, expanded |

`screens.jsx:172-441` is the reference implementation; the numbered constants
below are lifted from `screens.jsx:148-155`.

### The ticket — `domain/ticket.dart`

Pure Dart, no Flutter, no Riverpod. Hand-written, **not** freezed: `apps/pos`
has no code generator (nor does `apps/manager`, for the same reason POS-002 gave
— one class does not earn `build_runner` in a second app), and the ticket needs
neither `copyWith` nor JSON.

```dart
class TicketLine {
  const TicketLine({required this.itemId, required this.name,
                    required this.unitPrice, required this.quantity});
  final String itemId;
  final String name;
  final int unitPrice;   // minor units, snapshotted at the tap
  final int quantity;
  int get total => unitPrice * quantity;
}

class Ticket {
  const Ticket(this.lines);
  static const Ticket empty = Ticket([]);
  final List<TicketLine> lines;    // newest first
  int get total => …;              // sum of every line, including stopped ones
  bool get isEmpty / isNotEmpty;
  Ticket add(MenuItem item);
  Ticket bump(String itemId, int delta);
  Ticket withoutLine(String itemId);
}
```

Three decisions this shape carries, each already argued in the design repo:

- **The line keeps its own `unitPrice` and `name`** (`STYLE_GUIDE.md`, decision
  ledger: *Order lines carry their own unit price*). The ticket then survives its
  item being deleted mid-order, and a price edit becomes an event that happened
  *to* the line rather than a lookup that silently returns a different number.
- **Keyed by `itemId`, not by name.** The prototype keys by name because its
  fixture has no ids; Firestore's document id is the only stable identity, and it
  survives both a rename and a deletion.
- **`add` puts the line first and re-prices it** (`screens.jsx:240-252`). A tap
  makes that item the most recent whether or not it was already on the ticket, so
  the collapsed ticket always shows the last three things rung up and there is
  never anything to scroll to. The unit comes fresh from the tapped item, so
  ringing something up again adopts the price it is being sold at now — including
  for the units already on the line. `bump` does **not** re-order: a line must not
  move out from under the finger using its stepper.

`bump` returns the ticket unchanged when the delta would take a quantity below 1
— dropping the line is the screen's job, because it has to be animated first (see
*The choreography*).

### What a line has to say about itself — `domain/line_state.dart`

Derived from the live menu and the line, in pure Dart:

```dart
enum LineNote {
  soldOut, offMenu, newPrice;
  bool get isStopped => this != LineNote.newPrice;   // logic on the type
}

/// The menu indexed by id — the screen derives it once, not per line per build.
LineNote? noteFor(TicketLine line, Map<String, MenuItem> menu);
```

- item absent → `offMenu` (`Off the menu`, blocked) — stopped
- item present, `available == false` → `soldOut` (`Sold out`, blocked) — stopped
- item present, `price != line.unitPrice` → `newPrice` (`New price`, live)
- otherwise → nothing

A stopped line swaps its stepper for a `Remove` button (`OrderLine` already does
this on `isStopped`): you can no longer sell it, but taking it off the ticket
stays the cashier's move, never the system's.

**The prototype was wrong here, and is corrected in this change.** It applied a
re-price to the open ticket (`screens.jsx:181-185`, and again on the timeline at
`:217-219`) and took the note from its change log. `docs/FIRESTORE.md` is
explicit the other way: *an order line copies name and price at the moment it is
added and does not follow later menu edits — a quoted price must not change under
an open order. The divergence is surfaced to the cashier, never applied
silently.* The Flutter build follows the doc, and the design repo gets the
correction with the reason: the line keeps its unit, the drawn `price` artboard
reads `$9.00` with the cyan tag rather than `$10.50`, `stateOf` compares the two
numbers instead of reading the log, and the ledger row on unit prices in
`STYLE_GUIDE.md` gains the consequence.

Derived beats logged for a second reason: it self-heals. Ring the item up again
and the line adopts today's price, so the note goes because the divergence has.

**The total is the sum of every line, including stopped ones**
(`screens.jsx:311`). A number that quietly drops itself is a number the cashier
cannot check against the lines above it.

### The news — `domain/menu_news.dart`

Everything cyan on this screen is one mechanism: consecutive snapshots of the
same collection, diffed.

```dart
class MenuChange {
  const MenuChange({required this.itemId, required this.category,
                    required this.isNew});
}

class MenuNews {
  const MenuNews({this.byItem = const {}, this.unseen = const {}});
  final Map<String, MenuChange> byItem;      // the latest change per item
  final Set<MenuCategory> unseen;            // categories holding unread news
  MenuChange? changeFor(String itemId);
  bool hasNewsIn(MenuCategory category);
  MenuNews plus(List<MenuChange> changes);
  MenuNews markSeen(MenuCategory category);
  MenuNews withoutEdges();
}

/// Every change the manager can make, as one snapshot minus the one before it.
List<MenuChange> diffMenu(List<MenuItem> before, List<MenuItem> after);
```

`diffMenu` reports one change per item id: present after and not before →
`isNew`; before and not after, or `available` flipped, or `price` or `category`
differed → a change that is not new. A deleted item's category comes from the
*old* snapshot, the only place it still exists; a **moved** item's comes from the
new one, where the tile now is and where a dot has something to point at. A
rename alone is no news, because nothing on either screen draws it.

**Only arrival is told apart**, and only because the tile animates it. Sold out,
back, re-priced and deleted are the same cyan edge on the same tile — and a
deleted item has no tile at all, so its change exists purely to dot its category.
An enum of five kinds would be four values nothing reads.

**The screen owns the news, not a notifier.** `_Order` already receives
consecutive snapshots, so it diffs them in `didUpdateWidget` — before `build`,
which means the snapshot and the news it makes land in the same frame. That
matters: `MenuTile`'s arrival tween only plays if the tile is *first built* with
`isArriving` true, and a frame of skew would swallow it silently. A notifier over
the same `menuProvider` would be a second subscriber to one stream, holding a
shadow copy of its own state because a `Notifier` cannot read `state` in `build`.
There is one consumer; the news moves out of the screen when a second appears.

The cost, stated: the news lives as long as the screen. If the session dies and
the error branch replaces it, the accumulated dots go, and the first snapshot
after recovery is a shift starting again — no flood of edges. **The first
snapshot is never news**, or a cold start lights up every tile in the café.

`markSeen(MenuCategory)` drops a category from `unseen` — on a chip tap, and on
news landing in the category already open, which counts as read the moment it is
drawn (`screens.jsx:227-234`). The chip is additionally gated on
`category != selected`, so "the open category is never dotted" holds by
construction rather than by timing.

The **live edge expires** on one `Timer`, re-armed by each snapshot that carries
news: two seconds later `byItem` is cleared and `unseen` is not. `LiveEdge` fades
itself over `AppMotion.live` from the frame it is *built* on — so without expiry,
a tile remounted by a category switch or by `GridView`'s recycling would replay
news from an hour ago. Two known consequences, both shared with theprototype and neither drawn: a second change to the same item inside the window
does not re-flash (the flag never goes false, so the element is never rebuilt),
and a remount inside the window does re-flash.

### The ticket notifier — `providers/ticket_notifier.dart`

```dart
final ticketProvider = NotifierProvider<TicketNotifier, Ticket>(TicketNotifier.new);

class TicketNotifier extends Notifier<Ticket> {
  @override Ticket build() => Ticket.empty;
  void add(MenuItem item);
  void bump(String itemId, int delta);
  void remove(String itemId);
}
```

Four lines of forwarding, and deliberately no `clear()`: Clear is the screen
closing every row and letting each row's own timer take it off, so a line rung up
during those 180 ms survives it. A `clear()` on the notifier would be a second
path that quietly loses it.

**The names differ from `docs/ARCHITECTURE.md`'s tree**, which said
`domain/order.dart` + `providers/order_notifier.dart`: `OrderLine` is already
taken by the widget ported in the design commit, and `Order` beside it reads as
the same thing. The ticket is what `STYLE_GUIDE.md` calls it throughout. The doc
is corrected in this change, along with its line naming `@freezed` for a model in
an app — see `docs/CODE_STYLE.md`, corrected here too.

### The order slab — `widgets/order_slab.dart`

A fixed region with the lines scrolling inside it, never a panel that grows with
the ticket: the cashier is hitting targets at arm's length and the targets must
not move between taps (`STYLE_GUIDE.md` § Reach). Its height is derived from a
whole number of rows, so the scroll can never rest with a row sliced in half:

```dart
static const int restingRows = 3;        // whole lines visible at rest
static const int maxOpenRows = 13;       // the ceiling when expanded
static const double _headHeight = 68;    // holds whether or not Clear is showing
static const double _totalHeight = 108;

static double heightFor(int rows) =>
    _headHeight.r + AppSizes.orderRow.r * rows + 1 + _totalHeight.r;
```

Private constants beside the widget, not tokens: nothing else in either app has a
slab head or a total block, and `AppSizes.orderRow` — the one dimension the
prototype does share — is already a token. The `+ 1` is the `Rule`, unscaled
because `rule.dart` writes a raw `1`; everything else is `.r`, so the arithmetic
above is exact only at the 834×1194 design size.

**Thirteen rows, not the prototype's fourteen.** `heightFor(14)` is 1073 of the
1194 canvas, and the chips block above it is 104 — which fits only because that
canvas has no status bar. A tablet does, so fourteen covers the chips the cap
exists to protect. The row it costs is cheaper than a screen that overflows, and
the prototype is corrected to 13 in the same change.

Structure, top to bottom, inside `Slab(isPadded: false, borderRadius: top-only)`:

1. **Head**, `_headHeight`, `Row` between the expander and `Clear`.
   - When a line is hidden (`lines.length > _restingRows`) the *whole left half*
     is the expander button — `Label('Order', onSlab)`, the line count, a chevron
     up/down, and a `LiveDot` when a hidden line carries a note. A control hit at
     arm's length is the width of the thing it belongs to. Otherwise the same
     label sits there inert: the chevron is its own information scent and appears
     exactly when there is something behind it.
   - `Clear` (`ButtonKind.onSlab`, `ButtonSize.small`) only when the ticket has
     lines. The head holds its height either way.
2. **The lines**, `Expanded`, scrollable only when expanded. Empty ticket → the
   region keeps its height with `Tap an item to start.` vertically centred in it,
   because an empty ticket is still a ticket.
3. `Rule(isOnSlab: true)`.
4. **Total**, `_totalHeight`, `Label('Total', onSlab)` against
   `Money(size: display)`, baseline-aligned, `s20` vertical padding — 20 + the 68
   the numeral occupies + 20 is exactly the 108 (`screens.jsx:427-434`).

Expanded, the slab animates to `_height(openRows)` over `AppMotion.sheet` with
`AppMotion.easeOut` and gains `AppShadows.sheet` — the one shadow the system
allows, and only when it is a sheet over the menu rather than a panel beneath it.
`openRows` is **captured when it opens** (`min(lines.length, maxOpenRows)`, and
null while it is shut — one field, not a flag beside a count) and
not recomputed while open: sizing to the ticket avoids a screen of empty black,
but re-sizing live would move the total every time a line was removed, under the
finger doing the removing. Expanding is offered only while a line is hidden and
un-expands itself when the ticket shrinks back to what fits.

### The screen — `order_screen.dart`

A `Column`, not a `Stack`: chips, then the grid in an `Expanded`, then the slab.
The menu region is what gives way when the ticket opens, which is why it needs a
height to give.

`.when(skipLoadingOnReload: true)` exactly as the manager's — a provider Riverpod
is retrying holds its error, and without the flag a dead listener renders as a
screen that loads for ever. **Only the grid region is async**, because the slab
never moves (`STYLE_GUIDE.md` § Reach) and the chips row holds its height empty:

- `loading:` the same screen with no item list yet (`items == null` — the absent
  snapshot is the state, not a list plus a flag) and nine `MenuTileSkeleton`s
  where the tiles go — an empty chips row and the empty ticket at `$0.00` are
  part of that artboard, not a later frame.
- `error:` not drawn for the POS. It replaces the body with the manager's
  treatment in POS copy: the message centred, a ghost `Try again` that
  invalidates `uidProvider`. The ticket outlives it — the notifier is untouched —
  but is not on screen while the menu is unknown, because every line would read
  `Off the menu` against an empty list. The news does not outlive it: the screen
  owns it, and the snapshot after recovery is a shift starting.
- `data:` chips, grid, slab.

State held by the screen: the accumulated `MenuNews` and its expiry timer, the
selected `MenuCategory`, a `Timer` per closing line, the per-line tap counter
behind `emphasisCount`, and `openRows` — null while the sheet is shut.

**A category that empties out takes the selection with it**, in
`didUpdateWidget` and not merely in what is drawn: leaving `_selected` pointing
at an empty tab means the screen jumps back to it the moment the manager refills
that category — under the cashier's hand, mid-order. The menu indexed by id is
derived in `initState` / `didUpdateWidget`, not in `build` — the closing
choreography rebuilds three times per removed line (`CODE_STYLE.md`: build
renders, it does not derive). The chips row shows the fixed category order minus
the categories holding nothing — an empty tab wastes a cashier's tap — and keeps
its height with no chips in it, because on this screen nothing moves. If the
selected category empties out, the selection falls back to the first remaining
one.

No title bar. A heading reading "Menu" above a menu names the obvious; the
selected chip says which category, and nothing else has to.

An empty menu is a two-line message centred in the grid's own region:
`Nothing on the menu yet.` over `Items added in the manager app appear here.`

### The choreography

A line leaves the way it arrived — it closes, and the lines under it are pulled
up by the closing — so it has to stay on the ticket until the closing has
finished. Same shape as POS-002's delete, minus the Firestore write:

`Map<String, Timer> _closing` — a line the cashier took off, holding the timer
that will take it off the ticket 180 ms (`AppMotion.ui`) later. Clear is the same
move over every id at once.

The map *is* the mechanism, and that is the point. Ringing an item up again
cancels its timer and the line stays, at the top, with the quantity it had plus
the tap. Closing a line twice replaces the first timer with the second, so the
first cannot end a collapse it did not start. The prototype conflated cancelling
the animation with cancelling the removal and dropped the line the cashier had
just put back — corrected here in both.

Dropping a line that takes the ticket back to what fits also shuts the sheet, or
growing again would re-open it by itself at a row count captured for a different
ticket.

`OrderLine` renders `isLeaving` through `ClosingRow`, which keeps the content
visible while it collapses and stops taking taps for the 180 ms. Its
`emphasisCount` is a counter of taps on an item already on the ticket, so a
repeat tap reads as a second event. A line that is *new* has no entry animation —
`ClosingRow` opens from its resting height and `OrderLine` has no `isArriving`;
only the menu tile of a newly added item rises into place.

Both lists are keyed by document id (`ValueKey`) — `add` moves a line to the
front, and `ClosingRow`'s tween and `OrderLine`'s emphasis controller both live
on the element.

### Copy — `packages/core/assets/translations/en.json`

The drawn words win over the placeholders POS-001 left. `pos`:

| key | was | is |
|---|---|---|
| `title` | Order | Order |
| `total` | Total | Total |
| `clear` | `clear_order`: Clear order | Clear |
| `order_empty` | Tap an item to start an order | Tap an item to start. |
| `menu_empty` | The menu is empty | Nothing on the menu yet. |
| `menu_empty_hint` | — | Items added in the manager app appear here. |
| `line_sold_out` | — | *(uses `common.sold_out`)* |
| `line_off_menu` | `line_removed`: No longer on the menu | Off the menu |
| `line_new_price` | `line_repriced`: Was {previous}, now {current} | New price |
| `remove_line` | — | Remove |
| `load_failed` | — | Couldn't load the menu. |
| `checkout` | Charge {amount} | *deleted — see Scope/Out* |

Regenerated with `fvm dart run slang`; the generated file is committed.

### The undrawn states

Five, and each is a decision rather than a transcription:

1. **The menu fails to load.** Above — the manager's treatment in POS copy.
2. **An item deleted and re-created** takes a new document id, so the ticket's
   line stays `Off the menu` for ever and the new item is a separate tile. That
   is the honest reading: the thing the cashier rang up no longer exists. The
   prototype, keyed by name, silently un-stops the line instead.
3. **An item renamed under a line.** The line keeps the name it was rung up
   under and says nothing. A rename is not news on either screen, and a receipt
   that changes its own wording after the fact is worse than one that does not.
4. **A line scrolled out of view inside the expanded sheet.** The expander's dot
   only reports lines hidden by the *collapse*; once open, the news is on screen
   or one scroll away. No second affordance.
5. **The total wider than the money column.** `Money(size: display)` is a single
   line; six figures of minor units cannot be reached by a café ticket at the
   1–99999999 the rules allow per item, but the number is not truncated — it
   would overflow visibly rather than lie.

### Not touched

`firestore.rules` — the POS only reads, and POS-001's `allow read: if signedIn()`
already covers it. No rule change, so no rules harness run this ticket.

`apps/pos/test/widget_test.dart` is **deleted**: it asserted the placeholder's
`Order` heading, and the only "Order" left is inside a `Label`, which uppercases.
The screen's own tests replace it.

## Tests

`docs/TESTING.md` — the domain first, the widget layer only where a rule is
visible.

`apps/pos/test/features/order/domain/ticket_test.dart`
- a tap on an empty ticket makes a line of one at the tapped price
- a second tap on the same item is quantity two, and the line stays first
- a tap on an item already on the ticket moves it to the front
- a re-tap after a price change re-prices the whole line
- `bump` does not re-order, and will not go below one
- the total counts every line, including one whose item is gone

`apps/pos/test/features/order/domain/line_state_test.dart`
- absent item → off the menu, stopped
- unavailable item → sold out, stopped
- price differing from the line's unit → new price, not stopped
- a line matching its item → nothing

`apps/pos/test/features/order/domain/menu_news_test.dart`
- an item added, deleted, re-priced, sold out, back — one change each, and only
  the added one is `isNew`
- a deleted item's change carries the category it used to be in
- a rename alone is not news, a category move is
- an unchanged snapshot produces nothing
- looking at a category clears its dot and leaves its edge

`apps/pos/test/features/order/order_screen_test.dart` — the screen over a
`StreamController` the test pushes snapshots into, on an 834×1194 surface
- before the first snapshot: skeletons, no tiles, and the empty ticket already
  there
- an empty collection: the two-line message
- a session that dies mid-shift: the message and `Try again`
- tapping a tile adds the line and moves the total
- tapping a sold-out tile does nothing
- the stepper down from one closes the row and then drops the line
- ringing an item up again inside those 180 ms keeps the line
- Clear empties the ticket and the total returns to $0.00
- the chevron appears only past three lines, and expanding shows the fourth
- the collapsed list is `NeverScrollableScrollPhysics`
- an item going unavailable under an open ticket notes the line and swaps its
  stepper for Remove
- an item deleted under an open ticket keeps its line, its money and the total
- a re-priced item notes its line, **does not move the money**, and clears the
  note when the item is rung up again
- the first snapshot of a shift produces no edge and no dot
- a change in the open category is an edge and no dot, and the edge expires after
  `AppMotion.live`
- a change in a category that is not open dots that category's chip, and
  selecting it clears the dot
- a category that empties out and comes back does not pull the screen back to
  itself

## Acceptance

- [ ] `apps/pos` opens on the order screen; `_Placeholder` is gone.
- [ ] Before the first snapshot the grid is nine skeletons.
- [ ] An empty collection renders `Nothing on the menu yet.` centred, with the
      manager hint under it.
- [ ] The chips are the fixed category order, minus empty categories, at
      `AppSizes.controlMedium`, and the row holds its height with no chips.
- [ ] A category emptying out moves the selection to the first remaining one and
      does not take it back when that category refills.
- [ ] An item moved between categories is news in the category it landed in.
- [ ] A menu load failure shows the message and a `Try again` that re-resolves
      the session.
- [ ] Tapping an available tile puts a line at the top of the ticket at that
      item's current price and moves the total.
- [ ] Tapping the same item again is one line of quantity two, still at the top,
      and plays the emphasis rather than the arrival.
- [ ] A sold-out tile takes no taps.
- [ ] Stepping a line below one closes the row over `AppMotion.ui` and only then
      removes it; the lines beneath are pulled up by the closing.
- [ ] Ringing up an item whose row is still closing keeps the line: the pending
      removal asks again before it deletes anything, and Clear asks too.
- [ ] `Clear` closes every row at once and leaves an empty ticket; the panel does
      not move.
- [ ] The empty ticket reads `Tap an item to start.`, vertically centred, and the
      slab keeps the same height it has with lines in it.
- [ ] At 834×1194 the slab is `_headHeight + 64·rows + 1 + _totalHeight` tall at
      rest, with three whole rows.
- [ ] The expander exists exactly when a line is hidden, carries the line count
      and a chevron, and the whole left half of the head is its target.
- [ ] Expanding animates the slab to the captured row count over
      `AppMotion.sheet`, adds `AppShadows.sheet`, and caps at thirteen rows, so
      the chips stay uncovered on a tablet that has a status bar.
- [ ] The open slab does not re-size while lines are removed from it.
- [ ] The ticket un-expands itself when it shrinks to what fits, and does not
      re-open by itself when it grows again.
- [ ] `Clear` is absent from the head when the ticket is empty; the head does not
      change height.
- [ ] An item going unavailable notes its line `Sold out` and swaps the stepper
      for `Remove`; the line and its money stay on the ticket.
- [ ] An item deleted from the menu notes its line `Off the menu`, keeps its name
      and unit price, and stays until the cashier removes it.
- [ ] A re-priced item notes its line `New price` in the live tone, and neither
      the line total nor the running total moves — the tile shows the new price,
      the ticket the quoted one.
- [ ] The note clears by itself when the cashier rings the item up again at the
      new price.
- [ ] The total equals the sum of the lines shown, stopped lines included.
- [ ] A changed tile carries a live edge that holds and fades once, and a newly
      added item rises into place (`isArriving`); a new ticket line has no
      arrival animation.
- [ ] The edge record expires `AppMotion.live` after the latest news, so
      switching category does not replay old news; the dots do not expire.
- [ ] A change in a category that is not open dots that chip; selecting the
      category clears the dot; a change in the open category never dots it.
- [ ] A note on a line hidden behind the collapsed ticket puts a `LiveDot` on the
      expander.
- [ ] The first snapshot after a cold start produces no news of any kind.
- [ ] `pos.checkout` is gone from `en.json`; the drawn copy replaces the POS-001
      placeholders and the generated translations are committed.
- [ ] The collapsed list does not scroll; the expanded one does.
- [ ] `docs/ARCHITECTURE.md`'s `apps/pos` tree matches the files that exist, and
      its notifier rule and `docs/CODE_STYLE.md`'s model rule match what this
      ticket actually built.
- [ ] `../plugin-design` carries the re-price correction — `screens.jsx`, the
      `price` artboard and the `STYLE_GUIDE.md` ledger row — plus the cancelled
      removal and the expanded flag.
- [ ] `fvm flutter analyze` is clean; `fvm flutter test` passes for `core`,
      `design`, `manager` and `pos`.
