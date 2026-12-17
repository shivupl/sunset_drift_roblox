# The money system: full build plan (2026-12-18)

**Design it builds:** `docs/superpowers/specs/2026-12-18-monetization-system-design.md` (the research,
the layers, the sources). This file is the plan: what gets built, in what order, in which files, and
how each piece is checked. It was drafted, then tested twice (section 3), and changed each time.

Nothing here is built. The owner has not yet answered the ten decisions in the design, so this plan
runs on my recommendations as **working assumptions** (section 2). Changing one changes the phase it
names and nothing else.

Each phase below is specified to its files, data, config and checks. A phase gets its step-by-step
task list (tests first) when it is started, because the later phases depend on what the earlier ones
measure.

---

## 1. The seven findings, and the work each one causes

| # | Finding | What it forces | Phase |
|---|---|---|---|
| 1 | 1,000 Robux is $2.66; $5,000 a month is 62,700 Robux a day | Many things to buy at many prices, and logging that shows Robux per daily player | C, E, F, H |
| 2 | 3.8% ever pay; the top 15% of payers are half the revenue | A 49 Robux first purchase, and enough depth that a keen player is never done | E, F, G, H |
| 3 | Chat is off in Saudi Arabia and the UAE | Status worn on the car: a title over it, a plate frame, smoke, underglow, a horn | D, G |
| 4 | Under-16s cannot find the game until the account and the game pass Roblox's checks | The owner's account steps, started now; a game that keeps 16+ players for 10 minutes to pass the 100-play bar | Owner track, B |
| 5 | Roblox pays for 10-minute sessions; the median session is 9.8 | A first session built to run past 10 minutes, and a logged share of sessions that do | B, C |
| 6 | A paid track ending in anything random is paid random | The season's premium track holds named looks only; a spec that fails if a random thing is ever put on it | H |
| 7 | Prices on screen must come from Roblox | One client module every Robux price goes through; no price drawn from config once an id exists | A |

---

## 2. Working assumptions (the owner's decisions, answered my way for now)

| # | Decision | Assumed |
|---|---|---|
| 1 | Cash packs | Stay out |
| 2 | Robux skip prices on cars | Yes: 99 / 199 / 299 / 399 by tier |
| 3 | Season pass | Yes: 30 days, 20 tiers, 299, plus-8-tiers at 499 |
| 4 | VIP | 399, with a title and plate frame in place of the chat tag |
| 5 | Starter Look | 49, after the first drive, 72 hours |
| 6 | New slots | Tyre smoke, underglow, plate frames, titles, horns, in that order |
| 7 | One-digit plates | Held back from sale for later cash auctions |
| 8 | Starting cash | 5,000 |
| 9 | Tail lamps, sun strips, tyres | **Not assumed.** Phase G cannot finish its catalogue without it |
| 10 | The Club subscription | Not built in this plan |

---

## 3. How the plan was tested and what changed

### Round 1: against the rules and four players (in the design, section 10)

Seven changes, among them: cash packs dropped a second time, the season cut from 30 tiers at 399 to
20 at 299, the case taken off the premium track, the starter offer moved after the first drive.

### Round 2: numbers (a small simulation of the plan's own values)

Inputs: 18,000 cash an hour; 300 XP a tier; a daily mission 100 XP, a weekly 300, one extra daily for
premium; double XP in the last week.

**Season: tiers reached of 20**

| Player | Free | Premium | Without the double-XP week |
|---|---|---|---|
| Light: 6 days, 12 min, 1 mission a day | 2 | 4 | 2 / 4 |
| Median: 10 days, 22 min, 2 missions | 9 | 13 | 7 / 11 |
| Regular: 18 days, 35 min, all 3 | 20 | 20 | 20 / 20 |
| Daily: 28 days, 60 min | 20 | 20 | 20 / 20 |

**Cash: play-days to reach a goal (drift cash alone, then with missions and the 5,000 start)**

| Player | Cash a day | Second car 35,000 | Mid car 90,000 | Top car 250,000 |
|---|---|---|---|---|
| Light | 3,600 | 10, then 6 | 25, then 17 | 70, then 49 |
| Median | 6,600 | 6, then 4 | 14, then 9 | 38, then 26 |
| Regular | 10,500 | 4, then 2 | 9, then 6 | 24, then 17 |
| Daily | 18,000 | 2, then 2 | 5, then 4 | 14, then 11 |

What this changed:

1. **The second car was too far away.** Most players who leave do so before day 7 (the median game
   keeps 1.6% to day 7), and the median player needed 4 to 6 play-days for a second car. A player
   must **end session one close enough to a car that tomorrow buys it**. New: the first session pays
   6,000 across its steps, so it ends near 14,600 (5,000 start, 6,000 steps, about 3,600 driven), and
   the two starter cars not picked cost 20,000. The car menu shows the gap ("5,400 to go"). Day two's
   case and missions close it. This is now the main day-1 return hook, and it is Phase B.
2. **A median buyer of the season reaches tier 13 of 20.** A buyer who cannot finish feels cheated.
   Kept at 20 tiers because the regular player (the likeliest buyer) finishes; but the page must show
   "at your pace you reach tier N" before buying, and the best premium looks sit at tiers 5, 10 and
   15 as well as 20, so 13 tiers still pays for itself. Phase H.
3. **The double-XP week matters** for the median player (7 to 9 free, 11 to 13 premium) and for
   nobody else. Kept.
4. **The top car is 26 play-days for the median player**, about three months at 10 days a month.
   That is where a 399 skip is an honest offer and not a wall: the cash road exists and is finite.
5. **Light players get almost nothing from the season.** Accepted: the case and the shelf are their
   reasons to return.

### Round 3: against the code as it is

Read: `Economy.luau` (the profile and `transact`), `ShopService.luau` (passes, receipts, policy),
`Store`, `CaseService`, `Analytics`, the configs.

| Found | Effect on the plan |
|---|---|
| Receipts are already granted once, saved, then acknowledged (`ShopService.processReceipt`, `grant`; 100 ids kept) | New products reuse this path. No new purchase code path is written |
| `PolicyService` is already read on join | Nothing random is sold, so it stays a guard only |
| No call to `GetProductInfoAsync` anywhere | Phase A is new work, on the client, per player (a Plus member's price is theirs alone, so the server cannot cache one price for all) |
| A new profile's cash is 0 and it has no season, mission, offer or first-session fields | Six new profile fields (section 5), each with a default so old saves load; `EconomyCodec.spec` covers each |
| One funnel is logged (store: opened, viewed, bought) | Phase C adds the rest before anything is priced, so every later phase has a before and after |
| One Robux look is one developer product | About 45 products in the end. I considered one shared product per price (fewer to make), but a purchase made from Roblox's own Shop overlay arrives with no word on which item was meant. **One product per item**, each listed with a category. They can be made through Open Cloud in one pass, with the owner's yes |
| Passes are read by `checkPasses` at join and on purchase | The season's premium is **a developer product bought each season**, not a pass: a pass is owned for ever and a season is not |
| Scoring runs only in the HAJWALA drive | Missions about drifting only count there; the mission text says so. Missions about the garage and the world count in any drive |

---

## 4. The phases

Order rule: nothing that asks for Robux ships before A (right prices) and C (logging). Phases A, B
and C change no price and sell nothing, so they are safe whatever the owner decides.

### Phase A: prices from Roblox

**Finding 7.** Every Robux price on screen is the price this player will pay.

- **New:** `src/client/UI/Price.luau`. One function gives a product's or pass's live price and any
  discount (`GetProductInfoAsync`: `PriceInRobux`, `UserBasePriceInRobux`, `PriceDiscountDetails`),
  held for the session, asked once per id. If the call fails or the id is 0 it gives the config
  price and says so, so the caller can show SOON as today.
- **Changed:** every place a Robux number is drawn (`Menu/Passes`, `Menu/Shelf`, `Menu/Today`,
  `UI/Screens/Store*`, `UI/ItemCard`) asks `Price`. A discount shows the old price struck through.
- **Changed:** `CaseConfig.unlimited = false` and `unlimitedInStudio` left for testing.
- **Owner's dashboard:** a category for each product in Monetization > Shop; the Shop button on.
- **Spec:** `Store.spec` gains "no Robux price is formatted outside Price" as a source check; a unit
  test of the fallback.
- **Done when:** with Roblox's Dynamic Price Check set to a lower region, every screen shows the
  lower number and the purchase prompt agrees.

### Phase B: the first session, and tomorrow

**Findings 4 and 5.** The first session runs past 10 minutes and ends with a reason to come back.

- **Measure first:** three 10-minute mixed drives on the harness, cash banked each. Report the table.
  Only then is `cashPerPoint` touched, and only if the mean is outside 15,000 to 22,000 an hour.
- **New:** `src/shared/FirstRun.luau` (config and pure logic), `src/server/FirstRunService.luau`.
  Steps, each paying cash once, 6,000 in all:

  | Step | Pays | About when |
  |---|---|---|
  | First drift banked | 1,000 | minute 1 to 2 |
  | A slide held 5 seconds | 1,000 | minute 3 to 4 |
  | Open the garage and change one thing (the 5,000 start buys it) | 1,500 | minute 5 to 7 |
  | Drive to the city | 1,500 | minute 8 to 11 |
  | Open the daily case | 1,000 | minute 11 to 12 |

  One step is shown at a time, as one line under the score, in the HUD's existing type. No arrows,
  no pop-ups.
- **Changed:** `Economy.fresh` starts at 5,000. Old profiles are untouched.
- **Changed:** the car menu shows, on a car not owned, the cash still needed.
- **No offer of any kind** appears before the first step is done.
- **Spec:** `FirstRun.spec`: each step pays once; steps survive a rejoin; the total is the config's.
- **Done when:** a fresh profile, played by hand, passes 10 minutes before the last step and ends
  between 13,000 and 16,000 cash.

### Phase C: logging and live settings

**Findings 1, 2, 5.** A before and after for everything that follows.

- **Changed:** `src/server/Analytics.luau` gains named funnels: first session (spawn, first drift,
  first bank, garage, first cash buy, ten minutes, session end), offer (shown, opened, confirmed,
  bought; one per offer id), and later the season. Economy events for every cash source and sink by
  name; cash held, sampled at session end.
- **New:** `src/server/LiveConfig.luau`, a thin reader over Roblox's ConfigService with the config
  modules as defaults: prices in cash, offer timings, XP values, the first-run payouts. A change
  there needs no new build, and Roblox's Experiments can split it.
- **Spec:** the reader falls back to the module's value on any error or wrong type.
- **Done when:** the Creator Dashboard shows the first-session funnel and cash in and out by source
  from a Studio session, and one value changed in ConfigService is read by a running server.

### Phase D: status on the car

**Finding 3.** Two new slots that carry earned and bought status, needed by VIP, the season and the
Starter Look.

- **New slots in `CosmeticsConfig`:** `frame` (a plate frame) and `title` (a short word over the
  car). `CarLook` encodes both; the stock value is none.
- **New:** `src/client/CarTitle.luau` draws the title over other players' cars, within a distance
  from `PlateConfig`-style config, hidden in first person and in the garage. A title is two words at
  most, from a fixed list in config with English and Arabic, never typed by a player.
- **Frames** are drawn by the plate code as a border part in the frame's colour and material.
- Titles are earned or come with VIP; none is sold alone. Frames: four for cash, the rest earned.
- **Changed:** the garage gets the two slots (plates group: FRAME; a new TITLE row).
- **Spec:** `CarLook.spec` round-trips both; `CosmeticsConfig.spec` holds that no title has a price.
- **Done when:** two players in Studio see each other's title and frame, and an old profile's look
  string still loads.

### Phase E: the first purchase, and VIP

**Finding 2.** The floor of the ladder.

- **Starter Look:** `ShopConfig.starterLook` (three item ids, three days of 2x Cash, 49 Robux, 72
  hours). Profile field `offers.starter = { untilUnix, bought }`, set when the first-run's first
  step is done. Server decides whether it may show; the client only asks.
- **Timed 2x Cash:** profile field `boostUntil`; `Economy.award` doubles while it runs or the pass is
  owned (never both stacked).
- **VIP:** price 399; the chat tag removed from its text; grants the VIP title and gold frame from
  Phase D. Existing fields unchanged.
- **Surfacing rules** in one module, `src/server/Offers.luau`: what may show and when (the design's
  table in 11.1). Never while seated in a moving car; one offer a session at most; closable.
- **Client:** the offer is a page on the menu's frame, as the owner asked of new menus, with the
  three items shown on the player's own car. No floating pop-up.
- **Spec:** the offer cannot be bought after its clock; cannot be bought twice; a receipt arriving
  late still grants once; no offer is allowed before the first step.
- **Measure:** offer funnel; day 1 retention and the 10-minute share before and after (roll back if
  day 1 falls more than 1.5 points).

### Phase F: the dealership for Robux

**Findings 1 and 2.** The repeat purchase.

- **Config:** `ShopConfig.carRobux` by car, from four tiers; `productId` each (0 until made).
- **Server:** a receipt for a car's product grants the car through the existing `grant` path. A car
  already owned when the receipt lands pays its cash price back instead, so nobody pays for nothing.
- **Client:** the dealership's card and the end-of-test-drive sheet show both prices; Robux is the
  second button, never the orange one.
- **Spec:** every non-starter car has a Robux tier on `StoreConfig.robuxLadder`; starters have none.
- **Measure:** which of cash, rent and Robux a test drive ends in.

### Phase G: smoke, underglow, horns, and the catalogue's Robux share

**Findings 2 and 3.**

- **Tyre smoke:** a new slot `smoke`. Stock white; 6 cash colours; 4 for Robux (two-colour, fading).
  The drift smoke emitter reads the look. Checked on a phone for particle cost before any colour is
  added: the count does not change, only colour.
- **Underglow:** the slot the garage already names. 5 cash colours; 3 for Robux (pulse, chase).
  Light count per car is capped and culled by distance.
- **Horns:** 4 for cash, 2 for Robux, through the car standard's existing horn.
- **Presets:** three saved looks a car; a 99 pass for six more.
- **Robux looks** grow from 5 to about 30 across paint, rims, smoke, underglow, lamps. Each is a
  different kind of thing from the cash ones, and `Store.spec` holds each to the ladder.
- **Needs decision 9** before the catalogue and the shelf's pools are final.
- **Measure:** frame time on the emulated phone with 8 cars before and after, in a table.

### Phase H: missions and the season

**Findings 1, 2, 6.**

- **Missions:** `src/shared/MissionConfig.luau` (a pool of about 30, each with a kind, a count and
  XP), `src/shared/Missions.luau` (pure: today's three from the day and a seed, as the shelf does;
  progress), `src/server/MissionService.luau`. Three a day of different kinds; one a week. Reset at
  Riyadh midnight with the case. Profile field `missions = { day, progress, week, weekProgress }`.
- **Season:** `src/shared/SeasonConfig.luau`: id, start and end, 20 tiers, 300 XP each, the two
  tracks' rewards by tier, the double-XP week. `src/shared/Season.luau` (pure) and
  `src/server/SeasonService.luau`. Profile field `season = { id, xp, premium, claimed }`.
  - Premium is a developer product per season (299) and a second with 8 tiers (499). Bought late, it
    pays every premium tier already passed.
  - Rewards are claimed by tapping. Unclaimed ones are granted when the season ends.
  - 13 of 20 free tiers hold a reward. The best premium looks are at 5, 10, 15 and 20.
  - The final reward is an edition look, a frame and a title that never return.
- **The rule from finding 6, as a spec:** `Season.spec` fails if any premium reward is a case, a key,
  scrap, or anything `Cases` can roll; and if a free-track case key is reachable only by paying.
- **Client:** a SEASON page on the menu's frame; a dot on its button when there is something to
  claim; the final reward shown in 3D; "at your pace you reach tier N" beside the buy button, from
  the player's own days played this season.
- **Content for season one:** about 14 looks. Made in Phase G's slots, so G comes first.
- **Measure:** season funnel (tier reached, premium bought and at which tier); day 7 and day 30
  before and after.

### After launch numbers (not in this plan's build)

The Roblox Plus look and prompt, the private server price, editions sold for a limited time, plate
auctions, rewarded ads (needs 2,000 visitors a month), the Club. Each is small once A to H exist,
and each should wait for real numbers.

---

## 5. Data added to a player's profile

Every field has a default, so a profile saved today loads unchanged.

| Field | Shape | Phase |
|---|---|---|
| `firstRun` | `{ done: { [step]: true } }` | B |
| `offers` | `{ starter: { untilUnix, bought } }` | E |
| `boostUntil` | unix seconds or nil | E |
| `missions` | `{ day, progress, week, weekProgress }` | H |
| `season` | `{ id, xp, premium, claimed }` | H |
| `presets` | `{ [carId]: { look strings } }` | G |

Titles, frames, smoke and underglow are cosmetics and looks, which the profile already holds.

---

## 6. The owner's track (outside the code)

These have lead times that the build cannot shorten, so they start first.

| Step | Why | Lead time |
|---|---|---|
| Verify the account by ID; turn on 2-step | Needed to reach under-16s and for ads | days |
| Hold Roblox Plus or Premium | Two months held, or a refundable fee, to publish to all ages | **two months** |
| Fill in the content questionnaire | A rating of Minimal, Mild or Moderate is required | days |
| Answer the ten decisions | Section 2 is my guess at them | |
| Say yes to making the products | About 45 products and 3 passes; I can make them through Open Cloud in one pass and fill the ids in | after Phase A |
| Check whether chat is back in Saudi Arabia | My latest source is April 2026 | |

The 100 plays by engaged, age-checked 16+ players come from a soft launch to that audience. Phases A
to C are what that launch needs; the store phases can follow it.

---

## 7. Gates

| Gate | Condition | If not met |
|---|---|---|
| Before any Robux product goes live | Phases A and C done; the receipt path tested with a real test purchase | Do not fill in ids |
| Before Phase E ships to players | Day 1 retention at 10% or more and half of sessions past 10 minutes | Work on Phase B and the drive, not the store |
| After each store phase | Day 1 down by no more than 1.5 points; 10-minute share down by no more than 3 | Roll the phase back through LiveConfig |
| Before season two | Season one's premium bought by at least 1 in 100 of players who reached tier 3 | Re-price or re-fill the track before making 14 more looks |

---

## 8. Risks

| Risk | Guard |
|---|---|
| A season needs about 14 new looks every five weeks | Phase G makes a look a config row, not a model. If a season cannot be filled, run seasons every ten weeks |
| The earn rate is unmeasured for a real session | Phase B measures before anything is priced against it |
| Benchmarks are from other games | Section 7's gates use our own dashboard |
| Roblox changes a rule | Every rule this plan leans on is named with its page in the design's sources; recheck before launch |
| New particles and lights on phones | Phase G measures frame time before and after and caps counts |
| The owner decides differently from section 2 | Each assumption maps to one phase |
