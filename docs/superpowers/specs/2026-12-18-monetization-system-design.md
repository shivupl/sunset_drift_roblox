# The money system, from the ground up (2026-12-18)

The owner, 2026-12-18: "think through the entire monitization system deeply from ground up for this
game. think the entire customization system, dealership and more. do extensive research to ensure
maxiumum user spending potential and monitary gain, keep retention in line and research thresholds
and floors ... come up with a full plan and iterate and persist before implementing".

This is a plan. Nothing in it is built. Section 12 lists the decisions that are the owner's; section
11 is the build order once they are made. Every number is a starting value for a config module.

Status of the facts: platform rules were read from Roblox's own docs on 2026-12-18 (their pages were
last updated 2026-12-17). Benchmarks are third-party and marked as such. Where I could not find a
number I say so instead of guessing.

---

## 1. What the research says

### 1.1 What a Robux is worth to us

| Fact | Number | Source |
|---|---|---|
| Our share of a pass or product sale | 70% | Roblox Plus doc, subscriptions doc |
| Cash-out rate | $0.0038 per earned Robux | DevEx doc |
| So 1,000 Robux spent in the game | **$2.66** to us | 1,000 x 0.7 x 0.0038 |
| US 18+ rate (age-checked US adults, R15 only) | $0.0054 | 18+ DevEx doc. Not our audience |
| The goal of $5,000 a month | **1.88 million Robux spent a month, about 62,700 a day** | 5,000 / 2.66 x 1,000 |

### 1.2 How players really spend (third-party: GameAnalytics, 500+ games over 1M MAU, Aug 2025 to Jul 2026)

| Measure | Median game | Top games |
|---|---|---|
| Day 1 / 7 / 30 retention | 10.3% / 1.6% / 0.5% | top 1%: 22.2% / 9.1% / 4.7% |
| Session length | 9.8 min | top 5%: 16.6 min |
| Spend per paying user (ARPPU) | $0.70 | top 10%: $2.33, top 5%: $4.80 |

- 3.8% of players paid anything in a year. The median payer spent $0.81 in the year; the top 10% of
  payers $8.88, the top 5% $20.31, the top 1% $86.36.
- Roblox's own figure: the top 15% of a game's payers bring about 50% of its revenue.
- Newzoo and Gamefam: about 1.25% of daily users buy something on a given day.
- 80% of users reach Roblox on a phone.

**What this means for the design:** most money comes from a few players who buy again and again, so
the store needs both a cheap first purchase and enough to buy that a keen player is never "done".
A store with two passes and five items (today's) has no depth: a player who wants to spend runs out
of things within one visit.

### 1.3 Thresholds and floors found

| Threshold | Value | Why it matters to us |
|---|---|---|
| Creator Rewards | 5 Robux a day for each "active spender" (spent $9.99 on Roblox in 60 days) who stays **10 minutes or more**, if we are one of the first three games they open that day | A session under 10 minutes earns nothing from this. The median game session is 9.8 minutes: the first session must be built to pass 10 |
| Reaching under-16s | The game is shown only to age-checked 16+ players until it has **100 unique plays by "highly engaged" age-checked players in 60 days**, the owner's account is ID-verified with 2-step on, the content questionnaire is rated Minimal, Mild or Moderate, and the owner has held Roblox Plus or Premium for 2 months **or** paid a refundable fee of 1,000 Robux per game (an optional 50,000 Robux expedited review skips the wait for the 100 plays) | Our audience is 13 to 24. Until this is passed the 13 to 15 year olds cannot find the game at all. This is a launch blocker, not a store matter. Corrected later on 2026-12-18 after a second read of the page: the 1,000 Robux fee replaces the two-month wait, so the real wait is the 100 engaged plays from the 16+ audience. Roblox's pages disagree on when the fee is refunded |
| Rewarded video ads | 2,000 unique visitors a month, ID-verified owner; the reward must be a developer product, must not be random and must not inflate the currency | Not available at launch |
| Price testing by Roblox | about 60,000 transactions in 30 days | Out of reach at first. Regional pricing has no such floor and is on by default for passes |
| Regional price range | never under 30% of our price, never over it | The Gulf most likely pays full price (no country list is published) |
| Subscription price | 49 Robux or more; or $2.99 / 4.99 / 7.99 / 9.99 / 14.99 in local currency (70% first month, then 100%; not sold in the UAE) | |
| Roblox Plus members | 10% off everything, 20% from their third month, paid by Roblox: we still get 70% of the full price | Their real share to us is 78 to 88%. Prices drawn on screen must be read from Roblox, not typed in |
| Bringing a player to Roblox Plus | 250 Robux a month for three months (750) per new subscriber who subscribes from our prompt | Worth about seven average purchases |
| Private servers | Plus members get paid private servers free; we are paid up to 100 Robux a month for each who spends 60 minutes in theirs | A private server should cost about 149 Robux, not 0 |
| Pass price drop-off | Sales fall sharply between 400 and 600 Robux | One developer's own data and forum talk, not a study. Treat as a hint |
| Starter pack | "2 to 10% more revenue on average" | Roblox's design docs |

### 1.4 Rules that shape what may be sold

- **Paid random items.** Anything random bought with Robux, or with a currency Robux can buy, needs
  every outcome and its odds shown, and some players are barred from it by `PolicyService`. New to me
  in this reading: a **chain of paid steps that ends in a random item counts as paid random**, and so
  do **luck boosts and pity systems**. So the premium track of a season pass may not hold a case, and
  no pass may touch the daily case's odds.
- **Rewarded ads may never give a random item.**
- **Chat is off in Saudi Arabia and the UAE** (since September 2025; still off in April 2026, the
  latest report I found). Qatar blocked Roblox in August 2025 and I found no reversal; Kuwait's
  status is unclear. Saudi Arabia is one of Roblox's top-grossing markets and Roblox is opening its
  regional office in Riyadh.
  - A "VIP tag in chat" is worth nothing to our main audience.
  - With no chat, a player can only show off through what is **seen and heard on the car**. That
    makes visible status worth more here than in most games.
- **Roblox's own Shop overlay** lists every pass and every listed product, ranks them per player and
  is where Roblox shows its own funded discounts. It exists whether we plan for it or not.
- Since August 2026 Roblox gives more Home page room to games strong in both retention and spending.

### 1.5 What rival car games sell

Prices here are from guides and news posts, some from 2024, so treat them as leads.

| Game | What it sells |
|---|---|
| Car Dealership Tycoon | A season pass about every month (299 to 399 Robux, a 599 version that skips 10 tiers, 1,599 for every season to come); limited cars for cash or about 800 Robux |
| Driving Empire | Small passes at 15 to 125 Robux; limited cars in bundles at 800 to 1,100 Robux; a 500 Robux pass that is a cash boost plus a car |
| The three live hajwala games | One pass each, or 15 items. None has a season, ranks or looks seen on another player's car |

The pattern in the car games that earn: **a monthly season, limited cars, and many small passes**.
The hajwala games have none of these.

### 1.6 What I could not find

- Robux price drop-off or best-selling price points from a real dataset.
- Season pass buy rates on Roblox.
- Saudi spend per player, or the phone share in the Gulf.
- Whether chat has returned to Saudi Arabia since April 2026.

The plan does not lean on any of these. Each is something our own dashboard will answer.

---

## 2. Where the game stands today

| Piece | State |
|---|---|
| Cash | Earned only, from drift score in the HAJWALA drive (the other two drives do not score). A new profile starts with 0 |
| Earn rate | Measured 35,000 to 55,000 an hour on a held slide, against the 16,000 the prices were set for |
| Cosmetics | 87 items in 10 slots, 2,500 to 50,000 cash; all of them together cost about 722,000 |
| Cars | 11 cars, 20,000 to 250,000 cash; rent and a free test drive |
| Plates | Unique numbers, 10,000 to 1,000,000 cash by length; one free roll |
| Daily case | Free, streak of 7, odds shown, scrap and crafting. `CaseConfig.unlimited` is still true |
| Store | TODAY's shelf (3 cash drops, 1 Robux), a weekly set, wishlist |
| For Robux | 5 items (49 or 99), 1 set (199), 2x Cash (129), VIP (449). Every product id is 0 |
| Prices on screen | Typed into config. Nothing reads the live price from Roblox |
| Logged | Cash spent, and one store funnel (opened, viewed, bought) |

**The gaps, most costly first:**

1. **Nothing to buy again.** Seven Robux things in all. A keen player is done in one visit.
2. **No reason to come back that pays.** The case and the shelf bring players back but sell nothing.
   There is no season.
3. **No first purchase.** Nothing is cheap, timed and obviously good value.
4. **Earn rate and prices disagree** by two to three times, so cash goals arrive too fast and cash
   will pile up with nothing to spend it on. That weakens every cash price and every reason to care
   about 2x Cash.
5. **The VIP's lead perk is a chat tag** in a region with no chat.
6. **Prices are typed in**, so Plus members and regional prices will see a wrong number.
7. **A new player has 0 cash**, so the garage has nothing to offer in the first session.

---

## 3. The shape of the system

Seven layers. Each lower one must work before the one above it earns.

```
7  Measure      what we log, the targets, when to roll a change back
6  Surfacing    when an offer may appear, and when it may not
5  Robux        starter look, season, club, looks, car skips, passes
4  Come back    daily case, daily shelf, missions, the season
3  Plates       the one-of-a-kind collectible; where spare cash goes
2  Dealership   cars: buy, rent, try; editions
1  Customizing  every slot of the car, most seen first
0  Cash         one earned currency: how fast it comes, where it goes
```

Rules kept from what the owner has already decided:

- **Cash is only earned.** No cash packs (owner, 2026-11-11). I looked at this again because packs
  are the usual repeat purchase in car games, and I still recommend keeping the rule; section 10
  says why and what replaces them.
- **Robux never buys handling.** Tyres are drift modes and stay cash only.
- **Nothing random is ever paid for.** The daily case stays free.
- **The rarest things cannot be bought**: one-digit plates, season finals, rank rewards.

---

## 4. Layer 0: cash

### 4.1 The target

| Knob | Now | Proposed | Why |
|---|---|---|---|
| Cash an hour, an average player | 35,000 to 55,000 (held slide) | **about 18,000** for an average session, which is not one long held slide | The price tables were written for 16,000. Measure a real mixed session before touching `cashPerPoint` |
| Starting cash | 0 | **5,000** | One paint or rims in the first session, so the garage is opened on day 1 |
| First thing bought | no target | **inside 10 minutes** | The same 10 minutes Creator Rewards needs |
| Second car | 20,000 to 35,000 | 1 to 2 hours | Unchanged |
| Top car | 250,000 | about 14 hours | Unchanged |
| A one-digit plate | 500,000 to 1,000,000 | 28 to 55 hours | The long goal |

First step is to **measure, not tune**: a 10-minute mixed drive on the harness (launch, slides,
straights, a spin), three times, cash banked each time. If it lands near 18,000 an hour nothing
changes. I will not move `cashPerPoint` to fit a table without that number.

### 4.2 Where cash comes from and goes

| In | Out |
|---|---|
| Drift score (HAJWALA drive) | Cars, rentals |
| Daily case duplicates as scrap (crafting only) | Cosmetics, the shelf's cash drops, cash sets |
| Missions and the season's free track (new) | Plates (the big sink) |
| Welcome cash (new, once) | Plate re-style and re-number fees (new, small) |

All cosmetics and cars together cost about 1.7 million. At 18,000 an hour that is about 95 hours.
Plates add an open-ended sink above it. If the dashboard later shows the median player holding more
than about 150,000 unspent, cash is inflating: add sinks before lowering any price.

### 4.3 The 2x Cash pass

Keeps its place. It is only worth buying if cash is short, which is one more reason to settle the
earn rate first. With chat off and cash only earned, it changes no ranked result.

---

## 5. Layer 1: customizing

Order of effort is by how much another player sees or hears it while the car moves.

| Slot | Have it | Seen in motion | Plan |
|---|---|---|---|
| Paint, finish | yes | high | Keep. Add two-tone and colour-shift finishes as the Robux kind |
| Rims | yes | high | Keep |
| **Tyre smoke colour** | no | **highest in a drift game** | **New.** White is stock; cash colours; Robux for two-colour and fading smoke |
| **Underglow** | "coming soon" | high at night | **New.** Cash for solid colours; Robux for pulsing and chasing |
| Flames, exhaust | yes | high | Keep |
| **Horn** | stock only | heard by everyone, and chat is off | **New.** A few cash horns; Robux for tune horns |
| Plates | yes | medium | Layer 3 |
| **Plate frame** | no | medium, on show when parked | **New.** The place earned status is worn: season, rank, VIP |
| **Title over the car** | no | high | **New.** Earned (season, rank, streak) or VIP; none sold alone |
| Head and tail lamps, tint, strips | yes | low to medium | Keep. See open question 9 on tail lamps, strips and tyres |
| Tyres (drift mode) | yes | changes handling | Cash only, never in a case, never for Robux |

**The split:** every slot has a free stock look and cash options; about 70% of all items are bought
with cash. Robux items are a different kind of thing (animated, two-colour, a set), never a better
version of a cash item.

**Size:** today 87 items. A first pass of smoke (10), underglow (8), horns (6) and frames (8) takes
it to about 120, with the Robux share growing from 5 items to about 30.

**Presets:** three saved looks per car free; more slots as a small pass (99). It is convenience, and
it makes owning many looks worth more.

---

## 6. Layer 2: the dealership

- **Cash ladder stays** as it is: 20,000 to 250,000.
- **Rent and test drive stay.** The end of a test drive is the best moment in the game to offer the
  car: the player has just driven it.
- **New cars are always buyable with cash.** A new car locked to payers is what angers players most
  in car games.
- **Robux skip price on every car that is not a starter** (new): the cash price, or Robux now.

  | Car tier | Cash | Robux |
  |---|---|---|
  | Kamri SE, Krown Vik | 35,000 to 45,000 | 99 |
  | Krown Vik Fleet, Tahu | 60,000 to 90,000 | 199 |
  | Kruzer 80, Lekzas | 120,000 to 160,000 | 299 |
  | Kruzer 300, Batrol | 200,000 to 250,000 | 399 |

  This is the repeat purchase that replaces cash packs: direct, with the thing named and no currency
  in between. In the HAJWALA drive every car is the same kit underneath, so a bought car is a look
  and no advantage.
- **Editions** (new, after the season exists): a car in a livery that cannot be made in the garage
  (a taxi, a patrol-style stripe, a rally plate). One is each season's final reward; one a season is
  sold for a limited time at 399 with the date it leaves shown. The base car stays in the dealership
  for cash.
- **Not now:** selling cars back, trading, auctions.

---

## 7. Layer 3: plates

Plates are the game's one true collectible: each number exists once.

- **Numbers stay cash only.** A one-digit plate is the "I played 50 hours" flex. If Robux could buy
  it, it would stop meaning that.
- **Frames carry status** (section 5): season, rank, VIP, club.
- **Small cash fees** for changing a plate's style or giving one up, to take cash out.
- **Later, once there are players:** a weekly cash auction of a few held-back numbers (repeated
  digits, 1 to 9). It is the best cash sink there is and it costs nobody Robux. It needs nothing
  built now except not selling those numbers at launch (open question 7).

---

## 8. Layer 4: reasons to come back

| Thing | Rhythm | State | Change |
|---|---|---|---|
| Daily case and streak | day | built | Set `unlimited` false. Nothing paid ever touches it |
| TODAY's shelf | day, 19:00 Riyadh | built | Grows with the catalogue: 4 cash, 2 Robux |
| **Missions** | day and week | **new** | Three a day, one bigger a week. They feed the season |
| **Season** | 30 days, then 7 days' rest | **new** | Below |
| Weekly set | week, from Thursday | built | Keep |
| Wishlist | when a drop returns | built | Keep |

### 8.1 Missions

Three a day from different kinds, reset at Riyadh midnight with the case: drive ("bank 20,000 in
drift score"), skill ("hold one slide for 8 seconds", "a 360"), garage and world ("change your
paint", "drive to the city"). One weekly mission worth about three dailies. None may need Robux.
Each takes 5 to 10 minutes, so the three together carry a session past the 10-minute line.

### 8.2 The season

Built to Roblox's own season pass guide, with the numbers the car games use.

| Part | Value | Why |
|---|---|---|
| Length | 30 days, then 7 days with none | Roblox's guide; the gap gives time to make the next |
| Tiers | 20 | The guide says start at 10; 20 gives a reward about every day and a half |
| Free track | 13 of 20 tiers hold a reward | The 60 to 65% the store reference asks for |
| Premium | all 20, plus one extra daily mission | |
| Price | **299 Robux** | Under the 400 to 600 fall; the low end of the car games' 299 to 399 |
| Plus 8 tiers | 499 | The higher anchor that makes 299 look fair |
| Final reward | An edition car, a frame and a title that never return | Shown in 3D on the season page |
| Last week | double XP | Roblox's catch-up advice |
| Buying late | pays out every premium tier already passed | Roblox's advice |
| Claiming | by tapping, with a dot on the button | Brings the player back to the page |

- **Free track:** cash, scrap, cash-kind looks, two free daily-case keys (free, so allowed).
- **Premium track:** looks only, each one named and shown before buying. **No case, no key, no
  random anything**: a paid track that ends in a random item is a paid random item.
- A season needs about 14 new looks. That is the real cost of a season and it repeats every five
  weeks: the plan only works if making a paint, a smoke colour or a frame is cheap.

---

## 9. Layer 5: what Robux buys

### 9.1 The ladder

| Robux | What | Kind | Buy again? |
|---|---|---|---|
| 49 | **Starter Look** (once, for 72 hours) | first purchase | no |
| 49 | Small looks: lamp colours, strips, a horn | look | yes, new ones rotate |
| 99 | A paint, rims, smoke, underglow; car skip, first tier; preset slots | look, skip | yes |
| 129 | 2x Cash | pass | no |
| 149 | Private server, a month | server | monthly |
| 199 | A set; car skip, second tier | look, skip | weekly |
| 299 | **Season, premium**; car skip, third tier | season | every 5 weeks |
| 399 | **VIP**; an edition car; car skip, top tier | pass, look | editions each season |
| 499 | Season plus 8 tiers | season | every 5 weeks |

What a keen player can spend in a month: a season (299), four weekly sets (796), an edition (399),
two car skips (about 500) and a few small looks (about 200) is about 2,200 Robux, or $5.85 to us.
For scale, the top 1% of payers spend about $86 a year across all of Roblox. So the ceiling is high
enough; the work is in the floor and in bringing players back.

### 9.2 The Starter Look

- One paint, one rims and one plate frame in a colour sold nowhere else, plus 2x Cash for three days.
- **49 Robux**, shown against the 247 its parts would cost.
- Offered once, with a 72-hour clock on the server, **never in the first session before the first
  banked drift**. It first shows on the menu after the first drive, then on the menu's first open of
  each later day until it runs out.
- No cash in it: cash stays earned only.

### 9.3 VIP, reworked

| Now | Proposed |
|---|---|
| 449 Robux | **399** |
| VIP tag in chat | **A VIP title over the car and a gold plate frame** (chat is off in the Gulf) |
| 15% off cars and parts | keep |
| +1,500 cash with each daily case | keep. It adds cash, never odds |
| The VIP paint | keep, and add a VIP underglow when underglow exists |

### 9.4 The Club (a subscription), later

Only after two seasons have sold. One subscription at **149 Robux a month**: every season's premium
track while subscribed, one club-only look a month, the club frame. Roblox's rules allow a season
pass sold as a subscription. For a player who buys each season it is cheaper per month, and for us
it is income that renews by itself. Not at launch: a subscription cannot be taken back without
refunds, and its price can change only once in 60 days.

### 9.5 Money that needs almost no building

| Thing | What to do | Worth |
|---|---|---|
| Roblox's Shop overlay | Give every product a category; list the permanent ones; turn on the Shop button | Roblox's own funded discounts and ranking |
| Roblox Plus | A "Plus look" (one paint and frame), free to members; for others a button that opens Roblox's Plus prompt | Up to 750 Robux per new subscriber |
| Private servers | Price at 149 | Up to 100 Robux a month per Plus member who uses one |
| Regional pricing | Leave it on | Roblox reports 4 to 10% more spend |
| Creator Rewards | Nothing to build: get sessions past 10 minutes | 5 Robux per active spender per day |

### 9.6 Left out, and why

| Idea | Why not |
|---|---|
| Cash packs | The owner's rule; and see section 10 |
| A paid case, keys, luck boosts, a paid re-roll of the shelf | Paid random items: odds rules, barred players, and it makes the free case suspect |
| Selling grip, power or a drift mode | Breaks scoring and the game's one promise |
| A new car only for Robux | The thing players of car games resent most |
| Selling one-digit plates | Ends their meaning |
| Trading | Scams, real-money trading, policy checks. Cannot be removed once given |
| Rewarded ads | Needs 2,000 visitors a month first. Then: a 15-minute 2x Cash, never anything random |
| A purchase prompt at spawn | Roblox's own guide and ours both say no |

---

## 10. Second pass: where the first draft was wrong

I drafted the system once, then tested it against four players and the rules. What changed:

1. **Cash packs.** The first draft brought them back, as most car games sell them. Tested: with packs,
   every cash price becomes a Robux price in disguise, the one-digit plate becomes a 2,000 Robux
   item, and scoring a long session stops meaning anything. The same repeat spend comes from car
   skips and editions with the item named. Dropped again.
2. **The season at 399 with 30 tiers.** Tested against a median player (22 minutes a day): 30 tiers
   in 30 days cannot be finished by anyone but a daily player, and people who see they cannot finish
   do not buy. Now 20 tiers, 299, double XP in the last week.
3. **A case on the premium track.** Roblox's FAQ says a paid chain ending in a random item is paid
   random. Moved to the free track only.
4. **The starter pack at spawn.** Roblox's guide says show it at once; our reference says no prompt
   in the first minutes; and a prompt before the player has drifted sells a look for a car they do
   not care about yet. Now after the first drive.
5. **VIP as a subscription from day one.** A subscription's perks cannot be withdrawn and existing
   VIP is a pass. Kept as a pass; the Club comes later as its own thing.
6. **VIP's chat tag.** Found dead on arrival in the Gulf. Replaced by a title and frame on the car.
7. **Creator Rewards as a big earner.** My first sum assumed 10% of daily players were active
   spenders. Roblox has about 31 million monthly payers and the bar is $9.99 in 60 days, so the real
   share is far lower. It is a bonus, not a pillar, but the 10-minute line still shapes session one.

### Four players, one month

| Player | Share | What they do | Robux in the month |
|---|---|---|---|
| Never pays | about 96% | Case, missions, free track, cash looks, saves for a car | 0, but fills servers and earns Creator Rewards if a spender elsewhere |
| First-timer | about 3% | Starter Look in week one; maybe 2x Cash | 49 to 178 |
| Regular | under 1% | The season, a set, a car skip | 500 to 800 |
| Collector | about 0.1% | Everything new: season plus tiers, every set, the edition, VIP once | 2,000 and up |

### The sum, per 10,000 players a day

Assumptions, each one a guess until our dashboard replaces it: 1% buy on a day (Newzoo's platform
figure is 1.25%); the average purchase is 120 Robux; 2% of daily players are rewarded active
spenders.

| Stream | Robux a day | Dollars a month |
|---|---|---|
| Purchases: 100 x 120 | 12,000 | about $958 |
| Creator Rewards: 200 x 5 (no 30% cut) | 1,000 | about $114 |
| **Together** | **13,000** | **about $1,070** |

So $5,000 a month needs **about 47,000 players a day at these rates**, or fewer with better ones.
The thesis's 500 to 800 players at once is the same order: at 25 minutes a day each, 600 at once is
about 35,000 a day. The plan's job is to lift the two rates that are ours: the share who buy and how
often the same person buys again.

---

## 11. Layer 6 and 7: surfacing and measuring

### 11.1 When an offer may appear

| Moment | Offer |
|---|---|
| First session, before the first banked drift | **Nothing.** No prompt, no badge |
| Back at the menu after the first drive | The Starter Look, once, closable |
| A test drive ends | Buy, rent, or the Robux skip |
| A rental runs out | The same |
| Short of cash for something being looked at | How much more cash, and 2x Cash beside it |
| Previewing a Robux look in the garage | Its price, away from the preview controls |
| A season tier is reached | The claim; for free players, what premium would have added |
| **While driving** | **Never** |

Every Robux purchase keeps its confirm step. Every price shown is read from Roblox
(`GetProductInfoAsync`: the price this player pays, and any discount), so Plus and regional prices
are right. This is a must-build before any product id is filled in.

### 11.2 Targets and floors

| Measure | Floor: fix before spending on the store | Target |
|---|---|---|
| Day 1 retention | 10% (the median game) | 18% |
| Day 7 | 2% | 5% |
| Day 30 | 0.5% | 2% |
| Median session | 10 minutes | 15 |
| Sessions reaching 10 minutes | 50% | 65% |
| First session: something bought with cash | 40% | 60% |
| Players who buy on a day | 0.5% | 1.5% |
| Robux per daily player | 0.6 | 2.0 |
| Top 15% of payers' share of revenue | watch only | near 50%: far above means no depth for the rest, far below means nothing for the keen |

**The rule that keeps retention in line:** a store change that drops day 1 retention by more than
1.5 points, or the 10-minute share by more than 3, is rolled back whatever it earns. Retention is
what Roblox ranks on, and a lost player buys nothing.

**Below the floors, the store is not the problem.** If day 1 is under 10%, work on the first session
and the drive, not on prices.

### 11.3 What to log

Funnels: first session (spawn, first drift, first bank, garage opened, first cash buy, ten minutes);
each offer (shown, opened, confirmed, bought); the season (tier reached, premium bought, at which
tier). Economy: cash in and out by source, and cash held. Prices and timings sit in Roblox's
ConfigService so they can be changed and tested without a new build.

---

## 12. Decisions that are the owner's

My recommendation is first in each.

1. **Cash packs stay out?** Yes: car skips and editions take their place. (Your rule from 11 Nov; I
   am confirming it survives a second look, not reopening it.)
2. **Robux skip prices on cars** (99 / 199 / 299 / 399)? Yes. It is the main new repeat purchase.
3. **A season pass, 30 days, 20 tiers, 299?** Yes, as the second thing built. It commits us to about
   14 new looks every five weeks.
4. **VIP to 399 with a title and frame instead of a chat tag?** Yes.
5. **The Starter Look at 49, after the first drive, 72 hours?** Yes.
6. **New slots, in this order: tyre smoke, underglow, plate frames, titles, horns?** Yes; smoke first
   because a drift game is watched through its smoke.
7. **Hold back one-digit and repeated plates for later auctions**, or sell them for cash from day
   one as now? Hold back the one-digit ones only.
8. **Starting cash of 5,000?** Yes.
9. **Tail lamps, sun strips and tyres** (the store and case still give them, the garage hides them):
   bring the slots back or stop handing them out? Still open from the last branch; the season and
   the shelf need the answer.
10. **The Club subscription?** Not now; look again after two seasons.

**Yours to do outside the code, and worth starting now because of the lead times:**

- Verify the account by ID and turn on 2-step.
- Hold Roblox Plus or Premium for two months, or pay the refundable 1,000 Robux fee, so the game can reach under-16s.
- Fill in the content questionnaire.
- Make the passes and products in the Creator Dashboard so the ids stop being 0.

---

## 13. Build order, once decided

Each step is its own commit and leaves the game working. Nothing here starts before the decisions.

| Step | What | Depends on |
|---|---|---|
| 1 | **Measure the earn rate** on a mixed drive; settle `cashPerPoint`; starting cash | decision 8 |
| 2 | **Live prices**: every Robux price read from Roblox; `CaseConfig.unlimited` false; Shop categories | none |
| 3 | **Logging**: the funnels and economy events of 11.3; the settings moved to ConfigService | none |
| 4 | **Starter Look** and the surfacing rules of 11.1 | 5 |
| 5 | **VIP rework**: title over the car, plate frame (the first of the new slots) | 4, 6 |
| 6 | **Car skip prices** in the dealership and at the end of a test drive | 2 |
| 7 | **Tyre smoke, underglow** as slots, with cash and Robux items | 6 |
| 8 | **Missions** | none |
| 9 | **The season**: tracks, page, claim, premium, the first season's looks | 3, 8 |
| 10 | **Plus look, private server price, horns, presets** | none |
| 11 | Editions; the Club; plate auctions; rewarded ads | after launch numbers |

Steps 1 to 3 change nothing a player sees and are safe to do first whatever is decided.

---

## 14. Third pass: worked backward from the money (later on 2026-12-18)

The owner asked how passes can bring recurring income, set a target of $9 to $11 a month to us per
person, and then asked what to do instead once that was shown to be out of reach (the top 5% of
games get $4.80 per payer). This section is the answer. Where it differs from sections 8, 11 and 13
it replaces them. The owner's page for it is `docs/superpowers/artifacts/money-plan.html`.

### 14.1 The sum

Money a month = daily players x share who buy on a day x Robux per purchase x 30 x $0.00266, plus
Roblox's 5 Robux a day for each spending player who stays 10 minutes.

| Per 10,000 daily players | Median rates | Target | Stretch |
|---|---|---|---|
| Buy on a day | 1% | 1.5% | 2% |
| Robux per purchase | 120 | 135 | 150 |
| Robux a day from purchases | 12,000 | 20,000 | 30,000 |
| Creator Rewards a day | 1,000 | 1,500 | 1,500 |
| **Dollars a month** | **about $1,070** | **about $1,770** | **about $2,570** |
| Daily players for $5,000 a month | 47,000 | 28,000 | 19,500 |

Every rate is another game's until our dashboard replaces it.

**In CCU** (the owner asked for it, 2026-12-18): players a day = average CCU x 1,440 / minutes each
plays a day. At 20 minutes a day (a 15-minute session about 1.3 times; my assumption) 10,000 players
a day is about 140 average CCU, and 100 average CCU is 7,200 players a day: about $770 a month at
median rates, $1,290 at target, $1,850 at stretch. $5,000 a month is about 650, 390 or 270 average
CCU. Peak CCU runs above the average. Money follows people, not minutes: the same CCU from shorter
sessions is more people and more income.

### 14.2 Who pays

Per 1,000 players in a month, with section 10's four players:

| Mix | First-timers | Regulars | Collectors | Robux | To us per payer |
|---|---|---|---|---|---|
| The plan as first written | 30 x 110 | 9 x 650 | 1 x 2,200 | 11,350 | $0.75 (the median game is $0.70) |
| A strong mix | 20 x 150 | 17 x 800 | 3 x 2,500 | 24,100 | $1.60 |

So the target per payer is **$1.50**, not the $2 said in chat before this sum was done. Seven
payers in ten are first-timers who buy once; the money is in turning them into regulars, and the one
thing that does that is the season. The season needs players who are still here in week three, which
is why the retention work comes first.

### 14.3 Layer 4, as it now stands

Replaces the playtime ladder of the rewards report and section 8.1's wording; detail in
`docs/superpowers/artifacts/retention-ideas.html`.

- **Driven-time clock**, counted across the day. The daily case opens at 5 driven minutes (a new
  player's first at about 2). 10 minutes pays 1,500 cash and 2x cash for the next 10 driven minutes.
- **Quests** (section 8.1's missions): three a day from drive, skill and world kinds, one a week;
  a fixed first-session set that teaches the game.
- **The first week**: day 7 of a player's first streak gives a car (the Kamri SE), shown from day 1.
- **Streak rewards**: 14 days the avatar mask (a real Roblox item, capped stock, costs Robux per
  copy), 21 a smoke colour, 28 an edition of a car.
- **One free case for joining the group**; the favourite is asked for with no reward.
- **+25% cash while a friend is in the server**, for Roblox's days-played-with-friends signal.
- **New offer moment** for section 11.1: when a free 2x boost has ended and the player is back at
  the menu, 2x Cash (129) is shown once that day. The boost is a trial of the pass. Never shown
  while driving.

### 14.4 Build order, replacing section 13

| Phase | What | Gate to the next |
|---|---|---|
| 0. Groundwork | Measure the earn rate; live prices from Roblox; logging; `unlimited` and `sellAll` ready to turn off | The three numbers of 11.2 can be read |
| 1. Come back (free) | The clock, case at 5, 2x at 10; quests; starting cash 5,000; the first-week car; the friend bonus | Day 1 at 10% or more and half of sessions reach 10 minutes |
| 2. First purchase | Product ids; Starter Look; VIP rework; car skips; the 2x offer after a boost; the group case | 0.5% of daily players buy on a day |
| 3. Buy again | Tyre smoke and underglow slots; the season | Two seasons sold |
| 4. After our own numbers | Editions, the Club, the mask, plate auctions, rewarded ads | |

Phases 0 and 1 need nothing from the Creator Dashboard and sell nothing.

### 14.5 Decisions added to section 12

11. The case at 5 driven minutes (my pick) or at the door as now.
12. The Kamri SE as the day-7 car.
13. Group case plus an unrewarded favourite ask (my pick) or a favourite case on trust.
14. The mask: stock and Robux budget, once the per-copy fee is known.
15. Boost with the 2x Cash pass: 3x together (my pick) or 4x.
16. Quest amounts, after the owner has driven them.

### 14.6 The owner's decisions, 2026-12-18 (evening)

- **The launch set is three products:** a starter kit, a VIP kit pass and a 2x Cash pass.
- **No title over the car** ("dont want that yet"). VIP's visible part is looks in slots that exist:
  the VIP paint, plus VIP-only rims and a headlight colour (my suggestion, not yet confirmed).
- **Turbo is its own slot in the garage, in a future update**, not at launch: the sounds (whistle,
  blow-off; the six engine characters on `drive-feel` and `drive-feel-scrappy`; the parked backfire)
  and a small real top-speed gain shown truthfully ("+5 km/h"; the owner's "+2 speed"). Bought per
  car, with cash or Robux (my condition: cash can always buy it; top speed only, never grip; measure
  that drift score does not rise). To check first: whether other players hear a car's sound.
- **Natl:** my advice is free for everyone from the start, or switched on by a first-session quest;
  the owner has not answered.

- **The kits, from the owner's sheet (saved, not built):**

  | Starter kit | VIP kit pass | 2x Cash pass |
  |---|---|---|
  | 2x cash, 3 days | 2x cash, 2 weeks ("?") | permanent 2x |
  | Chrome rims | Gunmetal wheels | |
  | "basic color unlock" | Midnight Purple, **VIP only** | |
  | "basic light unlock" | Magenta lights, **VIP only** ("?") | |
  | Twin chrome tips | Quad tips | |
  | | Dark tint | |

  The owner then asked "what if i make magenta lights and midnight purple only through the VIP
  pass"; I advised yes. That takes Magenta out of the case (epics 6 to 5) and the cash shop, and
  ends Midnight Purple's own 99 Robux sale. My other advice, unanswered: keep Royal Maroon and the
  permanent perks (15% off, +1,500 a case); 3x for the two weeks if the buyer owns 2x Cash; one
  starter-only look; an owned item in a kit pays its cash price back. Open: whether "basic color
  unlock" is one paint of the player's choice (my pick) or every basic colour.
- **The Chrome finish is gone and Pearl made** the same evening (TUNING.md "Pearl in place of
  Chrome").

Order as it stands: (1) the free rewards of 14.3; (2) the three products; (3) launch and two to
three weeks of numbers; (4) the Turbo slot; (5) tyre smoke, underglow, then the season.

---

## Sources

Roblox's own docs (create.roblox.com/docs, read 2026-12-18):
[paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items),
[Roblox Plus](https://create.roblox.com/docs/production/monetization/roblox-plus),
[subscriptions](https://create.roblox.com/docs/production/monetization/subscriptions),
[Shop](https://create.roblox.com/docs/production/monetization/shop),
[regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing),
[managed pricing](https://create.roblox.com/docs/production/monetization/managed-pricing),
[Creator Rewards](https://create.roblox.com/docs/creator-rewards),
[Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select),
[rewarded video ads](https://create.roblox.com/docs/production/promotion/rewarded-video-ads),
[monetization foundations](https://create.roblox.com/docs/production/game-design/monetization-foundations),
[season pass design](https://create.roblox.com/docs/production/game-design/season-pass-design),
[contextual purchases](https://create.roblox.com/docs/production/game-design/contextual-purchases),
[18+ DevEx rate](https://create.roblox.com/docs/production/monetization/18-plus-devex-rate).

Roblox announcements:
[Managed Pricing](https://devforum.roblox.com/t/managed-pricing-one-system-for-better-pricing-and-earnings-growth/4684738),
[Roblox-provided discounts](https://devforum.roblox.com/t/roblox-provided-discounts-on-in-game-items/4861443),
[spending dimensions in analytics](https://devforum.roblox.com/t/new-analytics-dimensions-get-insight-into-your-players%E2%80%99-spending-behaviors/4438963),
[DevEx rate for 18+](https://about.roblox.com/newsroom/2026/04/roblox-fuels-high-fidelity-games-over-18-players-increases-qualifying-devex-rate-42),
[Kids and Select accounts](https://about.roblox.com/newsroom/2026/04/introducing-roblox-kids-and-select-accounts).

Third-party:
[GameAnalytics 2026 Roblox figures, summarized](https://gamedevreports.substack.com/p/gameanalytics-key-roblox-and-roblox),
[Newzoo on Roblox, summarized](https://gamedevreports.substack.com/p/newzoo-roblox-as-a-platform-in-2025),
[chat off in the Middle East, April 2026](https://www.thenationalnews.com/arts-culture/pop-culture/2026/04/13/roblox-expands-child-safety-controls-but-middle-east-chat-remains-off-as-arabic-ai-catches-up),
[Gulf restrictions](https://www.aa.com.tr/en/middle-east/saudi-arabia-uae-join-gulf-states-in-restricting-roblox-gaming-platform/3679106),
[Roblox's Riyadh office](https://www.pocketgamer.biz/roblox-to-establish-mena-headquarters-in-riyadh/),
[Car Dealership Tycoon's season pass](https://www.sportskeeda.com/roblox-news/car-dealership-tycoon-season-14-pass-all-rewards-price),
[Driving Empire's passes](https://earnaldo.com/blog/motorcycle-racing-vs-driving-empire),
[pass pricing, one developer's data](https://rowatcher.com/news/why-your-roblox-game-pass-pricing-is-backwards).
