# Monetization: economy, daily case, store (2026-11-05)

The owner: "work on developing a full monitizatio system for the game. daily cases etc, Daily case
with streak. Straight D1/D7 mechanic ... here is a guide you can follow partly but do your own
research and push back if needed". They skipped the questions ("skip questions and go"), so every
choice below not taken from their guide is the builder's call, marked *(call)*.

## Intent

Make tomorrow worth logging in for (the D1/D7 signal), give a new player something to buy in their
first session, and sell certainty and convenience for Robux, never randomness and never handling.

## Goals

1. **Economy that a player can progress in.** Cash 10x faster (the guide), prices worked back from
   hours of play.
2. **A free daily case with a streak** (D1/D7): one a day, odds rising with the streak, day 7 Rare
   or better, a one-day grace. Cosmetics only. Duplicates become scrap; scrap crafts a chosen item.
3. **A Robux store**: cash packs, a 2x Cash pass, a VIP pass.
4. **Policy-safe**: nothing random is ever paid for; PolicyService flags are read on join and kept
   for the trading that comes later.

## Non-goals (this round)

Earned cases (tafheet wins, weekly top 10, rank-ups: none of those systems exist yet), auctions,
trading, seasonal sets, subscriptions, wrap/plate-style/car packs (no such content packs exist;
plates are already bought with cash, any text).

## Anti-goals

- Anything for Robux that changes handling, grip, speed or drift.
- Paid random items, luck boosts, paid re-rolls, a paid upgrade of the daily case (any of these
  makes the case a paid random item: full odds disclosure, the restricted-user rules).
- A first session that ends with nothing affordable.

## Economy

- `scoring.cashPerPoint` 0.01 -> 0.1 (the guide). Measured earn rate in TUNING.md.
- Cosmetics a quarter of their old price (rounded to 500, never under 2,000): paint 4,000-10,000,
  chrome finish 50,000. *(call: one rule keeps their order.)*
- Plates: Saudi 1 digit 500,000, 2 digits 180,000, 3 digits 60,000, 4 digits 20,000 (the guide);
  Dubai, Abu Dhabi and Kuwait scaled by the same ratios.
- **Cars cost cash** (the guide's table; today every car is free) *(call)*: Kamri (`kamri07`, the default
  car; the hidden generated `kamri` too) and Hatch free (starters), Pickup 25,000, Krown Vik 45,000, Krown Vik Fleet 60,000, Cruiser 80,000,
  Kruzer 80 120,000, Lekzas 160,000, Batrol 250,000. The server refuses to spawn a car not owned.
  Existing profiles own the starters only.

## Daily case

- **Day** = the calendar day in Riyadh (UTC+3), from the server's clock. *(call)*
- **Streak**: claimed yesterday, +1; missed exactly one day and the grace unused this week, +1 and
  the grace is used; otherwise back to 1. The grace comes back every 7th day. Day in the cycle =
  (streak - 1) mod 7 + 1.
- **Odds** (published in the case, though free cases need not be): base Common 60, Uncommon 25,
  Rare 11, Epic 3.5, Legendary 0.5. Day d (2 to 6) multiplies every tier above Common by
  1 + 0.1 (d - 1) and Common takes what is left (day 6: 40 / 37.5 / 16.5 / 5.25 / 0.75). Day 7 is
  Rare or better in the base ratio (73.3 / 23.3 / 3.3).
- **Contents**: every cosmetic except stock items and tyres (tyres are drift styles: handling),
  each given a tier in `CaseConfig`, plus three case-only paints so Epic and Legendary have
  something money cannot buy *(call)*. Within a tier, uniform.
- **Duplicates -> scrap**: Common 5, Uncommon 15, Rare 50, Epic 150, Legendary 500. **Craft** any
  case item for ten times its tier's scrap.
- **Legendary** is announced to the server in chat with the player's name and plate.
- **VIP** adds a fixed cash bonus to the daily claim, never anything to the roll.

## Store (Robux)

Product ids are placeholders (0) until the owner creates the products in the Creator Dashboard;
a product without an id shows SOON, and in Studio it can be test-bought through the same grant
path as a real receipt.

- **Cash packs** *(call, pushing back on the guide)*: the guide's 50,000 for 19 R$ is about three
  hours at the new rate, not three minutes, and its 1,000,000 for 199 R$ buys every car and a
  1-digit plate. Priced against hours instead: 25 R$ 10,000 (~40 min), 75 R$ 35,000, 199 R$
  110,000, 499 R$ 320,000, 999 R$ 750,000, the bonus growing with size.
- **2x Cash** pass (129 R$): banked cash doubled.
- **VIP** pass (449 R$; not "Premium", which is Roblox's own word): a VIP chat tag, 15% off cash
  prices of cars and cosmetics, +1,500 cash with each daily case, and a VIP-only paint.
- Receipts: granted in one durable profile write with the purchase id recorded (the last 100
  kept), so a receipt is never granted twice and never granted unsaved; a profile not loaded yet
  answers NotProcessedYet.

## Policy

On join the server reads `PolicyService:GetPolicyInfoForPlayerAsync` and keeps
`ArePaidRandomItemsRestricted` and `IsPaidItemTradingAllowed` as attributes. Nothing paid is
random, so neither gates anything yet; trading, when it comes, must check the second.

## Flagged for the owner

- The garage's tyres are drift styles and cost cash, and cash can now be bought: Robux buys
  handling indirectly. Left alone as asked; the fix is to take tyres off cash or make them earned.
- Prices must be tuned with testers before launch (easy to lower, hard to raise).
