# The store (2026-11-11)

The owner: "i want to work more on the 'store', right now its showing the plates but plates should
be an element of the store as a whole ... reffer to the store document to construct a full store for
me to maximize everything and use best roblox practices from the best games". The store document is
`ref/STORE_DESIGN.md`. They skipped the questions except three, answered the same day: build on the
PC menu pass (`ui-polish`); Robux buys items and passes directly, no cash packs; bring in all four
pieces of the parked 5 Nov monetization work (the free daily case, cars for cash, 10x earning with
its prices, the 2x Cash and VIP passes). Mid-build: "make sure to make everything asthetic also, not
too blocky or anything and way more dynamic". Everything else below is the builder's call, marked
*(call)*.

## Intent

One place to spend, with a reason to open it every day: a shelf that changes on a published clock,
beside the catalogue that never does. It earns from looks other players see, never from handling,
luck or a bought currency.

## Goals

1. **The store is one thing with plates inside it.** The top bar's STORE opens TODAY, PLATES, CASE,
   PASSES (four tabs; the document's limit is six, rotation first).
2. **A hybrid shelf.** The garage stays the permanent, earnable catalogue. TODAY holds a few drops
   a day and one featured set a week.
3. **Honest rotation.** Every rotating thing shows how long it stays, and comes back within a
   published number of days. The same shelf on every server.
4. **Robux sold directly.** A Robux look is a developer product of its own; a Robux set is one
   product. No currency is sold.
5. **A wishlist.** Star a drop; the store says so the day it is back.
6. **Try before buying.** TRY ON shows the item on the player's own car in the garage.
7. **Looks right.** In the menu's own look, not a grid of blocks: a hero, cards in their own
   colours, motion.

## Non-goals (this round)

A season pass and rank rewards (no seasons or ranks exist), trading, group sets, a physical shop
counter in the world beyond the garage, a starter pack, underglow or sound items (they need new
rendering), logging what players earn (only spending and the store's funnel are logged).

## Anti-goals

- Anything paid that is random, or that changes the daily case's odds.
- A clock that is not real, or an item that never comes back without saying so.
- A purchase from one tap, or a prompt the player did not ask for.
- Robux buying anything cash buys (so: no cash packs).
- A wholesale restyle of the menu (two were rejected, 2026-11-10).

## The shelf

- **A store day** runs from 19:00 to 19:00 in Riyadh *(call: the document's "audience's evening")*.
  **A store week** is seven of them from Thursday's reset *(call: the Gulf weekend's eve)*.
- **Drops** are catalogue items flagged `drop`: the eight that were marked rare (Dusk Violet,
  Riyadh Rose, Chrome, Gold rims, Dusk Gradient, Burnt Titanium, Limo, Blue Flame) and eight new
  ones *(call)*. Four are on the shelf a day. Each kind's pool is shuffled once per cycle and dealt
  a day at a time, so a drop is back within two cycles less a day: 7 days today.
- **Robux looks** are five new items at 49 or 99 R$ *(call; unseen colours)*, two on the shelf a
  day, back within 5 days. With no product id (0) they are not offered in a live game.
- **The featured set**: five sets *(call)*, one a week. A cash set costs the parts you lack, 35%
  off; a Robux set is one product (199 R$ against 296 R$ of parts).
- **Every category keeps at least two permanent items to earn** in the garage (spec'd).
- **The free daily case** has a card on TODAY and its own tab (CASE); it is never sold.

## Buying

- A drop for cash: `CosmeticsAction buy`, refused `notinstock` off its day (60 s of grace after a
  reset). In the garage too, on its day.
- The set for cash: `ShopAction buySet`, the week's only; the price is worked out inside the write.
- Robux: `ProcessReceipt` grants the product's items once per purchase id, in one durable write; a
  paid receipt is always granted. Studio test-buys through the same grant.
- Server owns prices, the shelf and every grant; remotes carry intent only.

## The look

`UI_SYSTEM.md` "The store". Drawn by `Menu/Shelf.luau`: hero, case, clock bar, cards; staggered
entrance, scale on pick, a light across rare cards; loops off under Reduce Motion.

## Logged

`Analytics`: cash spent in a shop by what it bought (`LogEconomyEvent`, sink), and the store's
funnel: opened, item viewed, purchased (`LogFunnelStepEvent`).

## Flagged for the owner

- **Product ids**: five Robux items, one Robux set and two passes are 0 until made in the Creator
  Dashboard. Until then a live game shows only the cash shelf, and no PASSES tab.
- **The new colours are unseen** in the garage and outdoors.
- **Pass prices** (129, 449 R$) are the 5 Nov ones and sit off the item ladder (49/99/199/399/799).
- **Two clocks**: the shelf turns at 19:00 Riyadh, the daily case at midnight (as it did).
- **Rare items left the always-on catalogue.** They are still in the daily case and craftable.
- **A Robux item bought twice** (only by prompting oneself outside the UI) grants nothing the
  second time: the UI never offers an owned item.
- **Earn rate** is still two to three times the 5 Nov guide's (TUNING.md "Shop"): prices untouched.
