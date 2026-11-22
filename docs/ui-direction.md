# UI direction: "Sunset hajwala"

Phase 1 of the UI overhaul (the owner's brief, 2026-11-11): an audit of what exists, what the
references teach, and the direction proposed. **Nothing is built yet. This waits for approval.**

Branch: `ui-sunset`, from `store`.

## 0. What the brief pointed at, and where it really is

| The brief says | In this repo |
|---|---|
| `materials/` images and videos | `materials/`: 20 screenshots, no videos (nothing to extract) |
| `docs/garage-store-presentation.md` (the spec, source of truth) | `ref/garage-store-presentation.md` |
| Other docs: store design, game feel, world detail | `ref/STORE_DESIGN.md`, `ref/GAME_FEEL.md`, `ref/LIVING_WORLD.md`, `ref/GAME_DESIGN.md` |
| The `roblox-game-design` skill | `roblox-agent-kit/.claude/skills/game-design-feel` and `hajwala-design` (the closest two; read) |
| `src/shared/UI/Theme.lua`, `src/client/UI/Components/` | To be created as `.luau` (the project is strict Luau). Today's tokens are `src/shared/UITheme.luau` |
| Race HUD, Results | There are no races: the game is free-roam drifting with a chain that is banked. See question 6 |

## 1. Audit: every screen and component today

Verdicts come from screenshots taken this week and from the code. Marked "not re-shot" where I
judged from code and older pictures only.

### Screens

| Screen (module) | Verdict |
|---|---|
| **Top row** (`TopBar`): STORE, GARAGE, gear, EXIT, CAMERA, STYLE, cash | Six loose pills of equal weight; navigation (store, garage) and driving toggles (camera, style) are not told apart; no title, no back. The cash coin is the one premium-looking piece on screen. |
| **Menu frame** (`Menu/init`, `Looks/Showroom`) | Two big panels cover about 85% of the screen and hide the car and the world. Reads as a web dashboard, not a racing game. The left "stage" panel is mostly empty black on every tab. |
| **CARS** (`Menu/Cars`) | A grid of near-identical white cars on grey: cards cannot be told apart at a glance. The drive word appears three times per card (chip, watermark, header). Weight and length bars mean nothing to a player. SPAWN THIS CAR is a good, clear primary action. |
| **STORE · TODAY** (`Menu/Today`, `Shelf`) | The best-composed screen: a hero, the case, a clock, drop cards in their own colours. Still inside the dashboard frame; item art is flat discs; on a phone the stage is cramped. The car on the stage (added today) is the right idea in too small a box. |
| **STORE · PLATES** (`Menu/Plates`) | Dense: four style tabs, a search box, a help line, five price chips, a note, then the grid. The plate art itself is good. The big plate preview sits small in a large black box. |
| **STORE · CASE** (`Menu/Daily`) | Week strip, toolbox, five odds tiles. Two thirds of the screen is empty. Every tier tile uses the same gem shape (colour only). The streak is seven plain squares: no sense of a prize ahead. |
| **STORE · PASSES** (`Menu/Passes`) | The weakest screen: two cards with a generic star, and a stage holding a price and one bullet in 80% empty space. Nothing says why a pass is worth it. |
| **SETTINGS** (`Menu/Settings`) | A wall of about thirty equal toggles in four columns. Developer choices (HUD style, HUD layout, PC layout) are shown to players. No grouping a thumb can scan. |
| **Garage** (`Garage/GaragePanel`, `Looks/Showcase`) | Closest to the spec: the car is the hero, categories left, action bottom right, REV held. But the item column stands over the car's nose on a phone, categories are words with no icons, sub-tabs are small, and prices are tiny under the names. |
| **Confirm sheet** (`Parts.sheet`) | Clear and safe; plain. Sits bottom right, far from where the eye was. |
| **Reveal** (`Reveal`) | New. Card, tier mark and name read well; the item tile is a flat swatch. |
| **Welcome** (`Welcome`) | The owner likes it. Keep its flow and its reveal language; restyle to the theme. |
| **Daily case pill** (`DailyPrompt`) | A sodium pill under the top row; competes with the row and has collided with other pieces before. Replaced 2026-11-12 by the pop-outs from the left edge (`Popouts`). |
| **Drive HUD** (`HudLab`: STREET D) | A round analogue dial bottom right; debug-looking score; a key strip along the foot on a PC. Three finishes × three layouts × three PC layouts still ship: variant sprawl. |
| **Phone controls** (`HudLab/LayoutD`, `Widgets`) | Not re-shot. The owner's own layout; keep positions, restyle surfaces. |
| **Score, chain, event shouts** (`ScoreLive`, `ScoreBoard`) | Not re-shot. To restyle with the HUD. |
| **Load cover** (`LoadCover`), **toasts** (`Parts.toast`), **flame label** | Plain text on dark; no shared style. |
| **Debug panel** (`DebugPanel`) | Developer only; overlaps the top left. Stays out of the shipped look. |

### Under the screens

| Finding | Measured |
|---|---|
| Three UI kits side by side: `UIKit` (oldest), `CarPicker/Kit`, `Garage/Looks/Parts`, plus `HudLab/Widgets` | 4 kits |
| Three palettes: `UITheme` (asphalt, sodium, gantry), `Kit.C` (graphite, green), `Parts.C` (sodium again). `UI_SYSTEM.md` says "one sodium accent" while the menus use green as primary | 73 colour literals outside the kit files |
| Three type families: Oswald, Builder Sans, Montserrat | |
| Motion defined in five places (`UITheme.motion`, `Parts.IN/OUT`, `Shelf`, `Welcome`, `GarageConfig.feel`) | 36 `TweenInfo.new` sites in 12 files |
| Sizes are pixel offsets under a per-screen `UIScale`, not scale-based | 237 `fromOffset` against 264 `fromScale` |
| No localisation: every string is hard-coded; Arabic only on some titles; no right-to-left layout | 0 uses of a LocalizationTable |
| Sound only in the garage and menu (7 sounds); the top row and the HUD are silent | 0 sound calls in `TopBar` and `HudLab` |
| The spec's rule "UI never covers more than about 35% of the screen" | The menu covers about 85% |

## 2. What the references teach

Twenty screenshots: Forza Horizon and Motorsport, Need for Speed (Heat, No Limits, Rivals, 2015),
Asphalt 8 and 9, and four concept pieces. Techniques only; no layout, logo, car or artwork is
copied.

| # | What it is | Worth borrowing |
|---|---|---|
| 1 | Forza Horizon digital and analogue speedo | Speed as a big italic number outside the dial; leading zeros dimmed; one colour kept for the redline |
| 2 | Forza gauge close up | The gear in a ringed circle at the needle's hub; hairline tach arc |
| 3 | Five speedo variants | Thin arcs, only the redline coloured; small status chips inside the dial |
| 4 | Mobile drift HUD concept | Pedals with different shapes (wide brake, tall gas). Not its boxed cyan outlines |
| 5 | Neon night racer | Gauges in the bottom corners, the middle of the screen left clear |
| 6 | Neon city racer | A segmented arc with the number inside and a small mode word under it |
| 7 | NFS Heat store | Selected tile's caption inverts to a white block; currency chips top right |
| 8 | NFS No Limits packs | Price strip across a card's top, art breaking the frame, a timer in the card's foot. Not its "limited time only" seals |
| 9 | NFS Heat garage | Car in a real room; big square icon tiles for the garage's root actions; selection inverts; REV in the legend |
| 10 | NFS No Limits upgrades | A slanted back tab; part cards with a rating foot; a stat strip along the bottom with one big number |
| 11 | NFS Rivals driver details | A label line over an inverted value chip; big condensed numerals |
| 12 | NFS 2015 driver details | A bento mosaic of mixed tiles for stats |
| 13 | NFS No Limits tier event | Slanted tier cards with metal borders (bronze, silver, gold); a progress track with medals and locked steps; one big CONTINUE |
| 14 | NFS No Limits car series | Tall poster cards: small label, big title, a corner wedge with progress, a name strip at the foot |
| 15 | Main menu concept | Slanted white tabs; slanted level and cash chips; a side-profile car on dark |
| 16 | Main menu concept | A row of three wide cards along the bottom, over the car |
| 17 | NFS snapshot gallery | Selected tile gets an outline; text tabs that change weight only |
| 18 | Forza Motorsport home | Glass tiles over a blurred live scene; lowercase text tabs |
| 19 | Asphalt 8 home | A resource bar across the top; a row of mode cards at the foot with slanted colour headers |
| 20 | Asphalt 9 garage | One giant primary button bottom right; a thumbnail strip with an underline for the pick; bottom navigation tiles with a badge; a level bar top left |

### The patterns

| Pattern | Seen in | Use here |
|---|---|---|
| **A. The car is the hero, UI on the edges** | 9, 10, 15, 16, 19, 20 | Every menu screen. The dashboard frame goes |
| **B. A resource bar across the top**: back, title, currency chips | 7, 10, 14, 19, 20 | One top bar for every screen |
| **C. Bottom navigation plus one giant primary button, bottom right** | 9, 13, 16, 19, 20 | The frame's foot |
| **D. Slanted geometry**: parallelogram cards, tabs, chips | 10, 13, 14, 15, 19 | Already ours (the slanted action); make it the system's one shape |
| **E. Selection by inversion**: the picked thing becomes a light block with dark text | 7, 9, 11, 16 | Tabs and tiles, in place of today's green ring |
| **F. Tier cards with metal borders, and a progress track with medals** | 13 | The daily case's week, plate tiers, reveals |
| **G. Poster cards**: art breaking the frame, price strip, timer foot | 8, 14 | Store drops, sets, passes |
| **H. Bento mosaic for numbers** | 11, 12, 17, 18 | A run summary or profile, if we build one |
| **I. HUD: hairline tach arc, big italic speed, gear in the hub, colour only at the redline** | 1, 2, 3, 6 | The drive HUD |
| **J. Shaped pedals** | 4 | Phone controls |

Not taken: neon glow (5, 6: the wrong world for a desert at dusk), boxed outlines on everything
(4), made-up urgency and discount seals (8: our clocks are real rotations only), photo backgrounds
we do not have, any real brand.

## 3. The direction

**One frame for every menu screen.** The car in the middle, never under a panel. A top bar. One
row along the bottom. One big action bottom right. The dashboard goes.

```
┌──────────────────────────────────────────────────────────────────────┐
│ ◢ BACK   الورشة · AL-WARSHA                     ◉ 1,994,000   R$ ＋ │  top bar
│                                                                      │
│ ▍PAINT                                                               │
│  WHEELS              the car: at least 60% of the screen             │
│  LIGHTS                                                              │
│  EXHAUST                                                [ REV ]      │
│                                                                      │
│ ▱ ▱ ▱ ▰ ▱ ▱ ▱ ▱   one row: tabs at the root, items in a category     │
│                                                    ▰▰ BUY 9,000 ▰▰  │
└──────────────────────────────────────────────────────────────────────┘
```

- **One bottom row at a time.** At a screen's root it is the navigation tabs; inside a category
  it is that category's items, scrolling sideways. A phone 354 px tall then gives the car about
  62% of the height. Two stacked rows (the spec's drawing) would leave it 50%.
- **In the garage** the car is the real one in the room. **In the store** it is your car in a
  large picture frame over the dimmed world (today's `CarStage`, full size), so the store still
  opens from anywhere without a trip to the garage.
- **Look:** the spec's palette (§10.1): deep dusk ground, sunset orange for the one primary
  action, sand gold for prices and the picked thing, warm white text. Slanted shapes throughout.
  Selection by inversion. Metal borders only on tiers.
- **Type:** one display face and one body face (the spec: Builder Sans; Oswald stays for
  numerals if you want the condensed look), plus Arabic titles beside English.
- **Motion and sound:** from the spec's tables (§5.2, §6), with the limit you set today: see
  question 2.

### Screens and rough layouts

| Screen | Layout |
|---|---|
| **Garage** | The frame above. Root: category tiles with icons along the bottom. Category: sub-tabs as a short rail on the left, items in the bottom row, REV on the right above the action. |
| **Store · Today** | Your car in the middle wearing the pick. Bottom row: the week's set as a wide poster card, then the day's drops as poster cards (price strip, real clock in the foot). Action: BUY or TRY ON. |
| **Store · Plates** | The car from behind with the plate on it; the plate large beside it. Bottom row: plate cards. Styles as four slanted tabs; search opens from one icon instead of standing open. |
| **Store · Case (daily reward)** | The toolbox in the middle. Above the bottom row a seven-step progress track with a medal at day 7. Odds as five tier chips with their shapes. Action: OPEN. |
| **Store · Passes** | Two tall poster cards, each listing what it gives as icon rows. Action: BUY R$. |
| **Cars** (pick and spawn) | The car in the middle; a thumbnail strip along the bottom with an underline on the pick; drive chip and name in the top bar. Action: DRIVE. |
| **Drive HUD** | Bottom right: hairline tach arc, big italic speed, gear in the hub. Top middle: the chain and its multiplier. Top right: cash chip. Phone: shaped pedals right, steering left, as placed today. |
| **Settings** | Four groups as tabs (Drive, Display, Sound, Account); rows with one control each; developer variants hidden outside Studio. |
| **Welcome** | Today's two steps, in the new theme. |
| **Reveal, confirm, toast** | One Reveal player, one Modal, one Toast, used everywhere. |

### Components (Phase 2)

`Theme` (colours, type, spacing, radii, strokes, tier and plate colours, motion, sound ids) and,
built only from it: `Button` (primary, secondary, quiet; slanted; press scale; sound), `IconButton`,
`Panel`, `TopBar`, `TabBar`, `SubTabRail`, `SegmentTabs`, `ScrollStrip` (snaps to cards),
`ItemCard`, `PosterCard`, `PriceTag`, `CurrencyChip`, `TierMark`, `Badge`, `ProgressTrack`,
`StatBar`, `Countdown`, `CarHero`, `PlateArt`, `Toast`, `Modal`, `RevealPlayer`, and three
helpers: `Motion`, `Sound`, `Loc` (strings and right-to-left).

The four old kits are retired screen by screen and deleted at the end, so no screen is ever
half in each.

### Art (Phase 4, Replicate)

Likely list, about 35 pieces: 8 tab and category icons, 5 tier marks and 4 plate medals, 4 metal
card borders, the toolbox, 2 pass posters, 2 background textures, 7 part icons. Each batch over
ten is asked for first; every run logged in `assets/generated/LOG.md`. Two things to know: each
run is billed to your Replicate account (to your RunComfy account since 2026-11-22, when
generation moved there: `tools/concepts/runcomfy_concepts.py`), and each final image must be uploaded to Roblox under
your account and pass moderation before the game can show it.

## 4. Decided (the owner, 2026-11-11)

| Question | Answer |
|---|---|
| 1. The palette | "yes you may replace the palette, we can always change that" |
| 2. Effects | "yes i agree with you, no tacky effects": the response lives on the control; nothing over the car or the screen; no smoke wipe |
| 3. The store | **Not** the car-hero frame: "use the refference images for store, garage obviously has car as hero but store? no need". So the garage keeps the car as its hero, and the store is laid out like the store references (7, 8, 13, 14: a top bar, tabs, large poster cards) with no car on it |
| 4. Buying | "keep confirm" |
| 5. Tabs, and 6. Results | As recommended: Today, Cars, Plates, Case, Passes; the drive HUD now, Results when a mode ends |

Questions 7 to 12 were not answered; the recommendations stand until the owner says otherwise.

Calls made while building Phase 2, the owner's to overturn:
- **Type.** Montserrat (heavy italic) stays the display face: it is what the screens the owner
  likes are set in, and it slants with the shapes. Builder Sans (the spec's default) is the body
  face. Oswald for numerals.
- **OWNED green.** The spec's flag green (`#006C35`) is too dark to read on the dusk ground; the
  tick uses a lighter green (`Theme.color.owned`).
- **Sizing.** A screen is drawn in reference pixels (a phone 844 x 390, a PC 1280 x 720) under one
  `UIScale` fitted to the real screen (`Theme.fit`), which is how it scales to any device.

## 5. Questions put before Phase 2

Each has a recommendation; answer only where you disagree.

1. **The palette replaces graphite and green.** Green means "yours" and "go" everywhere today;
   the spec keeps green for rare use. Recommended: orange for the action, sand gold for prices
   and the pick, a small green tick only on OWNED.
2. **Effects.** The spec and the brief ask for a visual response to every interaction, a part-swap
   glint and a smoke wipe. Today you had the smoke wipe, the sparks and the light flashes taken
   out. Recommended: the response lives on the control itself (press, slide, inversion, the card
   popping); nothing is added over the car or the whole screen; no smoke wipe.
3. **The store moves into the car-hero frame** and stops being a dashboard. This is the biggest
   structural change. Recommended: yes.
4. **Buying.** The spec wants one tap, with a hold for expensive things. Today every purchase
   goes through a confirm sheet (your rule from September). Recommended: keep the confirm, as the
   new Modal.
5. **Tabs.** The spec lists Today, Garage, Plates, Drift Style, Season, Passes. There is nothing
   to put in Drift Style or Season yet. Recommended: Today, Cars, Plates, Case, Passes now.
6. **"Race HUD" and "Results".** There are no races. Recommended: build the drive HUD; leave
   Results until there is a mode that ends, or tell me what it should summarise (a banked chain?).
7. **PC.** The brief is mobile first. Recommended: the same frame on a PC, with the keyboard and
   pointer support that exists.
8. **Flavour text on cards** (spec §4.5) against your no-small-text rule. Recommended: none.
9. **The welcome's plate roll** keeps its reel (you asked for it), though the spec bans reels.
10. **The garage room** stays Tungsten with the 50 degree lens (the walls limit it), not the
    spec's golden hour and 40. Recommended: stay.
11. **Arabic.** Phase 2 routes every string through one table and builds the right-to-left
    mirror. The Arabic itself needs a native Gulf speaker; until then entries are marked
    UNREVIEWED. Who reviews?
12. **Testing.** I can test in Studio's phone and tablet emulation. The spec's checklist also asks
    for a real phone and its profiler: that part is yours.
