# POS-002 — The item sheet: create, edit, delete

## Goal

The manager stops being a viewer with one switch and becomes the app that owns
the menu: a sheet over the list that creates an item, edits its name, price and
category, and deletes it behind a confirmation. Serves the brief's fourth line in
full, and closes the loop POS-001 left open — after this ticket the menu the POS
will read in POS-003 is data this build put there, not an emulator export.

## Scope

**In:** `parseMoney`; the manager's item validation; the repository's three
remaining writes (`addItem`, `editItem`, `removeItem`) and the notifier intents
over them; `firestore.rules` for exactly those three; the manager's `New item`
button and the item sheet — form, validation on submit, delete confirmation —
assembled from the already-ported `Sheet`, `SheetHead`, `Field`, `AppChip`,
`Button` and `Rule`; the copy those states use; the row closing after a delete;
tests for the pure logic and for the sheet's two branches.

Three corrections come with it, each because this ticket is the first caller of
the thing being corrected:

- `ItemRow` loses the inert branch POS-001 put there.
- `ClosingRow` stops replacing its child with a blank box — as ported it
  *teleports* the row's content away and then animates emptiness, which is the
  one thing `STYLE_GUIDE.md`'s motion section forbids by name.
- `Sheet` learns about the keyboard, and `Field` learns `inputFormatters`.

**Out:**

- **Everything on the POS.** POS-003. `apps/pos` is untouched.
- **Availability inside the sheet.** `STYLE_GUIDE.md`'s ledger: it is one switch
  on the row behind the sheet, and two copies of one fact on one screen is one
  copy too many. New items arrive available; the sheet never writes the field.
- **Managing categories.** The four are a fixed list in shared code
  (`MenuCategory`), rendered as chips. No picker, no "+ New", no second
  collection — the ledger row and `FIRESTORE.md`'s *category is a field on the
  item* both say so.
- **A pending state on Save.** POS-001's spec predicted this would be the first
  write that blocks and confirms per `FIRESTORE.md`'s exception. It is not, and
  the reason is under *The undrawn states* — that prediction is superseded here
  rather than quietly dropped.
- **Undo, a trash bin, soft delete.** The confirmation is the safety, and the
  drawn copy says the deletion cannot be undone.
- **A `MenuDraft` model, and with it `freezed` in `apps/manager`.** See *Where
  validation lives* — the manager has no code generator today and this ticket
  does not give it one.
- **Search, reordering, bulk edit, duplicate-name enforcement.** None is drawn;
  the last one is a constraint Firestore rules cannot express, and what the sheet
  does instead is under *The undrawn states*.

## Design

**Artboards.** `Manager · menu list & item sheet — INTERACTIVE`, `Manager · item
sheet, new item`, `Manager · item sheet, editing`, `Manager · saved with nothing
filled in`, `Manager · delete confirm`, and `Manager · empty menu` again — the
`New item` button POS-001 deliberately did not render is what makes that state a
way in rather than a dead end. `screens.jsx:555-686` is the sheet; its header
comment carries the six decisions the ledger rows repeat: a sheet not a pushed
screen, Cancel and commit in the sheet's header, availability absent, category as
chips from a fixed four, Save never disabled with errors on the attempt, and the
confirmation replacing the sheet's body rather than stacking a second sheet.

Five things have **no artboard** and are settled under *The undrawn states*.

### The way in — `apps/manager/lib/features/menu/menu_screen.dart`

Two entrances, exactly as drawn: a full-width slab `New item` under the list
(`screens.jsx:539`, `Button(kind: .slab, isFullWidth: true, icon:
LucideIcons.plus)`, padded `s16 / screenPhone / s40`), and a row that opens on
tap.

The button is a **third child of `_Menu`'s `Column`, after the `Expanded`** — a
pinned sibling below the scrolling list, never the list's last item
(`screens.jsx:514-541` makes it `flexShrink: 0` for the same reason). It renders
in the **data** branch only — not in loading, not in error. Offering to create an
item into a menu that failed to load is offering a write whose result cannot be
shown; the empty menu is the state it exists for, and that state has data.

**`ItemRow` loses its inert branch.** `onOpen` becomes required, the widget is
`Pressable` again in every case, and the chevron comes back — POS-001 wrote that
branch with `POS-002 deletes this branch` beside it, and this is that. The row
now carries a switch *and* a chevron, which is the Shopify variant-row pattern
the ledger names.

`_Menu` becomes a `ConsumerStatefulWidget`: it owns opening the sheet from both
entrances and the closing rows, and nothing else. `build()` stays render-only
(`CODE_STYLE.md`), which here means the board is derived in `initState` and
`didUpdateWidget` rather than in `build` — the delete choreography below calls
`setState` three times, and a board derived in `build` would re-sort the whole
menu on each of them.

### `parseMoney` — `packages/core/lib/src/money/money.dart`

```dart
int? parseMoney(String input)
```

`formatMoney`'s inverse, and the only place a typed price becomes minor units.
Null means *not a price*; the sheet turns that into the drawn error.

A regex over the trimmed string, `^\d{1,6}([.,]\d{1,2})?$`, then

```dart
final minorUnits = whole * 100 + int.parse(fraction.padRight(2, '0'));
return minorUnits > 0 ? minorUnits : null;
```

Both halves of that matter. **The fraction is padded before it is parsed** —
`4.5` is 450, and the unpadded version returns 405, which is the kind of wrong
answer that ships. And **zero is rejected after the parse, not by the regex**:
`0`, `0.00` and `000000` all match the pattern, and none of them is a price.

Deliberately **not** `double.parse` followed by `* 100`: `4.35 * 100` is
`434.99999999999994` in IEEE 754 and `.toInt()` on that stores $4.34. A comma is
accepted because a decimal comma is what half of Europe types, and the field
already promises a decimal keypad.

Two bounds fall out of the shape — more than two decimals is not expressible in
minor units, and negatives cannot be typed into a decimal keypad. Six whole
digits is the one number here that is a decision: it caps a stored price at
`999999.99`, keeps the arithmetic inside `2^53` on the web as well as inside 64
bits on the VM, and mirrors the ceiling in the rules below. No drawn price is
near it.

Two things stop being private in the same file: `currencySymbol`, because the
sheet's price field prefixes the same `$` (`screens.jsx:658`) and a second
literal is a second place to change it, and `formatAmount(int)` — the digits
without the symbol — because the sheet opens an existing item on `4.50`, not on
`$4.50`. `formatMoney` becomes `'$currencySymbol${formatAmount(n)}'`. Stripping
the symbol at the call site instead is the silently-wrong version: `formatMoney`
writes the sign *before* the symbol, so `substring(1)` turns `-$1.00` into
`$1.00`.

**The prototype disagrees, and is corrected in this change.** `parsePrice`
(`screens.jsx:579`) is `Number(s.replace(',', '.'))`, so it accepts `4.567`,
`4.`, `.5`, `1e3` and a nine-digit price. Harmless where a price is a float,
impossible where it is minor units. `../plugin-design` gets the same regex and a
line saying why, per `CLAUDE.md`: where the Flutter build and the prototype
disagree, one of them is fixed in the same change, and here the Flutter side is
the one that is right.

### Where validation lives — `apps/manager/lib/features/menu/domain/item_validation.dart`

```dart
enum ItemError { nameMissing, nameTaken, priceInvalid }

ItemError? nameError(String name, {required List<MenuItem> menu, String? editingId});
ItemError? priceError(String price);
```

Top-level functions over a pure enum, in **the manager's** feature domain —
`menu_sort.dart` is the same shape one package over. Three rules decide the
address. `ARCHITECTURE.md`: data lives inside the feature that uses it and moves
out at the *second* consumer, and the POS parses nothing. `CODE_STYLE.md`: no
top-level pure helpers in a widget file, so it is not in the sheet. And the
alternative — a `freezed` `MenuDraft` — would drag `build_runner`, `freezed` and
the `analyzer` pin into an app that has no code generator at all, for one
throwaway form object. `AI_SLOP.md` says delete rather than add.

The error is an **enum, not a sentence**: copy lives in slang, slang's output
imports Flutter, and `ARCHITECTURE.md` keeps `domain/` free of it. The domain
names the fault, the sheet renders the words.

`nameError` mirrors `screens.jsx:583,606`: blank after trimming is
`nameMissing`; a case-insensitive, trimmed match against **another** item's name
is `nameTaken`; the item being edited is skipped by `editingId`, so re-saving
without touching the name is not a collision with itself. `priceError` is
`parseMoney(price) == null`. Category needs no validation — one of four is always
selected and there is no way to type a fifth.

`priceError` returning a one-member enum is deliberate: the sheet renders both
fields' errors through one `ItemError → String` mapping, and a `bool` for one and
an enum for the other would split that into two shapes for one job.

### The repository's three writes — `menu_repository.dart`

```dart
Future<void> addItem({required String name, required int price,
                      required MenuCategory category});
Future<void> editItem({required String id, required String name,
                       required int price, required MenuCategory category});
Future<void> removeItem(String id);
```

Named values, and no `MenuItem.toMap()`. `available` and `createdAt` are the
repository's to set on create and are the two fields an edit must not touch, and
a `FieldValue` sentinel has no business in a domain class — `ARCHITECTURE.md`
allows `cloud_firestore` in a model for `Timestamp` inside `fromMap`, which is a
read. Field keys stay in `data/` and in `MenuItem.fromMap`, the two places
`FIRESTORE.md` names.

`addItem` writes `available: true` and `createdAt: FieldValue.serverTimestamp()`
through `.add()`, so the id is Firestore's. The new row appears at the end of its
group until the server resolves the sentinel, because `sortedMenu` puts nulls
last — POS-001 built that behaviour and this is the write that first exercises
it.

`editItem` is `.update()` with three keys and **never `.set()`**: a full write
would drop `createdAt` and move the row, and — the trap worth the line — `.set()`
on a document deleted from another device silently *recreates* it. `.update()`
fails instead, which is the correct outcome for a sheet opened over an item that
no longer exists.

`removeItem` is `.delete()`.

### `MenuEdits` — `apps/manager/lib/features/menu/providers/menu_edits.dart`

Two intents beside `setAvailability`:

```dart
Future<void> submit({String? id, required String name, required int price,
                     required MenuCategory category});
Future<void> remove(String id);
```

One `submit`, not `create` and `save`: the id is the discriminator and it is
already in hand, so branching in the notifier keeps the branch out of the widget.
Each reports rather than rethrows, exactly as `setAvailability` does — see *The
undrawn states* for why that is still right for a write with a form behind it.

`ARCHITECTURE.md`'s manager tree lists `providers/menu_editor.dart` — *the
sheet's draft state and its intents* — and that file is not written. The form's
state is two `TextEditingController`s, a category, and three flags, all of which
live in the sheet's `State` for one route's lifetime; a notifier over it would be
a second copy of the same text, synchronised by hand. The intents land on
`MenuEdits`, which is already the manager's writes. The doc row is corrected in
this change, per `CLAUDE.md`.

### The sheet — `apps/manager/lib/features/menu/item_sheet.dart`

A `StatefulWidget`, no Riverpod: it is a form that returns what the manager
asked for, and the screen makes the writes. That keeps it testable with
`pumpWidget` and no `ProviderScope`, and it is what makes the choreography below
possible at all.

```dart
sealed class ItemSheetResult {}

final class SaveItem implements ItemSheetResult {
  const SaveItem({required this.name, required this.price,
                  required this.category, this.id});
  final String? id;
  final String name;       // trimmed
  final int price;         // minor units
  final MenuCategory category;
}

final class DeleteItem implements ItemSheetResult {
  const DeleteItem();
}
```

Sealed, so the screen's `switch` over the result is exhaustive and adding a third
outcome later breaks the compile rather than falling through (`CODE_STYLE.md`).

Opened with `Sheet.show<ItemSheetResult>` (POS-001 ported it; it pushes a
barrier-less route that paints its own scrim). Cancel, the scrim and the system
back gesture all pop with null — three ways out that cost nothing, which is the
point of a sheet over a visible list.

The `State` holds two `TextEditingController`s, two `FocusNode`s, the selected
`MenuCategory`, and `_hasTried` / `_isConfirming` / `_isLeaving`. All four
disposables are disposed (`CODE_STYLE.md`: everything that subscribes,
unsubscribes). There is no draft object held anywhere — the result is built at
submit time from the controllers.

**The form** (`screens.jsx:643-685`), in a `Sheet(hasHandle: true, isPadded:
false)`:

- `SheetHead(onCancel:, cancelLabel: t.common.cancel, action: Button(kind: .slab,
  size: .small))`, the commit labelled `Add item` or `Save changes`. The label is
  passed because `SheetHead`'s default is a hard-coded English `'Cancel'` — the
  design package cannot reach slang. In the header because the bottom third of a
  phone sheet belongs to the keyboard: the ledger row, and the reason Drinkit's
  full-width footer CTA was looked at and rejected.
- the body scrolls and the head does not — `Flexible(child:
  SingleChildScrollView(...))` **below** `SheetHead`, inside the sheet's own
  `Column`. Scrolling the whole sheet would carry the commit button out from
  under the keyboard, which is the one thing its placement exists to prevent.
- body padded `s24 / screenPhone / s40`, `s20` between the three groups.
- `Field` for the name, hint `Flat White…`, capped at 60 characters by a
  `LengthLimitingTextInputFormatter` — which is why `Field` gains an
  `inputFormatters` parameter.
- `Field` for the price, prefix `currencySymbol`,
  `TextInputType.numberWithOptions(decimal: true)`, hint `0.00…`.
- `Label('Category')` over a `Wrap` of `AppChip`s, `s8` gaps, one selected.
- when editing: a `Rule`, then a full-width `Button(kind: .blocked, icon:
  LucideIcons.trash_2)` — far from the commit at the other end of the sheet, so
  the thumb reaching for Save cannot find it.

**Nothing autofocuses.** The sheet opens showing the whole form — both fields,
the four chips, and on an existing item the delete button; raising the keyboard
on open would hide half of what was just opened, and no artboard shows the sheet
above a keyboard. The first tap is the manager's.

**Validation on submit.** Save is never disabled (`STYLE_GUIDE.md`: a greyed-out
button that will not say what is wrong is a dead end). Tapping the commit sets
`_hasTried`; while it is false no error renders however wrong the fields are.
With it set, errors render under the offending field, the border goes blocked,
and the **first** bad field takes focus — name before price
(`screens.jsx:616-622`). Errors then clear as each field is fixed, which falls
out of re-validating on `onChanged` once `_hasTried` is true. A valid submit pops
with `SaveItem`.

The menu the name is checked against is passed in from the screen, which already
has the board. The sheet does not watch `menuProvider`: a duplicate check that
re-runs under the manager's fingers is a check that can change its answer between
reading it and acting on it — see *The undrawn states* for what the frozen list
costs.

**`_isLeaving` guards every exit.** Two taps on Save pop two routes; the
prototype has the same guard (`screens.jsx:600`) for the same reason.

### The delete confirmation

Same route, same `State`, `_isConfirming` swaps the body
(`screens.jsx:627-641`): a `Heading(size: .sub)` reading `Delete {name}?`, one
ink-soft line, then a blocked full-width `Delete` over a ghost full-width
`Cancel` — and **no handle**. `Sheet(hasHandle: false)` also stops the scrim
dismissing it, which is the contract the ported atom already carries: the handle
promises it can be swiped away, so a confirmation never gets one.

The system back gesture is not covered by that, and would pop the whole sheet
past a confirmation the manager has not answered. `PopScope(canPop:
!_isConfirming, onPopInvokedWithResult: …)` turns it into the same thing Cancel
does — back to the form. Confirming pops with `DeleteItem()`.

### The choreography — the sheet leaves, then the row closes

`screens.jsx:480` spends four lines on this: the sheet has already slid away by
the time the row starts closing, so the two are one after the other rather than a
panel leaving and a list jumping in the same frame.

Flutter's `push` future completes when `pop` is *called*, not when the reverse
transition ends, so the screen's delete branch is:

```dart
final edits = ref.read(menuEditsProvider.notifier);   // before the sheet is shown
final result = await Sheet.show<ItemSheetResult>(…);
…
await Future<void>.delayed(AppMotion.ui);             // the sheet is gone
if (mounted) setState(() => _leaving.add(id));
await Future<void>.delayed(AppMotion.ui);             // ClosingRow collapses the row
await edits.remove(id);
if (!mounted) return;
setState(() => _leaving.remove(id));
```

Three things about it are load-bearing:

- **The write is never skipped.** The notifier is read *before* the sheet is
  shown and the `mounted` checks guard the `setState`s and nothing else. A
  `mounted` check between the sheet and the write would drop a deletion the
  manager watched themselves confirm — this screen can be replaced by
  `_LoadFailed` while the sheet is open — and reading `ref` after that point is
  what forces the question at all.
- **`_leaving` is cleared when the write settles**, and `remove` never throws. On
  success the row has already left with the snapshot and the `setState` is a
  no-op; on a rejection the row comes back *visible*, which is the whole feedback
  story under *The undrawn states*. A flag that is only ever set leaves a
  permanent invisible row.
- **It is a `Set<String>`.** The list stays live through those 360 ms and a
  second delete would overwrite a single field mid-collapse.

Writing *after* the animation rather than before is what makes it work: the
snapshot that removes the row can only arrive once the delete is sent, so the row
is already collapsed when the list loses it.

Create and edit need none of this. The sheet leaves, the write goes immediately,
and the row arrives or changes when the snapshot lands.

### `ClosingRow` — `packages/design/lib/src/widgets/closing_row.dart`

As ported it swaps its child for `SizedBox(width: double.infinity)` the instant
`isLeaving` flips, so the name, price, switch and chevron vanish on one frame and
what fades and collapses afterwards is an empty box. `tokens.css:167-170`
(`app-line-out`) animates height `64→0` **and** opacity `1→0` with the content
still in place, and `STYLE_GUIDE.md`'s *nothing vanishes on a frame* is the rule
it breaks. This ticket is its first caller, so it is fixed here:

```dart
TweenAnimationBuilder<double>(
  tween: Tween(end: isLeaving ? 0 : 1),
  duration: AppMotion.ui,
  curve: AppMotion.easeOut,
  child: child,
  builder: (context, factor, child) => ClipRect(
    child: Align(
      alignment: Alignment.topCenter,
      heightFactor: factor,
      child: Opacity(opacity: factor, child: child),
    ),
  ),
)
```

One driver for both properties, which is what the token file describes and what
`STYLE_GUIDE.md`'s *one movement per frame* asks for; the child stays mounted the
whole way down. POS-003's order lines get the fix for free.

It also takes the taps: an `IgnorePointer` while leaving. That is what lets
`ItemRow` keep its `onOpen` for the whole animation — nulling the callback to
stop a tap hands `Pressable` a disabled control, and the row would drop to
`AppOpacities.disabled` on the single frame it starts closing, which is the same
teleport in a smaller dose.

### `Sheet` and the keyboard — `packages/design/lib/src/widgets/sheet.dart`

Three Flutter-only additions the prototype cannot show, because a browser mock
has neither a keyboard nor Material:

- the sheet is padded by `MediaQuery.viewInsetsOf(context).bottom`, applied
  **outside** the sheet surface, or the keyboard covers the fields it was opened
  to fill. A `Scaffold`'s `resizeToAvoidBottomInset` consumes the inset for its
  own subtree only and never reaches another route.
- its body is `Flexible`, so the content column is laid out against bounded
  height rather than the unbounded main-axis constraint a `Column` hands a
  non-flex child. Without it the sheet's own `SingleChildScrollView` cannot size
  itself, and a form taller than the space left by the keyboard overflows.
- its body sits on a transparent `Material`. The sheet is a route of its own, so
  the app's `Scaffold` is not above it and a `TextField` in the body has nothing
  to be printed on — it throws `No Material widget found`. Transparent, because
  the surface is already painted and ink splashes are not in this design.

None is a design change — `STYLE_GUIDE.md` already puts the actions in the
header *because* the keyboard owns the bottom third, and these two make that true
rather than assumed. Nothing in `../plugin-design` changes for them.

### `firebase/firestore.rules`

Three writes arrive, so three rules arrive with them — `FIRESTORE.md`: a rules
change ships with the client code it governs, and the rules permit what this
build writes and not what it might.

```
allow create: if signedIn() && isNewItem();
allow update: if signedIn() && (isAvailabilityFlip() || isFieldEdit());
allow delete: if signedIn();
```

`isAvailabilityFlip()` is POS-001's rule unchanged, `available` key only and
`available is bool`. **The field checks do not gate it.** They gate `isNewItem()`
and `isFieldEdit()` and nothing else, because `hasOnly(['available'])` already
proves the write touches nothing else — and because the Emulator UI seeds through
the admin path (`FIRESTORE.md`), so a hand-seeded document with a `price` of `0`
would otherwise become a row whose sold-out switch fails silently for ever.

`isNewItem()` requires exactly the five keys this build writes, `available ==
true` (new items arrive available — the design decides it, so the rule holds it),
and `createdAt == request.time`, which is what a `serverTimestamp()` sentinel
resolves to and what a client-chosen date cannot fake. `isFieldEdit()` is
`affectedKeys().hasOnly(['name', 'price', 'category'])`, which is how `createdAt`
and `available` are protected from the sheet without naming a role.

The three shape checks, one per field: `name is string && size() > 0 && size() <=
60`, `price is int && price > 0 && price <= 99999999`, and `category in
['coffee', 'tea', 'pastry', 'cold']`. That list is `MenuCategory.wire` spelled
out — rules cannot import the enum, so a fifth category is a change in two files
and the rule comment says which. The price ceiling is `parseMoney`'s six digits
in minor units. The name's 60 is the one number with no drawn source: it is a cap
on what a signed-in client can store in a field with no other bound, and the
client mirrors it with a formatter so the two cannot disagree. The longest name
in the fixture is `English Breakfast`, at 17.

Delete is gated on being signed in and nothing else, which — as `FIRESTORE.md`
says out loud — means the counter tablet holds the same delete privilege as the
manager's phone. The trigger to restore a role is unchanged: the first deploy
against a project whose id does not start with `demo-`.

**Verification.** From a client SDK against the emulator, never over its REST
endpoint, which is the admin path and bypasses rules entirely. The harness is
`@firebase/rules-unit-testing` run from the session scratchpad, as in POS-001:
**nothing npm enters this repo** — no `package.json`, no lockfile, no second
setup step in a workspace whose whole story is `fvm flutter pub get`. What ships
is the matrix, which ran **27 of 27 as specified**:

| Write | Result |
|---|---|
| read the collection, signed in / signed out | allow / deny |
| read another collection | deny |
| create the five keys, `available: true`, `createdAt` sentinel | allow |
| create signed out | deny |
| create with `available: false` | deny |
| create with a sixth key / missing a key | deny |
| create with a client-chosen `createdAt` | deny |
| create with an empty name / a 61-character name | deny |
| create with `price` `0` / negative / `100000000` | deny |
| create with `category: 'wine'` | deny |
| update `name`, `price` and `category`; and `name` alone | allow |
| update `available` only, signed in / signed out | allow / deny |
| update `available` on a document the shape checks refuse | allow |
| update mixing an edit and the flip | deny |
| update touching `createdAt` | deny |
| update to an invalid price / an unknown category / a non-bool `available` | deny |
| delete, signed in / signed out | allow / deny |

The manager's own three writes were then run against those rules from the app's
repository and notifier — add, edit, delete against a running emulator — and the
menu stream saw each of them: the created item arrived `available` with a
server-resolved `createdAt`, the edit kept that same `createdAt` (which is what
`.set()` would have dropped), and the delete left the collection as it started.

### The undrawn states

Five, settled here rather than in passing:

1. **A write that fails.** The sheet closes, the write goes, and if the server
   rejects it Firestore rolls the local write back: the created row vanishes, the
   edited name snaps back, the deleted row returns. That rollback is the
   feedback, and it is the same mechanism POS-001 settled for the toggle. The
   notifier reports the exception through `FlutterError.reportError`; nothing is
   rendered, because no snackbar, toast or spinner is drawn anywhere in this
   design.

   This **supersedes POS-001's prediction** that Save would be the first write to
   block and confirm per `FIRESTORE.md`'s exception. Two reasons. A Firestore
   write's future does not complete while the device is offline — it completes on
   the server ack — so a sheet that waits for it freezes exactly when the
   register is offline, which is the case `STYLE_GUIDE.md` already says the
   product survives. And blocking needs a pending state on the commit button that
   is not drawn; inventing one to guard against a rejection the rules make
   unlikely is the trade running backwards. `FIRESTORE.md`'s exception is for a
   write the server can *legitimately* reject, and these three are shape checks
   the client cannot fail without a bug.
2. **The item is deleted from another device while its sheet is open.** Save then
   `.update()`s a document that is gone: it fails and is reported, and the sheet
   cannot resurrect it — the whole reason the write is `.update()` and not
   `.set()`. Here there is no local write to roll back, so **the row's absence is
   the feedback**: the sheet closes onto a list that no longer has the item, which
   is the truth.
3. **Two items with the same name.** Rules cannot express uniqueness across a
   collection without a second index document, and nothing in this app keys off a
   name — the document id does. So the check is a courtesy against the list the
   sheet was opened with. It can lose a race, and it can also *stick*: rename the
   colliding item from another device and this sheet keeps reporting `nameTaken`
   until it is closed and reopened. Both cost a moment of the manager's time and
   neither can corrupt the menu, which is why the frozen list is still the right
   trade.
4. **A very long name.** The rules cap it at 60 characters and the field stops
   accepting them at the same number; the row has ellipsised overflow since
   POS-001. No counter is rendered — none is drawn, and a counter on a limit
   nobody will reach is noise.
5. **The keyboard.** No artboard shows the sheet above one. The sheet sits on top
   of it, its body scrolls, its header does not, and nothing autofocuses.

### Copy — `packages/core/assets/translations/en.json`

Six of the sheet's keys already exist from the scaffold and keep their names:
`newItem`, `fieldName`, `fieldPrice`, `fieldCategory`, `deleteConfirm` (`Delete
{name}?`), and `common.cancel` / `common.delete`, which are the confirmation's
two buttons.

Nine are added, transcribed from the artboards rather than paraphrased:

| Key | String |
|---|---|
| `addItem` | `Add item` |
| `saveChanges` | `Save changes` |
| `namePlaceholder` | `Flat White…` |
| `pricePlaceholder` | `0.00…` |
| `deleteItem` | `Delete item` |
| `deleteWarning` | `It leaves the counter immediately. This cannot be undone.` |
| `nameMissing` | `Give the item a name.` |
| `nameTaken` | `There is already an item with this name.` |
| `priceInvalid` | `Enter a price, like 4.50.` |

Two go: `manager.editItem`, whose job the two commit labels do, and
`manager.invalidPrice` — its scaffolded `Enter a price like 3.50` is neither the
drawn wording nor the drawn number. `common.save` goes with them: the commit is
`Add item` or `Save changes`, never the bare verb, so it has no caller left.

Regenerating is `fvm dart run slang` in `packages/core`; the output is committed.

### Tests

Per `TESTING.md`, each names a regression:

`packages/core/test/money/money_test.dart` — `parseMoney`:
- `4.50`, `4,50`, `4` and a padded ` 4.50 ` reach the right minor units;
- **`4.5` is `450`** — the unpadded fraction returns 405, and that is the bug this
  line exists to stop;
- **`4.35` is `435`** — the float trap, pinned;
- `` , `abc`, `0`, `0.00`, `-1`, `4.567`, `4.`, `1e3` and a seven-digit whole
  part are all null;
- `parseMoney(formatAmount(n)) == n` round-trips, and `parseMoney` rejects
  `formatMoney`'s output because of the symbol.

`apps/manager/test/features/menu/item_validation_test.dart`:
- a blank and a whitespace-only name are `nameMissing`;
- a name matching another item's, differing only in case or padding, is
  `nameTaken`;
- the edited item's own name is not a collision with itself;
- an unparseable price is `priceInvalid`, and a valid pair has neither error.

`apps/manager/test/features/menu/menu_edits_test.dart` — extended:
- `submit` without an id adds, with an id edits, and sends what it was given;
- `remove` sends the id;
- a rejected write is reported rather than thrown, for the new intents too.

`apps/manager/test/features/menu/item_sheet_test.dart`:
- saving with nothing filled in renders both errors and does **not** pop —
  `Manager · saved with nothing filled in`, and the regression is a sheet that
  closes over an invalid draft;
- no error renders before the first attempt, however empty the form;
- fixing the name and saving pops with a `SaveItem` carrying the trimmed name and
  the parsed minor units;
- `Delete item` replaces the body with the confirmation and takes the handle
  away; its Cancel returns to the form; its Delete pops with `DeleteItem`;
- at 390×844 with `viewInsets.bottom: 336`, the head, both fields and the commit
  are all found and no `RenderFlex` overflows.

`packages/design/test/closing_row_test.dart`:
- a leaving row still reads its own name while its height collapses to zero —
  the ported version swapped the child for a blank box, so what animated was
  emptiness and the content vanished on a frame;
- a leaving row takes no more taps, which is what lets the row it wraps keep the
  callback that keeps it at full opacity.

`apps/manager/test/features/menu/menu_screen_test.dart` — the POS-001 case
asserting no chevron and no `New item` button is **replaced**, not deleted: every
row now opens, and the button renders in the empty state and the populated one.

No test for the three repository calls: `TESTING.md` skips thin wrappers around
Firebase, and what is worth pinning there — that `.set()` would recreate a
deleted document — needs the emulator, so the rules matrix covers that ground
instead.

## Acceptance

- [x] `parseMoney('4.50')`, `('4,50')`, `(' 4.50 ')` are `450`; `('4.5')` is
      `450`; `('4')` is `400`; `('4.35')` is `435`.
- [x] `parseMoney` returns null for ``, `abc`, `0`, `0.00`, `-1`, `4.567`, `4.`,
      `1e3` and `1234567`.
- [x] `grep -n 'double\|toDouble' packages/core/lib/src/money/money.dart
      apps/manager/lib/features/menu/domain/item_validation.dart
      apps/manager/lib/features/menu/item_sheet.dart` finds nothing.
- [x] `currencySymbol` and `formatAmount` are public in `money.dart`, and the
      sheet's `$` is that constant; no call site strips a symbol by index.
- [x] Validation lives in `apps/manager/lib/features/menu/domain/`, returns
      `ItemError`, and imports no Flutter, no slang and no Riverpod; no
      `MenuDraft` exists, and `apps/manager/pubspec.yaml` gains no code generator.
- [x] A blank name, a name already taken by another item (case- and
      whitespace-insensitive), and an unparseable price each produce their error;
      the edited item's own name does not.
- [x] `FirestoreMenuRepository` exposes `addItem`, `editItem` and `removeItem`
      alongside the POS-001 two, still contains no `.get()`, and `editItem` uses
      `.update()`.
- [x] `addItem` writes `available: true` and `createdAt:
      FieldValue.serverTimestamp()`, and the new row appears at the end of its
      group before the server resolves the sentinel.
- [x] No `Map<String, dynamic>` and no Firestore field-key string appears outside
      `menu/data/` and `MenuItem.fromMap`; `MenuItem` still has no `toMap`.
- [x] `MenuEdits` has `submit` and `remove` beside `setAvailability`, each
      reporting a rejection rather than rethrowing; no `menu_editor.dart` exists.
- [x] The `New item` button is full-width slab with a plus icon, sits below the
      scroll region rather than inside it, and renders in the empty state and the
      populated one — and in neither the loading nor the error state.
- [x] `ItemRow.onOpen` is required, every row is `Pressable`, and the chevron is
      back.
- [x] The sheet opens on `Add item` with an empty form and the first category
      selected; it opens on `Save changes` with the item's own values and its
      price without the symbol.
- [x] Nothing in the sheet autofocuses.
- [x] Cancel, the scrim and the system back gesture each close the form and write
      nothing; during the confirmation, back returns to the form instead.
- [x] No error renders until the commit is tapped; after it, the first offending
      field takes focus and each error clears as its field is fixed.
- [x] The commit is never disabled, and two taps on it pop one route.
- [x] Availability appears nowhere in the sheet, and no write from the sheet
      touches `available` or `createdAt`.
- [x] Category is four chips from `MenuCategory.values`, exactly one selected,
      with no free-text entry and no way to add a fifth.
- [x] Both `TextEditingController`s and both `FocusNode`s are disposed.
- [x] `Delete item` replaces the sheet's body in the same route, the confirmation
      has no handle and cannot be dismissed by the scrim, its Cancel returns to
      the form, and its `Delete` closes the sheet.
- [x] After a confirmed delete the sheet is gone before the row starts closing,
      the row collapses **with its name, price and switch still in it**, and the
      delete is written after the collapse.
- [x] A delete the server rejects leaves the row back on screen and visible, not
      a zero-height ghost; a screen disposed mid-sequence still sends the delete.
- [x] `ClosingRow` keeps its child mounted for the whole animation and drives
      height and opacity from one value.
- [x] Every `await` in a `State` is followed by a `mounted` check before it
      touches the tree, and every fire-and-forget call is an explicit
      `unawaited(...)`.
- [x] A widget test at 390×844 with `viewInsets.bottom: 336` finds `SheetHead`,
      both `Field`s and the commit, and reports no overflow.
- [x] `firestore.rules` permits create with exactly the five keys, `available ==
      true` and `createdAt == request.time`; an edit of only `name` / `price` /
      `category`; POS-001's availability flip; and delete — and the matrix in this
      spec is filled in from a run against the emulator.
- [x] The availability flip is not gated on the other three fields' shape, so a
      document seeded through the admin path stays toggleable.
- [x] Rules were verified from a client SDK, and no `package.json`,
      `node_modules` or lockfile entered the repo.
- [x] The rules' category list and `MenuCategory.wire` agree, and the rule says
      where the other copy is.
- [x] Creating, editing and deleting run through this app's own repository and
      notifier against the emulator, and each arrives on the menu stream — the
      new item `available` with a server-resolved `createdAt`, the edit with that
      same `createdAt` still on it, the delete leaving the collection as it
      started.
- [x] Every new user-facing string comes from slang and matches the artboard word
      for word; `translations.g.dart` is regenerated and committed;
      `common.save`, `manager.editItem` and `manager.invalidPrice` are gone with
      their last callers.
- [x] `SheetHead`'s cancel label comes from slang at the call site.
- [x] No spinner, snackbar or toast exists anywhere in the manager build.
- [x] `fvm flutter analyze` is clean; `fvm flutter test packages/core/test` and
      `fvm flutter test apps/manager/test` pass and cover every case listed above.
- [x] `docs/ARCHITECTURE.md`'s manager tree names `item_sheet.dart` and
      `domain/item_validation.dart`, has no `menu_editor.dart`, and says why the
      form's state is not a notifier; its core tree matches `money.dart` as it now
      is.
- [x] `../plugin-design`'s `parsePrice` rejects what this build rejects, with the
      reason recorded there.
</content>
