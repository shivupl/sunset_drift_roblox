# UI system

Every interface in the game takes its values from `src/shared/UITheme.luau`.
This file says what each token is for and the rules for using them. Nothing
in a UI file is a literal colour, font or size; if a screen needs a value
that is not here, add a token here first.

Asked by the owner on 2026-09-28: the menus looked generic because nothing
defined them. The look comes from the world we built: the UI is **the
highway at golden hour, seen from a dark cabin**. Dark warm asphalt
surfaces, lane-paint text, sand for secondary text, and one accent: the
sodium lamp. Colour means something; it is never decoration.

`UITheme.spec.luau` holds every allowed text-on-surface pair to WCAG AA
(4.5:1).

## Colour

| Token | Hex | From the world | Use |
|---|---|---|---|
| `asphalt950` | `#0D0C0B` | night asphalt | Scrim behind a modal (at `alpha.scrim` 0.45), shadows |
| `asphalt900` | `#15130F` | rendered asphalt (88, 88, 92) taken dark and warm | Panels (at `alpha.panel` 0.06) |
| `asphalt800` | `#1F1C18` | | Cards, inputs, secondary buttons |
| `asphalt700` | `#2B2722` | | A card pressed or hovered; disabled button ground |
| `asphalt600` | `#3D3832` | | 1 px strokes, dividers |
| `asphalt500` | `#5E5750` | | Disabled text, idle icons |
| `paint` | `#E8E2CD` | lane paint (232, 226, 205) | Primary text |
| `sand` | `#C6AC84` | sand (198, 172, 132) | Secondary text; the Arabic line of a pair |
| `sandDim` | `#9C8768` | dark sand | Hints, captions, placeholders |
| `sodium` | `#FFBA5C` | sodium lamp bulb (255, 186, 92) | **The accent.** Primary buttons, the selected thing, prices |
| `sodiumDeep` | `#E08A2E` | | Primary button pressed |
| `sodiumDim` | `#4A3418` | | Selected-option ground, price-chip ground |
| `lens` | `#FFECC8` | lit lamp lens (255, 236, 200) | Focus ring; the brightest highlight |
| `gantry` | `#105C34` | highway sign green (16, 92, 52) | "Owned" badge ground |
| `gantryBright` | `#5CCB8A` | | Owned ticks and text on dark grounds |
| `beacon` | `#F0533F` | aircraft warning beacon (255, 70, 60) | Danger, errors, "not enough cash" |
| `beaconDim` | `#4A1A14` | | Error message ground |
| `dusk` | `#B784C9` | skyline aura violet (140, 76, 150) | Rarity mark on premium items only |
| `duskDim` | `#352040` | | Rarity chip ground |

Rules:
- **One accent.** Sodium marks what you can press or what is chosen. If two
  things on a screen are sodium, one of them is wrong.
- **Sodium means pressable, chosen, or a price you are about to pay.** Your
  own balance is none of these: cash you hold is `paint` (the garage header,
  a sheet's "Your cash"); an item's price and the BUY button are sodium.
- **Green only means yours.** Owned, equipped, done. Never a button.
- **No Roblox blue, no neutral grey, no pure black or white.** Surfaces are
  warm asphalt; text is paint.
- Allowed text pairs (all 4.5:1 or better): paint, sand or sandDim on any
  asphalt 700 to 900; asphalt900 on sodium, sodiumDeep or beacon; paint or
  sodium on sodiumDim; paint on gantry; gantryBright on asphalt 800 to 900;
  paint on beaconDim; beacon on asphalt 800 to 900 (error text: 4.86 and
  5.31; not on asphalt700, 4.25); dusk on asphalt900 or duskDim. **Not**
  gantryBright on gantry (3.98).
- Transparency: `alpha.panel` 0.06 for panels, `alpha.scrim` 0.45 for the
  modal dim, `alpha.disabled` 0.5 for a faded control, and `alpha.hud` 0.35
  for the two surfaces that float over the road while you drive (the HUD
  card and the CARS button), which must let the road through.
- **The garage's shade** (`UITheme.shade`, garage-ui-overhaul 2026-10-06):
  the garage panel has no box. asphalt950 darkens the screen under it, 0.06
  see-through at the screen's edge to `shade.far` 0.16 at the panel's edge,
  then fades to clear over `sidePanel.fadeTail` (200 px, 96 on touch), so
  the panel melts into the garage. Its tail lets drags through to the
  turntable (the `PassThrough` attribute, which `GarageView.overUi` skips).
  It and the confirm sheet's dim run under Roblox's top bar, so neither
  shows an edge there.

## Type

Two families, from Roblox's own font set:
- **Display: Oswald.** Condensed caps, like the plates and the road signs.
  Titles, numbers, prices.
- **Body: Builder Sans.** Roblox's UI face, clear at 12 px on a phone.

| Role | Family | Weight | Desktop | Touch | Case | Use |
|---|---|---|---|---|---|---|
| `hero` | Oswald | Bold | 40 | 50 | CAPS | A single word on a big moment: GARAGE |
| `display` | Oswald | Bold | 28 | 35 | CAPS | Screen title |
| `title` | Oswald | SemiBold | 20 | 25 | CAPS | Section title, tab names |
| `heading` | Builder Sans | Bold | 16 | 20 | Sentence | Card name |
| `body` | Builder Sans | Medium | 14 | 18 | Sentence | Running text, descriptions |
| `label` | Builder Sans | Bold | 12 | 15 | CAPS | Buttons, chips, badges |
| `caption` | Builder Sans | Regular | 12 | 15 | Sentence | Hints, footnotes |
| `price` | Oswald | SemiBold | 16 | 20 | Digits | Cash amounts |
| `nav` | Oswald | SemiBold | 18 | 23 | CAPS | The garage's category rail (the chosen word Bold) |

- Touch sizes are desktop × `touchScale` (1.25), via `UITheme.px`.
- Nothing is smaller than 12 px on desktop, 15 px on touch.
- Numbers are grouped with commas: 25,000. Amounts are written without a
  currency symbol: `25,000`. A price is sodium; your balance is paint (see
  Colour rules).

## Arabic with English

The world's road signs put Arabic and English side by side. The UI does
the same, in a fixed way:

- **Titles pair on one line:** English at the left in its role, Arabic at
  the right edge in the same role, in `sand`, at `arabicScale` (1.15×) the
  size. The Arabic is right-aligned (`TextXAlignment.Right`).
- **Where a line is too narrow for both** (a phone header), the Arabic goes
  under the English, left-aligned, `body` role × 1.15, in `sand`.
- **Where the right edge holds something else** (the garage header: the
  cash and the close button), the Arabic follows the English after
  `space.md`, in `sand`, the `title` role × 1.15. Where even that row is
  too narrow (a phone with a big balance: measured on touch, GARAGE 79 px,
  the Arabic 37, a 12-digit balance 120, the close button 48, against a
  345 px phone panel's 305), the Arabic goes under the English at the
  same size (a smaller one would fit the row again and flip back).
- **Only titles are bilingual** (screen titles, sheet titles, section
  titles). Tabs, chips, buttons, prices, item names and running text are
  English only; doubling every line makes a menu twice as long and half as
  readable. (Ruled 2026-09-28 in the garage panel review: the spawn menu's
  tabs and the garage's category chips were already English only.)
- Arabic is never set in CAPS logic, never letter-spaced, and never in
  Oswald's condensed metrics: Roblox renders Arabic glyphs through its own
  Arabic face, at the weight asked for.
- Arabic numerals are not used in the UI; plates show their own digits.

## Space, radius, stroke, shadow

| Token | Value (px, desktop) |
|---|---|
| `space.xxs` / `xs` / `sm` / `md` / `lg` / `xl` / `xxl` / `xxxl` | 2 / 4 / 8 / 12 / 16 / 24 / 32 / 48 |
| `radius.sm` | 6: chips, badges |
| `radius.md` | 10: buttons, cards, inputs |
| `radius.lg` | 14: panels |
| `radius.pill` | 999: toggles, the collapse handle |
| `stroke.hairline` | 1: cards and inputs, `asphalt600` |
| `stroke.selected` | 2: the selected option, `sodium` |
| `stroke.focus` | 2: gamepad and keyboard focus, `lens` |
| `stroke.marker` | 3: the bar beside the garage rail's chosen word, `sodium` |
| `shadow` | A Frame behind the panel, `spread` 2 px larger, `offsetY` 4 px down, `asphalt950` at 0.55 |

- Padding inside a panel: `lg` (16). Between cards: `sm` (8). Between
  sections: `xl` (24).
- Everything scales by `touchScale` on touch, including spacing.

## Targets and layout

- The smallest tappable thing is 36 px on desktop, **48 px on touch**
  (`UITheme.minTarget` / `minTouchTarget`, read through `UITheme.target(touch)`).
- On a phone, controls you use often sit in the bottom two thirds of the
  screen or down the side panel, where a thumb reaches.
- A side panel is 420 px wide on desktop, 46% of the screen width (at most
  460 px) on touch, and always leaves the car or the road visible
  (`UITheme.sidePanel`; widened from 360 px and 42% in the garage-ui-overhaul,
  2026-10-06, because the garage's category rail costs width and a phone's
  width is less scarce than its height).
- The garage's category rail: rows a target plus `space.xs` tall on
  desktop; on touch the seven rows share the rail's height so all show on a
  350 px phone, at most a target and never under `railMinTouchRow` (40 px;
  Apple's floor is 44, and a 40 px row is as wide as the rail). Below that
  the rail scrolls.
- A palette (a grid of colour swatches) has as many columns as fit tiles
  `paletteMinTile` wide (76 px; 88 on touch): three on desktop, two on a
  phone. A palette name that does not fit shrinks, down to caption size.
- A phone plays in landscape only: `StarterGui.ScreenOrientation` is
  `LandscapeSensor` (default.project.json), and the client sets its
  PlayerGui's the same at boot (the owner, 2026-10-14: "when i startup the
  game it should automatically lock the screen to landscape"). Every
  layout is drawn for a landscape phone; portrait would stack them off
  the screen.

## States

| State | Ground | Text | Stroke |
|---|---|---|---|
| `button.primary` | sodium | asphalt900 | none |
| `button.primaryPressed` | sodiumDeep | asphalt900 | none |
| `button.secondary` | asphalt800 | paint | 1 px asphalt600 |
| `button.secondaryPressed` | asphalt700 | paint | 1 px asphalt600 |
| `button.selected` | sodiumDim | paint | 2 px sodium |
| `button.danger` | beacon | asphalt900 | none |
| `button.disabled` | asphalt700 | asphalt500 | none |

State changes tween over `motion.quick` (0.12 s). Panels slide over
`motion.panel` (0.25 s). Camera moves take `motion.camera` (0.8 s).

## Shop items: owned, equipped, previewing, for sale

The difference between what you own and what you do not must be
unmistakable at a glance.

**In the garage** (garage-ui-overhaul, 2026-10-06), an item's state is a
word under its name, with no badge ground: on the shade a coloured word
reads at once, and the swatch stays clear.

| Item state | How it looks |
|---|---|
| **On car** (saved on this car) | `ON CAR`, `label` role, in sodium |
| **Owned** | `✓ OWNED`, `label` role, in gantryBright |
| **For sale** | The price, `price` role, in sodium. No green anywhere. |
| **Showing on the car now** (saved or previewing) | Chosen: a palette swatch gets the 2 px sodium ring; a list row gets the `button.selected` ground and stroke. One item per set shows, so one per set is chosen; while a preview shows, the saved item keeps its `ON CAR` word without the ring. |
| **Previewing** (for sale, on the car now) | Chosen, with its price, and the foot names it: the item's name, its price, and a primary `BUY` |
| **Disabled** (the car can't show the slot) | The swatch at `alpha.disabled`, the name asphalt500, no word |
| **Rare** | A small `dusk` diamond before the name; nothing else changes |
| **Pressed** | A list row takes the `button.secondaryPressed` ground; any item shrinks to `GarageConfig.feel.pressScale` |

A set of colours is a **palette**, a grid of swatches with the name and the
word under each (paint colour, tint, rims, head and tail lights);
everything else is a **list**, a row per item with its swatch at the left
(finish, tyres, tips, flames, sun strips, plates, my cars; a car's word is
its drivetrain, or `✓ DRIVING`).

**In the menu's PLATES** (ui-flow, 2026-10-12), your plates are blocks
like the garage's: the one on your car edged green with `ON CAR`, the
others `✓ OWNED`, the session's default `THIS SESSION`.

A category is named for what a player knows it as: the windscreen banner
is `SUN STRIPS`, though the code, the slot key and the stored ids still say
`decal` (garage round 3 §4; ids are on profiles and never change). The
garage's seven categories are a rail of words down the panel's left
(`nav` role), the chosen one paint and bold with the sodium marker beside
it, which slides to a new choice.

A category with more than one set of items has **sub-tabs**: words in the
`label` role at the top of its content, the chosen one paint with a 2 px
sodium underline that slides to a new choice, the others sandDim (PAINT:
COLOUR, FINISH, TINT; WHEELS: RIMS, TYRES; LIGHTS: HEADLIGHTS, TAIL LIGHTS;
EXHAUST: TIPS, FLAMES). One set shows at a time (garage-polish,
2026-10-05, `GarageConfig.views`; FINISH became a sub-tab in the overhaul),
and each sub-tab moves the garage camera to its part. A category's action
that is not an item (EXHAUST's `REV`, which plays the flames on the
turntable car; PLATES' `SHOP PLATES`) is a `secondary` button at the end
of that row, never an item, and it costs nothing.

Buying always goes through a confirm sheet: the item, the price, your cash
after, and two buttons, `BUY` (primary) and `CANCEL` (secondary). Nothing
is ever charged from a single tap. The sheet is opaque (not `alpha.panel`):
over a panel of cards, 6% see-through let the cards show through its rows.
Plates too: the menu's PLATES BUY opens the same sheet (`Parts.sheet`: the
plate drawn, its name, price, your cash, cash after or `Short N` in beacon),
and only the sheet's BUY charges. Buttons under a sheet still hear clicks
through its scrim, so each one checks for an open sheet first.

## One frame for every screen (ui-flow)

The owner, 2026-10-12: "string together the entire UI from here for mobile.
make a couple different complete layouts but just stop it from being so
choppy and disconnected". Before, the car list was the car picker's own
panels, PLATES and SETTINGS the old spawn menu's panel on these tokens (where
the picker's plate and gear buttons dropped a player), the garage a third
arrangement, the load cover a fourth, and the coins a different pill in the
garage and missing in the menu.

Now the menu (`src/client/Menu`: CARS, the store's TODAY, PLATES, CASE and PASSES, SETTINGS) and the garage
(`Garage/GaragePanel`) are two controllers drawing through the same layouts
(`Garage/Looks`), in the look the owner picked for the car picker
(`CarPicker/Kit`: graphite panels with a dot texture, heavy italic
Montserrat, slanted tabs, cut-corner boxes, green for go and yours, sodium
for money). Every screen has the same anchors, so nothing moves going from
one to the next:

| Anchor | Where | Menu | Garage |
|---|---|---|---|
| The words | Down the left on a shade (or the dock's tabs) | CARS; the store's TODAY, PLATES, CASE, PASSES; SETTINGS | Its seven categories |
| EXIT, LAYOUT | Bottom left (or the dock's ends) | Closes the menu | Leaves the garage |
| The coins | Where the driving HUD has them, drawn as the HUD draws them (`HudLab.coins`): the price tag below | | |
| The title | Top, after the words: the place, small, then the subject, big | HAJWALA هجولة; the car or plate | GARAGE كراج; the car |
| The subject | The middle | The car's photo with its weight and length; the plate, big | The 3D car |
| The column | Under the coins: sub-tabs, a form, blocks, the item picked | Drive filters and cars; plate styles, search, your plates; the settings' rows | Sub-tabs and items |
| The action | Bottom right, the bottom row's height | SPAWN THIS CAR / RESPAWN; BUY with the price; DONE | BUY; DRIVE THIS; ON YOUR CAR |

**The layouts** are complete: one choice (`Looks/Layouts`, the LocalPlayer
attribute `UiLayout`) for every screen. Each screen has one now: a phone
GLASS (the column see-through), a PC SHOWCASE (the words on a shade, a
graphite column). FRAME (the column on a shade, the blocks in a tray) is
drawn by Showcase but on no list. DOCK (the words as tabs in a dock along
the bottom) was a PC's second until the owner kept SHOWCASE (2026-11-09),
and removed with Settings' row. SHADE is parked; SHADES, EDGE, SHELF,
CARD and WIDE were tried in the garage and removed.

**A phone has GLASS** (the owner, 2026-10-12: "lets go with 'glass' for
Mobile view garage"); a PC keeps all four. On a phone its column reaches a
little past the coins' right edge (24 drawing pixels, only into room the
screen has: never nearer its edge than a notch's depth, so with no margin
past the coins it stays put), and its list has no fades ("remove the
scroll shaddow"). In their place a rail (`Parts.scroller`; "add an
obvious scroll/updown for the options (make a couple versions)": ARROWS,
RAIL and MORE were tried, and from their phone the owner picked RAIL, then
"remove the two arrows on either side, have a simple scroll bar"): a track
down the list's right edge with a green thumb the track's width, as tall
as the share showing, dragged to scroll (the blocks give it 18 px). On a
phone the list's own finger scrolling is done by hand too
(`Parts.touchScroll`; the owner: "sometimes when i try it just doesnt
scroll"): Roblox's gesture takes a drag only once it moves mostly up or
down and drops one that starts across, so the list follows the finger
from its first pixel, up-and-down only, and flings on release
(`FLING_DECAY` 4 per second, `FLING_STOP` 24 px/s); the engine's gesture
is off there. A touch that starts on a button outside the list (the
thumb, EXIT) is that button's, unless the button is marked `PassThrough`
(drawn but not in the way): the menu's tap-outside button lies under
every point, and until it was marked (2026-10-14, the owner's phone: "i
cant tap scroll, only the scroll bar seems to work") it took every drag
on the car menu's list.
The settings' rows scroll the same way. With no fades a row cut by the
list's foot read as broken, so the list shows whole rows (`fitRows`): as
many as fit at the block size; a set that fits does not scroll, and the
list's spare height is left empty under the rows (MORE's pager follows
them up). The blocks used to shrink by up to a quarter to fit one more
row, so MY CARS drew 73 px boxes beside PAINT's 85 on a phone (the owner,
2026-10-14: "boxes need to be proportionate"); every tab's boxes are the
block size now.

The bottom row is one line: EXIT is the action's slanted shape in graphite
(`Parts.C.graphite`), the action's height on the action's foot, under the
words; the words share the height down to it (38 to 44 drawing px a row on
a phone, 46 to 50 on a PC), the first level with the title. The garage view hides the shell's
roof beams on this screen (`GarageConfig.viewHides`): they crossed right
behind the coins and read as their shadow.

**On a PC** (desktop-ui, 2026-10-14, the owner of the garage: "the
spacing is off all around. the left side menu options need to be
adjusted better also the right side menu needs to be compacted a bit so
that the exit and buy buttons can be raised slightly"): the margin from
the screen's edges is 22 drawing px (a phone's 8; EXIT and the action
had sat 8 from the bottom, the words 7 from the left); EXIT's cross and
word start where the rail's words do (`Parts.exit`'s indent, the rail's
own `size * 1.1`), so the left side has one edge; the column has 10 of
padding (was 12), 8 between its pieces and its blocks (were 10), the
item line 26 (28), 12 between the column's foot and the action.
Measured in Studio's 1257x683 viewport (the layout scaled 0.941): EXIT
and the action 56 tall at y 547 of 625, 22 from the gui's foot (were y
560, 9 from it); the words and the cross both at x 36 (were 23 and about
35).

**A PC's SHOWCASE is the bigger of three sizes tried** (`Showcase.luau`'s
`PC` sizing; the owner, 2026-10-14: "make a couple variants of the
customization UI, i feel like the text buttons on the left side need to
be a bit bigger and also the boxes in the right side menu also could be
bigger", then, of SHOWCASE, BIGGER and WIDE cycled with K: "for box
sizes - do bigger ... remove the k and j switching and the other
styles"). In drawing px: the rail's words 18, the chosen word 24, in
rows up to 56; the rail 200 wide; the column 372 with 3 blocks of 108
across; the swatch 66, the name 14, the word 12; the sub-tabs 34.
(SHOWCASE had 16/21 words in rows up to 50, a 332 column with 3 blocks
of 94, the swatch 56; WIDE 2 blocks of 156 across 352 with the swatch
88.) Measured at 1257x683: rows 52.7, the column 350 wide with 101 px
blocks, three rows whole and the fourth cut. The car sits a little
further left under the wider column (`GarageConfig.layoutOffset`
showcase -0.08, was -0.06). A PC's layout is SHOWCASE; GLASS and FRAME
are off a PC's list (DOCK went, 2026-11-09).

**The price on a PC's blocks sits on a band** (`Parts.BoxMetrics.band`;
the owner, 2026-10-14: "make a couple redesigned versions of the display
boxes where the price is more visible", then, of PLAIN, BAND and TAG
cycled with J: "do boxes band for prices"; the others went with J). The
name sits over a dark band along the box's foot (`Kit.C.chip` 0.3
see-through, inset 6 from the cut edge, the word's size plus 12 tall)
with the coin and the price in Oswald a size up on the plain word's, ON
CAR and OWNED in green with no coin, a note grey; the swatch gives up
the room for it (39 px of its 66). Measured at 1257x683: the band 90x22
in a 101 px block, the price 17 beside a 15 coin. A phone's blocks keep
the word under the name. (TAG was the price on a sodium pill in the
box's top right corner with the name alone at the foot; it kept the
swatch whole but covered its corner.)

**CARS and PLATES are the car picker's SHOWROOM** (`Menu/Looks/Showroom`;
the owner, 2026-10-12: "the old layouts were internally a bit better the
rhs boxes, the overall styling"; of PICKER, SHOWROOM and FRAME tried,
"lets go with showroom for the cars menu"; of a RAIL or a SEGMENT to the
pages and CUSTOMIZE on the STAGE or as a BUTTON tried from the canvas's
row E, "go with showroom segment stage"). Two panels: the subject on the
left (its name, chip and star in a row; under them the page's stage in a
framed graphite box the panel's width, F1 from the canvas's row F, chosen
over a big card and over spot, floor, glass, carbon and band looks of the
box, "lets just go with the original f1 background": the car with IN USE
top left and CUSTOMIZE, a dark pill with a green ring, bottom right,
which takes you to the garage with that car on the turntable (the owner,
2026-10-14: "clicking customize should take me to the actual garage";
`Actions.customize` → `GarageView.visit`: on foot a walk-in from where
you stand, LEAVE standing you at the door; driving your own car a drive-in
from afar, the server's "bringIn" parking it on the drive-out spot and
LEAVE seating you back in it; in another's car a notice and nothing moves;
far from the garage its parts are streamed in first, around the folder's
`DoorPosition`); or
the plate; the weight and length under the box; the action, SPAWN or
BUY), the page on
the right: a CARS | PLATES switch in the header with the count and close
beside it, the sub-tabs, a search beside them where the page has one, the
page's form (the plates' field) and its items, the picker's wide cards for
cars (`Parts.cards`: `Kit.tile`, the name, its own star, the photo on a
lit stage, the drive chip, the picked one edged green) or the blocks for
plates, with the rail and the finger's scrolling. A page says what the
cards need (`Entry.image`, `Entry.chip`, `EntryState.starred`,
`Actions.starEntry`, `Ctx.search` with `has`).

**SETTINGS is the BOARD** (`Menu/Looks/Board`, the canvas's "B. Settings";
the owner, 2026-10-12: "implement this version that we had planned but
remove the buttons at the bottom"): one panel in the showroom's frame, a
header (SETTINGS إعدادات and the close; its note, "Time of day saves
to your account", went 2026-11-09: "No small lines" below) and three columns the page draws (`Menu/Settings`). TIME OF DAY
down the left as art tiles (the sunset's band, the night's stars and a
lamp), the chosen one edged green with a tick; HUD STYLE across the
middle as cards, each a mock readout in the finish's own colours (the
slide score and its multiplier, a speed dial with the needle low on the
left); CAMERA on the right as slanted choices (CHASE, CLOSE, FAR:
`CameraViews.set`); HUD LAYOUT under it as rows (their words went
2026-11-09); CLEAR UI under them, one row that switches; SCREEN
LAYOUT (the garage's layout) last, only where there is more than one (a
PC). The canvas's bottom bar (CARS, PLATES,
SETTINGS, the note, the close) went: the words are the showroom's switch
and the phone's top bar (which reaches SETTINGS once the menu is closed),
and the note and the close moved into the header. No action: what is
picked is in force at once. Moving between the showroom and the board
builds the screen again, coming in from its edges. The screen's layout
(`Looks/Layouts`) is the garage's alone now.

**CLEAR UI** (`src/client/ClearUi.luau`, the LocalPlayer attribute
`ClearUi`, the session's; the owner, 2026-10-13: "add a 'clear UI' option
that literally removes every element from the UI except a small settings
gear button"): on, the driving HUD with its coins, callouts and edge glow,
the phone's controls, the top bar and a desktop's CARS button all go. What
stays is one small round gear in the top bar's place (`TopBar`, on a phone
or a desktop), which opens SETTINGS, where the switch turns it off. A
screen you open yourself (the menu, the garage) still shows while it is
up. Each gui's owner reads the switch as it shows (`ClearUi.on`) and
repaints on `ClearUi.changed`; the speed lines stay, being the camera's
effect, not UI. On a phone the controls are not drawn but still work where
they were, so the car can be driven (the owner, 2026-12-11: "make basic
controlls still usable while hud off (left right gas brake handbrake)",
"add the natl also", "not drawn but usable but still hidden for all those
buttons"): the arrows, the pedals, both HANDs and the NATL buttons (which
still take a thumb only once the car can lift). `HudLab.paintControls`
keeps the controls' gui on unless a screen covers it and calls SUNSET's
`setHidden`, which sets the `GroupTransparency` of the controls' root (a
CanvasGroup) to 1; the classic controls have no `setHidden` and stay drawn.

The pieces they share (`Looks/Parts`): the column lines up under the
coins, its right edge and just below their foot (`Parts.coinAnchor`: the
HUD's gui keeps out of the notch only, a panel's out of Roblox's margins
too, so on a phone the coins sat right of the panel); items are square
blocks (two across in the column, three in DOCK's panel; the owner,
2026-10-12: "make them blocks/squares"), the chosen one edged green; a list
fades into its panel (or shade) at an edge with more past it; the line
naming the item picked sits over the action (not on MY CARS or CARS, where
the car's name is the title's subject); titles' Arabic is at
`arabicScale`; the confirm sheet's dim covers the whole screen
(`UIKit.edgeToEdge`, BEHAVIOURS.md).

**The world behind** a menu page blurs (a `BlurEffect`, 16) and dims to 0.5;
SETTINGS leaves it clear (dim 0.8, no blur) because what it changes (the
time of day) is the world.

**Motion** is one language (`Parts.intro`, `outro`, `settle`): positions
only, since a fade needs a CanvasGroup, which redraws its children soft.
- Opening, every piece comes in from out of sight past the edge it lives
  on (the words and their shade from the left, the column and the action
  from the right, the title from above, the subject or the dock from below),
  a few hundredths of a second apart, over 0.42 s (Quint out), while the
  world blurs and dims over 0.35 s.
- Closing, they go back out the same way over 0.2 s (Quad in); what was
  under the menu (the top bar, the HUD, the garage) comes back once they
  are gone, the top bar sliding down from above the screen.
- A page, a sub-tab or a filter swaps its content in place, and that
  content eases up 14 px over 0.22 s; the rail's green marker slides to the
  word chosen; the dock's chosen tab widens as the one it left narrows.
- The garage's SHOP PLATES opens the menu's PLATES in the same frame: the
  garage hides under it with no slide, and EXIT hands it straight back.

The menu covers the HUD while driving (`HudLab.setCovered`): the pedals
showed through its middle. A toast is the same graphite pill everywhere
(`Parts.toast` in the menu and the garage, the HUD's own for STYLE and VIEW),
and the menu and the garage play the same sounds (`GarageSounds`: a tab, a
tap, a fit, a purchase, an error).

The action slot is never empty: where there is nothing to do it says why,
in grey (ON YOUR CAR, TAKEN, CHECKING…), so no layout shows a hole at the
bottom right or in the dock (the settings board has no action slot; its
page still answers DONE for a layout with one).

The load cover wears the same look (graphite, HAJWALA هجولة, the green
bar), and the menu slides in under it as it fades.

**The cash is one price tag everywhere** (`HudLab/CashTag.luau`; the owner,
2026-10-14, of the canvas's J7 "Price tag: a sodium plate with the cut
corner, dark ink": "uniformly implement this one throughout the ui"): a
sodium plate (#FFD592 over #FFBA5C, a white 9-slice `hud_tag` tinted by a
gradient; three corners rounded, the bottom-right cut, the kit's shape),
the amount in the HUD's italic digits in dark ink (#2B1903), the coin
1.25 the plate's height over its left end. The driving HUD draws it in
every version and finish (ScoreLive, ScoreBoard: BOARD's long CASH plate
went, BEST sits under the tag as in FLOW), and the menu and the garage
show the same drawing at the same spot (`Coins`). Sized in fractions of
the screen's height as before (`LayoutD.CASH_H` tall at `CASH_Y`), the
plate as wide as the amount: the mock's 34/32 of its height left of the
digits, 12/32 right, one atlas cell (80/150 of the digits' height, half
the plate's) a character.

The phone's **top bar** (`src/client/TopBar.luau`, 2026-10-11) is one row
right of Roblox's own buttons: STORE (the store's pages, TODAY first: "The
store" below; the plates page before), GARAGE (the car menu, tinted green) and SETTINGS always, EXIT
while driving (2026-10-14: "on mobile - need an exit car button"; the
same pulse as E, a group apart from the places), CAMERA and STYLE while
driving once they are back (RESET left the row 2026-10-13: "store,
garage, settings then camera, style buttons"; R stays on a keyboard). A
desktop has the same row since desktop-ui (2026-10-14; before it kept a
CARS button and the keys): see "The desktop HUD" below. The row is the kit's slanted tabs as
glass (the owner, of the TABS row on their phone: "i am a big fan of this
one but i think it needs some work"; the canvas's row L): each tab the
slanted shape nearly clear over a fainter copy of itself (a white tint,
green for GARAGE), sized to Roblox's pill, which is not centred in the
top bar inset but 12 px down it and 44 tall where the inset is 58
(Studio and the owner's phone agree), so the row takes those fractions
of the inset's height ("line the buttons up well with this
horizontally"). The tab is laid out from the mock's measurements, taken
in the browser ("make sure the text and icon sizes are also
proportionate", then "the spacing and proportions isnt as good as the
prototypes ... make sure they are close to 1-to-1"): an 18 px icon and an
11 px word on a 44 tab, 16 of padding and 8 between them, the tools 42
wide with the icon alone, 5 between tabs and 20 before the tools. The
icon shows its sheet cell cropped to the drawing (`ICON_CROP`: the
drawings sit in a margin of their cell), so an 18 px icon draws 18 px;
the word is a size up (12) because Roblox draws Montserrat narrower than
the browser, with no letter spacing. The places carry their words, the
tools their icons alone (of the four takes tried, with SETTINGS as a word
or the gear and the icon over the word: "just implement this version but
fix the spacing"). The row fits the room it has (the owner's phone: the
row ran into the coin; "make sure you are making all these changes so
that they adjust dynamically ... not hard programming for the mobile
emulation on pc"): it measures what it would need (the words through a
hidden label's `TextBounds`) against the room from where it rests to the
cash (the left edge of any "Cash" frame or hanging "Coin" showing, the
HUD's or a menu's; Roblox's inset's end with none) less 8, and if that is
more than the room scales the row down to fit, never past 0.7, keeping
every word; it refits as the tools come and go, the menu opens, the cash
appears and the inset changes. On the owner's phone (about 404 px of
room with the tools up, the row needing 428) that is 0.95. In Studio the
LocalPlayer attribute `TopRowRoom` (a number) stands in for the cash to
try a narrow phone. With CLEAR UI on the row is one small round gear.

SETTINGS is the gear alone (the owner, 2026-10-13, of four takes tried,
the row full size or compact and SETTINGS as a word or the gear: "go with
this one"), a slimmer slanted tab with a 24 px gear and 13 of padding.
CAMERA and STYLE are off the row for now ("forget the style and camera
buttons for now"; `TOOLS`, the code kept). The icons are 22 on 44 (the
mock's 18 was "big enough" only just: "make sure the icons are big
enough"); the tab itself is 40 tall round them (`TAB_SHARE`, 2026-10-14:
"buttons should be slightly vertically narrower (text and icon remain
the same)"), its middle on the pill's, and its art is drawn at 277x128,
twice the old 138x64 ("edges look wierd and blury": a 44 px tab is 88 to
132 device pixels on a phone, more than the old art had), and the
icon-and-word pair is leaned 2 px left ("the text is
centered well, right now it kind of looks off center and that there is a
little less room on the right of it"): an icon's drawing sits inside its
box and the italic word's ink leans past its box's right, so a
geometrically centred pair read right of centre (the owner's phone: 10 px
clear left of STORE, 8 right; a 3 px lean overshot to 10 and 12 in a
Studio capture).

The row stays up while the menu is open, which hangs under it
(`Ctx.top`: the drawing pixels to leave clear under the row, mostly 0
since the row ends above the menu's gui; nil with no row), and the button
of the page showing is lit; tapping it again closes the menu. The owner,
2026-10-13: "when clicking settings or garage the options should stay
there and the tabs/menu should just show below". The row draws over the
menu's dim (DisplayOrder 22), so the lit button stays crisp, and shades
its other buttons itself while the menu is open ("it should darken the
other buttons on top"), all of them under a confirm sheet
(`TopBar.setBusy`); Roblox's own pill is not ours to shade. Three ways
out of the menu: the × at the top right of every page, as before (the
cars header after the count, the settings header after the note; "there
should always be a like x button ... top right, as it was before"), the
row's lit button, and a tap anywhere outside the panels (the menu's
`Outside` button under everything it draws; "i should also be able to
leave the menu by clicking outside"). The frames over that button do not
keep a tap from it, Active or not (2026-10-14: a tap on a car card
activated it and closed the menu), so it hit-tests the tap itself, where
it came down and where it let go, and ignores one over a panel either
time (`Kit.panel` marks its frame with the attribute `Panel`; a drag down
a list that let go past the panel used to close the menu). The button is
`PassThrough` so the lists' finger scrolling does not take it for a
button over them.

Each layout is drawn for an 844x346 phone and a 1280x664 PC and scaled to
the screen it is on. In Studio the LocalPlayer attribute `ScreenSim` (a
Vector2) lays the menu and the garage out for that screen size at the
viewport's top left, to check a phone's proportions (`Parts.screen`).

## The desktop HUD (desktop-ui)

The owner, 2026-10-14, of the PC screen: "put a small guide on which
keys are for what", "the odometer and stuff should go on the right",
"the buttons and everything needs to be redone and spaced for pc", "make
a couple different full UI options ... and also implement them in game
for me to switch between". Three were drawn and built (DASH, STRIP,
CLUSTER: the canvas "Hajwala desktop HUD", boards A–C; the code at
`a669f1a`). The owner picked DASH "but still needs some polishing and
work, make a couple variants ... the controls on the bottom should be
faint and lighter opacity and more simple ... the keys inside [the
buttons] are off center and too dark". So every layout is DASH now, and
the layouts differ in the key guide (the canvas's A1–A3 boards, and "The
keys" board up close). `src/client/HudLab/Desk.luau` is the list
(`HudDesk` attribute; K cycles it, the PC LAYOUT rows under HUD STYLE's
cards in Settings pick one, the toast says `PC: DASH THIN`). Nothing of
it touches a phone: a phone's readouts are the dial in the bottom
middle, its controls layout D.

| | DASH | DASH THIN | DASH FADE |
|---|---|---|---|
| Key guide, bottom left | outlined keycaps, nothing behind them | the letters alone, no keycaps | the outlined keycaps on black fading up 130 px from the screen's bottom edge (0.58 at the edge), under the dial too |
| Measured at 1257x683 | 638x22 at 24 in, 28 up | 531x24 | as DASH; the fade 1257x130 |

The same in all three: the dial as it was (0.28 of the height, was 0.3
in the bottom middle) in the bottom right corner, the gear above its
cap and the speed under it (measured: 191 px at x 1048); the top row's
tabs 44 tall with their keys.

- **The keycap** (`KeyGuide.cap`): 22 tall, 4 round, the letter 11
  ExtraBold centred in a cap sized to it, never narrower than it is
  tall; a *tone* colours its face, its 1 px edge and its ink, each with
  its own transparency (`KeyGuide.TONES`). The guide's `ghost` tone is
  white: the face 0.94 see-through, the edge 0.66, the letter 0.28; the
  word after the keys white 12 SemiBold, 0.5 see-through. THIN's `bare`
  caps have no face or edge, the letter 12 (a 24 cap), the word 0.55.
  A held key does not light (the sodium `lit` tone was removed
  2026-12-16, the owner: "remove the tactile response"); the guide is a
  still legend, and only J HIDE lifts a step under a mouse. 4 between
  keys (THIN 3), 6
  before the word (8), 24 between pairs (28): W A S D DRIVE, SPACE HAND,
  Q E NATL, R RESET, H HORN, G LIGHTS, TAB PLAYERS (2026-12-28). The keys on the row's tabs (M, F,
  V, U) are not repeated.
- **The first cut's mistake:** the letter was drawn in a label of its
  own width set at the cap's left, so it sat left of centre by half the
  slack (F by 3 px at 22 wide) and 1 px high over a 2 px lip; the cap was
  near-black on the dark glass. Now the label fills the cap and centres
  the text; the lip went. Measured: every tab's letter box 0,0 off its
  cap's centre (was -1.5 to -3.0, -1.0).
- **The guide's row in whole pixels** (2026-12-16; the owner: "center the
  letters in the keys better ... if u reshape the pc window size it
  doesnt break"): the row used to shrink on a window under about 1010 px
  through a UIScale (0.80 at 800), so cap edges fell on fractions and
  Roblox rounded each alone: alike caps drew 15 to 17 px wide, letters up
  to 1 px off. Now a narrow window picks a factor and every cap, gap and
  text size is rounded from it (800: caps 14, letters 8, row 447 px, 59%
  of the width; 900: letters 9; 1024 and wider: the full 19 / 11, 581
  px), each cap measured on its own letter at the drawn size, laid out
  again on a resize (the HUD's AbsoluteSize, the camera's ViewportSize)
  and when a label's measure moves (a late font). Every letter and word
  is centred by Roblox in a label exactly its cap's height, with an even
  number of pixels left around its line (`evenFit` trims a text size by
  1 when it would be odd), so the line lands on a whole pixel on any
  screen. (A 1 px `TEXT_DROP`, tuned on Studio's 2x Retina render, put
  the line on a half pixel; the owner's 1x screen rounded it and drew
  every letter about 1.6 px low, 2026-12-16. Measured after at 2x: W's
  ink centred within 0.1 px of its cap, the old row 0.5 px low.) Across, within 0.5 px (the glyphs' own side
  bearings and pixel snap, not the layout), SPACE's padding within
  0.1 px of even. The tabs' keycaps are unchanged.
- **The top row on a desktop** (`TopBar`): the phone's row, STORE,
  GARAGE, SETTINGS (the gear), then EXIT, CAMERA and STYLE while driving
  (CAMERA and STYLE are off the phone's row for now), each tab with a key
  wearing it as the same keycap after its word (half the tab's height)
  in the `tab` tone: a white face 0.84 see-through, the edge 0.66, the
  letter white; GARAGE's key green with its word (`tabGreen`), and on
  the lit tab the dark green ink the word takes (`tabOn`); a shaded tab
  washes its key out 0.45 more. The tabs 44 tall (`DESK_TAB_H`), their
  middle on Roblox's pill's. The CARS (M) button went (`SpawnMenu`). The
  debug panel sits under the inset so it does not lie over the row.
  Measured at 1257x683: STORE 98, GARAGE 138, EXIT 116, CAMERA 140, STYLE
  125 wide, all 44 tall, the same as before the fix.

## The PC pass (ui-polish)

The owner, 2026-11-09: "do some research on my game as a whole and try to
perfect the UI even more for both mobile and PC. i think mobile is a good
place but PC needs some work still. understand the different aesthetics and
layouts and make a couple versions if needed. after that work on the shop
also as well as the garage if needed. for each make a couple variations
that are equally well thought through".

**The audit** (every screen captured at Studio's 1098x668 as a PC, and at
844x346 with `ForceTouch` and `ScreenSim` as a phone, before any change):

| Where | What was wrong | Measured |
|---|---|---|
| Every PC screen | Nothing answered the pointer: no piece had a hover state, only a press. | 0 `MouseEnter` in the menu, the garage or the top row |
| Every PC screen | The keyboard did nothing in a menu but M (open) and the garage's H and Esc. | |
| Every PC screen | The cash tag was a phone's: 0.096 of the screen's height. | 246x64 px; over the menu panel's corner and the garage column's top |
| Driving, PC | The top row's words washed out on the sky: white (the driving tabs grey) on glass 0.9 see-through. | |
| CARS, PC | The panels left the screen unused, two cards across. | 1060x604 drawn px of 1280x710: 110 px empty each side, 80 under; 6 cars showing of 12 |
| CARS, PC | The car's blurb was one line across the box's foot, cut, under the CUSTOMIZE pill. | 76 letters in 281 px: cut at 50 |
| PLATES, PC | One plate in a block the size of a card, alone in the panel; nothing said what a plate costs before one was typed. | a 264 px block in a 564 px panel |
| SETTINGS, PC | The third column ran out of the panel's foot (SCREEN LAYOUT hung under it). | 554 px of rows in 516 |
| SETTINGS, phone | The same, worse: BOARD, CLEAR UI and ARMS hung under the panel over the road, SIDE half out. | 411 px of rows in 266 |
| Garage DOCK, PC | Its blocks kept the plain price word the owner replaced with the band in SHOWCASE. | an 11 px price under the name |

A phone's screens were otherwise left as the owner has them.

What other games' menus and the writing on them say a PC needs, which the
audit agrees with: a mouse rests on things, so a hover state says what
can be pressed (a touch screen's press feedback cannot); a PC shows more
at once and scans a grid, where a phone pages; keys for everything, shown
on screen where they act; the way from one screen to the next short
(CARS to the garage is one press, C); and restraint, the UI quiet so the
car is the loud thing. A shop offers things to look at, with prices,
before it asks what you want.

### The pointer (`src/client/Hover.luau`)

On a PC every pressable lifts a step under the pointer: glass 0.08 less
see-through (`Kit.LIFT`), an outline from its rest (0.76 to 0.93
see-through, top to bottom) to 0.4 to 0.68 (`Kit.EDGE_LIFT`), a word from
`sub` to `tabInk` or to white, the green action a step lighter
(`Kit.C.greenLift`), EXIT's graphite a step up, BUY 22% toward white.
What is chosen (green) does not lift: it is already the loudest thing.
One watcher looks under the pointer a few times a second and tells the
topmost watched piece (not each piece's own MouseEnter: those missed a
list scrolled under a still pointer, and left cards lit). A confirm
sheet's dim is marked `HoverBlock`, so nothing under it lifts; a piece
clipped out of its list's window is not under the pointer. A touch screen
has no pointer and nothing lifts.

### The keyboard (`Garage/Looks/Keys.luau`)

| Key | The menu | The garage |
|---|---|---|
| ARROWS | CARS: picks each car it reaches (picking is free). PLATES: moves a ring. | MY CARS: puts each car on the turntable. Items: moves a ring. |
| ENTER | The ringed item if it is not the one showing; else the action (SPAWN THIS CAR, BUY). A confirm sheet's BUY. | The same: the ringed item is fitted or previewed, then BUY. |
| E, Q | The next page (CARS, PLATES, SETTINGS), the one before | The next category, the one before. (Not TAB: Roblox's player list takes it before a game can.) |
| 1 to 9 | The sub-tabs in order (the drive filters, the plate styles) | The sub-tabs (COLOUR, FINISH, TINT) |
| BACKSPACE | A sheet's CANCEL | A sheet's CANCEL; else EXIT |
| C | CUSTOMIZE: the garage with the car picked | |
| M / H | Closes the menu (as before) | Folds the panel (as before) |

The ring is the focus ring this file always asked for: 2 px in the lamp's
lens colour (`Parts.focusRing`), moved by the arrows and scrolled into
sight (`Parts.reveal`). Where a tap costs or saves something (an item
fitted, a plate put on the car) the arrows only move the ring and ENTER
taps; where it does not (a car picked) each one reached is picked, as a
car select does. The keys are bound above the car's own and sunk, so the
arrows do not steer a car left running under the menu, nor Q and E lift
it (W A S D still drive);
a text box being typed in keeps its keys; nothing is bound on a touch
screen.

**No legend.** A line of keycaps and words under the menu's panels and
along the garage's foot said what the keys did (ARROWS BROWSE, ENTER
SPAWN, ...). The owner, 2026-11-10, of it: "remove this". It went from
the menu, SETTINGS and the garage alike (`Keys.legend`, `Types.KeyHint`,
`Ctx.keys`); the keys themselves still work.

### The cash and the top row on a PC

- The cash tag is `LayoutD.CASH_H_DESK` 0.066 of the height at
  `CASH_Y_DESK` 0.03 (a phone keeps 0.096 at 0.026; `LayoutD.cash()`
  answers for the screen): 44 px at 1098x668, the top row's tabs' height,
  so the tag and the tabs read as one row. BEST and the garage's column
  hang from it as before.
- A PC's tabs are smoked (`TopBar`'s `DESK_SMOKE` 0.5: a black copy of the
  tab's shape under the glass) and the driving tabs' words white, where
  white and grey on near-clear glass washed out over the sunset sky. A
  phone's row is as it was.

### The picks (the owner, 2026-11-09)

Two looks were built for each of the menu, the plate shop and the garage
on a PC, switchable in Settings. Shown the screenshots, the owner kept the
defaults: "current defaults are all good, keep those and remove the
others". So the menu is **SHOWROOM**, the shop **SHELF**, the garage
**SHOWCASE**, and GRID, COUNTER and DOCK were removed with their Settings
rows (MENU LAYOUT, SHOP LAYOUT, GARAGE LAYOUT) and attributes
(`MenuLook`, `ShopLook`; `UiLayout` keeps one layout per screen). What
they were, in short: GRID put every car on one screen four across with
the picked car in a tray along the foot; COUNTER was the search-first
shop listing only your own plates; DOCK put the categories in a dock
along the bottom and the items in a panel on the left. They are in git
before this commit.

### The menu on a PC (`Menu/Looks/Showroom.luau`)

The picked car first: big on a stage at the left with its name, chip and
star over a box (IN USE top left, CUSTOMIZE bottom right) and its weight
and length under it, the action under that; the list beside it, the
cars' cards, the plates' blocks. SETTINGS is the BOARD.

**Its size** (`Showroom.PC`). The owner, 2026-11-09, of the first PC
pass's panels (1232 wide, the whole height): "while i do like this
layout, its taking up too much space, make it a bit smaller or make some
other variations (side etc)". Three sizes were tried in a Settings row
(COMPACT: 82% and centred; SIDE: narrower panels docked left with a
lighter blur; FULL), then a `- SIZE +` tester in 5% steps. The owner,
2026-11-10: "95% looks good" (on FULL). So a PC's panels are FULL's drawn
5% smaller (`shrink` 0.95), 1232 x 612 at most in drawing px, centred
in the room with 12 kept clear under them; SETTINGS (the BOARD) is the
same frame. The Settings row, the tester, COMPACT, SIDE and
`Types.View.backdrop` were removed; they are in git at 813e84e.
`Showroom.shrinkRoot` draws a root smaller. A phone has its own frame.

### The shop: the shelf (`Menu/Plates.luau`)

The plate shop is the menu's PLATES (the top row's STORE). Browse first:
under your plates, two plates from each price tier of the style picked,
dearest first, each with its price in sodium (the second of a tier a
repeat, 77 or 777, at double). A tap on a shelf plate puts it in the
search box as if typed: the subject shows it, the server says whether it
is still free, the action becomes BUY. A PC has the tiers as chips under
the box (`1 DIGIT 500,000` to `4 DIGITS 20,000`); a chip narrows the shelf
to its tier (again: all).

The shelf's plates are ideas, not stock: made on the client from the
style's rules (`PlateText.normalise` passes each), new each time the shop
comes up, never one you own; only the server knows whether one is free,
as for a typed plate. A phone has no chip row (no room over its list);
its shelf plates carry their prices, in blocks three across (two across
were cut above their names by the list's foot).

### Settings

A PC's board is four columns that fit the panel: TIME OF DAY; the HUD
(HUD STYLE's cards over HUD LAYOUT's rows); driving (CAMERA, WHEEL TURN,
ARMS, CLEAR UI); and PC LAYOUT. A phone keeps three, the third a list
that scrolls with the lists' rail and the finger (CAMERA, WHEEL TURN,
HUD LAYOUT, ARMS, CLEAR UI); a slanted choice in it counts as pressed only if the list did
not move under the finger.

### The garage on a PC

SHOWCASE answers the pointer and the keys.

**The peek** (`GaragePanel`'s `setPeek`, `Types.Ctx.peek`): the item the
pointer rests on shows on the turntable car, unpicked, after
`GarageConfig.peekSeconds` (0.12 s), and goes when the pointer leaves it;
the foot and the action still name what is picked, and a click previews
or fits as before. Sweep the pointer over a palette and the car wears
each colour. A touch screen has no pointer and no peek.

### No small lines (the owner, 2026-11-09)

"Get rid of everywhere this small useless text that is typical of ai
generated UIs" (the car's blurb under its box), and of CUSTOMIZE, which
the pass had moved to a PC's box's top right: "i liked how the customize
thing was on the bottom before". So CUSTOMIZE is in the box's bottom
right on a PC as on a phone, and a grey sentence that only describes is
not drawn. **The rule: a small grey line is for state, a price, or a
reason something can't be done; never for describing the thing.** Gone:

| Where | The line |
|---|---|
| CARS, the stage | The car's blurb ("Tall, heavy, built for the sand..."); a PC's box is 40 px taller for it |
| PLATES, the stage | "Plates are yours alone: nobody else can own the same one"; the box takes the whole stage |
| PLATES, under the box | The style's form while nothing is typed ("3 letters and a number, Arabic or English"; the placeholder shows it); "Repeats (77, AAA) cost x2" after the tier chips |
| SETTINGS | The header's "Time of day saves to your account"; the words on HUD LAYOUT's and PC LAYOUT's rows ("Score floats at the top", "Outlined keys"); ARMS' and CLEAR UI's sentences, now ON / OFF |
| The garage, the foot line | "Previewing", "On your Kamri" beside the item's name (the action says it: BUY, ON YOUR CAR) |

Kept, each for a reason: the plate typed's status under the box (its
price, taken, why it is not a plate); the count in the menu's header;
the garage's reasons ("This car's paint can't be changed yet"); the BUY
sheet's line. The key legend went later (2026-11-10). The garage's tyre line (how the showing
tyre drives) went too: under the arcade drive the tyres change nothing
(below). `CarCatalog`'s `blurb` fields stay (the owner's file; the
rig spec asks for one) and are drawn nowhere.

### Tyres are placeholders (2026-11-09)

WHEELS' TYRES tab sells the drift modes as tyres (`DriftStyles`,
`CosmeticsConfig` category `tyre`). Since the arcade drive (2026-11-06,
`CarConfig.arcade`) they change nothing about a drift: it reads only its
own `arcade` settings, and a mode's `drift`, `line`, `steering` and front
grip go to the old tyre model, which runs only with `arcade.enabled`
off and in a natl (not measured there). The one leak is Pivot's lighter
brake with gas and brake together. The owner, told so: keep the tab "as
placeholder options for now", and maybe have tyres change their colour
later. So the tab and the items stay, the line describing how each drove
went, and nothing else changed.

### Measured (Studio, 1098x668 as a PC; 844x346 as a phone)

| | Before | After |
|---|---|---|
| The cash tag, PC | 246x64 | 169x44, level with the top row's tabs |
| The menu's panels, PC | 908x518 screen px of 1098x609 | 1057x565 |
| Cars showing, PC | 6 (two across) | 9 (SHOWROOM, three across) |
| Plates showing, PC | 1 block of 264 px | 10 blocks of 5 across with their prices (SHELF) |
| A phone's plate blocks | two across, 150 px in a 130 px list: cut above the name | three across, 93 px: one row whole, names and prices |
| SETTINGS' rows past the panel | 38 px (PC), 145 px (phone) | 0: four columns (PC), a scrolling column (phone) |
| The car's blurb, PC | cut at 50 of 76 letters, under CUSTOMIZE | gone ("No small lines") |

Checked in Play with real input: the arrows walk the cars and the items;
ENTER spawns, previews, opens BUY; E and Q turn the pages; 2 picks
DUBAI; C goes to the garage; BACKSPACE leaves it; a shelf plate tapped
went into the box, came back "free to buy" and made the action BUY.

## The garage tweaks (2026-12-17, branch `garage-tweaks`)

The owner's list of five, for the phone's tiles frame and the PC's garage (`Screens/Garage.luau` `tilesCards`, `GaragePanel`):

- **Tabs.** TYRES and TAIL LIGHTS are gone, SUN STRIPS is not a category, and LIGHTS has UNDERGLOW with no items: the items' place says COMING SOON (`GarageConfig.views`, `GarageConfig.soon`, `Types.Ctx.soon`). The whole car is in view on it. A phone's rail has five tiles, so EXHAUST stands alone on its third row.
- **EQUIP.** A tap on an item you own no longer fits it. It is tried on, like an item not bought, and the action reads EQUIP; pressing it fits it (`GaragePanel.chooseItem`, `equipPreview`; the foot is the green action with the label EQUIP, so every layout draws it). Plates the same. Tapping what the car has takes a tried-on item off. Leaving with an owned item tried on says nothing; the "tried-on items came off" line is for items not bought.
- **MODS and MY CARS stand out (settled 2026-12-28).** "make the mods panel and my cars panel each stand out uniquely but not too much ... mods should stand out a tiny bit more"; of the looks tried in the game, "on pc my cars: 4, phone : 2. for mods button: e for both phone and pc" (`UI/Components/TabLook`; the other looks, their chips and the attributes `ModsButton`, `CarsButton` are gone).
  - **MODS, both:** an ember ground with a thin warm edge, and the front bumper of the player's own car by itself: in place of the icon on a phone, at the row's right end on a PC, where the icon is orange.
  - **MY CARS on a PC:** the paintings of the car on the turntable and the player's two rarest others at the button's right end (the factory colour, not the player's paint).
  - **MY CARS on a phone:** gold key and words, a thin gold edge.
  - An open page's button is the usual orange: ground, edge and gold go, pictures stay.
  - The bumper is a live 3D picture (`ModPicture.bumper`), drawn again when the car or its paint changes. It is what each kit takes off for "off"; where that is one piece with its neighbours the picture wears another mod that cuts them apart, and the Krown Vik, which nothing else cuts, shows its whole nose.
- **MY CARS on the phone is a straight rounded block** like the tiles, BACK and REV (2026-12-28, "format it to match the rest of the UI better (shape wise)"); it leaned before.
- **The right side, one size everywhere.** A card is the same size on every page: 120 x 138 for an item (and, since 2026-12-25, a car) and 256 x 138 for a plate in a 1064 px window. Before, each page divided its own room (136 on PAINT, 103 on WHEELS and MY CARS, 163 on PLATES). The height is worked out as if the head's row were always there. ON CAR and OWNED are in the label's letters at 14 (`ItemCard.wordSize`; they were the small body letters at 11 beside a price at 16). A car's card has no line under its name (`ItemCard.footless`); the car you have out says DRIVING in its corner. SHOP PLATES is raised in the sub-tabs' colours.
- **MY CARS: yours only, two across (2026-12-25; "mycars should only show the cars i own, also instead of making them so big do 2 per row").** It listed every car in the game, one wide card a row. Now it has the cars you own, and one you rent while its time lasts, with RENTED in its corner (the menu's MY CARS has the same ones; `GaragePanel.ownsCar`, `Borrowed.rentLeft`). It fills again when a car is bought, rented or handed back. A car's card is an item's card in size, on a phone and a PC; only a plate's is still one across.
- **Larger names, and a car's class on MY CARS (2026-12-25; "why is the text so small for the car names, this is actually the same for all things in custom shop. also add a subtle effect for car rarity in my cars").** Every name on the garage's cards was 14 at most. Now 18 on a phone and 20 on a PC, the price, OWNED and ON CAR under it 16 and 18, DRIVING and a plate's region 13 (were 11), the foot's name 22 at most (was 18): `LETTERS`, `FOOT` in `Screens/Garage`, `ItemCard.nameSize`. On a PC all 99 names stand at full size but three exhaust tips' ("Burnt Titanium Twin", "Single Chrome Tip", "Twin Chrome Tips"), which shrink to fit; on a phone the next longest ("Krown Vik Fleet", "Midnight Purple") shrink a little too. The store's cards are as they were. A car's card wears its dealership class quietly (`CarTiles.soft`, `ItemCard.class`): the same metal under the card's own colour, open at the top and closed by the name, the outline toward the class's colour, and the class's mark (`ClassMark`) in the corner. A common car has none; a legendary's light and a pack's foil roll slowly, nothing else moves. Turn it up or down with `SOFT.top` in `CarTiles` (0 hidden, 1 the dealership's own strength).
- **MY CARS sorted, with the dealership's menu (2026-12-25; "put in decending order by default of rarity, also remove the icons for the rarity. also add the same sorting as with the rarity like in the dealership").** The rarest first: a pack's car, legendary, epic, rare, common, the dearer first within a class (`Shop.rankCars`, in Shop.spec). The class's mark in the card's corner is gone; its metal behind the car and the outline stay. The classes' strip, ALL / SEDAN / SUV and the order are `Components/DealerMenu` with `mine = true`: RARITY for PRICE, what it was left on kept apart from the dealership's, all five classes always on the strip and the ones you own no car of dim and dead, and on a phone the strip down the panel's left edge as on a PC (its head's row is 230 wide). It is made as the page opens (`tilesCards`, `MENU`) and only the cards are drawn again on a pick; the arrow keys walk the list as shown (`Types.View.listed`).
- **Roblox's player list is off while the garage is open** (`GaragePanel.playerList`, as the dealership's): its click strip at the top right took the clicks of FINISH, TINT and UNDERGLOW in a 1064 px window.

**DRIFT KIT and BUMPER (2026-12-22, branch `temp-monetary`; DRIFT KIT was SPOILER until 2026-12-23; "put a spoiler on/off for it in the garage as a sepperate button", then "put the same switch on lux for bumper on/off like the spoiler for corola").** A car with a piece that comes off (`CarCosmeticMounts` `extra`: the Karolla's drift kit, the Kamri Lux's rear bumper `Body_Bumper`) has one switch in the garage, named for the piece: on a phone a tile in the cell beside EXHAUST, on a PC the column's last row (all six fit at the full 50 in a 1064 x 478 window; the rows close up only where they would not). Other cars show neither. It is not a category, so it is never painted as the picked one; its switch is gold while on, and on is how the car comes. A tap fits it at once (nothing to buy, so no EQUIP), the camera looks at the piece (`GarageConfig.shots` `kit`, `bumper`) for `extraShotSeconds`, then goes back. Saved per car as `kit = "off"` or `bumper = "off"` in the look (`CarLook.EXTRAS`), seen by everyone. The piece is hidden, not removed; a pearl shell is built again without it (`PearlShells` `extra`), and exhaust tips move to `exhaustOff`, 10 cm in on the Lux. Only the settled layouts have it (dressed `clean2x`, `tilesColumn`), not the older frames behind attributes. To give another car one: its `extra` entry, its triangles in `PearlShells`, and for a new kind of piece a slot in `CarLook.EXTRAS`, a shot, a word in `Strings.csv` and an icon in `UI/Components/ExtraSwitch` (`ICONS`; the switch, its icons and words moved there from `Garage.luau` on 2026-12-23, when the dealership got the same switch).

**The Karolla's two versions (2026-12-23;** "it should not just be spoiler but full drift kit, like have one version where its a regular car without the spoiler, front bumper thing, titanium exhaust tip, red brakes, etc"**).** DRIFT KIT on is the car as it came, and the default. Off:

| Drift | Street |
|---|---|
| Boot wing, carbon front lip | Neither |
| Intercooler in the bumper's mouth | A dark backing (`Street_Mouth`) |
| Burnt titanium muffler | A plain factory pipe (`exhaustOff`) |
| Red calipers | Iron grey |
| Wide deep-dish wheels | Plain steel wheels on a narrower tyre, inside the arches |
| Red bucket seats | Grey cloth seats (the Kabris's) |
| Red sport steering wheel | A plain black one (the Kamri Lux's); it turns too |
| Boost gauge on the dash | None |

It changes looks only, not how the car drives. The entry's `hides`, `shows` and `colours` (`CarCosmeticMounts` `extra`) name the pieces; those shown while it is off are in the catalog with `transparency = 1`, so another car needs no new code. Bought rims, tips, paint and pearl work on both versions. From the dealership the car is bought, rented or test driven as it stands on show (`Dealer.driveAway`).

The way out (camera in front, the car parked) is `GarageConfig.exitView`; TUNING.md has it.

A visit from the road that changes nothing (same car, look and plate) puts the car back where it was instead, parked, the camera behind; one that changes something comes out at the garage (TUNING.md, under `exitView`).

## The MODS page (2026-12-26, branch `temp-vehicle-mods`)

The owner: customizing a hajwala car is "not so much colors etc but like bumper removals and more cultural stuff", then "port the Kamri kit into the game". A car with a body kit (`Shared.CarMods.kitOf`; nine street cars since 2026-12-27, the Kamri alone before) has a seventh tab in the garage, MODS; other cars do not show it (`GaragePanel` `tabsFor`). On a phone it fills the sixth tile, beside EXHAUST.

- **Four sections, the owner's own list (2026-12-27, branch `temp-garage-feel`)**: "re-sort the ui menu options for mods", then "completely remove tire size as an option". What is where: `Shared.StreetKits.Menu`; `Tests/CarMods.spec` holds the list for all nine cars. Their "Wear" reads Damage since ("change wear to damage"; its id is still `wear`).

| Section | What is in it |
|---|---|
| Deletes | rear bumper, front bumper, bonnet, grille, left fender, right fender |
| Damage: Film and dust | bonnet film, roof film, boot film, blue tape, desert dust, bare bumpers |
| Damage: Cuts and dents | front left, front right, rear left, rear right, dented bonnet, black bonnet |
| Stance | height, camber, width, each for Both, Front or Rear |
| Parts: This car | its own front, rear, sides and engine piece, named per car |
| Parts: Every car | mesh grille, strut bar, plate holders |

- **Everything but the stance is on or off**, by one tap. What cannot go on says why where it stands ("Front bumper is off"). The strut bar and the engine piece take the bonnet off with them. Not on the list, so off the page: the torn film (a car saved with one keeps it; the page as it was is in f6b00fe).
- **RANDOMIZE is the menu's big button** (the owner, 2026-12-27: "instead of a builds button, make a randomize button with like a randomize icon like this kind of ... and some image in the background"). A tap puts 4 to 7 random items of the page on the car, and in three rolls of four a stance, in place of every mod it has; another tap rolls again, Reset takes it all off. Nothing a player could not put on by hand, never the same twice running (`CarMods.random`; numbers in `StreetKits/Menu` `Menu.random`, TUNING.md "The MODS page's views"). The crossing arrows are drawn in code (`UI/Components/ShuffleIcon`), no upload; behind them the player's own car with a cut corner and a black bonnet, dimmed. The five ready-made builds it took the place of are gone from the game (in bf65ac0).
- **RESET** puts back the section that is open and no other; on the menu, every mod.
- **Every item has a view of its own, worked out from the part's box on that car** (2026-12-27, "refine and adjust all viewing angles for each edit/part"): a shot with `part` in `GarageConfig.shots` names the panel, the side (`faceDeg`) and the height (`upDeg`), and client `Garage/PartShot` finds the point and the distance that put the part in the middle of the room between the menus (`GarageConfig.partShot`; TUNING.md "The MODS page's views"). Before, one point and one distance served all nine cars, and the roof, boot, dust and skirts had none.
- **A tap fits it at once.** Everything is FREE for now, so there is no EQUIP. The camera turns to the part (`shot`, `GarageConfig.shots`); each panel has its own shot, and what is on the far side is looked at from there (`fenderLeft`, `frontBumperRight`, `rearBumperLeft`). A panel is on or off at once: for a day (2026-12-27) it flew off and back over 0.55 s, and the owner had it out ("makes it too slow to cycle between options"). Do not bring it back.
- **The pictures are the car itself** (`UI/Components/ModPicture`), dressed for a moment in what the picture shows and copied, so a new option needs no art. Each shows the car with only that thing on it.
- **Held out on the owner's word (2026-12-27, "remove the wheels option for now and the stickers with arabic wirting also"):** the kit's wheels, stickers and writing (`StreetKits/Menu` `Menu.held`). They are on no page and dropped from a saved look by the server. The same day, for now: the exhaust and all the lamps ("remove lights , exhaust as options right now"), and the cabin (seats, their nylon, the mirror's hanger, the sun strip, the tint; "for now remove cabin").
- **STANCE is three sliders** (`UI/Components/ModsStance`); the car follows the finger. The owner had asked for "a slider for the 4 modes and assume its fully controllable"; the kits are. Both sets the two ends alike; where they differ it reads "0 / 5°" (front / rear), its knob between them. A knob stops where the tyres would come through the panels.
- **The Karolla's DRIFT KIT switch** says "Reset MODS to fit the drift kit" while a mod is on: the two do not fit together. On a phone it is a bar under the parts' tiles (MODS took its cell; from 2026-12-26 to 12-28 it was missing there).

**The page is one look** (`UI/Components/ModsPlain`), picked by the owner on 2026-12-27: "looks good now just finalize to panel 3/3". One narrow dusk sheet by the right edge, menu and pages alike. Menu: how many mods are on, RANDOMIZE as a big button, the four sections as squares under it, each with a green count. A page: its name, which goes back, over plain lines; a line that is on is green from end to end (DELETED, elsewhere ON), one that is off has only its word. The other looks, the chip that switched them and its attribute `ModsLook` are gone: BOARD and DOCK are in 99aa47e, the ones before in 6e0e00f and 1f3d6bc.

- **Its width** (the owner, 2026-12-27: "see if you can improve it even more and potnetially reduce the width overall of the right side menu when in the mods section"): `ModsPlain` `M.wide`, no taller than what is on it; the car stands in the middle of the room it leaves.

| Kamri, a 1022 px wide window, drawing pixels | Before | After |
|---|---|---|
| Panel's width | 247 | 188 (24 % less) |
| Menu's height | 453 | 350 |
| Damage's twelve lines | eight and a bit in sight, scrolls | all in sight |
| Styles between menu and pages | two (the garage's panel, a near-black sheet) | one |

  A finger's lines keep 37, so on a phone Damage still scrolls. Why a line cannot be turned is two words now ("No bumper", "No bonnet", "Dented"), which fit.
- **Shrinking words need the scale** (`ModsForm.fit`): a UITextSizeConstraint is in screen pixels whatever UIScale it is under, so the garage's scale goes into it. Until then a large PC window had 15 px words in boxes twice as big.
- **The car answers** (`UI/Components/ModsTouch`, through `ModsMenu.touch`): pointing at a choice lights its part on the car, and a tap on a panel opens its section and turns the camera to it (it changes nothing on the car). A part that is not on yet (foam, strut bar, plate holders) shows in its place, lit (`listed` panels). A click puts the light and the ghost out until the pointer goes to something else, so the car shows what the click did (the owner: "only highlight while i hover but when i clikc like remove the highlight"). The menu's tiles light nothing: "the hover should be for each individual part not for the larger menu options". Which panel is which: `StreetKits/Menu` `panels`, read off each car's kit.

## The store (2026-11-11)

The owner: "right now its showing the plates but plates should be an element
of the store as a whole ... construct a full store", then of the first build's
even grid: "make everything aesthetic also, not too blocky or anything and way
more dynamic". Design: `docs/superpowers/specs/2026-11-11-store-design.md`
(from `ref/STORE_DESIGN.md`); numbers: TUNING.md "Store".

**Pages.** The top bar's three buttons are three groups of pages
(`Menu/init.luau` `GROUPS`): GARAGE is CARS; STORE is TODAY, CASE, PLATES and
PASSES (CASE second since 2026-11-19, the owner: "rearrange the pages to put
cases before plates"); the gear is SETTINGS. A page's header switch shows its own group's
pages (CARS alone, or the store's four), Q and E step through them, and the
top bar lights the group's button. STORE always opens on TODAY. A phone's
header with more than two pages shows the Arabic on the lit page only and
drops the count. PASSES is not there in a live game until a pass has an id.

**TODAY is a shelf, not the block list** (`Menu/Shelf.luau`; what is on it,
`Menu/Today.luau`). In the menu's own graphite, sodium and green:

- The week's set is a wide hero: its name large, its parts as dots that
  overlap and drift, the saving on a green slanted tag, the price on a sodium
  one, the time it has left.
- The free daily case stands beside it: FREE in a glow while it waits, the
  time to the next one after.
- A line with the drops' clock, and the store day running out along a bar.
- Each drop is a card washed in its own colour: a paint is a glossy ball, a
  strip a banner, lamps and rims a dot. A light crosses the rare ones. Its
  price sits on a slanted sodium tag (the coin for cash, none for R$); OWNED is
  green words.
- The card picked steps out a little and takes the green ring; the left
  panel's stage shows it large in the same shape, with ENDS IN and BACK WITHIN
  N DAYS (the server's clock; the rule is real: `Store.returnsWithin`), the
  wishlist star beside its name, and TRY ON, which opens the garage with the
  item showing on your car before anything is paid.
- Motion: the pieces slide up one after another the first time the store comes
  up; picked, hovered and pressed cards scale; the sweep, the drift and the
  glow loop. All loops stop with Roblox's Reduce Motion setting.

PASSES draws its two passes as cards from the same pieces. CASE (the daily
case) and PLATES (the SHELF) keep their own pages as they were.

**Buying.** Cash: BUY opens the confirm sheet and only its BUY charges, as
everywhere. Robux: BUY opens Roblox's own prompt, which is the confirm. The
price and exactly what it buys (a set's parts by name) are on screen first.
Nothing in the store is random, and nothing is charged from a single tap.

**Words.** A block's word has a new kind, `robux` (`Types.WordKind`): a price
that is not cash (R$ 99, FREE), drawn as a price without the cash coin. In the
garage an item not sold there says where it comes from on the action: FROM
THE DAILY CASE, WITH THE VIP PASS, IN THE STORE (a Robux look), IN THE STORE'S
DROPS (a drop not on today's shelf; on its day it is bought in the garage too).

**No small lines.** The store follows the menu's rule: the daily case's lines
over its lists went, and the only words under a picked item are its clock and
its return rule.

## The welcome (2026-11-11)

The owner, of two reference recordings (DRIVE: Highway, Driving Empire): "i
like a lot of the aspects of these games ... 1. chose starter car 2. a license
plate 'roll'". `src/client/Welcome.luau`; notes on the two games in
`docs/superpowers/specs/2026-11-11-welcome-design.md`.

A new player gets it once, before the menu, as the load cover goes: one panel
in the middle over the dimmed, blurred world, in the menu's look (the shelf's
washed cards, the slanted action).

1. **CHOOSE YOUR STARTER CAR.** Three cards: photo, name, drive chip. A tap
   picks (green ring, a step out); the green action names it, START WITH THE
   KAMRI, and only that starts: two taps, since the pick is for good. The car
   picked then stands alone in a sodium glow for a moment.
   **Since 2026-11-12 the step is a scene, not cards** (the owner's pick from
   the enhance round, concept `welcome_push_H`: "then do the same for this
   ... reiterate and view until literally 1:1"; `UI/Screens/WelcomeCars`).
   One painted picture fills the whole screen, a notch's strips and the top
   row too: the game's three starters parked in a row on the highway's
   shoulder at sunset (`Make.art.welcomePlateLeft/Right`: the concept with
   its labels taken off and its three look-alike sedans repainted as the
   Kamri, the Sonatta and the Akord, no badges; two halves, since an upload
   is shrunk to 1024 across). Over it: the title on a slanted dark block
   hanging from the screen's top beside Roblox's buttons, its words level
   with them; over each car's roof a pin, a small slanted block with its
   name and its drive on a gold chip and a stem down to the roof, solid to
   its foot (smoked glass let the bright road through); the picked pin is
   the light block with dark words, and a tap on the car itself picks too
   (the names stood under the cars at first, on plates a quarter of the
   screen wide: "the big buttons ... look too huge rn - generate some
   options"; of six the owner took `wb_B_roof_pins`, "well go with the roof
   one"; a pin is as wide as its words and rides on its car's roof as the
   car moves); the one action bottom right, DRIVE KAMRI (PICK A CAR
   and off until a car is picked: the concept draws the Kamri picked, but
   the pick is for good, so nothing is picked for the player). Taken, the
   cars drive off under THE KAMRI IS YOURS (below), the screen goes dark
   behind the last, and the plates come in the panel as before. It draws in a gui of its own
   with `ScreenInsets.None` and keeps every control inside the safe area
   (`SCENE` and `SIZE` in the module: where each car is in the picture, the
   pieces as shares of the room; a car's roof point is in
   `Make.art.welcomeCars`). The cards are kept: the
   LocalPlayer attribute `WelcomeCars = "cards"` draws the step as it was.
   On the emulated phone: the title's block 561 x 76 reference pixels, a
   pin's block 118 to 138 x 35 over a 17 px stem, the action 204 x 58.
   **The scene moves** (the owner, the same day, of the one still picture:
   "see if there is a way you can make dynamic ... a mix of
   different/sepperated images and physical stuff maybe"; then, seeing it,
   "wow ok that looks great"). It is layers (`LIVE` in the module,
   `Make.art.welcomeBg*` and `welcomeCars`): the road with no cars, and each
   starter cut out as an image of its own. A car arrives out of the low sun
   along its lane (the line from the road's vanishing point through where it
   stands; its size is its share of the way along it), brakes with its nose
   dipping 1.3 degrees and rocking back, and lifts a little dust; its pin
   comes up as it stops, and the action with the last car. Picked, it rolls 4.5% further along its lane,
   its headlights come on and its starter is heard (the shared starter sound
   at 0.55 of its drive volume); the others dim to 0.82. **Taken, they
   drive off** (`LIVE.leave`): the other two pull away one after the other
   (0.2 s apart, the nearest first), lamps on, the nose up 0.9 degrees, dust
   left on the road behind the back wheel; the player's stands alone for
   0.15 s once they are off the screen, then drives off the same way, and
   the dark starts 0.55 s after it sets off. A car is pushed toward the
   camera at one steady rate (`accel`, 1.2 of the nearest car's distance to
   the camera per second squared) and its size is one over what is left of
   its way, so it creeps, then rushes past and off the screen's right edge;
   nothing fades. Each is heard pulling away (the drive's low-load engine
   loop rising and dying away, `PULL` in `Welcome.luau`; not heard by
   anyone when written). In the first build the two grew and faded where
   they stood, then the picture stood still for 1.6 s and faded to dark:
   "improve the drive away animation its like a bit of a slidehow right
   now" (the owner, 2026-11-12). `LIVE.leave.own = false` keeps the
   player's car standing. In Studio the LocalPlayer attribute `WelcomeRate`
   is the scene's clock (0.1: a tenth of the speed; 0: still), for judging
   or capturing the motion. Sand blows low across the road. Each car stands
   on its own painted shadow: it was painted standing on a plain grey floor
   under the scene's low sun (`tools/concepts/welcome_ground_jobs.json`),
   and `tools/concepts/ground_shadow.swift` lifts whatever is darker than
   that floor outside the car into a black layer with that darkness as its
   alpha (the tyres' contact, the dark under the body, the long shadow away
   from the sun), read clear of the cut-out's soft edge so it does not line
   the roof. Two drawn kinds came first and neither read as a car on the
   road: soft ellipses ("make sure they actually kind of look like they're
   on the road a bit more"), then the car's outline dropped under it and
   laid flat ("still doesnt look like actually realistic enought you added
   some wierd ass shaddow under the car"). Parked, a car is still: the layers
   drifted slowly against each other in the first build, which read as the
   cars "randomly inching left to right", and that is gone. Nothing
   sparkles or flashes. Under Reduce Motion the cars stand parked, and taken,
   the others are gone and the player's stands 1.6 s; if the scene cannot be
   built the cards are drawn instead. Measured in the
   emulator: the nearest car runs in over 1.7 s from 60 px wide to 309, and
   does not move a pixel after it has settled.
2. **ROLL YOUR FIRST PLATE.** The four countries as their plates. A tap picks
   one and shows the roll's shares for it as chips (4 DIGITS 90%, 3 DIGITS
   10%). ROLL (sodium) spins a column of that country's plates behind a window
   and stops on the one the server rolled; the window takes the green ring, the
   plates either side step back, the head names the plate, and DRIVE spawns the
   car with it on.
   **Since 2026-11-13 the plate is rolled in the starter cars' own scene**
   (the owner's pick of the flow round's `plate_1_pick`, `plate_2_rolling`,
   `plate_3_yours`: "go ahead and implement your suggested plate roll
   workflow it looks good", and, while it was built, "use same level and
   depth as you did with the inital car select animation";
   `UI/Screens/WelcomePlate`, with `WelcomeCars`' `won(..., stay)` and
   `plates`). The step was a flat panel over the dimmed game, cut to from
   the dark the car had driven into. Now only the other two cars drive off:
   the player's stays on the road and a slanted pane of smoked glass slides
   in on the side it leaves free.
   - **Pick.** The four countries as slanted cards that come up one after
     the other; the picked one is the light block with dark words. At the
     pane's foot the roll's shares as chips (PICK A COUNTRY stands there
     until one is picked) and ROLL, the one orange action. Nothing is picked
     for the player, as with the car: the concept draws KSA picked, but the
     plate is theirs for good.
   - **Rolling.** The cards go, the country's name hangs on the pane's top
     edge, and the pane holds the reel: that country's plates run past two
     gold marks with a tick for each and slow onto the server's.
   - **Yours.** The reel closes down on it: it steps out in a gold outline
     and the plates either side fall back. A plate of the same number leaves
     the reel for the car's bumper and is fitted there (the wrench; the nose
     is pushed down and rocks back, `LIVE.fit`). The plate's place on each
     car is measured off its picture (`Make.art.welcomeCars[i].plate`). Its
     number stands at the pane's foot beside DRIVE.
   - **DRIVE.** The pane slides away and the car drives off wearing its
     plate, as the others did; the dark, then the first drive.
   Where the car stands is `SCENE.stance`: the Kamri, nearest, stays at the
   left with the pane on its right (the concept's frame); the Sonatta, in
   the middle, would stand under any pane, so it rolls a fifth further along
   its lane toward the camera (nose up as it pulls, down as it brakes, dust
   as it stops) and the pane takes the left, as it does for the Akord. The
   pane keeps clear of the car's box, so it is as wide as the car leaves it.
   A player who has a starter and no plate yet (a roll that could not be
   made, LATER) gets the scene with that car alone, arriving along its lane
   (`only`). Nothing glows or flashes. Under Reduce Motion nothing slides or
   travels: the reel turns for 0.6 s and the plate is on the car at once.
   The panel is kept: the LocalPlayer attribute `WelcomePlate = "panel"`
   draws the step as it was, and it is what is drawn if the scene cannot be
   built or the starter is not one of the three painted. Knobs, all in
   `WelcomePlate.luau`: `K` (the pane's pieces as shares of the concept),
   `GLASS` (how see-through each is), `MOVE` (`lift = 0` puts the plate on
   the car without its trip from the reel). Seen on the emulated phone
   2026-11-13 with the Kamri (pane right) and the Sonatta (pane left)
   through pick, roll, the plate fitted and the drive off; the Akord's
   stance, the car-alone entry, a PC window and Reduce Motion were not run.
   Captures: `assets/generated/ui/refs/current/emu/built_plate_*.jpg`.
   **One grid for the three steps (2026-11-13, later the same day;** the
   owner: "improve the overall stylization, alignment etc of the first
   sequence as a whole (except the very first car selected part) generate
   some images and compare to current"). Four frames were generated from the
   picked `plate_1_pick` (`assets/generated/ui/screens/seq/`,
   `tools/concepts/seq_polish_jobs.json`): `seq_A_pick` kept the one row of
   four, `seq_B_pick` laid the countries two across and two down, and
   `seq_B_rolling` and `seq_B_yours` follow B through the roll. B is built,
   because of what the first build got wrong against its own concept:
   - **The plates were too small to read.** A phone's safe area and the
     car's nose leave the pane about 480 px of a 1222 px capture, not the
     concept's half screen, so four slanted cards across had 78 px plates.
     Two across they are 123 px. On a phone the name stands under its plate,
     where it has the card's width; where a card is wide enough for a name
     of `K.nameMin` of its height beside the plate (a PC window), it stands
     beside it, as B draws it. `WelcomePlate = "row"` brings the row back.
   - **Each step had its own layout.** Now the pane has one grid that no
     step moves: a cream tab on its top edge (PICK A COUNTRY, then the
     country), a stage (the cards, then the reel in exactly their place),
     and a foot (the shares on the left, the action on the right). The reel
     no longer closes down, the shares stay through the roll, ROLL stays
     where it is, unlit, and DRIVE takes its place. Everything keeps one
     margin (`K.pad`) from the pane's sides and foot, along its lean.
   - **The won plate said its number twice.** The number at the foot is
     gone; the share the plate landed in turns light instead (the chip's
     count of digits against the key's), so a 10% roll is seen to be one.
   - **A picked card grew** over its neighbours and the pane's edge. In a
     grid it inverts and stays its size.
   - **The pane was a flat slab** (5% see-through). It is 20% at its top
     and 34% at its foot, so the road shows in it as in the concept; every
     word on it stands on a card, a chip or a button of its own.
   - **The plate on the bumper was stretched into the painted holder**, 48
     px wide with a heavy edge. It keeps the plate's own shape at
     `SCENE.plateGrow` (1.5) of the holder's width (`Stage.shape`), with a
     thin dark edge: 69 px on the Kamri.
   Seen on the emulated phone with the Kamri (pane right, KSA, a 3-digit
   roll) and the Sonatta (pane left, Kuwait) through pick, roll, the plate
   fitted and, for the Kamri, the drive off. Not run: the Akord, `"row"`, the
   name-beside layout (a PC window), a failed roll's LATER, Reduce Motion.
   The title block was left as the first step has it. Captures:
   `assets/generated/ui/refs/current/emu/seq_*.jpg`.
   **Nearer the generated frames (the same day; the owner: "try to match the
   plate thing a bit more to the genereated version").** Against
   `seq_B_pick` the build above still had the name under its plate, sharp
   two-pixel corners, no outlines to speak of and a narrower pane. Now:
   - **The plate is on the card's left and the name on its right**, as the
     frame draws it; a name of two words takes two lines (ABU DHABI). The
     plate is `K.plateFace` (a half) of the card's face and the name as
     large as its longest word allows in the rest, measured in its own
     font. Under `K.nameMin` of the card's height the name goes back under
     the plate (the four-across row).
   - **The Kamri backs up a twelfth of its lane for the pane**
     (`SCENE.stance`, 0.92): after rolling forward for the pick it was 38%
     of the screen wide against the frame's 35%, and its nose bounds the
     pane. The pane is 522 px of the 1222 px capture, from 480.
   - **Cards, chips and the reel's bay are `Make.card`**: the panel's shape
     with corners a twelfth of its height and an outline that is still a
     line at a hundred pixels (`panel.swift outDir card 84 12`). A resting
     card is glass like the pane, more see-through toward its foot; the
     bay's gold outline is 80% solid, from 55%.
   - **The holder on the bumper is dark and empty** until the plate is
     fitted (`SCENE.holder`), as the frames draw it: the paintings have a
     white blank there, on which a white plate arriving was hardly seen.
   - The tab is a fifth taller (`K.tabH`).
   Cost: a card's plate is 98 px, from 123 with the name under it (78 in
   the first build); the name is the larger for it. Kept from the game and
   not the frame: the system's lean (60 in 256; the frame's is gentler, and
   a pane at another angle would sit skew to its own button and to the
   title), the game's own plates and Button. Seen on the emulated phone with
   the Kamri (KSA, through the roll and the drive off) and the Akord (pane
   left, pick only). Captures: `emu/seq2_*.jpg`.
   **A way back, the frame's buttons, no jerks, centred (the same day; the
   owner, four points).**
   - **"include a back button here"** (the plate step): its title is the way
     back while the plate is not rolled, as a menu's title is (‹ before the
     words, a tap anywhere on the block; `WelcomeCars`' `backable`). The ‹ is
     1.6 times the words (`BACK_SIZE`): at their size it was a speck. Back,
     the pane slides off, the car backs to where it parked and the other two
     come back up the road and park as they first came (`reopen`); the pick
     stays. For that the starter is no longer asked of the server on DRIVE
     KAMRI: where the plate is rolled beside the car, `Welcome` holds it
     (`pending`) and asks on ROLL, or as the welcome ends without a roll
     (LATER after a failed roll, Studio's SKIP, the panel drawn instead).
     Once ROLL is tapped the ‹ goes. A player who leaves the game before
     rolling has no starter yet and sees the welcome again from the cars.
     No server change. The car-alone entry (`only`: the car is theirs
     already) has no way back.
   - **"make sure the button styles match this more 1:1"** (`seq_B_pick`):
     colours read off the frame's pixels (`FACE`): a resting card is a warm
     grey falling darker to its foot (#72626C to #453843, from the panel's
     violet at 8% see-through), chips the same a step darker, the picked
     card and the tab a warm cream (#F7E8C7), ROLL an orange lighter at its
     top (#F9A75F to #FA895E). ROLL, the chips, the tab and LATER are rounded
     by a sixth of their height, as the frame rounds them: `Make.round`, a
     new art drawn 1000 wide so corners that large stay out of the 9-slice's
     stretched middle (`panel.swift outDir round 170 24 1000`), and
     Button's `round` and `face` (a painted fall; off it stays orange,
     faded, words too). Before a country is picked ROLL is that faded
     orange, where it was a grey block that read as no button. The chips
     still come with the pick (their counts of digits are the country's).
   - **"remove the little jerks ... after the first cars roll in and ...
     after u select"**: three causes, all gone. A frame's pixel offset is a
     whole number, so a car easing to a stop crept its last few pixels a
     pixel at a time (measured: the picked car's last steps 2, 1, 1 px
     apart); the cars and their pins now stand at shares of the room, which
     are not rounded. The nose rocked back and forth after the stop, kicked
     straight into the rock; it now eases back to level with no swing
     (`LIVE.dipSettle`; measured 1.29° to 0 in 0.9 s, never below 0). The
     pick's roll forward was at its fastest the instant it was tapped; it is
     a spring from still that settles without overshoot (`LIVE.roll`;
     measured 32, 43, 99 px/s over its first frames, then easing out). The
     pins sprang past their size and back in 0.15 s on arriving and on a
     pick; they ease in 0.4 s and 0.3 s, rising 8 px into place, and the
     action rises 14 px in 0.45 s.
   - **"make sure this is somehow a little more centered"**: the pane was
     pinned to the screen's far edge, so beside the Akord it stood against
     the left with a third of the screen between it and the car, whose nose
     the screen cut. Now the pane stands against the car at its gap and the
     car stands where the two are centred (`plates`' `beside`, told by
     `WelcomePlate.beside`; a car's middle is a straight line in how far
     along its lane it is, so it is found at once, within
     `SCENE.alongLimit`). Measured on the emulated phone: the Akord's pair
     180 px from the left and 177 from the right of the 1222 px capture,
     the Kamri's 128 and 132.
   Seen on the emulated phone: the Akord picked, the plate step, KSA
   picked, back, the cars returning, the Kamri picked, Dubai rolled (the
   starter given on ROLL: `Starter` was "" until then), DRIVE into the car.
   Not run: the Sonatta, a PC window, Reduce Motion, a failed grant.
   Captures: `emu/seq3_*.jpg`.
   **Where the way back stands, three places (the same day; the owner: "put
   the back button somewhere else perhaps? make a couple variations for
   where i could put it").** The LocalPlayer attribute `WelcomeBack` picks
   (`WelcomeCars.BACK_LOOKS`); in Studio a chip beside SKIP walks them:
   `corner` (default), a dark block of its own, ‹ BACK, under Roblox's
   buttons at the screen's top left (`SIZE.backH`, `backGap`); `tab`,
   ‹ BACK on the pane's top edge at its near end, the PICK A COUNTRY tab
   moving to the middle of what is left (WelcomePlate's `backable`);
   `title`, the ‹ in the title as above. All three go once ROLL is tapped.
   And the Akord stands 2.5% of the room's width further right than where
   it and the pane are centred (`SCENE.stance[3].nudge`; "have this car a
   tiny bit more to the right"): its tail was tucked under the pane's top
   corner. The pane stays where it was, so the gap between them grows.
   Seen on the emulated phone with the Akord: each place drawn, `tab`'s
   BACK and the title's tapped back to the cars. Captures:
   `emu/back_corner.jpg`, `back_tab.jpg`, `back_title.jpg`.

**Motion** (the owner, 2026-11-11, on seeing it: "i really like the small
effect/animations you have after you select the car ... continue to overall
enhance the UI and fluidity of the whole experience, including where the car
starts"). The welcome's vocabulary, used again wherever something is won:

- A step's content leaves to the left as the next comes in from the right.
- A button dips under a press.
- The head's words land with a pop when they announce something won (THE
  KAMRI IS YOURS, the plate's name), and a light crosses the thing once.
- **The first drive.** On DRIVE the panel sinks as the screen goes dark; the
  car is spawned under the dark (its drop onto its wheels unseen); the dark
  lifts on the car's nose and the plate just rolled, and the camera comes
  round behind it (`CarConfig.camera.arrival`: once, after the welcome only).
- **In the store**, a purchase is marked the same way: the card bought jumps,
  a sodium glow opens behind it and a light crosses it; the stage's picture
  gets the glow, and a light crosses the picture each time another block is
  picked (`Menu/Shelf.luau` `burst`, `sweep`, `celebrate`).

All of it stops under Roblox's Reduce Motion setting.

Free, and the server's decisions. A player with one step done gets the other
only. A roll that cannot be made offers LATER (the welcome asks again next
visit). In Studio a SKIP button takes the default car, since every Play there
is a new profile. The daily case's pill waits until the welcome is done. The
four Arabic phrases on it are the builder's and want a native speaker's eye.

## Garage and store presentation (2026-11-11)

The owner: "work more on the UI as a whole including garage, store ... reffer
to ... Garage store presentation" (`ref/garage-store-presentation.md`). What
of it is built, in the look the screens already have (no new palette: the two
restyles before it were turned down):

- **REV** (`Garage/Rev.luau`). A held button at the foot of the garage on every
  category, beside EXIT and away from BUY; a PC holds R. The turntable car's
  engine climbs in its own loops at the level of the exhaust showing (bought
  or only tried on), and letting go from high revs fires that exhaust's pops
  and flames. Tapping a tip or a flame revs the
  car once by itself. The tap-once REV on the EXHAUST row went.
- **A part going on is heard.** Whenever an item shows on the car (tried on or
  fitted): spray for paint and tint, a switch for lamps, the wrench for wheels
  and exhaust (`GarageConfig.swapSound`).
- **The reveal** (`src/client/Reveal.luau`). After the server says a thing is
  yours (a garage purchase, a store purchase, a Robux grant arriving, the daily
  case), a card of it comes up by tier: the screen dims, a glow in the tier's
  colour builds while a sealed card shakes, then it opens with the item, a
  light crosses it and the name pops. Common is short
  and lets taps through; rare and up take a tap to jump and another to dismiss.
  A tier seen before plays shorter. An epic or better bought in the garage is
  answered by the car: a rev and its pops.
- **Tier marks.** A tier is told by its shape as well as its colour
  (`Reveal.mark`): a dot (common), a diamond (rare), a star (epic), a sun
  (legendary). Four tiers since 2026-11-19; uncommon and its ring went.
- **The daily case** is a sealed toolbox on the stage. OPEN shakes it, the lid
  goes, and the drop's reveal plays. The reel that spun and landed went (the
  reference: "Never use a slot-machine or wheel visual"). The welcome's plate
  roll keeps its reel: the owner asked for that roll and liked it.
- **Not enough cash.** BUY on the confirm sheet shakes the sheet with the error
  sound; the line already reads "Short N" in red.
- **Leaving with something tried on** says it came off.

Under Reduce Motion: no shake and no light across the card; the card and the
sounds stay.

**Built and removed the same day** (the owner, 2026-11-11: "the strange
transitions are not great tbh, also the effects in the garage (sparkles/light
flashes etc)"): tyre smoke wiping the garage in and out (the plain fade is
back), the light, sparks and outline flash on a part going on, the view's
lights rising with the revs, and sparks flying from the reveal card. Do not
bring them back unasked: in the garage a change is heard and seen on the car,
with nothing added over it.

Not taken from the reference, and why: its palette and plate-shaped frames (a
third restyle; the owner's call), flavour text on item cards (no small lines),
one-tap buying with hold-to-confirm (the confirm sheet is the owner's rule of
2026-09-28), a 40 degree lens (the bay's walls: `GarageConfig.fovDeg`), its tab
list, mood switch, build presets, right-to-left mirroring and the car on a lift
outside for others to see. TUNING.md "Garage presentation" has the numbers.

## The overhaul: "Sunset hajwala" (2026-11-11, branch ui-sunset)

The owner's brief: "Overhaul the game's entire UI so it looks premium, smooth
and cohesive, like a top mobile racing game, in our own 'Sunset hajwala'
style." The direction, the audit and the owner's answers are in
`docs/ui-direction.md`. The theme is `src/shared/UI/Theme.luau` (the spec's
dusk palette: deep dusk ground, sunset orange for the one action, sand gold
for prices and the picked thing, warm white text), the words come from
`src/shared/UI/Strings.csv` through `client/UI/Loc` (Arabic marked
UNREVIEWED; `ForceLocale = "ar"` on the LocalPlayer in Studio mirrors the
screens right to left), and every rebuilt screen is drawn only from
`client/UI/Components`. Where this section and the older ones above disagree
(green as "go", the graphite surfaces), this one wins for the rebuilt screens.

- **Selection is inversion.** The picked tab is a light block with dark words
  that slides to the pick; a picked card's name strip turns light and the
  card steps out. No green ring.
- **One orange action per screen**, bottom right (bottom left in Arabic).
  Nothing to do: it turns graphite and says where things stand.
- **Rarity by colour and shape**: a disc, a diamond, a bolt, a star, and a
  crown for the packs' own (`Components/ClassMark`; an item's through
  `Components/TierMark`). One set everywhere since 2026-12-25.
- **Motion** comes from `Theme.motion` only, eased, never longer than 0.4 s on
  a repeated action; numbers count to new values; everything lands at once
  under Reduce Motion. No effects over the car or the whole screen (the
  owner, 2026-11-11: "no tacky effects").
- **The confirm** is `Components/Modal`, in the middle, for every purchase
  (the owner: "keep confirm"). Without the cash it shakes with the error
  sound.

**The garage** (`client/UI/Screens/Garage.luau`): the car is the hero. Three
frames, a PC's and a phone's two (`GaragePanel.layout`):
- All wear the chrome every screen does (the owner, 2026-11-12, of the first
  frame on their phone: "the coins marker on top right should stay uniform
  everywhere ... as should some top bar menu items ... uniformity throughout
  all the UI menus everywhere is essential"): the ‹ GARAGE كراج block beside
  Roblox's buttons, which is the way out (`Chrome.title`; there is no
  separate EXIT), and the cash in the screen's corner (`Chrome.cash`).
- A PC's (`layout`): the car's name and drive beside the title; the
  categories as a rail of words down the whole left side; right of the rail
  ("the bottom bar should be more to the right to make room for buttons on
  the left") the sub-tabs over one row of items that scrolls sideways; REV
  over the action on the right. It had a bar of its own under Roblox's row
  (EXIT, LAYOUT, GARAGE, the car, a smaller cash): "this stuff can be
  moved". The camera tips so the car sits above the row
  (`GarageConfig.layoutLift`). The owner, 2026-11-12: "pc i think i like
  what we have".
- A phone's first (`thumbs`, concept `garage_C`; the owner, 2026-11-12: "for
  mobile only - this could be good i think : maybe just find a way to clean
  up the right side menu a bit"): the car in the middle with a column under
  each thumb. Left, under Roblox's buttons, the categories as tiles two
  across, an icon over its word, the picked one light, with LAYOUT in the
  grid's spare cell. Right, under the cash and ending on its edge, one
  panel: the sub-tabs across its head, then the items as flat rows
  (`Components/ItemRow`: picture, name, price or ON CAR) parted by
  hairlines. The car's name and drive stand bare under the top, REV beside
  the action at the foot; the car sits in the middle of what is left
  (`GarageConfig.layoutOffset.sunsetThumbs`). The clean-up of the concept's
  right side (a strip of tabs over loose outlined cards, a scroll bar, the
  last card cut by the screen's edge): one panel holds it all; a row has no
  box of its own and the picked one is the only block (light, its words
  dark: gold and green wash out on cream); the rows are fitted so a whole
  number shows, and a small ⌄ at the panel's foot, which a tap pages, says
  there are more in place of the bar. Ours, not the concept's: the panel is
  0.26 of the width (the concept's 0.18 left a name 96 px on the owner's
  phone), and SHOP PLATES is pinned at the panel's foot in PLATES. Measured
  as the owner's phone (724 x 354): a tile 60 x 82, the panel 188 wide, a
  row 178 x 40 with seven in sight (eight where a category has no
  sub-tabs), REV and the action 41 tall; the grid, the panel and the action
  all end 10 px from the bottom edge.
- A phone's second (`side`, concept `garage_D`: "for phone this looks awsoem"): a
  panel down the right side from the screen's top: the car's name and
  drive; the sub-tabs sharing one row; the items
  as a grid three across (two for cars and banners), two rows in sight, that
  scrolls; REV, a light block now, beside the action. The categories are
  tiles on the panel's outer edge, an icon over its word, the picked one
  light. The car
  sits in the middle of what is left (`GarageConfig.layoutOffset.sunsetSide`).
  Ours, not the concept's: the panel is 0.36 of the width (the concept's is
  0.30: three cards across need it for names that read), an owned item says
  ✓ OWNED along its card's foot (the concept draws a badge in its corner),
  and the panel keeps the right in every language. The panel runs out
  through a notch's strip (`ClipToDeviceSafeArea` off), its cards do not grow
  when picked (`ItemCard`'s `still`: grown, one ran over its neighbours), and
  a category with nothing for the sub-tabs' row gives that row to the grid.
- Fixed from the owner's phone, 2026-11-12 ("fix the overflowing here"): in
  the first frame the row's cards are fitted so a whole number fills its
  window, with a › at its end while there are more (a card cut by the
  strip's edge read as overflow), and the car's name and drive stand on a
  block of their own beside the title (bare, they sat on the car whenever
  the camera came in close); in the side panel the rail stops at the
  action's foot (it ran to the glass's edge).
- While the owner compares them a phone keeps all three (2026-11-12, of the
  first two: "put both this one and the previous one for me to swithc
  between in the mean time"): LAYOUT (a tile of the grid in `thumbs`, a dark
  block on the left under Roblox's buttons in the side panel, at the rail's
  foot in the PC's) goes to the next; the choice is the LocalPlayer
  attribute `GarageFrame` (`sheets`, `pins`, `thumbs`, `side` or `row`; unset
  is `sheets` since 2026-11-20 and was `pins` from 2026-11-19, both below),
  for the session. Measured as the owner's
  phone (724 x 354): the panel 259 wide, a card 74 x 105, a rail tile 48 x
  48, REV and the action 39 tall.

**A phone's garage as tiles and an opened sheet (2026-11-27).** The owner had
the "two thumbs" frame on their phone and asked for "better variations of
this" in the style of the garage10 pictures; of the eight the garage11 round
drew over a capture of that frame (`tools/concepts/make_garage11_jobs.py`,
whose docstring holds what two thumbs measured): "implement the right side
like this [F, the opened sheet]: left like this [A, tidied tiles]". It is
`Garage.tiles` (`buildTiles`, measures in `TILES`), the first of
`GarageFrame`'s values since, so what an unset attribute gives a phone; the
five frames before it stay behind LAYOUT.

**EXHAUST's angle, three ways, 2026-12-06.** The owner, with a capture of a
rear 3/4 of the right flank: "the current exhaust angle sucks, can you
imrpove it to something like this from the side ... but maybe closer etc.
make a couple variations". `GarageConfig.exhaustAngles`: A the picture's
angle closer (128 degrees round, 3.4 m, eye 1 m; the first, so what an unset
attribute gives), B the same side low and close (135, 2.7 m, 0.55 m), C more
from the side (120, 3 m, 0.8 m); the shot before them is "old". The
LocalPlayer attribute `ExhaustAngle` picks one (`GarageConfig.shot`, read by
`GarageView`); an ANGLE chip at the stage's head (tiles) or under LAYOUT
(pins) walks them, and the panel moves the camera there at once. Seen in
Play on the Kamri with the tiles layout's offset, lightly (the owner asked
for light testing). The owner's picks the same day: "1 for flames 2 for
tips". So EXHAUST's tabs have a shot each, `shots.exhaustFlames` (A) and
`shots.exhaustTips` (B); C, the attribute and the ANGLE chip are gone.

**Narrowed to two, 2026-12-06.** The owner, with captures of the pins frame
and of this one (LOOK 2/4) on their phone: "narrow it down to these 2 ... (all
variants of that one). for both use the right hand side from this [tiles]".
So LAYOUT walks only `tiles` and `pins` (`GaragePanel`'s `FRAME_WALK`);
`sheets`, `thumbs`, `side` and `row` stay, reached by `GarageFrame` alone.
The tiles frame keeps every polish on its LOOK chip. The pins frame's panel
now draws its cards as the tiles frame's do: the store's pictures
(`GarageArt`, `ItemPicture`) where it had the flat discs, and the fade over
its foot takes the panel's fill at its height (tilesCards' fix of 11-27). Not
yet seen on the owner's phone: the Studio session would not take clicks that
day, so no capture was made.

**Its right side is the pins frame's panel (the same day).** The owner, of
the opened sheet as built, with a picture of the pins frame on their phone:
"actually make the right side like this exactly". So the frame's right side
is one of two, the LocalPlayer attribute `GarageTiles`:

| `GarageTiles` | The right side | On the emulated phone |
|---|---|---|
| unset or "cards" | the pins frame's panel: sub-tabs across its head, cards two across with their names, a third row peeking beside a gold bar (`GarageScroll`), and its foot, what is showing and its price beside the leaning action (`tilesCards`) | panel 204 x 319, a card 89 x 88, the action 104 x 42 |
| "opened" | the sheet of concept F, built first (`tilesOpened`): the table and the notes below describe it | panel 190 x 319 |

`tilesCards` is `buildPins`' own panel code and reads its measures from
`PINS`, so it is that panel and not a likeness of it; a change to one is owed
to the other. The left (MY CARS wide over the parts' tiles) and the middle are
the same under both. In Studio a SHEET chip under LAYOUT walks the two.
Checked on the emulator: a paint tapped and BUY in the foot
(`refs/current/emu/garage_tiles_cards_1127.jpg`), and the chip there and back.
Not checked under "cards": the other parts' pages, which are the pins
frame's own.

**Its left side is two thumbs' grid (the same day again).** The owner, of the
wide MY CARS as built beside that panel, with a picture of two thumbs' tiles:
"ok then left this looks better ... add it". So the left is one of two as
well, the LocalPlayer attribute `GarageRail`:

| `GarageRail` | The left side | On the emulated phone |
|---|---|---|
| unset or "grid" | two thumbs' tiles (`tilesGrid`): every category a tile two across, MY CARS the first, LAYOUT in the spare cell, no hairlines | rail 122 x 317, a tile 59 x 76 |
| "wide" | the left of concept A, built first (`tilesWide`): MY CARS wide over six hairlined tiles, LAYOUT a quiet block at the stage's head | rail 122 x 319, a tile 59 x 87 |

`tilesGrid` is `buildThumbs`' own grid code and reads `THUMBS`. What an unset
phone now opens to is therefore two frames the owner already had, joined: two
thumbs' left and the pins frame's right
(`refs/current/emu/garage_tiles_grid_cards_1127.jpg`). In Studio a LEFT chip
beside SHEET walks the two lefts; both chips were tried there and back.

**Polished, five ways, in the game (the same day).** Six finishes were drawn
for the settled frame (garage12, `tools/concepts/make_garage12_jobs.py`); the
owner: "no these are too agressive changes, just a polish - dont generate
images actually work on the variations in the studio". So the polish is built
straight into the frame as looks of it, the LocalPlayer attribute
`GaragePolish` (`POLISHES`, numbers in `POLISH`). A LOOK chip at the
stage's head walked them on a phone too until the owner chose "glass" on
2026-12-06 ("lets go with room 3 and look 4 for that layout"): it is what an
unset attribute gives (`POLISH_MAIN`), and the LOOK chip, the ROOM chip
beside it and the Studio LEFT chip are gone; the others are reached by the
attribute alone.

| `GaragePolish` | What changes | Nothing else does |
|---|---|---|
| "plain" | nothing: the two frames as joined | |
| "rim" | every tile wears the panel's own outline, sand gold along its top falling to the plain hairline | so the left and the right read as one set |
| "gold" | rim, and the idle tiles' icons are sand gold over their cream words | the picked tile stays ink on cream |
| unset or "glass" | rim, and an idle tile is 0.3 see-through (0.04) and the panel 0.34 (0.15) | the cards stay solid: every word keeps a dark ground |
| "gloss" | rim, and a paint's ball carries one soft highlight, up and to the left | only the `paint` slot's balls |

They reach two thumbs' grid and the pins panel only: in `tilesCards` the two
lines the polish adds are marked as not `buildPins`'. No size or place
changes under any of them. Checked on the emulator: each of the four set and
captured (`refs/current/emu/garage_polish_rim_1127.jpg`, `_gold`, `_glass`,
`_gloss`), a close-up strip of all five side by side, and the chip from 5/5
round to 1/5. Not checked: the owner's phone, and "glass" over a bright part
of the room other than the sunset door behind MY CARS.

**Three variations of the right side, in the game (the same day).** The owner,
of the polished frame: "work on some right side variations". They are more
values of `GarageTiles`, each the pins panel with one thing changed
(`tilesCards` marks where a variant departs from `buildPins`' code; as "cards"
it is that panel untouched). A RIGHT chip under LOOK walks all five on a phone
too; LEFT stays a Studio chip. Measured on the emulated phone, PAINT's COLOUR
(26 paints):

| `GarageTiles` | What changes | A card | Whole cards in view | A tab | The action |
|---|---|---|---|---|---|
| unset or "cards" | nothing: the pins panel | 89 x 88 | 4 | 61 x 25 | 104 x 42 |
| "rows3" | three rows in sight where two were | 89 x 61 | 6 | 61 x 25 | 104 x 42 |
| "balls" | a paint is its ball and its price, three across and three rows (`ItemCard`'s `bare` with `round`); the foot already names the one showing. Anything that is not a paint keeps its named card | 58 x 61 | 9 | 61 x 25 | 104 x 42 |
| "buywide" | the action is the foot's whole width, under one line with the name and the price; the tabs are a finger high (`CARDS`) | 89 x 77 | 4 | 61 x 34 | 192 x 42 |
| "opened" | the sheet of concept F | | | | |

Checked on the emulator with a paint tapped: each of the three set and
captured (`refs/current/emu/garage_right_rows3_1127.jpg`, `_balls`,
`_buywide`), and the chip from 4/5 through 5/5 to 1/5. Not checked: the other
parts' pages under the variants, a polish and a variant together beyond
"plain", the owner's phone.

**The right side settled, and its items shown the store's way (the same
day).** The owner, of those variations: "for the right side - keep it like it
was ebfore but just polish it - go through it tie up loose ends and for the
images and whatnot for each of the items - do it like you did for the store
item". So `GarageTiles` stays "cards" (the RIGHT chip is gone; the attribute
still reaches the others), and:

- **A card's picture is the store's** (`UI/Components/ItemPicture`, new: what
  a cosmetic's picture is, `of`, and its drawing, `paint`, moved there out of
  `Menu/Today` and `DropCard`, which now both go through it, so the store and
  the garage cannot show one item two ways). A paint is the wet swatch in its
  colour; a finish is that swatch in the paint the car shows, as wet as the
  finish is; a rim, a tyre, a headlamp, a tail lamp, a tip and a tint's pane
  are the part itself, tinted; a flame is a picture of its own (since
  2026-12-23; "The flames' pictures"). A sun
  strip, a plate and a car paint themselves as before. `GaragePanel` puts it
  on each entry (`Types.Entry.picture`), `ItemCard` draws it when given
  (`picture`), and the LocalPlayer attribute `GarageArt` = "flat" brings the
  discs and dots back.
- **Loose ends tied:** a picture's square is 0.98 of the art's room
  (`PICTURE_SHARE`: at 1.08 a tyre's top touched its card's edge and a
  swatch's foot ran under the picked card's name); the fade under the peeking
  row takes the panel's own tone at that height (it was the panel's flat
  colour and stood as a paler band over the foot); an item the car cannot
  show is veiled (`PICTURE_VEIL`), since a picture is several images and has
  no one transparency to fade.
- **A card's foot band keeps inside the card** (`ItemCard`, every screen that
  uses it). The owner, of the build on their phone: "there is still some
  overflow stuff that seems to be occuring in the boxes". The dark band
  under a card's name was a square block in a round-cornered card, so its two
  lower corners stood out past the outline, plainest on a picked card's gold
  one. A UICorner rounds a frame and does not cut what is inside it, so the
  band is now a rounded block one radius taller than the foot, hung from the
  foot's bottom edge inside a window that cuts its upper corners off square.
  Checked at four times size, a picked card and an idle one, one across and
  two (`refs/current/emu/garage_card_corners_1127.jpg`).
- **LOOK walks four**, not five: "gloss" lit the flat discs, which the
  pictures replaced.
- **Left as they are, noted:** a sub-tab is 25 px tall on the emulated phone
  (the pins panel's own; "buywide" has it at 34); a rarity's mark stands on
  the corner of a flame's picture.

Checked on the emulator, every page of the panel
(`refs/current/emu/garage_art_pages_1127.jpg`: the discs before, then COLOUR,
FINISH, TINT, RIMS, TYRES, HEADLIGHTS, TAIL LIGHTS, TIPS, FLAMES), SUN STRIPS
and PLATES unchanged, and the store's TODAY after the move (its swatches and
rim as before). Not checked: an item the car cannot show (the veil), MY CARS
in this run, the owner's phone.

| Piece | What it is | On the emulated phone |
|---|---|---|
| MY CARS | one wide tile over the parts, its key and words in sand gold: it is no part of the car | 122 x 47 |
| A part's tile | an icon over its word, a sand-gold hairline (`TILES.edge`); the picked one a light block | 59 x 87, two across, three rows (the rail 122 x 319) |
| The sheet | two thumbs' panel, all but solid (`TILES.sheet`) | 190 x 319 |
| Its head | a light block: the part small over the kind large (PAINT over COLOUR) and a ‹ | 178 x 40 |
| A colour | `ItemCard`'s `bare`: the swatch, and under it the price alone, or a tick alone on what is yours; the picked one's edge is the light block's colour | 52 x 57, three across beside the bar, three rows and a third in sight (of 26 paints) |
| Anything else | a card that keeps its name, two across (a banner or a car: one) | 81 x 85, two rows and a third in sight |
| The action | the sheet's whole foot, straight: BUY, the coin, the price | 178 x 48 |
| REV | where it stood | 92 x 40 at 197, 283 |

Two thumbs measured, the same day: a sub-tab 57 x 25, a paint's row 180 x 37
with seven in sight, the action 240 px from the row it acted on. Corners are
`TILES.corner` (6): the concepts' are nearly square, and the theme's 10 read
as pills beside them in a close-up.

- **The head folds the sheet.** The concept's ‹ has to go somewhere: a tap on
  the head puts the part's kinds in the cards' place, a row each (COLOUR,
  FINISH, TINT), under the part's name as a plain heading; a tap on a row
  opens it again. A part with one kind has its name on the head, no ‹, and
  nothing to fold. Another part always arrives opened. The fold lives in the
  frame (`folded`), since the panel fills nothing when the kind showing is
  tapped again.
- **Only a colour is bare** (`TILES_BARE`: the `paint` slot). A rim or a lamp
  is drawn as a dot of its colour and a finish as a fall of the car's paint:
  without their names they say nothing, so they keep the named card.
- **That the cards scroll** is the pins frame's pick: a row peeking (a third
  of one, `TILES.peek`) beside a gold bar. The concept drew three whole rows
  and no sign of the other seventeen paints.
- **Off the concepts, on purpose:** LAYOUT, which neither picture has, is a
  quiet block at the stage's head, as the sheets frame has it, while a phone
  keeps its other frames. REV stands where it stood beside two thumbs'
  action, which is where the concepts were drawn over it. The pictures' tile
  icons are the model's drawings; the tiles keep the game's own sheet
  (`Make.art.garageIcons`).
- **Checked** on the emulated phone (captures `refs/current/emu/
  garage_tiles_buy_1127.jpg`, `garage_tiles_folded_1127.jpg`,
  `garage_tiles_wheels_1127.jpg`; the frame before it,
  `garage_thumbs_1127.jpg`): a paint tapped and BUY with its price; the head
  folding to COLOUR, FINISH, TINT and FINISH opening; WHEELS (RIMS and TYRES
  behind its head), PLATES with SHOP PLATES over its one card, MY CARS with
  DRIVE THIS; a close-up of both columns beside the concepts' crops.
  **Not checked:** a buy carried through, the owner's own phone, a narrower
  phone, a right-to-left language, the LAYOUT walk through the other five.

**A phone's garage as two sheets (2026-11-20).** The owner, of the pins
frame brought to life (garage6): "i mean they look better but i am talking
full redo type for a 2 thumb layout"; then, of two of the five redesigns that
round produced (`screens/garage7/garage7_b_leaning_doors` and
`garage7_a_build_sheet`): "implement mix of these 2 ... but straight not
slanted - create a couple versions if needed". It is `Garage.sheets`
(`buildSheets`), the first of `GarageFrame`'s values, so what an unset
attribute draws; LAYOUT still walks to `pins`, `thumbs`, `side` and `row`.
No concept image of the mix itself was made first (the image account was out
of credit): the two picked pictures were the brief.

- **The left sheet, the left thumb's:** a sunset head carrying the car's name
  and its drive (7B), then every category as a wide row: its icon and word
  (7B) and at the row's far end what the car has there now, drawn small (7A).
  The picked row is the cream block. What is fitted comes from
  `Types.Ctx.fitted` (`GaragePanel`'s `fittedOf`): the first set of the
  category in the draft look, so a paint being tried shows; the plate; the
  car's own picture for MY CARS. A stock part draws as an empty outline.
- **The right sheet, the right thumb's:** the sub-tabs, the items as cards,
  and the one action along the whole foot (7A). Two versions, the
  LocalPlayer attribute `GarageSheets` (in Studio a SHEET chip beside LAYOUT
  walks them); the owner is choosing:
  - `head` (unset): a sunset head names what is showing, with its price on a
    dark chip while it is to be bought (7B), and the cards stand two across
    (`emu/built_garage_sheets.jpg`).
  - `plain`: no head, the cards three across (7A's sheet;
    `emu/built_garage_sheets_plain.jpg`). A long name shrinks to its card
    there (Sodium Orange beside Dune Gold), which reads uneven.
- **Straight.** Sheets, rows and the action are rounded blocks; nothing
  leans but REV and the top row's own blocks, which stand free. `Button` has
  `straight` for it.
- **The heads** are straight crops of two paintings made for the car menu's
  bar (`Make.art.sheetHeadCar`, `sheetHeadItem`, 550 x 126 each). Each
  picture is rounded with its sheet and stands taller than its window, which
  cuts its lower corners off square; its foot sinks into the sheet's colour.
- **That the cards scroll:** the pins frame's pick, a third row peeking
  beside a gold bar.
- **The car** has 0.42 of the screen's width between the sheets, so the full
  shot's eye stands 1.22 of the fit back (`GarageConfig.layoutFraming`,
  `GarageView.setFraming`): at the fit a car turned side-on reached under
  both sheets. It turns on its own as in the frames before the pins.
- **Measured on the emulated phone (733 x 391, drawn at 0.85):** the left
  sheet 183 x 321, a row 172 x 36, the right sheet 212 x 321, a card 94 x 76
  (`head`) or 61 x 91 (`plain`), the action 202 x 44, the sub-tabs 26 tall,
  the car's room 307 wide, REV 89 x 41. A row is under a finger's 44: seven
  rows and a head in 321 leave 36 each (41 with no head).
- **Checked in the emulator, `head`:** PAINT (a tap on a paint moves the
  head, the price, PAINT's swatch and the action), WHEELS, PLATES with SHOP
  PLATES, SUN STRIPS, LIGHTS, EXHAUST and MY CARS: each one's cards and its
  close shot, which stands in the room between the sheets (the wheel, the
  rear plate, the windscreen, the lit headlight, the pipes). The head and
  the action go on naming a paint tried and not bought while another
  category shows, as in every frame. In EXHAUST's shot the car's roof
  reaches up behind the LAYOUT chip.
- **Checked in the emulator, `plain`:** PAINT and WHEELS. With a paint tried
  and not bought, WHEELS shows `BUY 6,000` with nothing on the sheet saying
  what it buys: `plain` has no head to name it.
- **Not checked:** `plain`'s other categories, a press of BUY, a long car
  name on the head, other cars, a narrow phone, right to left, the owner's
  phone.

**A phone's garage as pins on the car (2026-11-19).** After three rounds of
layout references (garage3, garage4, garage5 on the references page) the
owner sent `garage_k_pins_on_car` back: "build this one". It is
`buildPins` in `UI/Screens/Garage`, a phone's first frame; the three before
it stay behind LAYOUT. Capture: `emu/built_garage_pins.jpg`.
- **The categories are labels pinned to the car.** PAINT at the door, WHEELS
  at a wheel, LIGHTS at a headlight, PLATES at the front plate, SUN STRIPS at
  the windscreen's top, EXHAUST at the pipes: a dark leaning label each, the
  picked one light and 1.22 times the size, a thin gold line and a dot on its
  part. MY CARS is no part of the car: a tile at the bottom left, REV beside
  it.
- **The labels stand still; the lines follow.** A thing to tap must not
  move, so each label keeps its place round the car's middle on the screen
  (`PINS.slots`) and only its line's end follows the part as the eye sees it
  (`GarageView.spot`, a point written as a shot's aim is:
  `GarageConfig.pins.spots`). So the car holds a pose in this frame in
  place of the idle spin (`GarageConfig.pins.faceDeg`, -35: the nose to the
  left). A drag still turns it, and it turns back where the spin would have
  come back.
- **A line is not drawn across the car.** Turned nose-on by a drag, four of
  the six ran through the body. A line longer than `PINS.reach`, or to a part
  well past the car's middle from its label's side (`PINS.cross`), is left
  out; its label stays. In a category's close shot the labels keep their
  places with only the line that still reaches its part (WHEELS to the wheel
  in the shot: `emu/built_garage_pins_wheels.jpg`).
- **The items are one panel on the right**: the sub-tabs across its head,
  cards two across (a banner's or a car's card one across), and a foot with
  what is showing, its price while it is to be bought, and the one action.
- **That it scrolls.** The owner, of the first build (two whole rows, nothing
  to say there were more): "make it more apparent that the options on the
  right are scrollable (make a couple variations)". Three were built, and
  of the peek's and the bar's captures the owner wrote on 2026-11-20 "make
  it a combo of these". The LocalPlayer attribute `GarageScroll` (in Studio
  a SCROLL chip under LAYOUT walks them):
  - `both` (unset, the owner's pick): the peek and the bar together
    (`emu/built_garage_pins_both.jpg`). The bar is drawn over the peek's
    fade, so it stays whole to its foot.
  - `peek`: the rows are shorter, so 0.42 of a third shows under the
    second and sinks into the panel's colour (`emu/built_garage_pins.jpg`).
  - `arrow`: two whole rows and a gold ⌄ under them; a tap brings the next
    two (`emu/built_garage_pins_arrow.jpg`).
  - `bar`: two whole rows and a track down their right, its gold thumb the
    window's place in the list (`emu/built_garage_pins_bar.jpg`).
  Each shows only while there is more to scroll to.
- **Moved off the concept:** PLATES and EXHAUST stand further out (the
  game's car is larger on the screen than the picture's, and at the
  concept's places they covered its nose and tail); WHEELS points at the
  front wheel (the rear one is behind the body at this pose).
- **Measured on the emulated phone (733 x 391, drawn at 0.85):** the panel
  204 x 319, a card 90 x 89 (`both`; 93 x 88 with `peek` alone), the bar
  4 x 227, a pin's label 79 x 25 inside a tap room
  79 x 44, the action 104 x 42, MY CARS 59 x 52, REV 88 x 40. The sub-tabs
  are 25 tall, as in the other frames.
- **Not checked:** `both` scrolled to its end (the fade going and the thumb
  reaching the foot were each seen in `peek` and `bar`, and that code is the
  same), a press of BUY, RTL, the other cars (the spots are shares
  of each car's own box), the owner's phone.

**Checked in Studio's device emulator, 2026-11-12** (every page, an 844 x 390
phone with a notch; captures in `assets/generated/ui/refs/current/emu/`), and
what it turned up:
- Roblox's thumbstick stood on the steering arrows through a new player's
  first drive. The welcome remembered "shown" when it opened on foot and put
  that back after the starter car had hidden it. `client/TouchControls` owns
  the switch now: a drive, the menu, the garage and the welcome each say
  while they want the controls hidden, and they show only when nobody does.
- The store's grid cut its second row under the action (on CASE two of the
  five tiers' odds were out of sight) and a picked card grew over its
  neighbour (PLATES). The grid fits its cards to whole rows (`ROW_MIN`,
  `ROW_MAX` in `Screens/Store`) and its cards do not grow.
- CASE drew a brown and gold box while TODAY's poster promises a red
  toolbox: the drawn case wears the toolbox's red and steel (`CASE_RED`,
  `CASE_STEEL` in `Menu/Daily`; it stays drawn because its lid lifts).
- Opened, the case was an empty faded box with the drop only named under
  it, and a long name ("Halogen Yellow") wrapped and pushed the small line
  below it out of the panel. The drop now stands in the opened case, behind
  its front wall, ringed in its tier's colour (`WON_SIDE`, `WON_SUNK` in
  `Menu/Daily`; put there, not animated), until the page is left; the line
  under it says only NEW or DUPLICATE and what a duplicate paid, since the
  row under the stage has the name and the tier, and it scales to its room.
  Checked through a whole opening: the shake, the lid, the reveal card, the
  drop in the case, and the spent case after ("Next case in ...").
- SETTINGS, the welcome and the loading cover were still the old kit's
  graphite, green and Montserrat between the theme's violet screens. The kit
  (`CarPicker/Kit`) wears the theme's colours and face now (`Kit.PALETTE`,
  "sunset"; "graphite" brings the old ones back): its roles keep their names,
  "green" being the picked thing (a light block, dark words) and `go` the
  one action (orange). Their shapes are still the kit's.
- The PC's garage frame wrote the car's name in lower case beside the
  title; capitals, as everywhere else.
- Dark surfaces were one flat colour edge to edge (the owner: "not so
  opaquely plain"). `Theme.glass`: a slanted dark block is smoked glass,
  solid at its top and see-through toward its foot (`Make.sheen`, one
  gradient on the block's image; light blocks stay solid), and a panel's
  fill falls toward its foot inside an outline that runs from sand gold to
  the plain hairline (`Make.glass`, `Panel`). A first version laid a wash
  and a gold line over each block as children: a scale-sized grandchild of
  a frame that sizes itself to its content stretched that frame across its
  parent (the cash, a top bar tab). Do not add GuiObjects under a slant.
- Waiting for the owner's picks, not built: the enhance round
  (`tools/concepts/make_enhance_jobs.py`, 26 pictures in
  `assets/generated/ui/screens/enhance/`): two takes on every page in one
  written look, and four of the top bar from the two styles they liked.

**The store** (`client/UI/Screens/Store.luau`): laid out as the store
references are, with no car on it (the owner: "use the refference images for
store, garage obviously has car as hero but store? no need"). Its frame is
the owner's pick of 2026-11-12, concept `store_passes_A` ("specifically make
this uniform for all store tabs", then twice "match it 1:1", phone first),
measured off the image (`FRAME`, shares of the frame's width): a slanted
‹ STORE المتجر block joined to the tabs as slanted blocks, the picked one
light, block and tabs exactly as wide as the one dark panel under them; the
cash alone top right. The top row is gone while the store is up
(`TopBar.ALONE`), as in the concept, so the STORE block is the way back (the
‹ is ours; the concept shows no way out). The frame is as wide as lets the
concept's whole stack (header, panel, the margin under it) fill the screen's
height: about 0.77 of an 844 x 390 phone, where the concept's is 0.64 of a
wider screen. Inside the panel, the page's content and a foot with what is
picked (its name, chip, a gold line such as its clock, the wishlist star), a
second button (TRY ON) and the action; a page that draws its own action
keeps no foot (`Page.footless`). Every slanted shape (blocks, tabs, the cash,
buttons) is one flat, crisp 9-slice (`Make.art.slant`,
`tools/concepts/slant.swift`); it was rounded and shaded like a raised
button, which the concepts are not.
- TODAY (`Screens/StoreShelf.luau`): the owner's picks of 2026-11-12, concept
  `store_today_B` ("looks awsome") with pieces of `store_today_D` ("could be
  incorperated somehow"), inside the store's frame. One picture fills the
  panel edge to edge (`Page.bleed`): a dusk highway with the game's own Kamri
  sliding across it (`Make.art.todayScene`; the concept's car is a real make).
  Over it: the week's set as a wide poster in the top corner; the free case
  as a tall dark poster down the far side with a painted red toolbox (D's);
  the one action under the case; NEW DROPS and when they change on a dark
  chip; the day's drops in one row along the foot, a colour drawn as a brush
  stroke of it (D's swatches, `ItemCard`'s `stroke`). Ours, not the
  concepts': the action follows the pick (OPEN TODAY'S CASE, BUY 9,000, PUT
  IT ON MY CAR: the concepts show it for the case alone and no way to buy a
  drop); a drop you do not own shows its wishlist star and TRY ON at the end
  of the NEW DROPS line; the side column is 0.26 of the width (the
  concept's is 0.19: OPEN TODAY'S CASE has to fit its button on a phone); an
  owned drop keeps the green ✓ OWNED along its foot (D draws a badge in its
  corner as well). Measured as the owner's phone (724 x 354): the panel 582
  x 278, a drop's card 72 x 85 with five and a half in sight (the row
  scrolls), the action 150 x 37.
  **Two more looks with the game behind, 2026-11-13** (the owner, of the
  car menu's looks over the game: "ok looks good options, do the same for
  the store page variants, also for the store have one continuous kind of
  thing where it has the tabs up top but you can also scroll right for other
  pages (passes,plates etc) you can first generate some idea image refs
  also"). TODAY's LAYOUT chip now walks four values of `StoreToday`: `1/4`
  polish (unset, the default), `2/4` push, and:
  - `3/4` **open** (`StoreShelf`, idea image `store_flow/
    flow_D_today_over_game`): polish with its painted scene left out, so the
    game shows behind the pieces and the player's own car stands in the open
    middle where the painted one was. Dim 0.75, blur 6 (`StoreShelf.DIM`,
    `.BLUR`).
  - `4/4` **strip** (`Screens/Store`, idea images `flow_B_pages_peek` and
    `flow_E_sections_headed`): the whole store on one sideways rail. Every
    page is built at once, each in the panel's box (750 wide on the emulated
    phone), a page and 14 apart; the page in view is in the middle and the
    next one's edge (44 reference pixels, and a notch's strip) shows at the
    screen's side under a dusk veil. A finger's sideways drag moves the rail
    with it and, let go past 14% of a page, settles on the next; the tabs
    jump as before and follow the page in view; a tap on a waiting page
    brings it in. TODAY is drawn as push there (its pieces stand free and
    leave room for the next page's edge). One backdrop under all of it
    (`Store.STRIP`: dim 0.7, blur 10), and the panels let the road show
    (0.2 see-through against 0.08 a page at a time).
    How it is wired: `Ctx.of(tab)` gives a page's own context whichever is
    showing; the screen's `View.stages`, `.show` and `.pageOf` tell `Menu`
    it draws every page (Menu draws every stage, paints every page, keeps
    the other pages' taps through a fill, and sends a tap on a waiting page
    to that page). A page is built again as it comes into view, after its
    `shown()`: PLATES deals its plates for sale there, and built before it
    showed one of them as OWNED.
    Roblox's own `UIPageLayout` was tried first and dropped: it spaces pages
    by its parent's width, not the page's, and took no notice of the
    emulator's touch drags.
  Seen in the phone emulator only: the strip dragged both ways, its tabs, a
  tap on a waiting page, a for-sale plate picked after a drag, the Arabic
  mirror at rest; `open` at rest. Not seen: a PC (no drag there: tabs
  only), a real finger's feel, a purchase made from the strip. Captures
  `built_today_open.jpg`, `built_store_strip_today.jpg`, `_plates.jpg`. The
  other three idea images (a ribbon of sections, a low shelf) are not
  built.
  **TODAY's two looks, 2026-11-12** (the owner, of the enhance round's
  `store_today_polish_G` and `store_today_push_H`: "start with implementing
  this 1:1 ... both versions for me to chose from"; a LAYOUT chip on the page
  swaps them, LocalPlayer attribute `StoreToday`, and goes with the one not
  picked):
  - Both draw the store's header in the top row, beside Roblox's buttons and
    up to the cash, as the car menu's title is (`ROW` in `Screens/Store`): on
    a phone the row has about 410 reference pixels for it, so STORE is the
    tabs' size, without its Arabic there, and the tabs' words are sized to
    fit the longest (17 where the header over the panel had 22). The top
    bar's own style is not touched (the owner: "leave the top menu bar for
    last"). The panel under it takes the height that frees on every tab
    (750 x 360 reference pixels on the emulated phone, from 638 x 306); a
    page that fills the screen (`Page.bleed`, TODAY) gets all the room
    under the header and no panel of the store's.
  - "polish" (the layout above, richer): one scene behind everything, edge
    to edge on the screen (`Make.art.todayPlateLeft/Right`: the concept with
    its panels taken off, in two halves because an upload is shrunk to 1024
    across), laid so the car's tail ends on the gold-edged frame's edge
    (`POLISH` in `Screens/StoreShelf`). The frame holds the set's card, the
    NEW DROPS chip and the drops; the case stands beside it, flush with its
    top, the action under it. On the emulated phone: the box 838 x 366, the
    set's card 410 x 125, a drop 89 x 115 with six across, the case 211 x
    293, the action 211 x 54.
  - "push": no scene and no frame, the blurred road between the pieces (its
    dim is lighter: `StoreShelf.DIM`). The set is a slanted banner with its
    own picture (`Make.art.todayBanner`, cut to the slant by
    `tools/concepts/banner.swift` since Roblox cannot clip to one, with the
    same outline as a white fill for the set's colour wash and a white edge
    for its outline), the time left on a tab at its corner, the parts as a
    row of balls under the name, the price on a slanted block at its foot;
    the drops are taller cards with a gold top edge (`ItemCard`'s `rim`);
    the case keeps a dark foot with its word in gold. The block keeps the
    concept's shape (1070 x 500) at 0.92 of the room's height: 728 x 340 on
    the emulated phone.
  - Ours in both, as before: the action follows the pick, the star and TRY
    ON stand at the end of the NEW DROPS line, six drops share the row and a
    seventh scrolls. The set's parts are the items' own pictures (the
    concepts' are four plain metal discs).
- PLATES: the plate big on a feature panel; the search, a status line and (on
  a PC) the price chips over a grid of plate cards.
- CASE: the week as a track with a medal at day 7 over the toolbox on the
  feature panel; the odds as tier cards; SCRAP's items as cards.
- PASSES (`Components/PassCard`, measured off the same concept: `K`): two
  cards either side of a hairline. A strip of colour along the top (green on
  2x Cash, gold on VIP); a darker head with a painted picture at its leading
  end fading out toward the name and PASS; what it gives a line each with a
  gold icon; the Robux along the foot; the bottom corner cut on a steep
  slant. The pictures are the game's own cars painted (the Kamri sliding,
  the Lekzas under a light), in place of the concept's, which were real
  makes. BUY sits under the picked card, as wide as it, and is what marks
  the pick (the concept's cards carry no outline). Ours, not the concept's:
  BUY is 44 tall on a phone (the concept's is 29; a finger needs it), a
  tick shows only on a pass you own (the concept ticks both), and the Arabic
  stays beside STORE.

**What every screen wears** (`client/UI/Chrome.luau`; the owner, 2026-11-12,
of the car menu on their phone: "have the coins thing stay at the top all the
time ... try to synthesize/uniform the general ui menu"). The same on the
store and the car menu, and what the next screens take:
- **The cash** is one slanted chip in the screen's top corner, level with
  Roblox's own buttons, wherever the screen's content is (`Chrome.cash`). It
  keeps to the right in every language there: Roblox's buttons keep the left.
- **The page's name** stands in the top row right of Roblox's buttons, level
  with the cash, the same on every page (`Chrome.pageTitle`, placed at
  `Chrome.pageTitleX`; the owner, 2026-12-16, of MY CARS, the store and
  DRIVE on their phone: "make sure they are all uniform"), in one of two
  looks, the LocalPlayer attribute `PageTitle` (a TITLE 1/3 chip beside the
  name switched them while the owner chose; it went at the pick):
  `big`, the final pick (the owner, the same day: "just go with and
  finalize option 3/3"): DRIVE's look without the icon, the screen face at
  34, the Arabic in gold at 0.8, 6 reference px right of where the top row
  starts. Before it: `elegant`, picked first ( "like the settings page was
  kind of before just with the arabic in golder ... more elegant", then "lets
  go with 1/3, just a bit bigger and ... tiny tiny bit more to the right"):
  no icon, the card face at 27 phone / 34 PC (24 / 30 before the pick), the
  Arabic in gold, 6 reference px right of where the top row starts; `bold`: DRIVE's, the page's own top-row icon in gold
  (`TopBar.pageIcon`), the screen face at 34, the Arabic in gold at 0.8.
  `big`: bold without the icon.
  On Settings, DRIVE, MY CARS, the dealership, the store and the daily case.
  Settings, MY CARS, the case and the dealership had a plain name (24 phone,
  30 PC) and the store none; MY CARS' sat under Roblox's button on the
  owner's phone (it read the row's place before the row had one). On a PC
  the store's tabs start after the name. The garage keeps its BACK block in
  that spot.
- **The title** is a slanted dark block, ‹ BACK and its Arabic in gold, and
  a tap on it is the way back (`Chrome.title`). It named its screen (‹ GARAGE,
  ‹ MY CARS, ‹ STORE) until 2026-11-22, when the owner wrote of their phone's
  car menu "it should say 'back' or 'exit' not garage", then "this looks
  perfectly fine, just the word change": so the block is as it was and only
  its word changed, on the car menu, the dealership, the store and every
  garage frame (seen on the emulated phone: `built_cars_back.jpg`,
  `built_garage_back.jpg`, `built_store_back.jpg`). BACK and not EXIT because
  EXIT on the driving row leaves the car; the Arabic beside it is رجوع
  (`chrome.back`, unreviewed). The daily case's opening keeps DAILY CASE
  (`named`): it is not a menu page. The LocalPlayer attribute `ChromeTitle`
  = "name" brings each screen's own name back. Not checked: the dealership,
  right to left, a PC. The top row is gone while a
  screen is up (`TopBar.ALONE`: the store and the car menu), so nothing else
  is. The store joins the block to its tabs; the car menu stands it beside
  Roblox's buttons, where the top row was (`ctx.rowX`, `TopBar.rowLeft`).
- **Blocks** (a title, a tab, the cash, a frame's panel) are `Theme.color.block`
  at `Theme.alpha.block`; tabs and filters are `TabBar` with `slant`.
- SETTINGS is not rebuilt yet: it keeps the old kit, the top row over it and
  the HUD's gold cash, until its concept is picked. The driving HUD's cash is
  the old gold tag too.

**The driving row's three looks (2026-11-22).** The row of buttons beside
Roblox's own while driving (`client/TopBar.luau`). The owner, after four
concept rounds turned down ("the other and main need a lot of work", "the
buttons should be sepperate", "look at other games"), picked three of the
topbar4 round together: "implement these 3 in game 1:1". They are built as
looks of the one row, with the row as it was kept as a fourth: the
LocalPlayer attribute `TopRow`, walked by a ROW chip under Roblox's buttons
while driving (the car menu's LAYOUT chip's kind, 64 x 40).

| `TopRow` | Concept | STORE and GARAGE | Tools (gear, camera, drift) and EXIT | Drift score | Store's tabs |
|---|---|---|---|---|---|
| unset / `finished` | topbar4 H | the dark leaning block every title and the cash are, an icon before the word, a 2 px line of colour along the foot (orange, violet) | smaller dark leaning blocks, icons alone; EXIT its word | its dark block, the multiplier on a light chip | joined as before, a line of sunset under each (orange, rose, violet) |
| `colours` | topbar4 C | painted: STORE orange to rose, GARAGE rose to violet, icon and word in cream | as `finished` | its dark block, the multiplier bare beside the points | apart (4 px), each painted in turn; the picked one the light block |
| `sizes` | topbar4 G | STORE painted and full size, GARAGE dark at 88% | round near-black discs the kind of Roblox's own button; EXIT a cross, no word | no block: the points large with a dark edge, the multiplier small on their baseline | joined as before |
| `plain` | | the row until 2026-11-22: words alone, edge to edge | | as `finished` | joined as before |

What the three share comes from looking at other games' rows that day
(Driving Empire and Car Dealership Tycoon on Roblox; Asphalt Legends Unite,
CSR Racing 2, Need for Speed No Limits; observations only, nothing copied):
a place to go carries an icon and is bigger than a tool, tools are icons
alone, and buttons stand in groups by what they do. So the three run places,
then tools, then EXIT, with 9 px between groups where the plain row ran
STORE, GARAGE, gear, camera, EXIT, drift edge to edge. The icons are a
second sheet (`tools/concepts/row_icons.swift`: a bag, a car side on, a
cross; filled, as the concepts'). The store reads its tabs' look as it is
built (`TopBar.tabColors`, `TabBar`'s `feet` and `washes`); SUNSET's score
follows the look live (`TopBar.lookChanged`).

Measured on the emulated phone (733 x 391, the row's room 404 px):

| Look | Row | STORE | GARAGE | A tool | EXIT | Scale at 404 | Scale at 343 (the owner's phone's room) | Tallest button at 343 |
|---|---|---|---|---|---|---|---|---|
| `finished`, `colours` | 381 px | 89 x 40 | 99 x 40 | 34 to 36 x 40 | 50 x 40 | 1.00 | 0.90 | 36 px |
| `sizes` | 353 px | 86 x 40 | 85 x 35 | 36 x 36 | 36 x 36 | 1.00 | 0.96 | 38 px |
| `plain` | 349 px | 68 x 40 | 78 x 40 | 42 to 44 x 40 | 54 x 40 | 1.00 | 0.98 | 39 px |

Every button is under a finger's 44, as the plain row's were (40): the row is
sized to Roblox's own pill. The grouped looks cost a tenth of the row's size
on the owner's phone for the two icons and the two gaps.
- **Checked in the emulator:** each look while driving (captures
  `built_row_finished.jpg`, `built_row_colours.jpg`, `built_row_sizes.jpg`,
  each with a still copy of the score holding sample numbers); the store's
  tabs in `finished` and `colours` (`built_store_tabs_finished.jpg`,
  `built_store_tabs_colours.jpg`), with PLATES picked in `colours`; SETTINGS
  open in `sizes` (its disc turns the light block, the rest shade, the chip
  goes); the row's fit with `TopRowRoom` 343.
- **The score in a real slide** (the harness: 4.5 s of throttle, then full
  steer and the handbrake; read off the gui, not captured): it shows in each
  look, centred on the screen (366) and 5 px under the row's foot: 110 x 40
  in `finished` (block and chip), 112 x 40 in `colours` (block, no chip),
  136 x 41 in `sizes` (no block, points at 35 px against 23).
- **Not checked:** a PC's row, whose tabs wear keycaps; right to left; the
  store's tabs in `sizes`; the owner's phone.
- **Off the concepts:** the concepts draw EXIT before the reset arrow in C
  and H and drop the row's sixth button in places; the game's circling arrow
  is the drift mode switch and stands with the tools, EXIT last and apart.
  The chain's line stays under the score in every look, with only its gold
  showing where there is no block: it is what says how long a chain has
  left. H's concept left the store's tabs joined and G's did too, so only
  `colours` parts them.

**The left column's tiles (2026-11-22).** The same day the owner moved the two
places off the row on a phone. Of a left column in the topbar4 concepts:
"something like this would also be great"; of its first round: "be mindful of
size"; of the second: "make more of this square tiles variations"; then "do
more in the gradiant type style"; and of three of those (gradtiles D, E and
A): "implement this 1:1". They are three more looks of `TopBar`, the first the
default. With those in the game: "cool make some more variations in game for
the side tiles one, clean an non distracting, sepperating store from my
cars/garage maybe", so four quieter looks follow them, with no paint, built
straight in the game (no concept round). The three row looks and the plain
row are kept behind all of them: `TopRow` now walks eleven.

| `TopRow` | Concept | The tile | Edge | Word |
|---|---|---|---|---|
| unset / `tile_foot` | gradtiles D | painted from its top left corner to its bottom right (STORE orange to rose, GARAGE rose to violet); the lower 16 px a near-black aubergine foot | 1 px sand, 6 px corners | on the foot, 11 |
| `tile_ring` | gradtiles E | a dark of the tile's own warmth, all but solid | the paint: 2 px, sand gold down to orange rose (STORE), rose down to mauve (GARAGE), 8 px corners | under the icon, 13 |
| `tile_clean` | gradtiles A | painted top to foot, leaning a little across | 1.5 px peach, 7 px corners | under the icon, 12 |
| `tile_glass` | | no paint: the dark glass block the cash and the score are; icon and word in the row's light | the block's hairline, 7 px corners | under the icon, 12 |
| `tile_line` | | that glass with a 2 px line of the place's colour along its foot (the `finished` row's blocks as tiles), the only colour | as `tile_glass` | under the icon, 12 |
| `tile_discs` | | two 44 px discs the kind of Roblox's own button and the tools beside it, near black, the icon alone | none | none |
| `tile_split` | | STORE and GARAGE parted: GARAGE alone in the column as `tile_glass`; STORE a dark leaning block with its bag, in the top bar 6 px before the cash it spends (89 x 40, level with the cash) | | |

In all three the row beside Roblox's buttons is the `sizes` look's discs: the
gear, the camera, the drift switch's arrow, then EXIT as a cross after a gap.
The score keeps its dark block and the store's tabs their lines of sunset, as
in `finished`. A desktop had no column then: a tile look drew the
`finished` row, keycaps and all.

**A PC's top row as the phone's (2026-12-16).** The owner: "for the menu
buttons - put them on the side and use the same ones as phone but bigger, for
the settings, Hide ui button, etc put them top column to match the roblox logo
+ chat button bar". A desktop in a tile look (the default) now draws the
phone's arrangement through the same code (`TopBar` `deskTiles`, sizes in
`DESK`): STORE and CARS (TUNE while driving) as the phone's raised tiles down
the left side under Roblox's buttons, at 1.4x a phone's (53 px against 38 at a
58 px inset, words 11 px), the FREE call on STORE as on a phone; the gear,
the hide-UI eye, the camera and DRIVE as the phone's discs in the row, each
44 px, the height of Roblox's own buttons and on their centre line (12 px
down the inset, its middle at 34), starting where the row always has (the
inset's left edge + 8, where the page titles start too), 8 px apart, EXIT
16 px after the tools. The tiles wear no keycap (the phone's have none); M,
F, V and U still work where they are bound. Under a mouse a tile's face rises
a third of its press off its lip (`TileRaised.hover`), a disc lightens as
before. A desktop on a row look (`TopRow` `finished`, `colours`, `sizes`,
`plain`) keeps the slanted row and its keycaps. Not yet seen in Play.

**DEALERSHIP as a tile (2026-12-16).** The owner: "for dealership - create
another button that looks like the store, my cars, tune buttons". A fourth
place in the left menu, under CARS, drawn as the others are (`TopBar` SPECS
`dealer`, word DEALER): the raised tile in the menu's colour (all orange by
default; `TileColor_dealer` gives it its own), its icon a key (Phosphor's
filled `key`, MIT, `place_icons.png` cell 3 and the raised sheet's fifth icon,
`tools/concepts/raised_tiles.py`; rbxassetid 101187546104362 and
113039655806897, the raised sheet 1024 x 1024 with DEALER's icon and shadow
in a fourth row: a 1280-wide one loaded shrunk to 1023 x 614 and cut every
tile wrong), turning a little under a finger (`TileMoves`). A tap opens the
showroom the way MY CARS' DEALERSHIP does (`Dealer.open`); with nothing for
sale, MY CARS. It is in tile looks only. On a phone it leaves while TUNE is up
in the car, so the menu never passes three tiles (124 px on the emulated
phone, which end where NATL starts); a PC keeps all four (4 x 53 + 3 x 6 =
230 px from 69 px down). The menu's tiles now stand in turn among those up,
with no hole where one is down. Not yet seen in Play.
TUNE is up in any car since 2026-12-17: it was up only in our own car
(`driving`), so in the kit car (HAJWALA, the starting drive) TUNE stayed
down and DEALER kept the slot (the owner: "why dpes the dealership button
replace the tune button while in car? it shouldnt"). `up()` now counts the
kit car (`inKit`) for TUNE and for DEALER's leaving a phone's menu.

**A PC's tiles centred and drawn for a PC (2026-12-16).** The owner: "make
sure they are centered and formatted better and good quality not just blown
up ... if u reshape the pc window size it doesnt break". The 1.4x tiles stood
with their left edge on Roblox's menu button's (16 px in), so a 53 px tile's
middle was 4.5 px right of the button's; 13 px under it but 6 between tiles.
Now (`TopBar` `DESK`, `placeColumn`): the column's middle is that button's
(measured in CoreGui: x 16, y 12, 44 square at a 58 px inset; the middle at
`DESK.menuLeft` + the pill / 2 = 38), the tiles 52 px (even, so whole
pixels), 8 px apart, the first 16 px under the button's foot so STORE's FREE
flag clears it, all from `TopbarInset` and the pill as they are now; on a
short window the column rises before it runs off the foot. A phone's nudge
does not apply on a PC. Inside a tile (`TileRaised` option `desk`): a 22 px
icon, 3 px, then a 12 px Bold word with a 1 px hairline of the tile's lip
colour, the two one block in the face's middle (about 7 px above and below in
the 47 px face), not a phone's places scaled up. The art: the same drawing at
160 px cells, `raised_tiles_desk.png` (640 x 640, rbxassetid 70588830916838):
the 256 px cells were drawn into a 69 px cell, 3.7 times down at 1x; now 2.3
times (near 1:1 on a 2x screen), `ResampleMode` set to Default (bilinear) on
purpose; the icon's box even so its middle lands on a whole pixel. A window
resized moves nothing stale: `fit` follows `TopbarInset` and the gui's
`AbsoluteSize` re-places the column and refits the row to where the cash (placed
in scale) now stands. Roblox's own chat window, when opened, stands over the
column (x 8, 62 px down, 410 x 136); left as it is. A phone is unchanged.

**A PC's tiles drawn, not pictured, and placed on Roblox's bar (2026-12-16).**
The owner, with a capture of their PC: "left hand side buttons on pc/larger
screen still look low quality and pixelated also placement and size can
definately be improved as well as inner alignment". Their capture is about
1.4 pixels a point with soft edges: a 1x screen, where Studio on the Mac
draws 2x. Roblox reads a GUI picture bilinearly with no mipmaps, so a picture
shown at less than about half its pixels stair-steps; on a 2x screen the
2.3x sheet was near 1:1 and looked fine, on a 1x one it was not.
- The tile's body is frames now (`TileRaised` `deskBody`, numbers in
  `DESK_BODY`): the face a rounded frame (radius 0.51 of its half side, which
  matches `raised_tiles.py`'s soft square within 1.2% of its side) painted by
  the same UIGradient, the lip the same shape 5 px lower (11 of 120 units),
  two steps of shadow under it (1 and 2 px down, 0.55 and 0.8 clear), and a
  1 px light 2 px inside the face's edge, 0.5 clear at the top to clear at
  the foot (a UIStroke with a UIGradient). Crisp at any size and scale. The
  lip is an ImageLabel with no image, as a round tile's, so `StoreBubble`
  turns it gold through its background.
- The icons, the case's toolbox and its rays are drawn for their size:
  `tools/concepts/desk_tiles.py` writes `desk_tiles.png` (512 x 304,
  rbxassetid 91146571301175, `Make.art.deskTiles`): the five icons in 64 px
  cells round a 44 px drawing (the 22 px icon at 2x), their shadows in the
  next row, the toolbox 80 x 69 (shown about 38 px; the 512 px one was shrunk
  13 times) and the rays 208 x 156 (shown about 78 px long; 5 times). And
  `desk_flag.png` (40 x 40, rbxassetid 129993951432786, `Make.art.roundSmall`):
  the round slanted block drawn 40 tall for the FREE flag (about 20 px; the
  1000 px one was shrunk 50 times). The halo is a soft blur and stays.
- Inside a tile: the drawing's own height (`DESK_INK`, printed by the script)
  + 4 px + the word's capitals, one block centred down the face in whole
  pixels; measured in a capture, every tile's block within 0.5 px of the
  face's middle (CARS 7.3 px above and 8.1 below in the 47 px face, DEALER
  7.3 and 8.0), the word 7 px or more from each side.
- Placement by the LocalPlayer attribute `PcTiles` (`TopBar` `DESK_PLACES`):
  `line` (the default): 52 px tiles with their left edge on Roblox's logo
  button's (x 16), so each spans the button and the 8 px after it and ends
  where Roblox's pill starts (x 68); 8 px between tiles (the bar's own gap),
  the first face 16 px under the bar's foot (y 72; STORE's flag clears the
  logo button by about 4.5 px). `middle`: the same tiles centred under the
  logo button (x 12 to 64), as before. `small`: Roblox's own 44 px, under the
  logo button exactly, an 18 px icon and a 10 px word. All three in whole
  pixels and re-placed on a resize as before.
- Checked by building the old and new tiles at half size in Studio (a 2x
  screen then shrinks the art as a 1x one does) and at full size; the real
  top row needs Play restarted to show it.

How the sizes were set. The first left-column concepts re-framed the screen
(a bigger car, smaller steering arrows), so their columns looked smaller than
they would be. From the second round on, every button was given its box in
the game's pixels and painted onto a capture of the game as built
(`tools/concepts/leftcol_guides.swift`), and the model filled the boxes. The
tiles' numbers below are measured off those pictures, 1.72 picture pixels to a
screen pixel: colours sampled at ten points a tile, edges counted across.

| | On the emulated phone (733 x 391) |
|---|---|
| A tile | 52 x 52 (a finger's 44 and more; the row's buttons are 36 to 40) |
| The column | x 12 (Roblox's round button's edge), 6 px under the top bar; STORE y 6 to 58, GARAGE y 64 to 116 |
| What it clears | the two lean buttons, which start at y 135 when they show, and the steering arrows at 211 |
| The row | 165 px: three 36 px discs, 13 px, EXIT's disc; the room is 404, so it is never scaled |
| The ROW chip | beside the column (x 72), where it stood before |
| The icons | the bag 20 px wide, the car 34, in cream (250 228 196): two new cells of the row's second sheet (`row_icons.swift`: the bag with its two dots and a heavier, lower handle; the car with a taller cabin and ring wheels) |

**Narrowed to the left columns (2026-11-23).** The owner, of the chip's eleven: "narrow
main menu hud down to layout 1, and 1+ 9(only for the in store buttons)". The
ROW chip then walked two (`TopBar` `WALK`): `tile_foot`, and `tile_foot_apart`,
which is `tile_foot` with the store's tabs as look 9 (`colours`) has them:
apart, each painted in turn, the picked one cream. Nothing else of `colours`
comes with it (the score keeps its block and chip). Then: "sorry put the
other left column layouts also", so the chip walks eight: those two, then
`tile_ring`, `tile_clean`, `tile_glass`, `tile_line`, `tile_discs` and
`tile_split`. The four row looks stay in `LOOKS` and are reached by setting
`TopRow` alone; with one of those on, the chip reads `-/8` and a tap goes to
the first. Checked in the emulator: a
tap on the chip goes 1/2 to 2/2, the driving screen is the same in both
(`built_tiles_walk_2.jpg`), and the store opened in the second has its tabs
apart and painted (`built_store_tabs_tile_apart.jpg`).

- **A tile is made of frames:** a face with a UICorner and a UIGradient, a
  UIStroke round it with a gradient of its own (the stroke draws outside its
  frame, so the face is inset by it and the tile keeps its 52), an icon and a
  word. D's foot is two blocks, a rounded one and a square one over its top
  corners, since a frame does not clip its children to its corners.
- **When the tiles show:** with nothing over the game. A menu page or a
  confirm sheet takes them down (they stand on the screen, where the settings
  page hangs; the row's own buttons stay and shade as before), as do the
  garage, the store and the car menu, which take the whole row. CLEAR UI
  hides them with the row.
- **The daily case's bubble** sticks out of STORE's tile to the right
  (`StoreBubble`, placed by `TopBar.storeRect`). The pop-outs that slid in
  from this edge under the column are deleted (2026-12-11).
- **STORE beside the cash** (`tile_split`, the look's `wallet`) is the row's
  own slanted block, off the row: placed from wherever the cash is drawn (as
  the row's room is), and its width and a gap come off the row's room (404 px
  less 99 on the emulated phone, against a row of 165).
- **Checked:** every look captured while driving in the emulator
  (`built_tiles_foot.jpg`, `_ring`, `_clean`, `_glass`, `_line`, `_discs`,
  `_split` in `assets/generated/ui/refs/current/emu/`), the three painted ones
  enlarged beside their concepts; the column and the row's places and sizes,
  read off the gui (the table above); the words' widths against the concepts'
  (D 26 and 32.5 px for 27 and 34, E 30.5 and 38.5 for 30 and 38, A 28.5 and
  35.5 for 29.5 and 37); STORE's block against the cash (both at y -45, 40
  tall, 6 px apart); the welcome covers the column as it covers the row; a tap
  on the STORE tile opens the store (the owner's, as they tried it).
- **Changed after the first look at it:** the bag and the car were redrawn
  once (the bag squarer at the shoulder, the car's cabin lower: a taller one
  read as a toy beside the concepts'); `tile_line`'s line went from 4 px up
  the foot, where it underlined the word, to 2.
- **Not checked:** a pop-out under the column; the lean buttons showing beside
  it; a narrower phone, where the pill and so the tiles are smaller (they
  scale with it: 43 px at a 36 px pill, under a finger's 44); right to left;
  the owner's phone, where Roblox's round button may not stand exactly at
  x 12.
- **Off the concepts:** the concepts' tiles are 1 to 3 px bigger than their
  52 px boxes (E's 53 x 55); the built ones are 52. E's fill is drawn solid (the concept's reads the same
  over sky and over road, so it was painted, not see-through). The concepts
  have no ROW chip; it goes when a look is settled.

**The car menu** (`client/UI/Screens/Cars.luau`): the owner's pick of
2026-11-12, concept `cars_polish_G` ("ok now implement this for the garage car
menu ... use principles/ideas from how you made the inital car select menu to
make this really well and good quality"). Built the welcome's way, as layers,
and measured off the image (`K`: shares of the room under the top row, of the
pane, of a card).
- **The scene** is the concept's own desert road at sunset with every panel,
  the car and the turntable taken off (`Make.art.carsPlate*`, two halves),
  across the whole screen: under the top bar and into a notch's strips. The
  screen measures how far the screen runs past the menu's room against an
  empty gui with no insets (`HajwalaScreenProbe`). The road's middle stands
  under the pane's. A shaded band with a gold hairline is behind the top row,
  and a shade under the cards.
- **Top**, level with Roblox's buttons: the ‹ CARS سيارات block and the cash
  (`Chrome`).
- **The hero** is a slanted pane of smoked glass (`Make.panel`: the slant drawn
  1000 px tall, so a pane half a phone's screen high keeps crisp sides, with
  the same lean for its height as every button and tab on it). On it:
  - the turntable, its own cut-out picture (`Make.art.carsTurntable`), with a
    soft shadow on the road;
  - the car picked, painted, standing on its own painted shadow (below);
  - its name in capitals, its drive on a dark chip, the star on a chip of its
    own, and what it is to you on a chip (IN USE light, ✓ OWNED dark, its
    price with the coin);
  - CUSTOMIZE as a light block at the pane's near foot and the action
    (RESPAWN, DRIVE THIS, BUY 45,000) at its far foot;
  - the filters (ALL, RWD, FWD, AWD, ★) over the action, running out past
    the pane's side as the concept's do.
- **The strip**: every car on a slanted glass card (`Components/CarCard`) in a
  row that scrolls sideways across the whole screen: the car's picture, its
  name in capitals at the foot, its price with the coin beside it; IN USE
  with a green tick in the top corner for the car you are in, the tick alone
  for one you own, a gold star in the other corner for a starred one. The
  picked card is lighter, in a gold outline. Five show across a phone, as
  the concept's (a card narrows a little to fit them: `K.cardsAcross`); the
  strip brings the picked car into sight when the menu opens.
- **The cars were paintings; since 2026-12-28 they are your own cars as they are now ("Your own cars' pictures"), the painting until ready** (`Make.painted`, one per car id): the game's own
  car painted in the concept's style and light from its render in
  `art/carmenu/out`, standing on a plain grey floor, cut out, and its shadow
  lifted off that floor as a second picture (`tools/concepts/
  ground_shadow.swift`; jobs in `tools/concepts/cars2_art_jobs.json`). The
  same painting is on the card and on the turntable. A car without one shows
  the older photo (`CarPicker/Art.cars`), hung so its tyres meet the
  turntable (`PHOTO` in `Menu/Cars`). **A new car needs a painting**: add its
  job, run it, lift the shadow, upload both, add its entry.
- **Motion**: the road fades up as the menu opens and the pieces settle onto
  it; a new pick rolls onto the turntable from a short way along it with its
  shadow (`ROLL_IN` in `Menu/Cars`) and nothing fades or grows (the welcome's
  lessons). Under Reduce Motion everything is simply there.
- Ours, not the concept's:
  - the turntable is rounder than the concept's. Its disc is seen from a
    bumper's height; the cars were painted from about a door handle's, and on
    a disc that flat their far tyres hung off its back edge (`K.tableFlat`,
    `K.tableUp`);
  - the actions are 46 tall and the filters 40 on a phone (the concept's are
    about 31 and 26 there): a finger's floor;
  - the title is the way back and carries its Arabic, as on every screen;
  - an owned car's card shows its tick and no price;
  - a car's name shrinks to the room its price leaves on a card, and the
    longest takes two lines.
- **The look before it** (concept `cars_C`: one painted stage picture as the
  hero, upright cards) is `Screens/CarsStage` with `Components/CarCardStage`,
  behind the LocalPlayer attribute `CarsLook = "stage"` (read when the menu
  opens), until the owner drops it. It shows the paintings too.
- **MY CARS, and a + to the dealership** (the owner, 2026-11-13: "for the
  'garage' it should be my cars or smt and instead of showing all the other
  cars - there should be a + button from where you can click and then browse
  other cars in a dealership or something. for the 'dealership' window just
  generate some concepts"). The menu showed all eleven cars, owned or not.
  Now it opens on MY CARS (the title's words; the Arabic is the garage
  tile's): the strip holds the cars you own and, last, a + card named
  DEALERSHIP (`CarCard`'s `plus`; always there since 2027-01-02: it and the button went once
  every car was owned). The + opens
  the cars you do not own, under the title DEALERSHIP, each with its price,
  BUY behind the confirm sheet exactly as before; the title's ‹ goes from
  there back to MY CARS, and from MY CARS out of the menu. The menu always
  opens on MY CARS, on the car you are in. For now the dealership is this
  same screen with the other list (`Menu/Cars.luau` `scope`; a page's
  `title` and `back`, `Types.Ctx.titleKey` / `back`): the window of its own
  is five concepts for the owner to pick from
  (`assets/generated/ui/screens/dealer/`, `tools/concepts/dealer_jobs.json`),
  and the + is where the picked one opens. DEALERSHIP has no Arabic yet (a
  native speaker's to give). The top row's button that opens the menu still
  says GARAGE: the owner's to rename if MY CARS should be its word too.
  (This list, the dealership's `list` look, was removed on 2026-12-10 with
  the showroom's other layouts: below. `Menu/Cars` has no `scope` now; the +
  only opens the dealership, and says the dealer is unavailable if it cannot.)
- **The dealership's menu** (settled 2026-12-24, branch `temp-monetary`; the
  owner, of thirteen on trial: "ok menu go with a more polished and refined
  version of number 1"). `Components/DealerMenu` with the strip
  `Components/EdgeTabs`; the other twelve, their button and `DealerMenu`
  attribute are deleted (last in dd788b9).
  - **The classes** are one strip of marks (all, exclusive, legendary, epic,
    rare, common), of the panel's own material: down the list's left edge on a
    PC, on the rail's head on a phone. One piece in the class's colour slides
    between them and carries its word; on a PC the mark under the pointer says
    its own. All's is only its mark, as the switch beside it says ALL. It was
    six separate boxes.
  - **The style** (ALL / STREET / DUNE / LUXURY; until 2026-12-27 the type, ALL /
    SEDAN / SUV) is a flat switch; one the class has no car
    of is dim and does nothing, so the list is never empty. **PRICE** is the
    same flat block with three bars that say which way it runs (a coin in the
    word's place on a phone).
  - **A phone** has all three on one bar 30 high, a thumb's 44 px reach over
    it. (Before, the switch had no room there and was left out.)
  - Nothing says what the cash buys ("remove : you can buy from all").
  - **Keys:** 1 to 6 the classes, the arrows walk the cars.
  - `Strings.csv`: `dealer.all`, `street`, `dune`, `luxury`, `price`; the Arabic unreviewed.
  - **Sorted by what a car is for (2026-12-27, the owner's own list):** "style
    becomes the tabs, and rarity stays as the card colour". `GarageConfig.dealer.
    styles` has each car's; a new car needs its line (`GarageConfig.spec`). The
    card's chip and MY CARS' switch say the same. Each word has its own width
    (`DealerMenu.kindWidths`): four equal ones left no room on a phone, whose
    marks are 27 wide (were 30), rules 7 (were 9) and price's order 38
    (was 46): 143 px for four words of 111, by the measured widths.
  - **ADMIN** (client `AdminPanel`) stands higher while the dealership is open:
    it lay on a phone's first mark.
  - **Cleaned the same day** (the owner: "icons and everything needs to look
    way better overall that menu needs to be way way cleaner"):
    - **The marks are pictures since 2026-12-25** (`Components/ClassMark`).
      Drawn from frames and the font's star, five sets of them were
      "horrible"; of eight drawn sets on a page the owner tried two in the
      game and took the emblems: "lets go with 1, change these icons for
      everywhere". So the same marks are on the garage's MY CARS and, through
      `TierMark`, on every item's box and foot in the garage, the store's rows
      and posters, the buy sheets, the reveal and the daily case (its odds
      cards wore a generated sun and gems). An exclusive item's box keeps its
      pack's gold plate. One sheet, 1000 x 464, by
      `tools/concepts/rarity_icons/sheet.py` with the page's own code: 64, 112
      and 192 px (Roblox shrinks a GUI picture with no mipmaps; a mark takes the
      row for the size it stands at) and a white 64 row, for a mark on its own
      class's ground. 18 px on a PC's strip, 16 on a phone's. The shapes are
      Phosphor Icons' (MIT; its licence is beside the tool).
    - All's piece is the panel's own quiet colour, not cream: it stood beside
      the switch's cream ALL.
    - The switch and PRICE have no box or outline of their own on a PC.
- **The dealership's tiles: painted metal** (settled 2026-12-24; the owner, of
  twelve looks on a CARDS button: "ok lets go with 4", then of eight effects
  on an EFFECT button: "ok lets go with shine but remove the random white
  streak that goes by every now and then"). `Components/CarTiles`, colours
  `Theme.carTile`. The class's metal stands behind the car down to the words,
  which stand on the tile's own dark band. No look or effect is on trial: the
  buttons and their attributes are gone (b5a1488 has the other eleven looks,
  1262d59 the other seven effects: still, colour shift, a turning light, hard
  glints, speed lines, blinds, a light that follows the scrolling).
  - **The ladder** (the owner: "gold and exlusive shoudl stand out more from
    epic and rare. like there should be an accending order ... of appeal"):
    | Class | Metal | Light | Line round the tile |
    |---|---|---|---|
    | common | flat, muted | none | none |
    | rare | satin (`M.satin` 0.62 toward its flat colour) | none | none |
    | epic | satin (0.5) | none | none |
    | legendary | polished gold | rolls, 0.4 of the tile, 2.6 s a way | gold, 2 px |
    | exclusive | the packs' foil (`Prize.foil`) | rolls | the foil's rim, 3 px |
    The line is `rim` and stands still.
  - **The white streak** was the band of light that crossed an epic every
    7 s (`Shine.run`): removed, so nothing comes and goes on any tile. Only a
    top class's metal moves, and it never stops.
  - **Rules kept:** the car's picture never moves; no glow, soft light or
    sparkle; nothing runs round a rim; all is still under Reduce Motion.
- **The dealership's classes, order and prices** (2026-12-24, branch
  `temp-monetary`; the owner: "put effects on the cars and sort them ... make
  them different and more subtle than in the garage for the cosmetics ... do
  something to the menu so that idk it can be sorted more"). Same layouts,
  on the phone's rail and the PC's list alike.
  - **Racing stripes** were this round's effect ("slightly too subtle");
    deleted with the owner's "remove 6 and 7".
  - **The platform's light** takes the picked car's class
    (`GarageInterior.seam`, 0.35 s); a common car keeps the room's amber.
  - **Order:** `Shop.sortCars`. PRICE turns it down or up. In either the packs'
    cars lead and your own come last. Kept for the session.
  - **Opens on** the best car your cash buys, or the nearest to it
    (`Shop.firstCar`), not the list's first; `AheadPlan` warms that one.
  - **A car out of reach** has a dim price and a gold line along its foot, as
    long as the share of the price you have.
  - **Chips by the name:** the class, the body (PC only) and WITH VIP 200,000,
    which opens the VIP showroom; not on a pack's, an owned or a rented car.
  - Fixed with it: the phone's rail scrolled a third short of the picked car
    (`reveal` was in reference pixels), unseen while it opened on its first.
  - The VIP chip has a 44 px thumb area on a phone.
- **The dealership on a PC: RAIL, the list at the right** (settled
  2026-12-16, the owner: "lets go with option 4, rail"; the other eight
  layouts below and their Studio chip and `DealerPc` attribute are removed
  from the code, kept here as the record). An owned tile's tick sits as far
  from the face's top as from its right (5.6 real px each at 1024 x 603; it
  was about 2 and 10, then 8 and 8 before "move it a tiny tiny bit more
  into the corner"; the owner: "make sure the tick icon is better aligned
  to the corner and equedistant from both sides"; `TICK.inset`).
- **Earlier: the dealership on a PC, nine layouts**
  (2026-12-16). The owner, of the generated rounds: "for dealership this
  looks ok, but i think it can be rows of 3, and the room can just be moved
  a little bit to the left, then for the bottom thing, make much better
  looking options they really dont need to be wrapped in a box" (round
  three's base, `assets/generated/ui/dealer_pc4/dealer_pc4_base.png`); then
  "make some variants of the general layout i decided, remember to just
  repurpose and rearrange where possible". `DealerLot` on a PC, picked with
  the LocalPlayer attribute `DealerPc` (a chip under BACK in Studio, e.g.
  PLATE 1/9, steps through them; `Dealer.luau` builds the screen again on
  a change). Phones keep the rail and card.
  - **All four new ones:** the store's panel at the right (0.4 of the room,
    460-600 ref px), ALL / SEDAN / SUV across its top, the same tiles three
    across with the name over the price (`GRID_TILE`), sized so about 3.3
    rows show (a fourth cut across its picture says there is more), a thin
    cream scroll bar and the mouse wheel. The car stands in the room left of
    it. Under the car the card's own pieces with no panel round them, over a
    dusk fade of the floor (`FloorShade`).
  - **PLATE** (default): the card on its side along the foot: the cream
    nameplate, the two stat tiles one over the other, BUY over RENT and TEST
    DRIVE.
  - **FLOOR** (round four's A): the name large (66 ref px, smaller for a long
    name) with its chips, the stats in a line under it, TEST DRIVE, RENT and
    BUY in a row along the foot.
  - **COLUMN** (C): the name and the stats on the floor; under the list the
    pair over a BUY as wide as the list.
  - **RAIL** (F): the name and the stats over a thin gold line, the three
    buttons hanging under its far end.
  - Four more, the owner: "for the layout options can u make some more?"
    (all measured clear of each other and the screen's edges at 1024 x 603):
  - **TOP:** the name and the stats in a line at the top, level with BACK
    and right of it and of Studio's chip (`PC.chipW`), over a taller dusk
    (`PC.sky.tall`); the three buttons along the foot. Nothing on the floor
    round the car.
  - **CENTRE:** FLOOR's pieces centred under the car.
  - **SIDE:** the two stat tiles one over the other in the room's top right
    corner, beside the list and level with BACK; the name and the buttons
    along the foot. Built first with the tiles at the left half way down
    and the car moved right of them: the room is not wide enough for both,
    and the Batrol's nose went under the list.
  - **DOCK:** the name and the stats on the floor; TEST DRIVE, RENT and BUY
    in one row under the list (COLUMN's place in one row, so a taller list).
  - **BEFORE:** the rail and card, as before.
  - **No drive tags** (the owner, 2026-12-16: "remove the fwd awd rwd tags
    everywhere"): the dealership's tiles and its name row, the welcome's
    car tags and its row chips, the old picker tiles (`CarPicker/Kit`), MY
    CARS' chip (`Menu/Cars` gives an empty drive) and every garage look's
    chip and car word (`GaragePanel.carDrive` is empty). MY CARS' RWD / FWD
    / AWD filter tabs stay: they are filters, not tags.
  - **One stat, TOP SPEED** (the owner, 2026-12-16: "remove drift as a
    scale option"; `GarageConfig.dealer.statNames`). A PC's stat line keeps
    each stat its old width (`PC.statW` is now one stat's, 205 ref px), so
    one bar does not run the old two's 440; PLATE's tile stands in the
    middle of its row. Checked on all eight PC layouts: clear of each other.
  - **The camera:** `GarageConfig.dealer.pc`, framing 1.1, lift 0 (at
    1.05 the Batrol ran off the left of the narrower room; at 1.4 the camera
    stood behind the room's wall). It was 1.2 and 0.09; the owner: "move
    everything a bit higher or maybe the view or something so there isnt
    soo much floor". Now the car is bigger and lower, its turntable just
    over the name (RAIL, PLATE; the Batrol side-on clear of both sides).
  - **The list's top** (the owner, again: "the menu on the right can start
    where the top of the back button starts"): the tabs' tops level with
    BACK's (both 7.6 real px down at 1024 x 603), the panel's edge 6 ref px
    under the cash chip (`PC.cashGap`); its pad over the tabs shrinks to
    stay level (`PC.topPadLeast`). `GarageView` now stops the eye 0.5 m short
    of any wall between it and the car whenever a framing is over 1: at 1.2
    a Krown Vik Fleet's camera stood inside the showroom's Pier and the
    screen showed only its blur.
  - **Roblox's player list** takes clicks along the screen's top right
    (about 170 px wide, 64 real px down), unseen in Studio's captures: SUV
    sat under it and a click on it did nothing. First the list started
    under it; then the owner: "can't you move the menu higher a bit? like
    start a bit higher". `Dealer.luau` now hides Roblox's player list
    while a PC's layout is open (`SetCoreGuiEnabled`, given back as it was
    on leaving), and the list starts level with BACK (8 real px down at
    1024 x 603, was 64); SUV took a click there.
  - **ALL / SEDAN / SUV told apart** (the owner, the same message:
    "distinguish the all sedan suv from one another"; three alike dark
    blocks 4 px apart read as one bar): the words alone, 12 ref px apart
    (`TABS.gap`). Picked from four looks on a TABS chip (the owner: "go
    with tabs spaced"); PHOTO (a car of each kind beside its word), COUNT
    (each word's number of cars), the chip and `DealerTabs` are gone.
  - **Polish** (the owner: "these all look solid but see how you can
    improve them even more"), on every PC layout:
    - **The list's ends:** the panel's dusk over the tiles at an end it
      runs on past (`ShadeTop`, `ShadeFoot`, 0.45 of a tile, `PC.ends`),
      as MY CARS' strip has; the cut fourth row fades instead of ending on
      the panel's edge.
    - **A mouse drags the list** (MY CARS' rule): past 8 real px the press
      picks nothing.
    - **Keys** (as `Garage/Looks/Keys` has them for the garage and the
      menu): the arrows through the cars showing, a row up or down, each
      picked; 1, 2, 3 ALL, SEDAN, SUV; BACKSPACE BACK (not while a sheet is
      up). Bound over the car's keys and sunk.
    - **A dusk at the top** (`SkyShade`, `PC.sky`): the lower camera showed
      the ceiling's lit strips through DEALERSHIP and the cash.
    - **The picked car stays in sight after a filter:** its row is worked
      out from its place among the cars showing; the tiles' positions were
      still the old layout's (1 after 3 with the Kruzer 300 picked left the
      list at its top).
    Read in Studio: Right and Down three times picked the Kruzer 300 and
    scrolled to it; 2 showed the six sedans; 3 then 1 kept the Kruzer 300
    in sight; a 93 px drag on the Tahu scrolled to the top and kept the
    pick; BACKSPACE left, the keys unbound, the player list back.
  - **Your own cars, last and ticked** (the owner, 2026-12-16: "show the
    ones i already own but at the end of the menu just put a tick icon top
    right like in the drive shift menu same icons"). `Dealer.forSale`
    lists the cars for sale, then yours (`Car.owned`, `Status.owned`). On
    an owned car's tile, phones and PC alike: the drive menu's green tick
    at the top right (`UI/Components/Tick`, the drive menu's `ticked` now
    drawn through it), the drive word before it, and OWNED in the owned
    green where the price was, no coin (the owner: "instead of the money
    for owned cars write owned"; `state.owned`). Picked, the
    orange button reads DRIVE and takes you into it (`Dealer.drive`, which
    took rented cars only); RENT and TEST DRIVE are hidden. Read in Studio
    with the starter Kamri: last in ALL, ticked, DRIVE alone. DRIVE itself
    not pressed (it spawns the car).
  - Read in Studio at 1024 x 603: each layout built; a tile picked the car
    (name, stats, prices, the car); SUV showed the four SUVs; the wheel
    scrolled the list to its end; a long name came down to fit beside the
    stats. Not tried: BUY, RENT and TEST DRIVE (the same buttons as
    before), a wider screen, right to left.

- **The dealership: LINEUP alone, the rail along the whole foot** (the
  owner, 2026-12-10: "narrow to layout 2 - have the bottom scroll go the
  whole way area, then for the right panel, decrease the vertical height to
  be above the horizontal scroll. also polish and format everything in the
  UI and just make it look way nicer/better. move back button to top left
  for this one"). Drawn by `UI/Screens/DealerLot`:
  - **The top row:** DEALERSHIP beside Roblox's buttons, the ROOM and CARD
    chips; the cash in the corner. **BACK** stands at the screen's top left
    under Roblox's button (the owner, same day: "put top left like below
    the roblox logo area"; the dealership only, every other menu keeps it
    at the foot). It was first put in the top row before DEALERSHIP.
  - **The rail:** every car for sale on a panel of its own along the whole
    foot, margin to margin, scrolling sideways. A step taller the same day
    ("increase the height/ size of the bottom scroll menu by just a bit"):
    tiles 82-100 ref px tall on a phone (0.23 of the room's height; were
    72-88, 0.2), 112-146 on a PC (0.19; were 100-130, 0.17), then a step
    again after the lock-in (below): 88-106 at 0.245 and 118-154 at 0.2;
    1.75 wide for their height. As the screen opens the picked car's tile is scrolled to
    the rail's middle (after the canvas has its size: set before, it is
    clamped to 0). ALL / SEDAN / SUV stand on the rail's top edge at its
    left, picked in the sunset gradient. A tab tapped takes the highlight,
    the rail shows its kind, and where the picked car is not of that kind
    its first is picked (the card and the platform follow, with the tab's
    sound alone); the rail is then scrolled to the picked tile. See "Locked
    in" below: until then the highlight never left ALL.
  - **The tiles' highlights** (same day: "make sure the button heighlights
    work well"): the picked tile turns cream with dark words and grows to
    `Theme.pickScale` (1.06), both eased; on a PC an unpicked tile under the
    mouse lights a step (face toward the hairline colour, a gold edge, the
    tick sound; `Hover.watch`, so a wheel scroll under a still pointer moves
    it); a press sinks the tile about its middle (the body is held by its
    centre: the old UIScale on the button shrank it toward its top left), is
    let go anywhere, and a scroll of the rail lets go of any pressed tile, so
    a finger that drags the rail leaves none stuck small.
  - **The card: PLATE, the owner's pick of four formats** (same day: "for
    the right side pannel think of some more ways/formats for it", then
    "lock in card 2/4"), at the right between the top row and a gap over the
    rail: the name and chips on a cream nameplate (`Make.raiseBox`, dark
    words, dark chips), the two stats as tiles side by side (the word, the
    number large in gold, the ten pieces along the foot; 36-54 ref px tall
    on a phone), BUY over RENT and TEST DRIVE. No price row: BUY carries the
    price and says NEED ... MORE when short. Button words scale down to fit
    their button rather than spill. The other three were on a CARD chip
    (attribute `DealerCard`) until the pick and are removed (see "Locked
    in"): STACK (name, chips, a hairline, stat bars, a price row, the pair
    over BUY), FLOAT (a short card, the buttons standing free over the room)
    and WIDE (two columns over one button row).
  - **The tiles** (2026-12-10, "match the asthetics of the image drafted ones
    more"): straight raised tiles (`Make.raiseBox`, the garage's: a dark
    block over its lip, a hairline, the picture, the drive in the top corner,
    the name and the price with the coin along the foot; the picked one the
    light block's cream with dark words; a rental says RENTED in green).
  - The stat bars (TOP SPEED and DRIFT; ACCEL and GRIP dropped; 0 to 10, ten
    pieces from the primary's orange to its pink) are **display numbers**
    (`GarageConfig.dealer.stats`, guesses): every car shares the arcade drive.
  - The car stands in the middle of the room left of the card (`View.offset`),
    lifted by `GarageConfig.dealer.lift` over the rail and framed by
    `GarageConfig.dealer.framing`.
  - Removed the same day: GALLERY, COMPARE and GARAGE (round three's A, C, D,
    built that morning), the LAYOUT chip and the `DealerLayout` attribute,
    COMPARE's marks on the bars, GARAGE's stat card and top-row title.
  - Built in Play at 750x323 in touch metrics (the device emulator on), all
    four formats: no errors, every word fitting; the rail scrolls to the last
    car when opened on it; the picked tile at 1.06 and cream. At that short
    window FLOAT's bars first thinned to 11 ref px and PLATE's price touched
    BUY, so both dropped their price row. Hover not exercised (touch on).
    Not seen; not checked at 724x354 or in PC metrics.
  - **Reviewed 2026-12-10** (the owner, choosing between PLATE and FLOAT:
    "review my ui for the dealership page ... see if there is anything you
    can polish at all (including for the backdrop setting)"), measured in
    Play at 750x323, nothing captured. Three things changed:
    - **Hairlines one device pixel thick** (`hairline`): FLOAT's rule under
      the chips measured 0 px tall. A 1 ref px frame under a scale below 1
      can have both edges round to one pixel and is then not drawn. The rule
      and WIDE's divide are now sized in device pixels and scaled back (the
      rule 197x1, the divide 1x73 after).
    - **PLATE's gaps alike:** nameplate to tiles, tiles to BUY and BUY to the
      pair were 5, 5 and 7 px; now 5, 5 and 5. Where the card has air (a PC)
      BUY keeps `gap` over the pair and the tiles stand in the middle of the
      rest, as before.
    - **PLATE's left edge:** the stat tiles' words stood 2 px left of the
      name and chips; all three now start on one line (`PLATE_PAD`, x 540).

    Found sound and left: the card's top on BACK's (y 8), the rail's left on
    BACK's (x 9), the card's right on the cash's (x 738), 7 px between the
    card and the rail, every word fitting with the longest name (KROWN VIK
    FLEET at full size). The room (Atrium View): the car's body spans x
    120-445 and y 50-151, clear of BACK (to x 88), the card (from x 522) and
    the tabs (the platform's border ends at y 199, the tabs start at 200);
    nothing of the workshop behind the showroom's walls is in sight (34 of
    its parts project on screen, all behind a wall or the floor). Open: the
    tabs are 21 px tall on that phone (`Theme.minTarget` is 44); with PLATE
    or FLOAT a player short of cash reads NEED ... MORE on BUY and the price
    only on the rail's tile. The room's look itself (light, colour, the
    window's picture) cannot be judged without a capture. Golden View, PC
    metrics and 724x354 not checked.
  - **Locked in 2026-12-10** (the owner: "for dealership lock in card 2/4
    and room 1/2 although keep the other room stored in case for the
    future", then "for the scroll menu at the bottom - make sure the button
    hilighting works for when i select sedan suv etc"):
    - **The card is PLATE.** STACK, FLOAT and WIDE are removed with what
      only they used: the CARD chip, the `DealerCard` attribute, the stat
      rows, the price row, the hairlines (`hairline`, `rule`), the `price`,
      `stat`, `statGap` and `wide` metrics. They are last in commit cbe7dec.
    - **The room is the Atrium View** (`GarageThemes.DEALER`, as before).
      The ROOM chip, its string (`dealer.room`) and
      `GarageView.refreshDealerRoom` are removed. The Golden View is kept
      in `GarageThemes` (`bayGoldenView`, still in `DEALER_ROOMS` and under
      its spec): set the LocalPlayer attribute `DealerRoom` to
      `bayGoldenView` before the dealership opens to stand in it. To make
      it the room, set `GarageThemes.DEALER`.
    - **The top row** is DEALERSHIP and the cash alone.
    - **The tabs' highlight.** The screen's `onPick` filtered the rail and
      never moved the tab bar's block (`TabBar` leaves that to its caller),
      so ALL stayed lit whatever was tapped. And with a sedan picked, SUV
      left the rail with no picked tile (the picked car hidden, still on the
      card). Now the tab tapped takes the block and the white words, and a
      car of its kind is always the picked one. Measured in Play at 750x323
      with real taps (Krown Vik picked): SEDAN moves the block from x 17 to
      88, 7 tiles, the Krown Vik still picked; SUV to 159, 4 tiles, the
      first (Batrol) cream at 1.06 and on the card; a tap on Kruzer 300,
      then ALL: the block back at 17, 11 tiles, Kruzer 300 still picked and
      scrolled into the rail (its tile at x 599 of a rail ending at 732).
      The card measured as in the review (panel 522,8 216x210; gaps 5, 5,
      5). No errors. Not captured; PC metrics, 724x354 and Golden View not
      checked.
  - **After the lock-in, the same day** (the owner: "slighting increaase
    the size of the bottom scroll menu a bit and shift the right up pannel
    a tiny amout so that the top of it matches the heigh of the top of the
    left side back button"):
    - **The rail a step taller again:** `tile` 0.245 of the room's height,
      88-106 ref px on a phone (was 0.23, 82-100), 0.2, 118-154 on a PC
      (was 0.19, 112-146). At 750x323 the rail went from 87.8 to 92.8 px
      tall and a tile from 127.5x72.9 to 135.8x77.9; the tabs' top from
      200.4 to 195.5, 14 px under the platform's near edge (181).
    - **The card's top line level with BACK's top.** Both stood at the same
      y (10 ref px, 8.3 on screen), but the card's outline is drawn outside
      it (`UIStroke`, Outer, `Theme.stroke.hair`) and BACK has none, so the
      card's line stood a hairline over BACK's top. The card now starts
      that hairline lower (`cardTop`): its frame at 9.1, its line's top at
      8.3, BACK's top 8.3. The card is 247 ref px tall (was 254): the stat
      tiles took the difference (39.8 to 34.0 px), the three gaps still 5.
      Not captured; PC metrics not checked.
- **The dealership dressed as the other menus, with BUY, RENT and TEST
  DRIVE** (the owner, 2026-12-10: "work on the UI for the dealership - make
  sure it matches a) the cars needs etc with game context and b) the other
  UIs for the other pages. add a buy rent and test drive option"), drawn by
  `UI/Screens/DealerLot.luau`. The only look since the same day (the owner:
  "get rid of the old layouts for the dealership, keep only this new one u
  just made and the 2 room switch button"): `floor`, `inside` (with its
  cabin view and picture window), `list`, the LAYOUT chip, the `DealerLook`
  attribute and `UI/Screens/Dealer.luau` are gone, and so are
  `GarageView.setCabin` / `hasCabin` / `inCabin` and
  `GarageConfig.dealer.cabin`. The car stands on the showroom's platform as
  before (left of the panel, over the strip; since the four layouts above,
  wherever the layout leaves it room).
  - **Top:** DEALERSHIP bare in the top row beside Roblox's buttons (the
    daily case's), the cash in the corner; ROOM under the name (the two
    showrooms, 1/2 and 2/2).
  - **Panel:** the store's dusk panel (`Panel`) at the right: the car's
    name; chips for what it is in this game, its drive (which sets its drift
    modes) and SEDAN or SUV (by its weight: the four-by-fours are 2,200 kg
    and up); its price in gold with NEED 12,500 MORE in red when the cash is
    short (a reason, not a blurb); at its foot RENT 12,500 (light) and TEST
    DRIVE (dark) side by side over BUY 250,000, the one orange action, all
    raised and round as MY CARS' are. Rented, the chip RENTED 24:10 joins
    the drive's, and the pair read DRIVE and +30 MIN 12,500. A car tried in
    the last five minutes reads AGAIN IN 4:36, off.
  - **Foot:** BACK at the bottom left (`Chrome.back`, the light block), the
    cars for sale along the foot right of it (MY CARS' cards; a rented one
    says RENTED).
  - **Actions:** BUY and RENT behind the confirm sheet; TEST DRIVE at once.
    Each closes the view and seats you in the car. At a test drive's end the
    server takes the car back and the showroom opens on it again (attribute
    `TestDriveBack`). TUNING.md "Shop" for the prices and times; server
    `Rentals`, client `Borrowed` (the clocks, against the server's time).
  - **Checked** in Play in code, no capture: the screen built at 750 x 323
    (Studio's PC view: panel 248 x 218 clear of the strip, BACK level with
    the strip's foot). Not seen on the phone emulator or at 724 x 354; MY
    CARS' RENTED state not opened.
- **The dealership as a showroom** (history: its layouts F and J and the
  LAYOUT chip were removed on 2026-12-10, above; the room, the platform and
  the buying below still hold). (The owner, 2026-11-13, of ten concepts,
  with `dealer_F_turntable` and `dealer_J_inside` attached: "ok implement
  these 2 ontop of current dealership options"). The + card now opens a
  showroom where the car for sale stands in three dimensions on a turntable
  and is turned by dragging it; the list above stays as the third look. The
  LocalPlayer attribute `DealerLook` names the look and a LAYOUT chip on each
  walks them (`Dealer.LOOKS`): `floor` (F, the default), `inside` (J),
  `list`. Remove the chip and the losers when the owner picks.
  - **What it is.** The garage's own view opened as the dealership
    (`GarageView.visit(id, "dealer")`): the same turntable, drag, flick and
    idle turn, with a car you do not own built on this client alone
    (`staticCar`, as the garage shows a car you are not in). So going there
    is going to the garage, as CUSTOMIZE does: on foot you stand at its door
    when you leave; driving your own car it is parked there and you are put
    back in it. `client/Dealer.luau` is the garage panel's counterpart for
    that mode (it takes the screen, holds the pick, hands the screen back);
    `UI/Screens/Dealer.luau` drew it (since 2026-12-10 `DealerLot`).
  - **FLOOR painted (2026-11-18 to 2026-12-09, removed).** The floor look
    was enhance concept dealership_A painted from one fixed eye
    (`client/DealerRoom`, `GarageView.setFixedEye`): every car framed from
    8.6 m (30.8 studs) and fitted by narrowing the field of view. The owner,
    2026-12-09: "looks very low quality and pixelated with horrible lighting.
    just like you fixed the customization workshop do the same for the
    dealership car display". From that far the engine draws the car's
    farther levels of detail, the painting's 1024 px panels were stretched
    over a wall and the floor, and the car was lit flat; all of it is gone
    (DealerRoom, `setFixedEye`, `GarageConfig.dealer.room`). The car is
    framed by distance as in the garage.
  - **The room since round six, 2026-12-10: `GarageThemes.DEALER` (`bayGoldenAtrium`), a showroom built of parts at sundown** (client `Garage/GarageBay.luau`): the Atrium's layout (tall glass on the left, a walnut slat wall behind the car, the lounge on the side wall) in Golden Hour's colour and light (greige plaster over dark walnut, brass, a dark polished floor, amber cove lines), with `bayGolden`, Golden Hour polished (drapes, a sunset over dunes and palms, the sun's path on the floor, brass inlaid joints, sconces, floor lamps), on the ROOM chip; since round seven only `bayAtriumView` (now `DEALER`) and `bayGoldenView` (1/2, 2/2, attribute `DealerRoom`; the owner: "narrow it down to 3 adn 4"): the same two with a photograph of the desert at sundown in the glass (the owner: "really improve the backdrop in the windows big time"), Golden View on the Golden Atrium's floor and roof. The turntable is a platform: polished dark stone plate, brass rim, an amber light line at its foot, a dark stone border, the gold line on the plate (TUNING.md "The platform"). Before them (round five) the owner had picked round four's daylight showroom out of twelve rooms and asked for variations in its direction, the rest removed; then took room 3's light and colour with room 2's layout, and a polished room 3. The removed rooms' concept images stay in `assets/generated/ui/dealer_room/`. Forced while the dealership is open (`GarageInterior.force`), not one of the garage's looks. TUNING.md "The showrooms". Checked in Play in code; not yet seen.
  - **The glass showroom (2026-11-13 to 12-09, unused since).** `GarageThemes.themes.showroom` (kind `showroom`,
    `GarageInterior.buildShowroom`), forced while the dealership is open
    whatever the player's garage look is (`GarageInterior.force`) and never
    offered among the garage's looks: glass for the left and back walls with
    a desert at dusk painted behind each (two generated paintings, each cut
    in two tiles; `assets/generated/ui/showroom/`), a dark polished floor, a
    row of pendants, the turntable ringed in gold. Its light is Sundown's
    real sun with more ambient. The left painting is mirrored so its sun
    stands at the picture's left edge as the concepts have it; the real sun
    is about 50 degrees further forward, which keeps the car's seen side lit.
  - **F, `floor` (removed 2026-12-10).** A slanted pane on the right (it runs off the screen's
    edge, as drawn): name, drive, price, BUY. The cars for sale in a strip
    under it. The car left of centre (`GarageConfig.dealer.offset`).
  - **J, `inside` (removed 2026-12-10).** A tall pane: OUTSIDE and INSIDE, a picture window, the
    name, the price, BUY; the strip under the car. INSIDE puts the eye at
    the driver's (`CarCockpits`, as the DRIVER camera does; through the
    view's short fade), the glass cleared, the car still turning so the
    showroom passes the windscreen. The window shows the other of the two
    views: a copy of the turntable car in a ViewportFrame with the desert's
    painting behind it (`Dealer.luau` `WINDOW`). A car with no cockpit entry
    shows neither tabs nor window.
  - **No arc.** The gold line under the car that followed the turntable's
    near rim (`GarageView.rim`, 2026-11-13 to 2026-12-10) was removed with
    its helper (the owner: "that thin gold kind of rotating half circle
    ring"). A drag on the car turns it.
  - **Buying.** BUY is the one orange action, behind the same confirm sheet
    (`Modal.buy`), and the server decides (`ShopAction` "buyCar"). A car
    bought is driven: the view closes and the car is asked for, as the list
    does. The title's way back closes the view and opens MY CARS again.
  - **Run on the emulated phone 2026-11-13**, from a drive: + card to F;
    picking a car (the turntable's car changes); the confirm sheet; a buy in
    Studio's test store (2,000,000 to 1,880,000, seated in the Kruzer 80);
    LAYOUT to J; INSIDE and back; LAYOUT to the list and the list's chip
    back to the showroom; the way back to MY CARS. Not run: on foot, a PC
    window, a failed buy, a car without a cockpit, Reduce Motion. Once the
    look moved on without a tap on its chip; a single tap afterwards moved
    it once, and the chip now rests 0.4 s after each rebuild. Captures:
    `assets/generated/ui/refs/current/emu/dealer_*.jpg`.
  - **Departures from the concepts.** The game's cars and its showroom, not
    the paintings'; the pane's lean is the game's. OUTSIDE and INSIDE have
    no Arabic. (No SELECTED at first; it is there since 2026-11-17, below.)
  - **Toward 1:1 with F, the room and its light (2026-11-17;** the owner,
    beside F's concept: "why does it looks so so bad? ... keep going and
    trying differnt things until its 1:1 including the lighting - create
    physical assets, tune lighting, generate images etc"). Measured by
    region on the emulated phone against `dealer_F_turntable`:

    | Region | Before | Now | Concept |
    |---|---|---|---|
    | The car's flank (shaded side) | 222/174/120, flat | 136/125/119, shaded | 180/160/149 |
    | Floor | 30/13/9 | 55/41/46 | 54/47/43 |
    | Sky through the glass | 77/50/73, a smear | 173/146/100, sharp | bright gold |
    | Turntable top | 16/6/6 | 59/45/39 | 140/120/114 |

    What was wrong, and what was done:
    - **The desert was a smear.** One SurfaceGui across a 50 m wall is drawn
      at a resolution of its own, whatever the picture; and the garage's
      depth of field softened it again. Each wall is now a grid of cards,
      four by two, one 792 x 672 tile each (GarageInterior's `painting`,
      GarageThemes' `Painting`), and the showroom has no depth of field.
    - **The view was dusk violet behind the car.** New paintings
      (`showroom_art2_jobs.json`, `assets/generated/ui/showroom/outside2_*`):
      bright gold, the low sun in the left wall near the corner.
    - **The car was one flat orange-white.** A half-grey ambient, the
      world's outdoor ambient (a glass room is open to the sky), Sundown's
      soft panel at the eye, its two door lights on the flank and its warm
      grade. Now the showroom has its own sun behind the car through the
      back-left glass, 12 degrees up (lat 66, 16.88 h), paler, no lights of
      its own, a lower neutral ambient and outdoor ambient (`env.
      outdoorAmbient`, new, put back on leaving) and a near-neutral grade:
      the roof and edges in the sun, grey shaded sides, the rear in shadow.
    - **The floor was one dark field.** ShadowMap reflects only the sky, so
      each glass wall lays its reflection on the floor: the painting upside
      down, blurred and fading into the room (`tools/concepts/reflect.swift`,
      `gl.reflect`), 3.4 m deep.
    - **The turntable was black in a black moat with a thick orange band.**
      No moat; the rim under its edge dark; the top a steel grey with a thin
      gold inlay a hand in from the edge (`gl.inlay`); the pendants over the
      car at 0.12, from 0.3 (a hotspot on the disc).
    - **The picked card** in the strip is the light block with SELECTED, as
      F draws it (CarCard's `invert`; the car menu keeps its look).
    Seen on the emulated phone, the Batrol turning. Not yet like F: the
    paint has no reflections (SmoothPlastic white), the disc does not stand
    proud of the floor, the pendants are smaller than F's domes, and the
    left painting is drawn flatter than the back one. Captures:
    `emu/dealer2_before.jpg`, `dealer2_floor_front.jpg`, `dealer2_floor_rear.jpg`.
- **Three looks with the game behind** (the owner, 2026-11-13, of the painted
  road: "this looks great, can you make a couple layout variants of it now
  where the background is like not fully that overlaid image but the game
  background"). The same attribute picks them, and a LAYOUT chip in the far
  corner under the top row walks them all (the painted road was the default
  until the owner's pick of 2026-11-20; remove the chip and the losers once
  that pick is settled). They
  are `LOOKS` in `Screens/Cars.luau`:

  | `CarsLook` | What it is | Dim / blur of the game |
  |---|---|---|
  | (settled, 2026-12-11) | **one layout, no attribute**: see "MY CARS settled" below | 0.82 / 4 |

  The rows below are history: none of them is drawn any more, and their
  code is deleted.

  | `ribbon` | `low` with its bar painted as a ribbon of sunset: the owner's pick of 2026-11-20 (below), the default until 2026-12-10 | 0.82 / 4 |
  | `road` | the painted road across the whole screen (the default until 2026-11-20) | 0.05 / 16 |
  | `open` | the same layout, no painting | 0.78 / 5 |
  | `side` | the pane at 58% of the width at the near side, the filters out on the game level with the actions | 0.78 / 5 |
  | `low` | no pane or turntable: one glass bar on the cards, the car standing on its near end, its name and chips beside it, CUSTOMIZE and the action at its far end, the filters over that | 0.82 / 4 |

  **Layout 6 narrowed down, 2026-12-10.** The owner, of the twelve on the
  chip: "ok lets just go with layout 6, narrow it down to that. but them make
  some variations of 6 itself. try to see if you can make it a little less
  wide as a whole, remove the "owned" word and try find different places for
  the star. then highlight the dealership button make it a little bigger and
  orange like the other select buttons". Layout 6 was `corner`. `LOOKS` is
  now its four variations (`size`, `star`); `Screens/CarsShowroom.luau` is
  deleted; the other looks' drawing is still in `Cars.build`, unreached,
  until one variation is settled (then it and the chip go).
  - **Less wide:** the bar, the filters and the cards are children of `Body`,
    laid out for the whole room and drawn through a UIScale (`size`: 0.88,
    0.78) standing on the middle of the foot. The cards keep to the body and
    leave at its sides, not the screen's. Everything in it is smaller by the
    same share, tap targets too.
  - **OWNED:** the chip beside the drive's says IN USE or a price; a car you
    own and are not in says nothing. Its card keeps the green tick.
  - **The star** (`star`): `name`, bare after the name's last letter (its
    room comes off the name's); `chip`, as it was; `action`, a dark raised
    block with a gold star (`Theme.raised.blockGold`) before CUSTOMIZE.
  - **DEALERSHIP:** `kind = "primary"` (the action's orange, a second orange
    on the screen by the owner's word), 196 x 46 ref px on a phone with its
    lift (was 172 x 40), 228 x 44 on a PC (was 200 x 36).
  - Read in the phone emulator (750 x 381, real px; one car owned, in it):

    | | before | `corner` (0.88) | `cornerSmall` (0.78) |
    |---|---|---|---|
    | bar | about 730 wide | 642 x 52 | 569 x 46 |
    | actions | | 115 x 34 each | 102 x 30 |
    | filters | | 193 x 29 | 171 x 25 |
    | a card | | 133 x 72 | 118 x 64 |
    | DEALERSHIP | 143 x 33 | 162 x 34 (face) | the same |
    | star | chip 24 x 17 | 29 x 29 after KAMRI; block 42 x 34 (`cornerAction`) | 25 x 25 |

    Not tried: a tap on anything, a starred car, a car owned and not in use,
    a long name, several cards and scrolling, a PC, right to left.

  **Option 3 and DEALERSHIP's places, 2026-12-10.** Of those four the owner:
  "option 3. now just move it a tiny bit higher and put the back button top
  right under rolox logo - same as in dealership page. then dealership button
  find some different places to put it on that side. like aboce drive maybe
  or what. also add the same color option wheel for that gradient button as
  in the store page currently". This replaces the variations listed above
  (`cornerChip`, `cornerAction`, `cornerSmall` and the `star` field are gone;
  the star is always the block, the size 0.88).
  - **Higher:** `RAISE = 10` ref px between the body and the screen's foot
    (8 real px in the emulator: the bar's top from 175 to 167).
  - **BACK and the name:** as `DealerLot` has them. MY CARS is plain words in
    the top row beside Roblox's buttons (24 px on a phone, 30 on a PC) and
    BACK is `Chrome.back` at the top left under Roblox's button (9,8 79 x 34
    real px, the dealership's own spot). `Chrome.title` is no longer used
    here. Both stay on the left in every language; so do DEALERSHIP's corner
    and LAYOUT on the right.
  - **DEALERSHIP's places** (`dealer`), measured in the emulator, 161 x 34
    in each (on the bar it is made 1 / 0.88 larger, since the bar's scale
    draws it smaller):

    | `CarsLook` | `dealer` | Where | At (real px) |
    |---|---|---|---|
    | `corner` | `corner` | far corner under the cash, LAYOUT beside it | 577,14 |
    | `cornerAbove` | `above` | over the bar's far end (over DRIVE); the filters at the bar's near end (53,132) | 533,126 |
    | `cornerStack` | `stack` | on top of the filters, which stay over the far end | 533,91 |
    | `cornerMid` | `mid` | the room's far side, halfway between the cash and the filters | 577,53 |

    The + card stays last in the row in all four.
  - **COLOR:** the store's chip (`Fade`, attribute `StoreFade`, nine colours)
    in the top row left of the cash (482,-37 112 x 26; the cash starts at
    606), beside LAYOUT where there is no top row. DRIVE THIS and DEALERSHIP
    are `fade = true`, so they wear it; it is the same attribute the store
    reads, so a colour picked here shows there too.
  - Not tried: a tap on anything (BACK, COLOR, DEALERSHIP, the star), a PC,
    right to left.

  **DEALERSHIP's places, third round, 2026-12-10.** The owner: "have the
  color button only apply to the dealership button keep the drive button the
  same colr as before. also switch drive this to drive. then find again
  better places to put the dealership button. option 3/4 but just higher
  could work maybe. also for all increase the size of it a little and make
  like a subtle glow around it". This replaces the table of places above
  (`cornerAbove` and `above` are gone).
  - **COLOR** changes DEALERSHIP and its glow alone; the action is the
    theme's orange again (`fade` off). Read with `StoreFade = pink`:
    DEALERSHIP's face f8609a, the action's ffa858.
  - **DRIVE:** the action's word for a car you own and are not in
    (`Menu/Cars.luau`; `action.drive` in Strings.csv still says DRIVE THIS
    for the screens that read it).
  - **Bigger:** 216 x 50 ref px on a phone with its lift (was 196 x 46),
    248 x 48 on a PC (was 228 x 44); 178 x 38 real px in the emulator (was
    161 x 34).
  - **The glow:** `Make.art.glow` behind the button in the colour it wears
    (`Fade.now().top`), 1.4 of its width and 2.6 of its height, 0.55
    see-through (`DEALER`); 250 x 107 real px. Still, no pulse. Its strength
    is the builder's number, unseen.
  - **Places** (`dealer`), real px in the emulator:

    | `CarsLook` | `dealer` | Where | At |
    |---|---|---|---|
    | unset, `cornerStack` | `stack` | over the filters at the bar's far end, 19 px clear of them (`DEALER.step`; it stood 7 px over them) | 516,76 |
    | `cornerMid` | `mid` | the room's far side, halfway from the top row to the filters | 560,51 |
    | `corner` | `corner` | the far corner under the cash, LAYOUT beside it | 560,14 |
    | `cornerTop` | `top` | the middle of the room under the top row | 284,14 |

  - Not tried: a tap on anything, a PC, right to left.

  **MY CARS settled, 2026-12-11.** The owner, of the four places: "ok layout
  1 color gold". `Screens/Cars.luau` now draws that one arrangement and
  nothing else (912 lines, was 1,556): the ribbon's bar with the car, name,
  chips, star block, CUSTOMIZE and the action; the filters over its far end;
  DEALERSHIP a step over them; the cards along the foot; MY CARS in the top
  row and BACK under Roblox's button.
  - **DEALERSHIP** is fixed at the store's "gold" (`Fade.named("gold")`:
    ffcf4d to ff8b2c, its glow ffcf4d), whatever `StoreFade` says. The
    action stays the theme's orange.
  - **Gone:** the LAYOUT chip and the COLOR chip on this screen; `LOOKS`,
    `Cars.look()` (Menu/Cars reads `Cars.backdrop`) and every look's code
    that was not picked (the painted road, the glass pane and turntable,
    `open`, `side`, `low` without its painting, the rail looks, the + card's
    other places, the star's other places). `CarsLook` now means one thing:
    `"stage"` still brings back the menu before the overhaul's
    (`Screens/CarsStage.luau`). `Make.art.carsPlate*` and `carsTurntable`
    are unused by this screen.
  - The store's own COLOR chip and `StoreFade` are untouched: that pick is
    still open.
  - Read in the phone emulator after the rewrite, the same as before it
    (real px): bar 53,167 642 x 52; star 419,177 42 x 34; CUSTOMIZE and the
    action 115 x 34; filters 501,132 193 x 29; DEALERSHIP 516,76 178 x 37;
    BACK 9,8 79 x 34; a card 133 x 72. Not tried: a tap on anything, a PC,
    right to left, several cards and scrolling.

  **The strip shows it scrolls, 2026-12-16.** The owner: "make it obvious
  that you can scroll if there are more cars, put the shadow on the corner
  edge and also maybe a scroll thing", then "also make the scroll menu mouse
  draggable". In `Screens/Cars.luau` (`ENDS`), only while the cards run past
  the strip:
  - **End shadows:** dusk (`Theme.color.ground`) over the cards at each end
    the strip runs on past, 0.7 of a card wide, 0.45 see-through halfway,
    0.2 at the very end (solid left a hard slab over the road). They fade in
    and out as the end is reached (`Theme.motion.fade`). `reveal` keeps the
    picked card clear of them.
  - **The bar:** a 6 px track under the cards (85% see-through, the text
    colour), its thumb as wide as the share in sight (20% see-through). A
    mouse or a finger takes it by a 28 px band: the thumb comes under the
    pointer and follows it.
  - **Mouse drag:** a left-button drag on the cards scrolls them, as a
    finger already did. The menu's taps let go of a card once the pointer
    travels (`TAP_SLOP_PX`), so a drag does not pick one.
  - The strip, its shadows and its bar sit in `StripBox` and arrive as one.
  - Read in Studio at 1024 x 603 with eight test cards added in Play (a fresh
    profile owns one car, so the strip has two cards and shows neither):
    canvas 1428 against a 900 window; a 400 px drag moved it 392; a click at
    the bar's start went to 0, a drag to its end to 527 (the end); the
    shadows showed at the right end only at the start, both midway, the left
    only at the end. With two cards the bar and shadows stay hidden. Not
    tried: a phone, right to left.

  **The + card, settled 2026-12-11; the cards' backdrop still open.** The
  owner asked for other backdrops for the car cards ("subtle/light") and a
  different + card without text. Two rounds were built in game on chips
  (CARD, PLUS, ICON; commits 4fa2148 and fe7a022). Their verdict:
  - The + card: "plus 4 , icon 4". No pane and no words: a sand-gold
    outline (30% see-through) on a card about as wide as it is tall (82 x 72
    on the phone where the cars' are 133 x 72; `CarCard.plusWidth`), the +
    two round-ended bars, 26 px across and 5 thick, its upright leaning
    13.2 degrees as the card's sides do (`PLUS` in CarCard). The other seven
    cards and five icons are deleted.
  - The backdrops: the first four (glass, frost, spot, horizon) "suck and
    are too simple"; the five built scenes after them (sunset, stage,
    livery, window, hatch) "sitll all suck". All nine are deleted and the
    backdrops themselves are gone. The owner asked for concepts on a page
    instead, "like a constant design": read as one treatment every card
    wears, not a scene per card. Ten were drawn in HTML (the artifact
    "MY CARS: card backdrop concepts").
  - Of the ten: "do 8 3 2 in game" (halftone dots, a sunset underline, a
    light pool, on a CARD chip: commit 8fe5ec7), then the pool kept. The
    chip, `CarsCard`, the other two and the dots' picture are deleted.
  - **The backdrop, settled 2026-12-11: the light pool** (`pool` on
    CarCard, numbers in `POOL`). The pane is the ground's colour, 6%
    see-through (the panel's when picked, in the gold outline as before).
    Behind the car a soft light (`Make.art.glow` in the line's violet, 25%
    see-through, 138 x 87 on the phone's 133 x 72 card, cut at the card's
    top and foot by a plain frame; a step toward cream when picked), under
    it a black shadow (`Make.art.spot`, 45%, 79 x 14). The old menu
    (`stage`) keeps the dusk wash.
  - Lessons kept from the builds: nothing in a card can be cut to its
    slanted shape, so a part must keep inside the sides itself; leaning
    stripes can be one `UIGradient` turned 13.2 degrees on a plain frame
    (the slanted picture's nine-slice needs 0.6 of its height across); a
    1 px line under the menu's scale measured 0 px high on the phone.

  **MY CARS as a showroom, 2026-12-10.** After the three ribbon layouts
  below ("i didnt mean just vary what i had already") and four rounds of
  drawn layouts, the owner pointed at the car menu the game had on branch
  ui-polish (SHOWROOM on a phone): "implement this one but just have the
  buttons colors asthetic etc match the rest of my game currently also remove
  the stat bars". It is `showroom`, first in `LOOKS`, so an unset `CarsLook`
  draws it and the chip reads `1/9`. The other eight stay on the chip until
  the owner has seen it in the game; then remove them and the chip.
  - **Near panel** (36% of the room between the margins, 270 to 460 px): the
    name, the drive word's chip and the star in a dark box along the top; the
    painted car in a dark box, with IN USE / OWNED on a chip in the box's top
    near corner and CUSTOMIZE (light, raised) in its far foot corner; the one
    action (primary, raised) across the panel's foot. No weight or length.
  - **Far panel:** the filters at the near end of its top row, DEALERSHIP
    raised in gold (`Theme.raised.gold`) at the far end where that menu had
    its search box, the LAYOUT chip after it; under them the cars on
    `CarCard`s with the dusk wash, two across on a phone and three on a PC,
    scrolling down. The + card is not drawn: the gold button is the way in.
  - Read in the phone emulator (750 x 381, scale 0.83, real px): panels 262
    and 460 wide, 311 tall; the car 221 x 108 in a box 245 x 203, clear of the
    chip above it and of CUSTOMIZE (122 x 29) below; the action 245 x 41;
    filters 48 x 33 each; DEALERSHIP 142 x 29; a card 230 wide. Seen with one
    car only (Studio's new profile): the grid's rows and its scrolling are
    not yet tried with more, and nothing has been seen on a PC.

  **The showroom's versions, 2026-12-10.** Of that first build the owner
  said "looks not bad just a) reduce the size, b make the shapes different";
  of four drawings that leaned and cut the panels, "no not leaning your doing
  too much just have it be like the same shape and all as the concept green
  one just a bit softer with the raised buttons etc - implement some versions
  in game"; and of those, "size wise make it like settings kind of not too
  big not too small but proportionate. back button elsewhere (top left or
  bottom)". So `CarsShowroom.versions`, each a `CarsLook` id, first to fourth
  on the LAYOUT chip (`1/12` to `4/12`; the ribbon's eight follow):

  | `CarsLook` | What differs |
  |---|---|
  | unset, `showroom` | the picture's shapes: panel corners 14, card and box 10, plain dark cards, two across |
  | `showroomSoft` | rounder (22, 16, 16), the panels see-through (`Panel` glass), the cards' tops washed with the sunset's rose |
  | `showroomSmall` | everything drawn a step smaller (zoom 0.86 against 0.92), three cards across, corners 18 and 12 |
  | `showroomWide` | the first build: the whole room, the strip's slanted `CarCard`s, BACK in the top row |

  - **The card** in the first three is the picture's (`plainCard` in
    `CarsShowroom`, CarCard's interface): an upright rounded block, the name
    in its top near corner, a starred car's star in the far one, the car in
    the middle a little to the far side, the drive word on an outlined pill
    in the far foot corner, IN USE with its tick (or a price with the coin)
    in the near one. The picked card stands in a 2 px gold outline.
  - **Placed as Settings is** on a phone (`place = "settings"`): the panels
    run from the store's tabs' top to its page's foot (`Store.place`,
    `Store.tabsTop`, `Store.backLine`), about the room's middle, their near
    edge 14 px past BACK; BACK is `Chrome.back`, the light raised block at the
    bottom left, on the same spot as on the store and Settings; the screen's
    name (MY CARS and its Arabic, 24 px) is in the top row where BACK was.
    A PC, and a phone with no top bar, keep the whole room and BACK in the
    top row. The filters are 48 wide there (58 elsewhere), so DEALERSHIP
    keeps its words while the LAYOUT chip stands beside it.
  - Read in the phone emulator (750 x 381, real px), `showroom`: panels 205
    and 336 wide, 262 tall, from x 100 to 648 (BACK ends at 88); the car's
    box 190 x 163, the action 190 x 38, CUSTOMIZE 95 x 27, a filter 30 tall,
    a card 154 x 71. `showroomSmall`: panels 196 and 345, a card 104 x 56,
    the action 182 x 35. With the filters at 58 DEALERSHIP was 73 px wide
    and its words touched its sides; at 48 it has about 111, not read again
    in the game. One car owned: rows and scrolling still untried.

  **Three more on the ribbon, 2026-12-10** (the owner: "i like layout 1/5 the
  most but im not sure the overall layout is right. i want the users cars to
  be easily acecessable and the functinoalituy to be the same but also - i
  want the dealership option to be highlighted elsewhere also ... could you
  design some options that fit my asthetic overall while being functional").
  Each is the ribbon's own bar, cards, filters and actions placed again, with
  the way to the dealership in a place of its own. They are second to fourth
  on the LAYOUT chip (then 1/8 to 8/8: ribbon, corner, lineup, shelf, road,
  open, side, low; now 2/9 to 9/9 behind `showroom`), all at the ribbon's dim and blur. Awaiting the pick; then
  the chip and the others go.

  | `CarsLook` | What it is | The dealership |
  |---|---|---|
  | `corner` | the ribbon as it is | a dark raised block with gold words (`Theme.raised.blockGold`) in the far corner under the cash, LAYOUT beside it; the + card stays last in the strip |
  | `lineup` | the dealership's arrangement: the cards smaller (0.22 of the room's height, 76-110 ref px on a phone, 104-160 on a PC, 1.6 wide) on a `Panel` along the whole foot, the filters on its top edge at the near side, the bar on them | a block raised in sand gold (`Theme.raised.gold`) on the panel's top edge at the far side, in place of the + card |
  | `shelf` | `lineup` with the cards in rows on the panel (0.205 of the room's height; as many across as fit, widened to fill; two rows where one does not hold the cars, more scroll down; the upper row stands the slant's run to the side, so a column shares one slanted line) | the + card as tall as the rows, in the picked card's gold outline, fixed at the panel's far end, in place of the + card in the list |

  The numbers are `RAIL` and the metrics' `railMin`, `railMax` and `dealerW`
  in `Screens/Cars.luau`. Measured in Play at 750x323 (screen px), by
  position, not captured:

  | | ribbon | corner | lineup | shelf, 9 cars |
  |---|---|---|---|---|
  | The bar | 156-215 | 156-215 | 126-186 | 61-121 |
  | The filters | right, 116-149 | right, 116-149 | left, 192-225 | left, 128-161 |
  | The cards | 152x83, 5 in sight | 152x83, 5 | 111x70, 7 | 120x65, 5 and 4 in two rows: all 9 |
  | DEALERSHIP | + card, last (off screen with 9 cars) | 143x33 at 597,12 and the + card | 143x33 at 592,192 | 124x134 at 610,171 |

  With one car (a new player's) `shelf` is one row and reads as `lineup`
  with the fixed card. Real taps: a card in the second row picks its car;
  each look's DEALERSHIP opens the dealership and BACK returns to MY CARS.
  Not checked: PC metrics, 724x354, a right-to-left language, the arrow keys
  in rows, and more than two rows (needs 11 cars on a narrow phone).

  The dim is Menu's, in the theme's ground (`Menu/Cars` sets the page's
  `dim` and `blur` from the look and builds the screen again when the
  attribute changes). At 0.5 / 8, tried first, the sunset went grey. Over the
  game the pane is nearer solid (`GLASS.worldPane` 0.06 to 0.12 at its foot,
  against 0.14 to 0.34 on the painting): the player's own car, which the
  camera keeps in the middle of the screen, showed through it in the picked
  car's place. That car is the cost of these looks: it stands behind the
  pane in `open`, half out from under it in `side`, and over the bar in
  `low`. A fourth look, the layout with the pane taken away, was dropped
  unseen by the owner: the painted car hung in the air over the real one.
  Seen in the emulator only, each with an owned and an unowned car, `low`
  right-to-left as well; captures `built_cars_open.jpg`, `_side`, `_low`
  beside the others.
- **The bar as a ribbon of sunset (2026-11-20).** The owner, of `open` and
  `low`: "i like these 2 the most ... try to generate more variations but make
  them a bit more alive"; then, of concept `screens/mycars/
  mycars_h_bar_panorama`: "implement this one ... but remove the the images
  for the smaller boxes. but something else". It is the look `ribbon`, first
  in `LOOKS`, so an unset `CarsLook` draws it and the chip reads `1/5`
  (`emu/built_cars_ribbon.jpg`):
  - *The bar* is `low`'s, nearly solid (`RIBBON.pane`), with a painting on
    its near end (`Make.art.carsRibbon`, 1024 x 146: a low sun, dunes and two
    palms, generated without car or words and cut to the bar's slant on its
    near side by `tools/concepts/ribbon.swift`). The painting stands at the
    bar's height and fades into the bar's dark over its last 0.22
    (`RIBBON.fade`, a UIGradient), so the two actions stand on plain dark and
    one picture serves a bar of any length; on a bar shorter than the picture
    its near part shows, uncut (`ImageRectSize`). The bar's outline is gold.
  - *The car* is 3.3 bar heights wide (`RIBBON.car`; `low`'s is 3.0).
  - *The cards carry no picture of their own.* Where the concept gave each a
    sunset painting, `CarCard`'s `dusk` washes the pane with the painting's
    sky by a gradient: its orange at the top, its rose by 0.3 of the way
    down, the pane's own colour from 0.68 (`DUSK`), so the name stays on
    plain dark. The + card stays plain. (This is my reading of "something
    else": no picture, the same dusk.)
  - *Right to left* the car is at the bar's other end, which the picture is
    not cut for: the bar stays glass there, as `low`.
  - *Measured on the emulated phone (733 x 391):* the bar 712 x 61, the
    painting 430 x 61, the car's room 202 wide, CUSTOMIZE and the action
    135 x 40 (as in `low`), a card 149 x 85, the filters 34 tall.
  - *Not checked:* a second owned car and a long name over the palms, an
    unowned car, the dealership's list (which draws through this screen, so
    its cards are washed too), a narrow phone, a PC's window, right to left.
- Seen only in Studio's phone emulator (851 x 391) as of 2026-11-12: not on a
  PC's window, not right-to-left on a real phone.
- Measured in Studio as the owner's phone (724 x 354 under the top bar): the
  hero 703 x 221, the strip's cards 150 x 102 with four and a half in sight,
  CUSTOMIZE and the action 150 x 42, a filter 55 x 34 (real pixels: the
  screen is drawn at 0.86 of its reference there).

**The driving HUD** (`HudLab` version SUNSET: `SunsetHud`, `SunsetControls`,
`SunsetTop`; the top row is `TopBar`; the daily case's bubble `StoreBubble`) is built from
the pieces the owner picked off the HUD concepts on 2026-11-12, one crop each
(`assets/generated/ui/hud/`):
- **Controls** ("i like how sleak the controls are here, not obstrucing
  anything"): layout D's places and behaviour, drawn with no bodies. The
  arrows are bare chevrons, the pedals flat plates the road shows through
  (their holes are holes), HAND and the NATL pair their icons alone. At rest
  a pale wash (`K.rest`, `K.plateRest`); under a thumb they fill in; lit
  (HAND held, the side the car is up on) sand gold. The art is drawn, not
  generated (`tools/concepts/hud_art.swift`). HAND sits `K.handDrop` (0.03
  of the height, 11 px on a phone) under NATL's line, and a second HAND
  (`HandStill`) stands in the right NATL's place over the right arrow while
  the car is under `K.handStillKmh` (8 km/h) or a thumb holds it: one lever,
  either thumb, both light (the owner, 2026-12-11).
  Since 2026-12-15 the NATL pair shows on the kit car too (HAJWALA): client
  `KitNatl` runs natl there and `KitHud` no longer sends `natlOff` while it
  does (TUNING.md "Natl on Takhmees and Hajwala").
- **Speed** ("this kind of positioned/shaped speedometer"): a shallow arc of
  ticks at the bottom middle and under its crown KM/H, the speed, a hairline,
  the gear. The ticks are the revs: lit up to the engine's, a taller gold
  tick at the edge, the redline's four in the accent. On a phone the arc
  takes the room the thumbs' controls leave and narrows on a squarer screen
  (`K.arcWidth`, `K.arcMin`). A PC's stands in the bottom right corner
  (`K.arcWidthDesk`): at the bottom middle its readout sat on the key guide,
  and the owner wanted a PC's dial on the right (2026-10-14).
  The owner then asked for two more to compare (2026-11-12: "do one with the
  odometer like this ... and one like this", two crops): `SunsetSpeedos`
  holds all three, picked in Settings' SPEEDOMETER row (attribute
  `HudSpeedo`). BARS, the one a player gets: a half ring of thick bars over
  the pedals on the right, the speed large inside it, the gear on a light
  slanted chip. DIAL: a small round dial at the bottom middle, cut by the
  screen's foot, a needle for the revs, the gear in a ring at its hub, the
  speed beside it with its empty places dimmed. ARC: the first.
  Since 2026-12-08 the row holds five half-dials at the bottom middle instead
  (the owner's own round; a sixth, AMG, deleted by them that day): RING,
  GLOW, ARCH, BARS, BLADE, ids `lfa` / `optitron` / `gt3` / `forza` /
  `blade`; the right-side BARS is in `BarsSpeedoBackup`. The same day's
  polish ("fix text, funcitionality for shifts(visually) and make them just
  look better"):
  - The scale ends at 7, red from 6 (it was 9, GLOW's face 8). The engine
    stops at 6,800 rpm and shifts at 6,400, so no needle had ever reached the
    red: flat out it stood at 76% of the sweep, now 97%, the shift at 91%.
  - The gear, and the ring / red zone / lamps / bars, heat toward the shift;
    the gear rolls up or down to the next. On the limiter the needle
    trembles; nothing blinks (a held drift sits there). Timings: `K`.
  - Numerals are live text over the needle. Faces are drawn at 1024 by
    `tools/concepts/half_dials.py`; its pivots and radii match the specs.
  - **RING is the owner's pick** (2026-12-08), to be made less distracting.
    Its face is three pictures (`ring_glass`, `ring_track`, `ring_marks`), so
    each part fades by itself: `SunsetSpeedos`' LOOKS, `HudSpeedoLook` FULL /
    SOFT (their pick, the default) / CLEAR (no glass) / LINE (arc, speed and
    gear only) / AUTO (FULL parked, SOFT driving, nearly gone in a slide).
    `HudSpeedoOpacity` (0-1) goes over any of them; `HudSpeedoCalm` keeps the
    arc cream, the gear tile alone heating up.
  - The dial's test switches are gone. `HudOdoRev` = true runs the car's own
    ratios while parked (`SunsetSpeedos.demo`). The drift score's went
    the same day and came back the same day, with the cash's ("for the point /
    money counter add the options back and create more - these kind of suck.
    put the variation panel on the left though"): **a panel right of the left
    menu's buttons while driving** (`ScoreSwitch`; `HudScoreHideSwitch` hides
    it). POINTS walks the eight scores (`HudScoreStyle`), CASH 15 looks
    (`CashLook`), then where the score stands (`HudScorePos` top / below /
    side) and DEMO, a drift played while parked. Ten more scores with shapes
    of their own (a second pill, a ring, an odometer...) and their SETs were
    built that day (e2dad7a) and dropped that evening: "bring back the older
    point counters and remove the new ones u added". SPLIT is the default
    until one is picked; then delete the panel. **Picked 2026-12-09** ("points:
    option 2/8, cash: option 1, beside cash"): the score is GOLD (the
    default now), the cash the pill (`CashLook`'s first, already the default),
    the score beside the cash (`HudScorePos` "top", already the default). The
    panel and its DEMO are deleted; the other seven scores, the other cash
    looks and the other two places stay, by their attributes alone. In Studio `HudScorePreview` = true holds a still score for a
    capture. Seen on the emulated phone; not on a PC or a real phone, nor in
    a real drift.
- **Top row** ("top menu like this ... with a camera icon also for views"):
  flat dark slanted blocks inside a hairline, STORE, GARAGE and EXIT as
  words, the gear, a camera (the driving views, back on a phone's row), the
  drift switch as its arrow. The tab of the page showing is the light block.
  GARAGE's green went.
- **Drift score** ("have the drift counter thing at the top here"): a block
  in the top row between the tabs and the cash, up while a slide is live and
  1.4 s after: the points in gold, the multiplier on a light chip, the
  chain's grace as a line along its foot. On a PC the row keeps room for it
  (`TopBar.setReserve`). On a phone there is none to give: Roblox's buttons
  end at 216 px and the cash starts at 575 on the owner's, and the six tabs
  fill that; so there the block hangs centred just under the row (the row is
  never shrunk under 0.9 to make room).
- **The daily case's call on STORE** (`StoreBubble`; the owner, 2026-12-11:
  "the free case popup ... looks bad so remove it. instead have a little
  speechbuble type thing that sticks out of the store icon saying free case
  ... and pulsates maybe ... like other video games have"): up on the top
  row's STORE button while today's case is unopened and STORE is on screen
  (not over a menu, the garage, the welcome or CLEAR UI; STORE stays up while
  driving, so it does too). A tap opens the store. Two rounds drawn from
  plain shapes were thrown out the same day (a gold pill, "horrible"; four
  raised bubbles, "these all suck ... be a lot more creative"; "the store
  icon also can glow"), so six concepts were drawn on a page with the game's
  own toolbox art (https://claude.ai/artifact/8TDpfKgR5RiRqtAcS1eL46) and the
  owner tried four in game, kept two to be polished, and settled on concept
  6 ("lets go with option 2 - looks good", 2026-12-11); the others (the
  toolbox hopping on STORE's corner, the tag, the medallion) and the BUBBLE
  chip are deleted. What stands: nothing beside STORE. The tile's own lip and
  fade are repainted gold (TileRaised's `Lip` and `Lid`, put back when the
  call goes; FFD75E to F5A524, deep enough that the white icon and word
  still read), four fans of the case's rays turn behind it over a warm light
  that breathes, its icon fades in turn with the toolbox every two seconds, a
  light runs across its face, and a red FREE flag sits with its middle on
  the tile's far top corner. Its numbers are the concept page's, in a 43 px
  tile's units. The light behind STORE is in a gui of its own under the top
  row's (`HajwalaStoreBubbleUnder`, DisplayOrder 21; the rest is 23), both
  with `ClipToDeviceSafeArea = false` so it is not cut at a notch's strip.
  Rays turn by being hung on a frame that is only a point, which turns
  everything in it. Still under Reduce Motion. In Studio `BubbleNow = true`
  shows it whatever the case's state. Seen whole on the emulated phone.
  It replaced the pop-outs (`Popouts`, `PopoutConfig`: a block
  sliding in from the left edge for the case, a starred drop, the week's set,
  new drops and a pass, 2026-11-12), deleted whole; only the case is
  announced now.
- **Cash**: `Chrome.cash`, the chip every screen wears, in the same corner,
  now up on foot too (`SunsetTop`), and on SETTINGS, which is still the old
  kit (`Parts.hudCash` draws the chip while SUNSET is on).
- The pedals are 0.75 of layout D's (`SunsetControls.PEDAL`; the owner,
  2026-11-12, on their phone: "the pedals here can be reduced in size").
  The same day: "not a fan of the overall character of this HUD"; four more
  concepts are in `assets/generated/ui/hud/drafts4/` (blocks, a cluster,
  outlines, a round tach), waiting for a pick.
- Ours, not the concepts': no edge glow or flash (the older versions keep
  theirs); the callouts (تخميسة!, ترفيع!, هجولة!) stay, in the overhaul's
  lettering; BEST and ANGLE under the score went (no small lines).
- The versions before it (FLOW, SIDE, BOARD, with their finishes and a PC's
  DASH layouts) stay under Settings' HUD LAYOUT row and Y, to switch back to.
- Measured in Studio (a 1078 x 659 viewport as a phone): the arc 329 wide
  between the arrows and the brake. With the cash where the owner's phone
  has it (575) and the score's room asked for, the row shrank to 0.7 (tabs
  28 px tall) and the block still did not fit, which is why a phone's hangs
  under the row.

**The lettering** is Roboto Condensed bold italic for titles, tabs, buttons
and numerals since 2026-11-12: it is what the picked concepts are set in, and
the one of Roblox's own families that matches (tried beside Oswald, Titillium
Web, Highway Gothic and Builder Sans). It was Montserrat heavy italic with
Oswald numerals. One line each in `Theme` (`FAMILY`).

**Concepts first** (the owner, 2026-11-11: "create a detailed concept through
a generated image and then replicate that image exactly into roblox";
2026-11-12: "match it 1:1"). `tools/concepts/runcomfy_concepts.py` makes the
concepts with reference images attached, on RunComfy since 2026-11-22 (the
owner: "i want to change my image generation from replicate to runcomfy");
it reads the same jobs files as `replicate_concepts.py`, which made every
image before that day and still makes the art that needs cutting out
(RunComfy had no still-image background remover): generated, cut out, trimmed
by `trim.swift`, uploaded. Nano Banana 2.1 there is $0.039 an image at 1K,
$0.059 at 2K, and each reference adds $0.0008 (the catalogue, 2026-11-22);
the token is one line in `~/.config/runcomfy/token`. RunComfy's docs ask for
references as public links, but it takes them as data URLs, the way the
script sends them (nine requests with four references each, 2026-11-22,
$0.0422 each). `assets/generated/LOG.md` lists
every run, the picks and the uploaded ids. A screen's measures are taken off
its concept as shares, written as a table beside the code that uses them.

Things learned building these, for the next screens:
- **A card's coin is not named "Coin" in vain.** The top row keeps clear of
  the cash by looking for a "Cash" frame and the "Coin" hanging off it; it
  used to take any "Coin" on screen, and the overhaul's cards shrank the row
  to its smallest (fixed 2026-11-12: a coin counts only inside a "Cash").
- **The menu's gui starts under Roblox's top bar.** `ctx.topPx` is 0 there; a
  piece level with the top row sits at a negative Y (the cash, the car
  menu's title: `Chrome.rowMiddle`). Buttons there take taps.
- **A square strip sticks out of a rounded card.** Roblox does not clip to a
  UICorner: a strip along a card's foot is a rounded block taller than its
  box, cut square at the top by the box's clip (`PosterCard`'s foot).
- **A ScrollingFrame's bar at 0 thick still draws a hairline.** Its image is
  made clear too (the car menu's strip).
- **Roblox's fonts have no ✕ or ⌕.** They draw as empty boxes. The close is ×;
  a search glass is an image (`Make.art.search`). ✓, ★ and ☆ do draw.
- **A tap on a frame reaches the menu's tap-outside button.** The menu closes on
  a tap that does not land on something marked solid (`Make.solid`, the
  attribute the old kit's panels carry): every new panel, card and screen
  region carries it.

## The store's TODAY as "stage" (2026-11-18)

The owner's picks from two reference rounds (the concepts page
https://claude.ai/artifact/XUKJTd83XEf3V3WZ8NWCxv; images in
`assets/generated/ui/screens/store3` and `store4`, jobs
`tools/concepts/make_store3_jobs.py` and `make_store4_jobs.py`): "i like this
concept [TODAY on the one-rail strip] a lot", then of
`store4/today_2_stage_tier`: "this looks good, the case shoudl be closed - if u
click it it should open up and take u to the 'cases' page", and of the drops:
"colors should be shown like this [the wet swatch], mods/accesories like this
[the thing itself] ... when u click on it it should open another like confirm
page/popup with this showing [the car wearing it] ... also it should indicate
somewhere, mod/paint, etc".

- **The default look.** `StoreToday` unset (or `stage`) is the strip
  (`Screens/Store`: the whole store on one rail) with TODAY drawn as
  `StoreShelf`'s `stage`. The looks before it stay behind the attribute:
  `strip` (the rail with TODAY as `push`), and `polish`, `push`, `open` a page
  at a time; their LAYOUT chip still walks all five. `stage` has no chip, so
  the attribute is the way back from it.
- **The daily case stands free** (`caseStage`, `STAGE`): its name, the red
  toolbox on a pool of warm light with a shadow under it, FREE, the action. A
  tap on the toolbox or on the action lifts the lid (three pictures of the one
  toolbox, lined up by their bodies: `Make.art.toolbox`, `toolboxAjar`,
  `toolboxOpen`; 0.42 s, with the opening's own lid sound) and then goes to
  CASE. Reduce Motion skips the lift. The light needed `Make.art.glow` reaching
  2.4 times the toolbox's width: a glow the toolbox's own size hides behind it.
- **A drop's card is a `DropCard`** (`UI/Components/DropCard`): a colour is one
  wet swatch tinted the paint (three layers cut from one grey swatch by
  `tools/concepts/layers.swift`: shape, shading, highlights; a finish is the
  silver swatch more or less wet); a part is a picture of the part tinted the
  item's colour (`Make.art.obj*`: tip, wheel, tyre, headlamp, tail lamp, glass);
  a flame is a picture of its own; a sun strip keeps its own drawing. Top
  left: the rarity's mark and the kind of thing (`CARD_WORDS` in `Menu/Today`).
  The outline's top is the rarity's colour; the price is on a leaning tag.
- **Nothing on the shelf is picked.** A tap on a drop or on the week's set
  opens it (`Modal.item` through `shell.item`): at the left your own car
  wearing it (`UI/CarPreview`), at the right its kind, rarity, name and price,
  the one action (BUY, or PUT IT ON MY CAR once owned), TRY ON and the
  wishlist's star. This sheet is the confirm: a cash price is charged by its
  action alone, a Robux one by Roblox's prompt after it. The action under the
  case is therefore always the case's.
- **The car in the sheet** is the car you are driving: dressed in the look to
  show, copied into a ViewportFrame, and dressed back in the same step (a
  ViewportFrame solves no welds, so a car built inside one would fall apart).
  Tail-side things (exhaust, flame, tail lamps) are seen from the rear. A
  ViewportFrame draws no particles, so a flame is a picture laid at the car's
  exhaust outlet. On foot there is no car to copy: the sheet shows the thing's
  own drawing instead.
- **Studio:** the LocalPlayer attribute `StoreDayAhead` (a number) shows the
  shelf of that many days on, to see the other kinds of card; the server still
  sells only today's.
- **Checked** on the emulated phone (733 x 391): the page, a paint's sheet, a
  flame's sheet, a cash purchase (2,000,000 to 1,992,000, the card to OWNED,
  the reveal), the toolbox to CASE. **Not checked:** a real phone, a PC window,
  the lid's sound by ear, a Robux drop's prompt, the set's sheet, right to
  left, on foot.
- **Still to do from the same picks:** CASE and PASSES have no pick.

### The case on TODAY, and four tiers (2026-11-19)

The owner picked the case as concept `store6/today_a` draws it ("do this kind
of"): **DAILY CASE with its chip beside it** (FREE - EVERY DAY, or NEXT IN 5h
3m once today's is taken), **the toolbox a finger open** (shut once taken) and
**the week's seven marks** under it (behind you gold, the one in reach light
and larger, day 7 a square on its corner). No word FREE and no button: the
whole of it is the tap. The banner and the drops are as wide as "push" makes
them (the owner: "extend the image thing to its origional length", after a
pass that had narrowed them for the case); the case stands 0.04 of the block
past the banner and reaches up to 0.05 past the block into the margin, the
block and that reach centred on the page together (`STAGE.caseGap`, `reach`,
`edge`). A little more room than "push" between the banner, the NEW DROPS line
and the drops, and between drops ("increase overall spacing in this page a
bit": `STAGE.lineY` 0.53, `cardY` 0.585, `cardGap` 0.016).

**Four drops, each bigger, in the row six shared** (`StoreConfig.daily`, 3 for
cash and 1 for Robux; the owner, 2026-11-19: "make each box bigger and reduce
it from 6 to 4 boxes while maintaing the exact space its taking up as a
whole", after the same day's four spaced out and six put back). From that
day's spacing pass ("improve overall spacing and alignment and some small
issues (cutoffs/gaps etc)"): the drops span the banner edge to edge; the
week's marks keep inside the toolbox's width; the name's top is level with
the banner's and the week's numbers' foot with the drops'; a drop's name
shrinks to fit and is never cut (MIDNIGHT PURPLE read "MIDNIGHT..."). The
case's column sits a little further right (`STAGE.shift` 0.02: "move this a
bit little more to the right").

**No page edges at rest** (the owner, the same day, of PLATES showing at
TODAY's side: "find a way to make this more seemless (the next page) instead
of sticking out like that and taking up page"): the store's rail shows the
pages beside the one in view only while it is dragged or slides
(`Store.STRIP.peek` false), so the next page comes in from the screen's edge.
A swipe and the tabs still move between pages; a tap on a waiting edge no
longer does, as there is none. Capture of the slide: `emu/built_store_slide.jpg`.

**The set's banner opens where it stands** (the owner, the same day: "for the
upper thing when u click it it should expand down ... and display all the items
that come in that pack and push the other shop items out of the way"; of the
five reference frames `screens/store8/set_a` to `set_e`, "this: [set_c]"). A tap
on the banner no longer opens the set's sheet. Its two slanted sides run on
down to the foot of the page's left side, so the panel's foot stands left of
the banner's; the set's parts leave their row of balls for a list down its
leading side, each with its name (a wheel or a lamp as its own picture, the one
a drop's card shows; a paint's disc with a sheen; a part you own with the green
tick); the price drops to a dark band along the foot, BUY SET at its far end;
NEW DROPS and the drops are pushed down off the page by as much as the banner
grew, and a small NEW DROPS tab at the page's foot brings them back, as does a
tap anywhere on the panel but BUY SET.
- **Where it lives:** `setBanner` in `Screens/StoreShelf`, its shares in the
  `OPEN` table beside it; `Menu/Today` gives it the set's parts (`Hero.items`)
  and the buy (`heroBuy`: a cash set is charged by BUY SET's press, as a
  sheet's action charges a drop; a Robux one goes to Roblox's prompt). The
  page built again while it stands opened builds it opened; leaving the page
  shuts it.
- **Its pictures** (`Make.art.todaySet*`): the panel's own painting
  (`store8/set_c_art`, the concept's picture with the list and words taken
  off), cut to the slant by `tools/concepts/banner.swift` with its fill and
  edge, 1024 x 632 leaning 85; and the dark behind the list and along the
  foot as one white picture to tint (`tools/concepts/panel_shade.swift`,
  whose shares are `OPEN`'s: keep the two agreeing).
- **One picture, shut and opened** (the owner, 2026-11-19: "smoothen out the
  image change ... i dont want it to look like the picture is
  resizing/lagging"). The banner had its own painting (`todayBanner`), its
  car smaller and elsewhere, which gave way to the panel's while the panel's
  slid 28 px to meet it: two cars crossing and a picture trailing the edge.
  Now a banner that can open wears `todaySetShut`: the same rows of the same
  painting at the same size as the panel's top, so opening changes no pixel
  of the picture and nothing in it moves; the panel shows more road. The
  cuts, to keep the two agreeing if either is made again (the painting is
  1264 x 848; the banner is 0.4485 of the panel's height and 0.9552 of its
  width on the emulated phone):
  `tall.swift set_c_art.png set_c_art_tall.png 96 52` (the panel's band
  starts 82 rows lower than it first did, so the car stands where a banner
  shows it whole; the rows that adds are the painting's last 52 stretched,
  under the foot's band),
  `banner.swift set_c_art_tall.png final 0 150 1264 780 1024 632 85 13 setopen2`
  and `banner.swift set_c_art_tall.png final 57 150 1207 350 1024 298 40 14 setshut`.
  Opened, the car stands 28 px higher than in the first build. A banner that
  opens a sheet (`StoreSet` "sheet") and the looks before "stage" keep
  `todayBanner`.
- **The move** is one, shared by every piece (`OPEN.seconds` 0.4, cubic out,
  `glide`): the window on the panel grows downward; the banner's own picture
  and wash give way in the first `fade` (the picture to the same picture, so
  only the dark behind the list is seen to come); the names come in from
  `namesFrom` of it. It was 0.32 with each piece on its
  own until the owner's "make the animation/transition smoother, also the
  text/style needs to match more of the refference", which also took the
  names from 0.062 to 0.082 of the panel's height, the discs from 0.125 to
  0.137, the price's row from 0.105 to 0.125, and gave BUY SET the
  reference's sand falling to orange (`OPEN.buyFace`). Reduce Motion: at
  once. `StoreRate` slows it.
- **Its edges** (the owner, 2026-11-19, of the 0.5 s quint build: "the edges
  ... during the animation also it lags a bit", "generally edges alignment
  needs to be improved", "some golden edge leak happens"). What each was and
  how it stands now, so the next slanted piece does not repeat it:
  - *Blocks in a slanted shape's corners lean as that shape does.* The clock's
    tab, the price's block and BUY SET were the 13 degree block every screen
    wears, set 2 or 3 px inside a banner whose sides lean 7.6: a wedge of the
    banner showed between the two (BUY SET stood 3 px from the panel's side at
    its top, 8 at its foot). They are `Make.chip`'s now
    (`tools/concepts/chip.swift`: the banner's lean, each corner its own
    radius): the tab is the banner's upper left corner and the block its
    lower left, flush, under the banner's outline, which is drawn over them;
    BUY SET (`Button`'s `banner`) stands `OPEN.buyGap` 3 px inside the panel's
    side, its foot and the band's top alike. A block is placed a pixel in,
    never out: the outline covers a gap, not a spill.
  - *The moving edge is the panel's real foot.* Both sides lean alike, so the
    panel's foot (its lower edge and both rounded corners) is the same shape
    at any height: the lowest `OPEN.foot` of the outline is a piece of its own
    (`Foot`, a crop of the outline's picture) that is the banner's foot shut,
    the panel's opened, and rides the window's lower edge between. Before, a
    straight hairline short of both sides moved over the window's square cut
    while the banner's own foot faded where it stood.
  - *A slanted picture that slides, slides along its slant.* The panel's
    painting waited 28 px straight up, so its slanted side stood 4 px left of
    the banner's at every height: a stripe of the painting's sand down the
    banner's left side until it had come down (the "golden edge leak"). And
    under the window's straight top its square corner showed 3 px past each
    rounded one. The picture no longer slides at all (above); a piece that
    must, moves along the slant and keeps a still strip under the corners.
  - *One outline colour where two outlines stand.* The panel's outline was
    gold for 0.6 of its own height, past the banner's foot, so the banner's
    lower left turned gold the moment the panel's outline took over. It is
    gold as far down as the banner's own is (`EDGE_GOLD`) and plain below.
  - *The lag was the curve, not the frame rate:* 60 frames a second through
    the move before and after (16.7 ms a frame, none over 18 while it moves).
    Quint out over 0.5 s spent its last 220 ms moving the edge under a pixel
    a frame, a crawl in whole-pixel steps (nine frames for the last 12 px);
    cubic out over 0.4 s moves 156 px in 21 frames with four at a pixel or
    less. And the banner no longer dips under the finger that opens it: the
    dip shrank it for the press and its spring back overshot while the panel
    was already opening, so every edge moved twice. Its answer to a tap is
    the opening (a banner that opens a sheet still dips).
- **Measured on the emulated phone:** the banner 434 x 127, the panel 458 x
  282 (its foot 24 left of the banner's), BUY SET 137 x 44, the tab 84 x 20.
- **The LocalPlayer attribute `StoreSet`** = "sheet" brings back the sheet.
- **A narrow phone, measured not seen** (`ScreenSim` 568 x 320 inside the
  emulator, 2026-11-19; the Mac's screen was off, so no capture): the panel is
  374 x 230 with its left edge 9 px inside the screen (31 px on the emulated
  phone), nothing over it clips, BUY SET is 112 x 36 and the tab 67 x 16, its
  foot at 266 of 320. So the panel fits, but BUY SET falls under the 44 px
  tap height there and the tab is small on both (a tap on the panel closes it
  too).
- **Not checked:** a press of BUY SET (it spends cash), a PC's window, RTL,
  Reduce Motion.
  The third disc keeps the sun strip's own art, its word on amber, where the
  reference drew a plain strip on a dark disc.
- Captures: `emu/built_store_set_shut.jpg`, `emu/built_store_set_opening.jpg`
  (part of the way, slowed), `emu/built_store_set_open.jpg`.

**The tap opens today's case there and then**, in its own room (`Daily.open`,
called by `Menu/Today`'s `goCase`), and COLLECT comes back to TODAY. The owner,
of what was built first: "looks shitty right now, actually just have it go from
the main page to the actual case opening page we built before. skip the odds
etc". With today's case taken the tap says when the next comes (a toast).

**The store has no CASE tab** (the owner, the same day: "remove the case tab
from the store"): its pages are TODAY, PLATES, PASSES. `Menu/Daily` is still
made, since it owns the opening, and anything that asks the menu for "case"
(the HUD's pop-out now asks for "today") is given TODAY. **Scrap has nowhere
to be spent meanwhile**: the SCRAP view, where duplicates' scrap crafts an
item, was on that page. Duplicates still pay scrap.

What was built first, kept behind the LocalPlayer attribute **`StoreCase`**,
read when the menu starts: "tab" brings the CASE tab back as the store's
panel (with SCRAP), and **"fan"** brings it back as a fan of tier cards
over the open toolbox
(`UI/Screens/StoreCase`, to `screens/store7/case4_end`), reached by TODAY's
toolbox flying across to it, its lid coming up (`UI/CaseFlight`), the cards
then flying out of it on beams of their tier's colour (`case4_mid`). In Studio
the attribute **`StoreRate`** slows that flight, the burst and the rail's slide
(0.1: a tenth of the speed). Capture: `emu/built_store_case_fan.jpg`.

**Four tiers** (the owner, of the fan: "remove uncommon, just common, rare,
epic, legendary"): `CaseConfig.tiers`, `Theme.tier`, the reveal's tables.
What was uncommon is common, and common's chance is 85% (60 + 25), so rare,
epic and legendary drop as often as before (TUNING.md `baseOdds`).

Capture: `emu/built_store_today_case.jpg`. Not checked: a PC, right to left,
the look with today's case taken (the limit is off: `CaseConfig.unlimited`).

### PLATES as the poster (2026-11-19)

The owner, of `store4/plates_1_poster`: "this one ... do this one". Built as
`UI/Screens/StorePlates`, drawn by `Menu/Plates` whenever `StoreToday` is unset
or `stage` (any other value keeps the page as it was: the plate on the store
screen's stage, the regions as sub-tabs, a grid, a foot).

- **One block with TODAY.** The page stands in TODAY's block (`StoreShelf`'s
  PUSH shape and margin) and its cards start at the same height (0.56), so the
  two pages' rows stand level as the rail slides.
- **The banner:** a painting of the game's sedan from behind with a blank
  plate (`Make.art.platesBanner`, 1024 x 250, leaning 34), the plate's
  characters big at its left with its region's chip, its price on a leaning
  tag at its far foot (ON CAR or YOURS in green for one you own). The
  characters shrink for a long plate so they stay clear of the car
  (`K.nameW`).
- **The poster:** the blank plate close up and square on
  (`Make.art.platesPoster`, 512 x 800, leaning 36), with the page's one action
  inside its foot (since 2026-11-20; "A button stands inside its card" below): BUY and the price, or grey and saying why not (ON YOUR CAR,
  TAKEN, CHECKING, YOURS, CAN'T BUY). BUY still opens the confirm sheet.
- **Every plate is the game's own drawing.** `PlateStyles.draw` lays the plate
  being looked at on each painting's blank one (`PLATE_AT`: the blank's box as
  shares of the picture, measured off the generated paintings), in the format
  of the car you are in. The concept's plates carried Arabic the image model
  drew; none of it is used. The first poster painting had its plate skewed in
  perspective, which a flat drawing cannot follow, so it was painted again
  square on.
- **One line:** the regions (the picked one a cream block; the page's own
  buttons, since the store screen's sub-tabs are not drawn for a page that
  draws itself) and the search box, with what the page says of the plate typed
  at the box's far end (nothing for a free plate: its price is on the banner).
- **The cards** are `DropCard`s holding the plate, its characters and its
  price or what it is to you; the one the banner shows has the gold outline
  (one card, where the list before lit both the plate on the car and the plate
  asked for). At least 0.74 as wide as tall, so four and a bit show on a phone
  and the row scrolls.
- **Checked** on the emulated phone (733 x 391): the page, a tap on a plate
  for sale (banner, poster and action follow), the confirm sheet, a purchase
  (2,000,000 to 1,500,000, the plate ON CAR). **Not checked:** the other three
  regions, typing in the box on a phone's keyboard, a long-format car, a PC
  window, right to left, a real phone.

### A button stands inside its card (2026-11-20)

The owner, of a capture of the PLATES poster's BUY: "go over and look at all
these type buttons overall everywhere and make sure no overflowing and that
they are integrated/lined up well". Every page was walked on the emulated
phone and each action's corners enlarged. The rule the pages already kept,
and the four places that broke it:

- **The rule.** An action stands inside the card or pane it belongs to, the
  same gap from both sides and the foot, its sides parallel to the card's. A
  card that leans other than the 13 degrees of `Make.slant` gets a button drawn
  with its own lean (`Button`'s `banner`, `poster`; `tools/concepts/chip.swift`
  draws one for any lean). A box holding a leaning button is wider than the
  button looks by the button's own lean: add it when fitting a button between
  two leaning sides, and overlap neighbours by it so their sides are one gap
  apart.
- **PLATES' poster** (`emu/built_store_plates_button.jpg`). The poster leans
  2.6 degrees and its BUY was the 13 degree block, as wide as the poster, as
  the concept drew it: the foot stood 5 px past the poster's left side and
  the top 3 past its right, with the poster's round corners showing
  under it. It is `Make.art.chipPoster` now (the poster's lean), 7 px inside
  both sides and the foot (`K.actionInset`, 0.04 of the poster's width).
- **PASSES' poster** (`emu/built_store_passes_button.jpg`). BUY stood 13 px
  from the card's left side and 18 from its right (its box was fitted without
  its own lean). 13 and 13 now.
- **The item sheet** (`emu/built_store_sheet_star.jpg`). The wishlist's star
  was a square box beside TRY ON's leaning side: 6 px apart at the top, 14 at
  the foot. It is a leaning block (`Button`, the raised colour: the header's
  dark block is the sheet's own colour and did not show), 6 px from TRY ON all
  the way down, its right on BUY's.
- **The confirm sheet.** CANCEL and BUY stood 8 px and the lean apart (their
  boxes did not overlap). 8 now. Not seen on screen: it opens on a purchase.
- **Looked at and left:** TODAY's set (BUY SET), the car menu (CUSTOMIZE and
  the action; its filters run past the pane on purpose), the dealership's
  floor layout, the garage's pins frame, the welcome's two screens.
  **Not looked at:** the dealership's other two layouts, the garage's older
  frames, the driving HUD and its pop-outs, a PC window.

### PASSES as leaning posters (2026-11-19)

The owner, of six more PASSES references (`screens/store9/`, asked for as
"this type colors/poping: [passes_B] [passes_D_split] with this similar shape
type: [passes_A]"), of `passes_h_breakout`: "liks this but animate the purple
smoke/car when u click a little" (the moving was later taken out: below).
Built as the page's look; the cards in the
store's panel (above, `Components/PassCard`) stay behind the LocalPlayer
attribute `StorePasses` = "cards", read as the menu starts.

- **The page** has no panel (`bleed`): two leaning posters stand over the
  game, their facing sides parallel and a gap apart, as tall as the page's
  room (`POSTER` in `Menu/Passes`).
- **Replaced 2026-12-22** by `Components/PackPoster` ("The packs and their
  showroom"); what follows is the leaning poster's story.
- **A poster** (`Components/PassPoster`, its shares `K`, measured off the
  concept's picked card): a parallelogram leaning as the store's banner does
  (7.6 degrees), a gold outline, its painting across the top 0.6 fading into
  the glass, the name large over the painting's foot with PASS small beside
  it, what it gives a line each with a gold icon, the Robux at its foot. The
  picked poster stands forward (the other at 0.95, its outline dimmed) and
  carries BUY along its foot, its sides parallel to the card's
  (`Button`'s `banner`), with the price over it where the lines leave room.
  Ours, not the concept's, which shows BUY on the one-line card only: VIP's
  four lines sit higher and closer (`K.many`) so that picked, a finger-high
  BUY fits under them on a phone, and its price is then BUY's own words.
- **Its pictures** (`Make.art.pass*`, `tools/concepts/passes_art_jobs.json`):
  the card's fill and outline and each painting already cut to the slant
  (`tools/concepts/passcard.swift`, 1024 x 912); the paintings are the game's
  own cars with no badge (the concept's carried a maker's emblem). 2x CASH's
  is layers (`DOUBLE_LAYERS`; cut apart so they could move, which was taken
  out, below; they stay layers so each can be placed and sized): the road at sunset with no car,
  the Kamri cut out with its shadow lifted off the floor it was painted on
  (`ground_shadow.swift`), and two clouds of smoke painted on black and keyed
  (`tools/concepts/smoke.swift`: a pixel's alpha is its brightness; its rim
  is raised toward a bright 0.8, not left dark, or the cloud wears a dark
  line against the sky). The big cloud stands over the card's outline.
- **A poster is a still picture.** Nothing on it moves and nothing leaves
  the card: the big cloud stands inside it (0.54 of the card wide, its top
  10 px under the card's on the emulated phone). A tap picks the poster and
  does nothing else; the page is not built again for a pick. **The concept's
  smoke rose out past the card's top, and four tries at it were taken out
  the same day**, in the owner's words: the layers a few pixels out and
  back on a tap ("make it lok like the car is sliding in or something -
  this looks pretty random/horrible"); the car sliding in along the road,
  the smoke rising behind it ("it still looks bad, just make it non
  animated, have the smoke not spill out - only when u click it"); the
  cloud standing larger, out of the card, once tapped ("it should ease in/
  out though right?"); that eased over 0.4 s ("yea this looks stupid just
  remove the overflow smoke thing entirely"). The lesson for this store: a
  painted poster stays a still picture inside its own outline. The pick
  itself still steps the card forward, as every picked card does.
- **Measured on the emulated phone:** a poster 330 x 295 (the one not picked
  314 x 280), BUY 38 high on the screen (44 in the menu's own units, as the
  store's other buttons are).
- **Not checked:** a press of BUY (in Studio it switches the pass on with no
  way back from the page), a pass owned, one pass listed alone, a PC's
  window, RTL (the posters swap sides; their words stay as they are).
- Capture: `emu/built_store_passes_posters.jpg`.

### The packs and their showroom (2026-12-22)

The owner, of the STARTER and VIP packs: "build both packs. make sure you
build a store page for them as well and make it as appealing, interactive,
cool as possible with effects etc". What each gives: TUNING.md "The packs".
The first page (the same morning, commit 824b40e) stood the packs in the
dealership's rooms. The owner: "it needs to look very different to the
dealership in all ways. also in the store itself it has to look way more
appealing so that the user gets the chance to click it", then "you dont have to
follow to a tea the rest of the slanted format ... make the things u get more
obvious without having to click each item to see the name of what it is. if its
exclusive make sure its very obvious and has a way way way nicer unique effect
than just that shine pass animation". So:
- **Everything a pack holds is a card with its name on it**
  (`UI/Components/Prize`; the list is `Packs.things`, names shortened by
  `GarageConfig.packs.names`): `card` in the showroom, `slabs` on TODAY's open
  banner (cut to its slant), `grid` on the parked StoreFront. The names roll by
  on the shut banner and the PASSES cards (`Components/PackRoll`). The names in one set share a size, the largest that
  fits each on one line or two (`Prize.textSize`).
- **What only the pack has is gold foil:** its light rolls over the ground all
  the time, a bright point runs round the rim, and on a showroom card rays turn
  behind the thing, which floats, a warm light breathes round it and a plate on
  its head says ONLY VIP. It comes first in every list. All of it stands still
  under Reduce Motion. This is the one place the store's "nothing moves on a
  card" rule is set aside, at the owner's word.
- **TODAY is the stage page** again ("definately store old looks better",
  2026-12-22), the packs turning in its banner (`Components/PackBanner`) where
  the week's set was. The full-width page (`UI/Screens/StoreFront`) stays
  behind `StoreFront` = "new"; its SHOW OLD / SHOW NEW button is gone.
  **The week's set is therefore not sold on TODAY while a pack is**; it returns
  to the banner once both are owned or neither is live.
- **The banner opens** ("it should be collapsable like before to show
  everything"): shut it has the name, the price (which buys), a little of
  what is in it (the looks below) and a chip, ALL 9. A tap on the chip grows it down over NEW DROPS: the car, everything by name
  in slanted slabs, and under them, on the same columns, SHOWROOM and the price,
  which buys there and then. CLOSE or a tap on NEW DROPS shuts it. The
  turning stops while it is open.
- **Everything on the banner keeps its slant** (the owner, later on 2026-12-22,
  of three foil boxes and a square button there: "the boxes ... and the button
  need to be changed a lot to fit way more"): name, rows and button start on one
  line parallel to its side, and the buttons are `Button`'s `soft` shape. Put
  a new piece at `leanAt(its foot) + pad`.
- **The lettering and the button** (the owner, 2026-12-22, of the names and
  prices all in one white face, weight and size: "pretty good now with the
  cycling of features - just needs better styling as looks kind of robotic"):
  - Each pack has a metal of its own, `Theme.pack`: the Starter white falling
    to dusk peach, VIP champagne gold. Its name
    (`Components/PackType.name`) wears it, its buttons do not.
  - A thing's name is in two weights (`Prize.words`): what it is in bold, what
    sort of thing that is after it, smaller and light: SILVER paint. The tail
    is `tail` on the thing (`Packs.things`).
  - The VIP's car has its Arabic name (the owner, 2026-12-23: "for the ghost
    thing it would be cool if u put the arabic name also on the previews"):
    `GarageConfig.packs.arabic`, drawn beside VIP on the banner and the PASSES
    card (`PackType.name`), and after SHABAH in the open list and the
    showroom, not on the wheel or the "+ 8 MORE" line, where it would be there
    twice or run into the car. Keep Arabic last in its label: a number after
    it is drawn before it.
  - The names turn by on a wheel (`Components/PackRoll`): the clear one large,
    the ones either side smaller and fainter, easing as a spring with no
    bounce. In the banner's "wheel" look only the next is shown. It
    goes on from where it stopped when the banner's packs shift, or the last
    things in a pack never came up.
  - The button (`PackType.buy`) is the store's own raised orange, as OPEN FREE
    beside it, in the banner's lean (`Button`'s `soft`,
    `tools/concepts/pack_button.py`), with the price alone on it. A tone per
    pack, a lit rim and an arrow lasted a day (2026-12-23: "button is a bit
    too different").
  - Robux prices everywhere wear Roblox's own sign (`Make.robux`), not "R$".
- **The Starter's car is the Kabris** (the owner, 2026-12-31: "make the caprice
  for the starter, set the lux corolla to the side for now, make some cool
  animation to indicate all the customizations you can make to the caprice with
  the mods. smooth, createice and continuous"). Two things show its mods:
  - **In the showroom the car does 6a for real, once round** (the owner,
    2027-01-01: "it should be really cool 3d version of 6a, lift and land ...
    jus a quick lift", then "while it rotates it should show each thing like 1/2
    times and be respective of what the angle is at that point of the rotiation -
    not go on endlessly. also it should show the stance briefly").
    `Shared.ModShow` the rules, `Garage/ModsPlay` what is drawn,
    `GarageConfig.packs.mods` the looks. The opening ends at the tail, so the
    car swings round to its front, every panel lifts off at once, hangs over the
    engine and lands. Then one slow turn: each mod goes on as its own side faces
    you and stays on, only the panels it is about leaving the car. Nose, engine,
    LOWERED, WHEELS LEANED, bare back end, mud flaps, fender off, LIFTED; at the
    front again every panel flies back on, and it ends on KABRIS with the plain
    turntable. What flies is copies of the panels, so nothing is seen to swap.
    The MODS card plays it again from the front (not in mid-air); another card,
    the other pack or BACK stops it, in mid-air too, the car whole. If the car is
    turned by hand past a mod, it swings round to it. Under Reduce Motion the
    looks change with no flight. (The garage's own options have no such flight:
    "makes it too slow to cycle between options".)
  - **In the store it is a photograph** (2027-01-01, of the Kabris drawn from the
    real car in the dunes: "the main image for it should be an image, not a 3d
    render. and it should like just like the corola lux looked"): the same place
    and light, lamps on. Option 6a of the ones shown: its tail, wing, bonnet and
    front bumper come off, hang and go back on ("make it liftoff but not fade").
    Its loose ends, the same day ("looks good but just needs some ends tied up"):
    a panel stays drawn for as long as the bare car under it is (it blinked as it
    left and as it landed), none of them crosses the card's gold line, the PASSES
    cards' list is two lines so none stands on the front wheel (the VIP's too),
    a drawn car keeps clear of its words and fades with its line, and the
    pictures are kept ready (`Ahead.keep` the banner's, `Ahead.hold` the cards')
    so neither comes up as words over nothing.
    Only the purchase's sheet, the reveal and the MODS tile still draw the real
    car (`Components/PackCar.alone`, `UI/OwnCar`).
- **What the shut banner says: four looks, the owner choosing** (2026-12-23, of
  the wheel over the button: "kind of squished next to the cycle words ... maybe
  there for the narrow one - we dont need the cycle can do a couple variations
  for me to pick from"). `PackBanner.LOOKS`, the LocalPlayer attribute
  `PackLook`, walked by the LOOK chip on the NEW DROPS line: "line" (unset: the
  car's name + 6 MORE), "name" (name and price alone, larger), "pictures"
  (four of the things, then +2), "wheel" (the names turning by, two at a
  time). Once picked, take the chip and the other three out.
- **Each store picture is one finished scene**, car and place together (the
  owner, of cut-out cars: "seem out of place from back drop"). The game's own
  car, shot in Studio wearing the pack, is the reference the scene is painted
  from (`tools/concepts/packs6_jobs.json`, nano-banana-2.1), cut to the slant
  for the banner, the open panel and the card (`packs6_cut.py`, files in
  `final6`; `Make.art.packScene`). Both cars stand still in a quiet, real
  photograph. The Starter sliding in a burst of sand before a big sun was
  called "tacky", and the VIP's tyre smoke and stained floor were to be toned
  down: no spray, no smoke, no glow painted on. Look at a new one closely:
  takes keep putting a real badge on the grille.
  Cut at the shape the store draws, not the file's (`SHOWN` in the script): the
  banner is stretched to 3.70:1 and the open panel to 1.674:1. The Kamri Lux
  was then drawn 6% taller on the shut banner (`TALLER`): true to its picture
  (measured on screen, within 1%) the owner still saw it squashed in a frame
  that low.
- **The pictures live** ("they both just need to look better and more alive"),
  only by what the photograph could hold: `Components/PackLife` lays over each
  what moves. VIP: the Shabah's blue flame, 24 frames at 30 a second, 3.4 s
  burning and 0.7 out, its light on the ground, the tail lamps brighter as it
  goes out. Starter: the same photograph with the car's lamps on comes up over
  the one with them off (`packScene.starter.lit`: head and tail lamps, the
  cabin, their light on the road), stays 7 s and goes down, and faint sand
  drifts over the road. (Grains off the tyre, flashing headlights and a
  breathing sun were tried first and removed.) The Kabris has `apart` instead:
  the picture with the four panels off lies over the whole one, and each panel,
  cut from the same photograph, moves over that, so nothing fades. The pictures
  and their numbers come from `tools/concepts/packs8_cut.py game`; nothing inside
  its `SAFE` box is ever stretched (the card's car was once drawn 1.74 times as
  tall below its middle). Still under Reduce Motion, at
  rest off screen. Where each stands is `packScene.<id>.at`: check it after any
  recut.
- **The Kamri Lux's cabin shows** ("the camry should show the interior"): tan
  seats through the glass, and LUX
  INTERIOR as a thing of its own, which in the showroom takes the camera inside
  (`GarageConfig.shots.cabin`, `packs.cabin`, lit by `packs.cabinLight`). The
  giant letters are off while the camera is inside: they filled the windscreen.
- **PASSES** is two leaning cards (`Components/PackPoster`; straight ones
  under the slanted tabs were "not harmonious"): the store's slant, the block as
  wide as the tab row, one gap between their sides, and a fixed shape (1024 by
  853) so the picture is never cropped or stretched. The name, the car, the
  wheel of what is in it, the price, and a light that runs round the
  gold line. A tap opens the showroom; an owned one (YOURS) opens too.
- **A pack's card goes to its showroom, its price to its purchase** (the owner,
  2026-12-23), on TODAY's banner and on PASSES. The banner's corner chip (ALL 9)
  is what opens the list in place, with 44 px to press. While a pack has no
  pass id Roblox has no prompt to show, so in Studio and for a tester our own
  sheet asks instead ("BUY (TEST, FREE)", `Menu/Packs.buy`). The showroom's BACK
  returns to the page it was opened from (`SpawnMenu.backToStore`).
- **The showroom** (client `PackShow`, `UI/Screens/PackShow`, `GarageView`'s
  "pack" mode; settings `GarageConfig.packs`) is outdoors, not a room
  (`Garage/GarageStage`, theme kind "stage"): VIP on a wet roof over the city at
  night, STARTER in the dunes after sundown, the pack's name in giant letters
  behind the car. The car arrives in another paint, bare, and the pack goes on
  a part at a time, the camera going to each and that part's card filling. A
  tap on a card skips it; it plays once a session for each pack.
- **A tap on a card** sends the camera to that part, writes its name over BUY
  and runs a gold line from the name to the part. The exhaust and the flame rev
  the car. REV and BEFORE were removed (the owner, 2026-12-23).
- **The VIP's car shoots its flames by itself** now and then while its tail is
  in the picture, turning or dragged (`GarageConfig.packs.flames`; not under
  Reduce Motion, while the pack is being put on, or behind the reveal).
- **No test drive of a pack's car** (the owner: "remove test drive for
  passes"): not here, not in the dealership, and the server refuses it. REMOVE
  stands beside DRIVE IT for a pack got free (Studio, a tester).
- **Roblox's player list is off while it is open**, as in the dealership: its
  click strip at a PC's top right took the presses of a button there.
- **Its layout** (2026-12-22, "move around the elements ... make it look more
  asthetic"): the pack's things along the foot, over them the picked one's name
  at the left (66 px on a PC, 36 on a phone: "make it a bit bigger") and the
  price at the right; BACK at the top left, the packs at the right. The ADMIN button is away while it
  is up (`PackShowOpen`).
- **BACK is the store's own white one** (`Chrome.back`, top left; a dark one
  lasted an hour: "make the back button white again like before").
- **The packs' buttons** (`Components/PackTabs`, 2026-12-23: "style them way
  better", then "put it on the right side and put some kind of cool effect on
  the vip button") stand at the right under the cash, one over the other: each
  a small leaning picture of its own car, cut close
  (`tools/concepts/packs7_cut.py`, `Make.art.packTab`), its name in its own
  metal, the one you are in inside a gold line. The VIP's lives, picked or not:
  its car shoots the Shabah's blue flame past the button's edge (`PackLife`,
  cut "tab"; check `packScene.vip.at` after a recut) and a light runs round its
  line. They show only when the showroom was opened on STARTER, to go back and
  forth; opened on VIP there is only BACK (`GarageConfig.packs.switch`).
- **The gold cards were picked** of four looks tried on a LAYOUT chip ("layout 1
  is good"); the tray, the list and the medals are in commit 98d001a.
- **The light** ("i feel like it looked better before"): dark again after a
  brighter round. VIP: the city at 0.42 of its painting, gold letters, and the
  car taking little of the sky (`env.reflect`) so its black is black. STARTER: a
  deep coral dusk. Numbers: TUNING.md "The packs".
- **The far view** is four 1024 px uploads side by side and a sky picture over
  them, in place of one stretched picture that was soft on a PC. Its panels and
  the letters must stay self-lit: the garage's painted-light pass had set them
  to `LightInfluence` 1 and each flat panel took the light at its own angle,
  4-6 of 255 apart, as upright bands in the sky; now under 1.5
  (`GarageConfig.bakedGlowSkip`). The letters are pictures too, not text.
  Checked at graphics level 3 and 21: the same picture.
- **Measured at the owner's phone's size** (`ScreenSim` 724 x 354): VIP's nine
  names 10 px in the store, two across (6 px three across). `ScreenSim` draws
  the new TODAY's painting faded and short on the right: the page is off the
  middle there, which the painting reads as sliding away. Not so on a screen.
- **Buying** is Roblox's own prompt (Studio: the server's testPass). The
  server's grant starts the reveal, then BUY reads DRIVE IT.
- **The dealership** shows the two cars with "STARTER PACK" / "VIP PACK" for a
  price and no RENT; the button goes to the showroom without leaving the room.
- **Pictures:** `tools/concepts/packs_art_jobs.json` (Runware), cut on this Mac
  with `tools/concepts/cutout.m`, since Replicate had no credit. The paintings
  and backdrops: `packs2_art_jobs.json`, cut by `packs2_cut.py`; the files in
  `assets/generated/ui/packs/final2`. The third round's places,
  backdrops, letters and cars: `packs3_jobs.json`, `packs3_cut.py`, `final3`.

## The daily case opening (the owner's scripts, 2026-11-18)

The owner designed the case opening themselves (design_handoff_roblox_case_opening,
then "design_handoff_roblox_case_opening 2" with ready-made scripts) and asked for
their scripts in place of what was built before: "Replace your previous
case-opening implementation with roblox/CaseOpening.lua, CaseCard.lua and
CaseClient.client.lua ... Remove any old case-opening scripts so they don't
conflict." The workbench of 2026-11-17 (CaseBench) and the workshop rebuilt from the
first handoff (CaseWorkshop) are gone.

- **Their files, as written** (`src/case/`, mapped by `default.project.json`):
  `ReplicatedStorage.CaseOpening` (the timeline, camera and light, ported from
  their three.js prototype), `ReplicatedStorage.CaseCard` (DAILY CASE and the
  result card), and the LocalScript `StarterPlayerScripts.CaseClient` (their
  test: O plays a NEBULA reveal). One line added: an `Uncommon` row in
  `CaseCard.Rarity` (the case has five tiers; theirs had four).
- **The scene is in the place, not in Rojo:** `workspace.CaseScene`, 1400 studs
  over the map's origin. It is their imported `nebula_case.glb` (Toolbox with its
  lid, LatchL and LatchR, and Swatch) scaled to 20.18 studs per metre, with
  their `SetupScene.lua` run once (`FLIP_FRONT = false` for this import: the
  importer had turned the model half round), and a room, workbench and hanging
  Lamp around it from the prototype's layout (`tools/case_scene/build_room.luau`;
  rerun SetupScene after it). ModelStreamingMode is Persistent. **The place has
  to be saved for it to stay.**
- **OPEN on CASE** (`Menu/Daily.luau`) calls `CaseOpening.Play(workspace.CaseScene, {...})`
  with the drop's name and tier, and holds the game off around it
  (`playOpening`): the menu and top row aside, the car camera stood off
  (`CameraHeld`), the player's sky held (Sky would reset the hour the module
  sets), the world's grading, sun shafts, focus, blur, bloom and haze off. EQUIP
  fits the drop on the car there and then; COLLECT puts it all back and the page
  shows the drop as before. Without a CaseScene the old drawn shake and reveal
  card play.
- **The room in layers (2026-11-18, `CaseLook`, `CaseConfig.look`).** Asked to make
  it match the enhance concepts (`assets/generated/ui/screens/enhance2/case_A..C`),
  the opening now plays inside: the case_D room repainted from the opening's own
  last camera and extended (a wall of unlit panels at the back wall's distance),
  the painted bench on a second wall just behind the box, the place's room and lamp
  body hidden, the lights set to the painting (warm lamp, no purple wash), a contact
  shadow and a darkening skirt so the box sits on the bench, a chrome face on the
  swatch in the drop's paint, and the concepts' effects (violet from inside the box,
  on the bench and under the swatch, glitter, dust, halos on the lamp and window).
  The owner's CaseCard is restyled to case_C (glass with its gradient inside, so the
  text is crisp; big name; one rarity chip; leaning EQUIP / COLLECT), and the top
  row every screen wears stands over it (`UI/Screens/CaseTop`: DAILY CASE, which
  closed like COLLECT, and the cash; dressed as the store since 2026-12-09, see
  "The daily case's opening dressed as the store"). Tuning: TUNING.md "The case room"; how the
  paintings were made: `tools/case_scene/README.md`. (The box showing black or
  unpainted the first time it is seen in a session is covered since 2026-11-19 by
  the show's black lead-in.)
- **The show (2026-11-19, `CaseFx`, `CaseConfig.show`).** The owner: "i dont really
  like the direction we're heading - please have another look at the case opening
  animation and really enhance/polish it completely". Looked at again on the
  emulated phone, the opening had a blocky, flat box, no sound, one silver swatch
  for every drop, the same violet for every tier, and a first frame of black room
  and unpainted box. Now: the screen goes through black into the scene and out of
  it; the sun stands in for the lamp so the box has a lit side (ShadowMap lamps
  cannot give one); the focus blur that drew the box in blocks is off; the
  prototype's squash and stretch and rattling handle are in (the owner's
  CaseOpening places the box's parts one by one; every change there is marked
  "Hajwala"); the swatch is a polished chip of the drop itself; every light is the
  drop's tier colour, starting with the lid's seam glowing while the box rattles,
  then a flash, a column of light, sparks, smoke and a ring at the opening, rays,
  glitter and glints round the swatch, each scaled by the tier; there is sound on
  every beat; a tap skips the wait; the card says NEW or what a duplicate turned
  into, its rarity in the game's own tier colour (the owner's table had uncommon
  green, which in this UI means "yours"). The painted room, bench and card of
  2026-11-18 stay. Tuning and what was measured: TUNING.md "The case's show".
  Not checked: any of it on a real phone; the sounds by ear (they were picked by
  name and loudness curve); a PC window; Reduce Motion (the flash and the camera
  kick play regardless).
- **The reel (2026-12-25, `Shared.CaseReel`, client `CaseWheel`, `CaseConfig.reel`).**
  The owner: "change the way it works, have it open and then spin through the options
  kind of above the case - like a csgo case but in 3d over the case"; of the first
  build, the same day: "the idea is there but needs to improve big time, also no need
  for that bouncing animation at the beggning it can be a bit more subtle. the rolling
  and item reveal need to be way better". This replaces the chip that rose out of the
  box, the hops, rattle, squash and stretch, and what this file says of them above.
  - **The beginning is quiet:** the camera moves in, the latches let go, the lid
    swings up in one move that slows into its stop.
  - **The reel fills the frame:** cards 5.6 x 7.2 studs on a drum square to the
    camera, the box's open top under them. They come up out of the box already
    rolling, run past a gold stud over and under the front card (each edge knocks and
    ticks it), and the front card swells toward the camera as the reel slows. (At
    first the front card was a third of the screen's height over a box filling half
    of it, with two leaning neon triangles that read as play buttons.)
  - **A card is two layers** (`UI/Components/CaseFace`): its face (the rarity's foil
    round its ground, the emblem, the name) and the item on a clear sheet of its own
    standing off it, over the card's edge. A common card is lit in the item's own
    colour, so a run of them is not grey. A sun strip is drawn on a windscreen.
  - **The reveal:** the rest go dark and swing away round the drum; the winner spins
    up and forward (one turn, two for an epic, three for a legendary), lands facing
    the camera at `CaseOpening.T.hit`, its item leaps clear of the card, and it sways
    slowly there. Flash, sparks, ring, rays, hit and chime land on that beat.
  - **The server still rolls first**; the reel is told the answer. Its other cards
    are drawn at the day's own odds, tier then item, so what goes by is what the case
    holds and how often; nothing is placed as a near miss (CaseReel.spec).
    (`ref/garage-store-presentation.md` says never a wheel; the owner asked for this
    one, for a free case.)
  - **Nothing tells the drop early:** the box and bench take the light of whichever
    card is passing, which says no more than the card does; the opening's effects are
    the same for every tier, and the drop's own (`show.power`) wait for the winner.
  - **A tap hurries it** (`ctrl:Skip`: the clock runs 7 times faster, to 0.9 s before
    the stop); BACK leaves at any time, the drop is already yours.
  - **The box's walls are plain red enamel** while it plays (`look.enamel`): the
    painted look changed brightness at a hard line down the middle of its front.
  - The pictures are fetched by `AheadPlan` ("case cards") and kept ready from the
    tap on (`HajwalaCaseReady`): the first opening ran some cards past bare.
- **The result (2026-12-25, `UI/Screens/CaseResult`).** The owner: "the ui layout for
  collecting or whatever an item needs to be improved big time" (it was a panel beside
  the box that said the card's name again). No panel: the thing stands in the middle
  of the screen, and under it, down the middle on a dark foot, its rarity (emblem and
  word), its kind and the red NEW flag (or DUPLICATE and the scrap it paid), its name
  as large as fits (gold for a legendary), EQUIP and COLLECT. The name lands with the
  card. EQUIP is there only with a car out, and says EQUIPPED only once the server has
  fitted it. BACK goes as the result comes. CaseOpening drives it as `data.card`
  (Show, Hide, SetTag, Destroy); without one it still makes the owner's `CaseCard`.
- **Lighting.Technology:** their setup sets Future, which a script cannot; the place
  is on ShadowMap, where the scene's lamps take seconds to come up (the first
  beats are near black in Studio). Future is a place-wide change (the world's
  look and phone cost too), the owner's to make in Lighting's Properties.

### The cash as a pill, and its looks (2026-12-06)

The owner, of the slanted chip in the top corner: "the coin counter top right
i hate it". Every take drawn before (the coin round of 2026-11-12, the top
bar's, the top row's and both uniformity rounds) was gathered on one page, and
was "really ai"; eight fresh takes, none slanted, were drawn into a real
capture of the driving screen (`tools/concepts/coin2_jobs.json`,
`assets/generated/ui/screens/coin2/`). The owner: "lets do something like this
[coin2_A_pill] but with the better looking gold coin like this [the struck
coin of the first round]".

- **What it is** (`UI/Components/CurrencyChip`, look "pill"): a dark pill with
  round ends (`Theme.color.block`, 0.12 see-through), the gold coin over its
  left end, as tall as the chip and so a little taller than the pill (0.8 of
  it), the number upright in cream (the cash's numerals, not italic). Measures
  off the concept: `PILL` in the module.
- **The coin** was cut out of concept `coin/coin_A_endblock.png` as a circle
  (`assets/generated/ui/coin/coin_gold.png`, 256 px, rbxassetid
  101981017536077). The flat coin (`Make.art.coin`) stays on prices.
- **Where:** every screen's cash, through `Chrome.cash`. The dealership's
  price is a `CurrencyChip` too and keeps the slanted look.
- **More looks, switchable (the same day; the owner on seeing the pill: "make
  some more variations that match the rest of the game - let me switch
  between the variations").** The LocalPlayer attribute `CashLook` names one
  of `CurrencyChip.LOOKS`, walked by a CASH chip under the ROW chip while
  driving; every screen's cash redraws itself when it changes (`follow`).
  Each borrows something the screen already draws: `pill` (above, the
  default), `glass` (the glass tiles' block and hairline, gold number),
  `line` (that with a sand-gold line along its foot), `roblox` (Roblox's own
  near-black round button), `paint` (the STORE tile's paint as a square
  holding the coin, joined to the tile's dark foot), `ring` (the ringed
  tiles), `gold` (the gold chips, the coin on a dark seat), `cream` (the picked
  tab's inversion), `slant` (the cash before 2026-12-06).
- **Picked (the same day): the pill.** "ok cash do 1": the CASH chip went; the
  eight others stay reachable by `CashLook` alone.
- **Seen:** the emulated phone, driving and on the store's TODAY. Not seen: a
  PC window, right to left, a real phone, the count running.

### The left column's tiles: five more looks and new icons (2026-12-06)

The owner, the same day: "same for the left side menu options, make more
variations. change the icons also etc".

- **Five more looks on the ROW chip** (`TopBar` TILES, after the eight; the
  chip now walks 13): `tile_cream` (the picked tab's inversion: cream, icon and
  word dark), `tile_gold` (the glass with a sand-gold edge and a gold icon),
  `tile_accent` (STORE in the primary action's orange, GARAGE glass),
  `tile_wide` (the glass as two wide short blocks, the icon before the word),
  `tile_widepaint` (those in tile_foot's paint). A tile now has a width and a
  height (`wide`, `tall`), its inks per place (`inks`, `iconInk`).
- **Icons on an ICONS chip** (under ROW, with tiles up; the LocalPlayer
  attribute `TileIcons`): `bag` (the bag and the car, as they were), `tag` (a
  price tag and a wrench), `cart` (a cart and a garage door), `shop` (a shop's
  awning and a steering wheel), `coins` (a coin stack and a car from the
  front). The four new pairs are drawn by `tools/concepts/tile_icons.swift`
  (one 8-cell sheet, filled, on the same 24-unit grid as the others;
  rbxassetid 137564891396223) and work with every tile look.
- **Seen:** the emulated phone, each look and each set, the chips tapped.
  Not seen: a real phone, the store's tabs with the new looks, a PC (no
  column there).
- **Then (the same day): "icons and row need a lot of work. dont make the
  icons - find already existing ones out there. present in an artifact. same
  for the buttons on the left side menu".** 53 store and garage icons from
  open-source sets (Lucide, Phosphor, Tabler, Material Symbols, Font Awesome
  Free, Ionicons, Heroicons) and eight button designs drawn over a capture,
  on the page claude.ai/artifact/A5k88Lufd7xcsiB7G5m2XR (built by a script in
  the session's scratch folder, not kept); 40 more garage icons were added on
  2026-12-07.
- **Icons picked (2026-12-07): "store - s21 , garage - g5".** Ionicons'
  `storefront` and Phosphor's filled `car` (both MIT), in
  `assets/generated/ui/toprow/final/place_icons.png` (rbxassetid
  131602547593398; `PLACES` in `TopBar`), on every look, the desktop's row
  too. The ICONS chip, the `TileIcons` attribute and the drawn sheet are gone.
  Seen on the emulated phone: tile_foot, tile_glass, tile_wide and the
  "finished" row. The button design (B1 to B36 on the page) is still to pick;
  the ROW chip stays until then.
- **The wrench (the same day): "add a button with this icon also ... that
  takes you straight to customize garage with the current car you're
  driving".** A third place, `customize`, up only while driving: it calls
  `GarageView.visit()`, the car menu's CUSTOMIZE route, so the car is parked,
  the garage opens on it, and BACK seats you in it again. The icon is Font
  Awesome Free's `wrench` (CC BY 4.0: **it needs a line in the game's
  credits**). On a PC's row it is the icon alone after GARAGE.
- **Three in line, so smaller and without words** ("make sure the csutomize
  tool button is in line with the other buttons"; "slightly smaller and also
  some without text"). NATL starts 124 px under the column's top on the
  emulated phone; three 52 px tiles need 168. Square tiles are now 38 px
  (`TILE.small`), the icon alone, each taking taps 46 x 43; three measure 124.
  The wide looks keep their words. The LocalPlayer attribute `TileWords`
  (true) brings the 52 px tiles with words back. The store's pop-outs start
  4 px under the column (10 before), to stay off the steering pad.
  Seen on the emulated phone: tile_foot, tile_discs, tile_line,
  tile_widepaint; the wrench tapped, and BACK. Not seen: a pop-out under the
  three, a PC window, a real phone.
- **The menu as a square (2026-12-08): "instead of making it a line make them
  like a square shape and have the exit vehicle button be one of them that
  shows up when u get in car (alongside tuning)"; "make the exit button icon
  instead of an x like the door exit sign thing".** Two by two on a phone:
  STORE and CARS on foot, TUNE and EXIT under them in the car; EXIT has left
  the row. It ends well above NATL, which the line's TUNE overlapped by 14 px.
  EXIT's icon is Phosphor's `sign-out` (MIT), "the 3rd option looks best";
  `ExitIcon` run / door brings back Material Design Icons' `exit-run` (Apache
  2.0) or Tabler's `door-exit` (MIT), all in
  `assets/generated/ui/toprow/final/exit_icons.png` (rbxassetid
  99863629109786). A PC's row still says EXIT in words.
  Then "still thinking between line and grid, make some more options of just
  those 2": `TopMenu` (SHAPES in `TopBar`) line / line_icons / rail / across /
  strip and grid (default) / side / small / big / wide (then bigicon and
  storetop, below), with `ExitRed`,
  `TileGlass` and `StorePlain` over any of them. The three that stand down the
  side keep EXIT on the row: four would stand over NATL. `TopBarSwitch`'s
  three rows under the cash pick them (`HudScoreHideSwitch` hides them); once
  picked, delete it. block, icons, mini and round by the attribute alone.
  Then "i like the way the icons look but they just need to be more lively yet
  simple ... while keeping incons the same": the same drawings, in colour
  (`TileLively`, LIVELY in `TopBar`: now / ink / sunset / warm / rise
  / bright; gold, coral, rose and violet across the four) and moving
  (`TileMotion`, `TileMoves`: still / tap / alive (default)). The shop hops,
  the car goes up on two wheels, the wrench turns, the arrow leaves its door:
  under a finger, as TUNE and EXIT come up in the car, and with alive one
  every 3.5 s on foot or parked, never while the car moves. Nothing moves with
  Roblox's reduced motion on. The switch's rows are now the colour, the
  motion, and the shapes stepped through with RED EXIT and GLASS;
  `StorePlain` is by the attribute, and only "now" warms STORE.
  Those were "just a recolor": "the buttons have to actually appear better
  looking". Twenty designs went on a live page (Hajwala Menu Icons,
  https://claude.ai/artifact/GXUqBPGh7wjtoh5KdZU2Zs), and "implement in game
  along with current options - sunset fade and raised": `TileLively` fade (the
  default) and raised, drawn by `TileRaised`: a soft square with a lip under
  it, whose face goes down onto the lip under a finger. They take every shape,
  GLASS and RED EXIT. The art is `tools/concepts/raised_tiles.py`'s, a
  shadow always its own picture: with the white icon in one, Roblox drew a
  grey line round it.
  Then "add the ability for me to chose colors for even the new variants (raised
  etc) and also arrows to actually move the layout as a whole": the art is one
  white sheet the game colours (`TilePaint`), from 13 palettes (`TilePalette`)
  or a colour for each button (`TileColor_store` / `_garage` / `_customize` /
  `_exit`), with the icons' ink `TileInk` auto / white / dark / gold. The flat
  ink, warm, rise and bright take the colours too; now and sunset have none.
  `TileNudge` (a Vector2, px) moves the whole menu, kept on the screen; EXIT as
  a disc on the row stays there. The switch is tabs now: LOOK, COLOR (palette,
  ICONS, which button, 32 swatches) and LAYOUT (shape, RED EXIT, GLASS, the
  arrows: 3 px a tap, held they go on). In Studio each change is printed as a
  `[Menu]` line, since attributes go when Play stops.
  Then "wide in grid is growing on me make some more variants": twelve on the
  same page, and of them "add this" (Big icon, Store on top) "also correct the
  spacing with the one in game right now". `TopMenu` bigicon: the word, then
  its icon at 50%, 1.7 times a wide tile's, cut off by the button's far end (a
  CanvasGroup, as a plain frame does not cut what is turned); the flat looks
  keep it whole. storetop: STORE as a 166 x 34 px bar over CARS, TUNE and EXIT
  at 52 x 41 (`STORE_BAR`, `tileRect`); on foot CARS stands alone under it.
  wide: the word 13 px (11 before) and the icon with it in the button's middle
  (`TileRaised.pair`). Left and right of them, px: STORE 10 and 17 before, 11
  and 11 now; EXIT 10 and 26, 17 and 17.
  Then "narrow to just the wide options, with tap, change red exit from full
  button red to just the inner icon red maybe, add a size option also". The
  switch offers only wide (the default), bigicon and storetop, and the motion
  is tap (no STILL / TAP / ALIVE); the rest by `TopMenu` and `TileMotion`
  alone. `ExitRed` reddens the icon and leaves the button its colour: a thin
  white edge round the red "looks wierd should not be so promminent but just
  like the white etc but red same opacity", so it is the white icon's twin in
  #ff3b30 (`TilePaint.RED`; a lighter red on the dark flat tiles and the row's
  disc). `TileSize` is
  the whole menu's size, 80 to 150 percent, 5 a tap. LOOK now holds the look
  and the shape; LAYOUT the size, RED EXIT, GLASS and the arrows.
  Then "bring all the other layouts back too with the current adjustment
  settings for me to try everything": LOOK's second row steps through all
  sixteen, the wide ones first, block, icons, mini and round among them. round
  is `dusk_circle` now, so it takes the looks and the colours (its raised
  circle is drawn by `TileRaised`, not from the sheet). In line, line_icons
  and rail EXIT is still a disc on the row, which SIZE, the colours and the
  arrows leave alone; RED EXIT works on it.
  **Settled the same day: "color - orange and rest of settings here"**, two
  screenshots: LINE, FADE, the orange palette, 90%, 6 px left of its place,
  RED EXIT. They are the defaults and the switch (`TopBarSwitch`) is gone;
  everything above stays by its attribute (`ExitRed` = false: white).
  Eight concepts of STORE over the other three in the game's own colours
  (`make_storetop_jobs.py`, on the same page) came just before, not taken up.
- **Three designs picked to try (the same day): "ok implement these ones in
  game", B25, B26 and B11.** The ROW chip walks only these: `tile_painted`
  (the default: 36 px squares, 10 round, 6 apart, the sunset paint, no edge,
  white icons), `tile_dark` (the same in the dark glass with a hairline, cream
  icons), `tile_discs` (38 px, the tools' near black). The earlier looks stay
  by `TopRow` alone. Each seen on the emulated phone by tapping the chip. More
  concepts of B15 (a bright tile, a thick dark outline) are on the page, B37
  on.
- **Lower, further right, a tiny bit bigger, and colour schemes (the same
  day, the owner of those three: "i like them").** The squares are 39 px, 4
  apart (36 and 6 before), the discs 40, 3 apart (38 and 5); the column stands
  10 px further right and 5 lower (`TILE.right`, `TILE.down`). The NATL pair
  went 6 px down to make the room (`natlDrop` in SunsetControls): the last
  tile ends at 136, NATL starts at 136. `SCHEMES` holds eleven colour schemes
  beside each look's own; a COLOR chip under ROW walks them (the LocalPlayer
  attribute `TileColors`: trio, dusk, store, gold, sand, sign, green, tail,
  signal, night, teal). The painted squares take a scheme as paint, the dark
  squares and the discs as their icons' colour. Type checked only; not seen in
  the game (the owner: "no testing required for this one").

## Don'ts

- No literal `Color3`, font or size in UI code: read `UITheme`.
- No gradients on controls, no drop shadows on text, no emoji.
- No sodium on anything that cannot be pressed, chosen or paid (a price).
- No text on the world without a surface behind it.

## The store's page size and the upper buttons (2026-12-08)

The owner: "reduce the store page size overall", "keep the exact same layout
but make it smaller", "keep the buttons with the menu as well". Five sizes and
an attached / detached switch were tried in the game; picked: "vary 1 attached
is a good size just needs to be moved down a little kind of centered below the
bar". So on a phone each store page is drawn as before and scaled to 76%
(`Store.PAGE.phone`; a PC's is 1), BACK and the tabs stand on it, as wide as it
and sized with it (`JOIN`), and the two are one piece in the middle of the room
under the top bar. The cash keeps its size and corner. A swipe divides by the
same scale. The test buttons, `StoreSize` and `StoreDetached` are gone.

**On a PC too (2026-12-17).** The owner, of the store and Settings on a PC:
"better format store and settings pages for pc, dont make them so big or take
up the whole screen". A PC's store page was drawn at 1 with its tabs across
the whole top row. Now a PC's is a phone's arrangement: the page at 72%
(`Store.PAGE.pc`), its tabs on it and as wide as it, the ✕ beside the tabs'
right end, the piece in the middle of the room under the top row (`JOIN.up.pc`
= 0). Settings on a PC is laid out as before and then drawn at the size that
makes it as tall as the store, from the tabs' top to the page's foot
(SettingsDeck `size`), so `Store.PAGE.pc` sizes both. A PC's ✕ and the daily
case's BACK keep their own size and corner. Measured in a 1064 x 510 window:
the store went from 79% of the screen's width and 77% of its height (tabs in
the top row besides) to 58% and 62%; Settings from 55% and 69% to 52% and 64%.
Not checked at other window sizes.

The owner, the same day: "looks good but can be slightly bigger": `Store.PAGE.pc`
is 0.8 (the store 64% of the screen's width and 69% of its height in that
window).

**MY CARS on a PC (2026-12-17).** The owner: "work on the my cars page
formatting for pc as well, review every element". Each element was measured
in a 1064 x 510 window with eleven cars owned, and three were changed, on a PC
only:
- **A card's name** stood on the card's slanted outline and near its foot,
  and was as big as the picked car's name on the bar. A PC's card
  (`CarCard`'s `desk`, its `DESK` measures) draws it at 25/150 of the card's
  height (30 before), its line at 124/150 (128) and 17/150 in from the
  slanted side (9).
- **DEALERSHIP's word** was small in a long block: the word is 0.52 of the
  block's height (`DEALER.word.pc`; 0.42 on a phone) and the block 216 wide
  (`PC.dealerW`, 248 before).
- **The filters** were small beside the bar's actions: 42 x 80 (`PC.filterMin`,
  `filterMinW`; 36 x 70 before).
Left as they were: the name and the cash in the top row, BACK, the bar (its
painting, name, IN USE, star, CUSTOMIZE and the action), the cards' pictures
and ticks, the strip's shades and its scroll bar. The bar's middle is empty on
a wide screen (about a third of its length); nothing was put there.

**Two more PC arrangements (2026-12-17).** The owner, of that pass: "i wanted
you to not polish but reimagine possibly a better layout for pc if you see one
fit. you can make a couple". `UI/Screens/CarsDesk.luau` draws two, beside the
ribbon, on a LAYOUT chip in the top row left of the cash (a PC only; the
LocalPlayer attribute `CarsDesk`: "page", "side", anything else the ribbon;
Menu/Cars lays the page out again when it changes):
- **page**: a page in the middle of the room on the store's and Settings'
  lines (`Store.place`). A panel with the filters, DEALERSHIP and the cars in
  a grid three across; beside it a panel with the car picked painted large,
  its name, IN USE or its price, the star, CUSTOMIZE and the action; the ✕
  beside its corner.
- **side**: the game left in sight. A tall panel down the screen's far side
  with the filters, the cars two across and DEALERSHIP along its foot; the car
  picked on a short bar in the near bottom corner; BACK under Roblox's button.
Both grids scroll up and down, so a mouse wheel moves them (the ribbon's row
must be dragged). Neither is mirrored for a right-to-left language yet, and
neither has the ribbon's shades on the game. Seen in a 1064 x 510 window with
one car and with eight; a filter was tried on "side". Picking a card, the
star, CUSTOMIZE and the action were not pressed. Awaiting the owner's pick;
the ones not picked, the chip and the attribute go then.

**Two made of the ribbon's pieces (2026-12-17).** The owner, of the page and
the side: "solid but can you keep the dna kind of of 1 but just really think
through some other layouts please, and make sure they make sense".
`UI/Screens/CarsBand.luau` draws two from the ribbon's own pieces (the painted
bar, bare slanted cards on the shaded game, DEALERSHIP in gold with its glow,
BACK under Roblox's button). The chip's order is now ribbon, block, corner,
page, side (`CarsDesk.LOOKS`).
- **block**: one band along the foot. The cards in two rows on the near side,
  the upper row stepped along the slant; the car picked on the painting grown
  from a bar to a block on the far side, its roof standing over the block's
  top as it stands over the ribbon's bar, with the star, CUSTOMIZE and the
  action in a row under it. DEALERSHIP over the cards' far end, the filters
  over their near end. One row along the foot while every car fits in one.
  Why: twice the cars in sight in a lower band (in a 1694 x 720 room six
  across, so all eleven cars and the + show with nothing to scroll), a larger
  picked car, the action in the bottom far corner. The rows scroll sideways
  under a mouse wheel when there are more.
- **corner**: the ribbon turned at the corner. The cards two across up the
  screen's far side, scrolled by the wheel (the dealership's list is on that
  side too); the ribbon's own bar along the foot, as long as what is on it
  (1220 at most) and ending at the cards; DEALERSHIP over the bar's far end;
  the filters over the cards. Why: the bar has no empty middle, the game's
  middle is clear, and the buttons are beside the list.
Not mirrored for a right-to-left language yet. Seen in a 960 x 460 window
with ten and eleven cars: a card picked, the star, the wheel in both, and the
console clean. CUSTOMIZE and the action were not pressed, arrow keys not
tried, other window shapes not seen; the block's last nudge (the car a little
further along, so a tall car's nose clears its name) was not looked at again.

**Narrowed to the ribbon and the page (2026-12-17).** The owner: "narrow down
to layout 1 and 4, then make improved versions of each. for 4- the bxes dont
need to be slanted". The block, the corner (`CarsBand.luau`, deleted) and the
side (cut out of `CarsDesk.luau`) are gone. The chip now steps four
(`CarsDesk.LOOKS`): ribbon, ribbon2, page, page2.
- **ribbon2** (UI/Screens/Cars `TIGHT`): the bar as long as what is on it (the
  car, 330 for the name, the three actions), DEALERSHIP on the bar's line at
  the row's far end where the row leaves it room, the filters over the far
  end as before, and the cards at 0.9 of their height, six across.
- **page2** (`CarsDesk`): straight cards with a 10 gap (CarCard's `straight`:
  upright sides, plain round corners, a stroke for the outline), and the car
  picked standing on the sunset the garage's sheets wear
  (`Make.art.sheetHeadCar`) across the top half of its panel, sinking into the
  panel's colour.
Seen in a 960 x 460 window with ten cars; on page2 a card picked and the star
pressed. CUSTOMIZE, the action and arrow keys not tried. Awaiting the pick of
one; the other three, the chip and the attribute go then.

**Two left, each refined (2026-12-17, later).** The owner: "narrow to 4 and 1,
refine and polish each more, make sure for 1 its not too long and the car
boxes could be a bit smaller, for 4, spacing etc can be improved". The chip
steps two now (`CarsDesk.LOOKS`): ribbon, page. ribbon2 and the slanted page
are deleted (ribbon2's `TIGHT` with them).
- **ribbon**: first tried as ribbon2 pushed further (bar 250 for the name,
  cards at 0.8, seven across); the owner, seeing it: "doesnt look good right
  now, dont just reduce length of ribon but all". So a PC's ribbon is the
  phone's arrangement unchanged, the whole body drawn smaller: `BODY` in
  UI/Screens/Cars, 0.88 on a phone, 0.74 on a PC. DEALERSHIP's metrics are
  divided by the phone's 0.88 on both, so it shrinks with the rest. Lesson:
  for this owner "smaller" on a settled screen means the whole piece in its
  proportions, not one part cut.
- **page** (`CarsDesk`, the straight one): nothing slanted now (the filters are
  the straight raised tabs); one step (`K.pad` 16) inside a panel, between the
  two panels and from the filters to the grid, `K.near` 10 between cards and
  between buttons; the cards run from the filters' near edge to DEALERSHIP's
  far one (the scroll bar stands in the panel's edge) and whole rows fill the
  panel to its foot (a card grows taller for it, down to 1.6 wide for its
  height); the picked car's panel is laid from its foot up (action, star and
  CUSTOMIZE, state, name) and the sunset takes the rest, so no empty stretch.
Seen in a 1064 x 510 window with ten cars: on the page a card picked, the
star and the RWD tab pressed; on the ribbon one capture after the change.

**The filter tabs, tried off (2026-12-17).** The owner: "tentitvaely im
thinking about removing the sorter, fwd,rwd awd". A TABS chip beside LAYOUT
(a PC only) sets the LocalPlayer attribute `CarsTabs` to "off": every PC
arrangement is drawn without the tabs, Menu/Cars shows every car, and the
ribbon's DEALERSHIP stands where the tabs stood. The star tab goes with them,
so a starred car is then marked on its card and nothing more. Awaiting the
owner's word; if the tabs go, the chip, the attribute and the tabs' code go.

**The page, without the tabs (2026-12-17, last).** The owner: "ok go with
layout 2 with tabs off, but create more options for the right side pannel as
spacing seems off right now... you can also shorten the whole thing a bit.
also polish refine and visually optimize the whole thing". A PC's MY CARS is
now the page alone (`UI/Screens/CarsDesk.luau`); the ribbon (`Cars.luau`) is a
phone's, with its tabs. Gone: the PC ribbon (`BODY.pc`), the LAYOUT and TABS
chips, the attributes `CarsDesk` and `CarsTabs`, the page's filter tabs.
- **Shorter:** the whole page is drawn at `K.size` (0.92) about the middle of
  the store's place, every piece smaller together.
- **DEALERSHIP** stands over the cars' panel's near corner, `near` above it
  (as it stands over the ribbon's bar); the grid fills its panel. With every
  car owned there is no DEALERSHIP and the panels take its line.
- **The picked car's panel**, three arrangements on a PANEL chip (the
  LocalPlayer attribute `CarsHero`), awaiting the owner's pick:
  | `CarsHero` | Sunset | Name | Chip (IN USE, RENTED, a price) |
  |---|---|---|---|
  | `under` (unset) | Across the panel's top | Under it | Far end of the name's line |
  | `over` | Down to the buttons | Written over its foot | The picture's top corner |
  | `inset` | A framed picture, a pad in | At the panel's top | Far end of the name's line |
  In all three the chip is a straight rounded block and stands where nothing
  moves for it: the empty band a car with nothing to say left between its
  name and the buttons is gone, and the name takes the chip's room when
  there is none. The buttons keep their places in all three.
Seen in a 1064 x 510 window with ten cars: each arrangement once; a car
picked (the name widens as the chip goes). Not tried: CUSTOMIZE, the action,
arrow keys, other window shapes. When the owner picks: the chip, the
attribute and the other two arrangements go.

**The cars' panel, three arrangements too (2026-12-17, last).** The owner:
"left pannel show both old and new options, also make an old option that has
the dealership button up top stretch whole length. resize the left old panels
to be like the new ones". A LIST chip beside PANEL (the LocalPlayer attribute
`CarsList`):
| `CarsList` | DEALERSHIP |
|---|---|
| `over` (unset, the new one) | Over the panel's near corner; the grid fills the panel |
| `in` (the old one) | In the panel, 190 wide at the far end of a line over the grid |
| `wide` (the old one, stretched) | In the panel, that line's whole length |
The panels are one size in all three: with DEALERSHIP in the panel the page
is its line shorter and stands in the middle as before. `cardAspectMin` went
from 1.6 to 1.45 so three whole rows fill the panel under DEALERSHIP (at 1.6
a cut fourth row showed). Seen in a 1064 x 510 window: `in` and `wide` once
each. When the owner picks: the chip, the attribute and the other two go.

**The picked car's panel settled, its own sunset, no ticks (2026-12-17,
last).** The owner: "i think right pannel 1/3 looks the best but see what you
can do to improve the background more as it may be just reusing the old one
maybe you can make a similar but better for this layout", and "for the left
pannel remove the tick icons".
- The panel is `under` alone; `over`, `inset`, the PANEL chip and the
  attribute `CarsHero` are deleted.
- The old background was the garage sheets' strip (550 x 126) cropped to the
  panel's 4:3, so only its plain middle showed, stretched. Three sunsets were
  painted for the panel's shape (`tools/concepts/cars_head_jobs.json`,
  Runware, $0.10 for the three; 800 x 597 in `Make.art`), on a BACK chip (the
  LocalPlayer attribute `CarsHead`):
  | `CarsHead` | Picture |
  |---|---|
  | `glow` (unset) | The sun just set: a glow on the horizon, dunes and palms at both edges |
  | `sun` | A large sun in the middle (the car covers it; its glow shows round the car) |
  | `road` | The sun to the near side, dunes and palms on the far side, a road's ground |
  | `old` | The garage sheets' strip, to compare |
  Their own ground is near the panel's colour, so the fade into the panel is
  0.22 of the picture's height for them (0.4 for the strip).
- The cards on this page have no tick (`CarCard`'s `noTick`); IN USE is
  still written on the car you are in.
Seen in a 1064 x 510 window: `glow` and `sun` once each, with one car owned.
`road` was not looked at in the panel. When the owner picks: the chip, the
attribute and the others go.

**The sunset's dark run down the panel (2026-12-17, last).** The owner: "the
backs looks good but you have to make the bottom part (the dark part) kind of
stretch and transition down into the dark behind the buttons". The sunset's
foot now fades into the panel's colour over 0.34 of its height
(`headSinkOwn`, was 0.22), and under it a block of that colour (`Run`) goes
on behind the name and the buttons, thinning to nothing by the panel's foot
(`K.headRun`), so there is no line where the picture ends. Seen once, with
`glow`.

**MY CARS on a PC, settled (2026-12-17).** The owner: "finalize list 3 back
1". `CarsDesk.luau` is now one layout: DEALERSHIP in the cars' panel its
whole width with the grid under it, and the sunset with the sun just set
(`Make.art.carsHead`). Deleted: the LIST and BACK chips, the attributes
`CarsList` and `CarsHead`, the other two places for DEALERSHIP, the other
two sunsets' ids and the old strip's use here (the garage's sheets still
wear it). The page keeps the height it had on the chip. Checked in code in
Play: no chips, DEALERSHIP as wide as the panel's inside, the picture loaded.

The same message asked for new upper buttons for the store, the garage, the
cars and the settings, drawn in HTML over the game's own captures: ten
designs, A to J, on https://claude.ai/artifact/GXUqBPGh7wjtoh5KdZU2Zs
(earlier rounds linked at its foot). Nothing picked yet, nothing built.

Settings' CONTROLS and AUDIO drew their rows at the panel's foot, mostly cut
off: the panel's list stacked its `WarmBounce` glow as a first row. A panel's
rows now sit in a frame of their own (`rowsIn`).

## The raised orange on the menus (2026-12-08)

The owner: "do some work on cohesion and asthetics ... the color scheeme we
were going for in the shop and the left side menu buttons ... just a light
polish". Four looks over eleven screens are on the page linked above. Picked:
**B, raised**, for the starter cars, the first plate, the driving HUD, MY CARS
and the garage ("but make the button not slanted", of the garage's BUY). The
store, the dealership, Settings and the buy sheet were not picked and keep
their flat orange.

- **The main button** (`Button`'s `raised`, `Theme.raised`): the left menu's
  fade (#FFA858 to #FF3D54), its lip and white words. CUSTOMIZE is the same in
  white. The face stands `Theme.raisedLift` (4) over the button's box, so a
  button centred in a bar goes half that lower. Off, the face fades where it
  stands and the lip goes.
- **Corners**: slanted blocks on those screens are `Make.art.round` (a sixth
  of their height; `Make.slant`'s `round`, `Make.shape`), panes and car cards
  `Make.card`. The HUD's gear tile too.
- **The garage's panel** is straight, so BUY and SHOP PLATES are
  (`Button.straight`).
- **BACK** (`Chrome.title`) is one block on MY CARS, the garage and the
  dealership: rounder, its word 0.48 of its height, no Arabic. The store's
  stays `crisp` beside its crisp tabs.
- **The top row's discs** are the menus' dusk (`Theme.color.block`), not black.
- MY CARS' ribbon look has no gold line under the top row; its band fades out.

## The store cleaned up, and its button colours (2026-12-08)
The owner's pick of four versions of the store at its 76% size ("this looks
good, cleaned up": A). Every piece stays where it was and still leans.
- **BACK and the tabs** are raised (`Make.raise`): solid blocks over a 4 px
  lip, light words, no coloured line under them. `Chrome.title{raised}` and
  `TabBar{raised}`.
- **Every action is the raised straight button** (`Button{straight, raised,
  fade}`): OPEN FREE, BUY SET, the plate's BUY, and a BUY on both passes.
- **TODAY:** the set's time left is a chip beside its name, its parts stand
  apart with their own pictures, its price has no strip behind it. A drop's
  card has no kind label and no price tag; its whole outline is its rarity's
  colour; a long name takes two lines. The case has OPEN FREE (the toolbox is
  still a tap too) and its days' numbers stand inside their marks.
- **PLATES:** as wide as TODAY. The banner says the plate alone, a card shows
  the plate and its price, the poster has no title.
- **PASSES:** both cards the same size, shorter lines, no second price.

**Colours:** `UI/Fade` holds the nine fades the store's buttons can wear, the
left menu's earlier ones ("collect the other gradients we used before, there
was like a pink/purple one before"). The LocalPlayer attribute `StoreFade`
names one: unset or "orange", "pink" (TUNE's, `#F8609A` to `#A545D6`), "gold",
"sunset", "violet", "rose", "plum", "indigo", "amber". A test button in
the store's top row, left of the cash (where Settings had VARY), walks them on
a phone until the owner picks (it stood in the lower left until the owner
asked to "move the vary color button in store to make space for the back
button").

**Height:** a phone's store stands 19 reference pixels above the middle of the
room under the top bar (`Store.luau`'s `JOIN.up`), set by the owner by hand,
2026-12-09.

**BACK beside the page's foot** (the owner, 2026-12-09: "back button bottom
left", then "reposition the back button to be in a better spot", then
"positioned better and slightly bigger" with the colour test button "out of
the way"): `Chrome.back`, the menus' raised title block, 42 reference pixels
tall on a phone (36 before; 46 on a PC, 42 before), 12 from the room's left,
its foot level with the page's foot, on the store (a phone's) and Settings
alike, so both put it on the same spot. Where there is no such page (a PC)
it stands in the screen's bottom left corner. The store's header is the
tabs alone, sharing its whole width. Measured on the emulated phone: BACK
79 x 35 at 10, 241 on both, its foot at 275.8 (the store's page ends at
276.1, Settings' body at 275.7); before, 69 x 29 under each page.

BACK is a fixed 96 reference pixels wide on a phone (104 on a PC), so a
page can keep clear of it: `Chrome.backRight(touch)` is its right edge.
Settings' body, centred, is narrowed (not moved) until its left edge is
`BACK_CLEAR` (14) past it (the owner, 2026-12-09, on their phone: "back
button seems to overlap a bit on settings page"). At the owner's phone's
size (`ScreenSim` 724 x 354, room 844 x 413) the body ran about 9 reference
pixels under BACK; now it starts 12.6 px (14.7 reference) clear, 599
reference pixels wide against 647. The emulated phone's body was already
clear and is unchanged (108.5, 19 px from BACK).

**One set of lines on a phone** (the owner, 2026-12-09: "synthesize the
vertical alignment between settings store and back button more"): the
store, Settings and BACK all take three lines from `Store.place`
(`Store.tabsTop`, `Store.backLine`): the store's tabs' top, its page's foot
and the tabs' height. Settings' panels run from the tabs' top to the page's
foot (they stood 2 lower before; their top is level with it now); BACK is
as tall as the tabs, and its lip, not its face, ends on the page's foot,
as the tabs' lip lands on the page's top (OUTLINE, which has no lip, comes
down to the same foot). Offsets are whole reference pixels, so each is
rounded, not cut. Measured, emulated phone / the owner's phone's size
(`ScreenSim` 724 x 354), screen px:

| Line | Store | Settings | BACK |
|---|---|---|---|
| Top | tabs 13.9 / 19.6 | 14.1 / 19.7 (14.9 before) | |
| Foot | page 276.1 / 299.7 | 276.4 / 299.5 (275.7 before) | lip 275.8 / 299.4 (279.1 before) |
| Height | tabs 35.1 | | 34.8 (the same 42.4 reference, rounded) |

**BACK is LIGHT** (2026-12-09: six looks were tried behind a test chip,
RAISED, ARROW, OUTLINE, LIGHT, TILE and PILL, and the owner picked "option 4
light for the back button"): CUSTOMIZE's light raised block (`Theme.raised.
light`, white over its `#A8998C` lip) with ‹ BACK in dark `#1A1423`. The
other five, the `BackLook` attribute and the chip are removed.

## TODAY comes alive (2026-12-11)

The owner, after the gold STORE tile: "expand and liven up the store a little
maybe and also polish it ... surprise me". Thirteen moving concepts in two
rounds were drawn over captures of the store
(https://claude.ai/artifact/BvPgxPhSjmHGsobRrtteUh); the owner: "for now just
implement number 1". Concepts 2 to 13 are not built.

**The case, its lid lifting (2026-12-25).** The owner: "next enhance the free case
system as a whole. visually how it looks in the store first"; then, of three looks with
the reel in the store: "the store preview of the case should not have that wheel just
the case like it was before but just make the animation etc better". Those looks and
their chip are deleted. The box stands still
(it rocked and hopped before) and its lid lifts on its hinge and settles, slowly, on the
rays' own beat, with gold light in the gap that grows with it.

It is drawn in layers made beforehand by `tools/concepts/case_store_cut.py` from the
1200 px paintings: the body with the gold inside, the lid, the light out of the gap, and
the box shut. Two sheets, a 320 px cell for a box up to 300 wide and a 508 px one above
(`UI/Components/CaseLid` picks), because a GUI picture has no mipmaps. For its first day
it was one 512 px picture cut in the game into 130 upright strips: "it looks really bad
an pixelated now ... polish and refine it comepletely". Until the sheets have ids in
`Make.art.caseStoreSmall` / `caseStoreLarge`, the old picture is shown whole, its lid still.

While today's free case waits, the case on TODAY calls as the STORE tile does
(`UI/Shine`, the lights StoreBubble first drew, shared by both now):

- **Rays and light** turn and breathe behind the toolbox (`Call` in its box).
- **The lid lifts and settles** (above).
- **A red FREE flag** leans on its top corner, swaying.
- **A light crosses OPEN FREE**, and a **ring** leaves today's day mark.

The week's set has a light across its banner every few seconds whether or not
the case waits (`Glint`, in the banner's own leaning shape). The page's pieces
rise 0.06 s apart (0.03 before). Numbers: `STAGE.call` and `GLINT` in
`UI/Screens/StoreShelf.luau`. Once the case is opened the call is gone and
the toolbox stands shut and still. All of it is still under Reduce Motion.

Measured on the emulated phone: rays, light and flag stand whole, nothing
clips them. Not checked: a PC, Arabic, the call going once the case opens.

## The garage dressed as the store (2026-12-09)

The owner: "the same light polish you did for the store do for the buttons in
the customize shop ... the back/exit option is kind of where the current my
cars option is and top where back is right now put a my cars option ... the
car model ... not in a bubble". Built in `UI/Screens/Garage` (`buildTiles`,
`tilesClean2x`, `tilesCards`) for the settled rail and head (`GarageRail`
clean2x, `GarageChrome` left_rev); every other rail or head is untouched.

Every version:
- The six part tiles are raised blocks over a lip (`Make.raiseBox`), solid as
  the store's tabs are. The panel's sub-tabs are raised the same way
  (`TabBar`'s `raised` on a straight bar), and its action is in the store's
  button colour (`Button`'s `fade`).
- BACK is a raised dark block at the bottom left where MY CARS stood, on
  REV's row; REV is raised too (`Rev`, the slot's `RevRaised`). The dark
  raised block is `Theme.raised.block`.
- MY CARS is a raised slanted block in the head where BACK was, light while
  picked.
- The car's name has no block: its word with a dark edge, the drive in gold
  beside it.

Its places are version 4 (D) of six built that day, the owner's pick: "for
pure positioning of everything - use version 4". The other places (the name
on the floor or over the car, REV under the car) were removed. The
LocalPlayer attribute `GarageDress` = "old" brings the garage as it was.

Its colours are **"orange pick"**, the owner's pick (2026-12-09: "for the
customize garage lets go with option 3") of eleven schemes walked by a COLORS
button ("make some more and let me cycle those"): the dusk blocks
(`#20182B` over a `#0E0914` lip, cream words) for the tiles, MY CARS, BACK,
REV and the sub-tabs, and the picked tile, sub-tab and MY CARS in the store's
button colour (`Fade`); the icons in the tiles' words' colour.
`UI/GarageColors.luau` holds that one scheme; the other ten, the COLORS button
and the `GarageColors` attribute are removed. Captures of all eleven stay on
the artifact's index.html.

### The garage's cards by rarity, and what only VIP has (2026-12-23)

The owner: "make the effects of legendary/epic etc better in the garage ...
for the 'exclusive items' ... make sure they are also a bit different and have
instead of the price at the bottom to purchase - something taking u to the VIP
pack ... a full polish and refinement of the right side of the garage UI".
Built in `ItemCard`, `Theme.tierCard`, `tilesCards` (PC and phone alike) and
`GaragePanel`:
- **Each tier has a ground of its own** and each step up adds something that
  moves: common the plain card, rare blue and still, epic violet with a light
  running round its rim and a sheen, legendary gold falling to bronze with
  rays turning behind its picture (which rose and settled until the owner
  asked, the same day: "make sure the items in the boxes dont acutally
  move/wiggle"; no picture moves now, in any look). Not orange: orange is the picked
  tab's and BUY's. It stays on the card; nothing plays over the screen. (The
  store's TODAY has cards of its own, `DropCard`, and is as it was.)
- **What only VIP has** (`Entry.only`, from `vipOnly`) is the packs' foil
  (`Prize.foil`) with a VIP plate, the name on a dark band, and VIP PACK › in
  ink on gold where a price would be. A tap on the card tries it on, a tap on
  that line or on the gold VIP PACK button in the foot opens the VIP showroom
  (`GaragePanel` `openPack`), whose BACK returns to the same car, page and
  item, still tried on. Owned, it reads ✓ OWNED or ON CAR like the rest.
- **The foot**: the name large with its rarity under it, BUY with the price
  (said once), and ✓ ON YOUR CAR as green words, not a faded button. It speaks
  only for the page it is on: something tried on elsewhere stays on the car
  and is offered on its own page (`triedHere`).
- **The scroll track wears the rarities it runs past**, so the rare ones far
  down thirty paints show from the top. The picked card's outline is white,
  since gold is legendary's.
- Order: stock, then rarity, then price, then what only VIP has.

**Versions to choose from (2026-12-23), settled the same day.** The owner
asked for versions of the boxes and of the VIP cards to choose from, on two
buttons beside the panel. Three rounds: five and five (neon, slash, metal,
beam; black, holo, bar, burst), of which "i didnt like any of the new 'boxes
color' vars u made. for vip - 1,3,4 are not bad ... see if u can redo the
entire box design to just be better and less ai looking"; then fifteen flat
box looks and eight VIP looks (blocks of one colour with hard edges, no glow,
no light round a rim). **Picked: the first of each, the cards as described
above**: "lets go with boxes color 1. then vip foil but save options 2/3 later
for something perhaps in the future". So:
- The buttons, the `GarageBoxes` and `GarageVip` attributes and every other
  look are deleted (commits 6c68fe2, 42f9a25 and 50b8f65 have them).
- VIP's 2 and 3, `holo` (a hologram) and `bar` (a bar of gold), are kept in
  `Components/CardLooks` for later. Nothing wears them: `ItemCard` draws one
  when its `vipLook` prop names it.
- What stays from the rounds: no picture moves in any card ("make sure the
  items in the boxes dont acutally move/wiggle"), and the VIP plate stands top
  right, off a flame's pipe.

**The flames' pictures (the same day):** "for the exhausts flames- please make
the images better and more centered in the boxes". Each style is a picture of
its own (`Make.art.flames`, by ExhaustStyles id), composed by
`tools/concepts/flames_cut.py` from the store's own tip and flame paintings,
coloured by heat, centred by what is seen, 320 px: Classic one tongue, Crackle
ragged licks and flecks, 2-Step a ball of fire, Blue Flame a long torch. The
store and the packs show the same ones (`ItemPicture`).

## Settings overhauled (2026-12-09)

The owner: "the same button treatment and work do for the settings page but
also completely overhaul the settings page ... the time adjustments should be
there, audio, language (english arabic - put flags also for each (saudi and
uk or something))". Five HTML concepts went on the references artifact; the
owner had 3 (one screen) and 5 (four cards) built in the game, then both
matched 1:1 to the concepts (commit 4256220), then the first build and the
1:1 build side by side (807306b). **Picked: concept 3 as first built**
("leets go with one screen before, just size and possition it like shop").
The cards, the 1:1 builds and the LOOK chip are removed; the pick is
`UI/Screens/SettingsDeck.luau` (the first build's code, commit f7401dc).

Three panels on one screen. TIME OF DAY has the Sunset and Night pictures
stacked and the clock under them. SOUND has three faders like a mixer
(ENGINE, EXHAUST, MENU) and MUTE ALL. LANGUAGE has the two languages stacked,
and DRIVING under them opens the driving options as a sheet in the three
panels' place, with ✕ at its top right (since 2026-12-15, "The DRIVING sheet"
below; over SOUND and LANGUAGE alone before).

**Size:** first built the store's page size (472 x 225 on the emulated
phone); the owner: "settings can be bigger than it is now i didnt mean to
make it exactly the same proportion just scale it down a bit from origional
size". So the body is laid out as first built, from under the top row down
to BACK's row, and drawn smaller (0.88 then, 639 x 271 on that phone,
against about 722 x 303 first; `LAYOUT.size` now, below). The name stays in
the top row and the cash in its corner. `Store.place` (the store's frame and
phone `JOIN` math, kept apart from its build) gives Settings the store's top.

**Panel sizes, set by the owner** (the same day: language "take up less
space and almost match width of center sound", DRIVING bigger "with the
extra vert space", TIME OF DAY narrower; then, of TIME OF DAY alone shorter,
"they should all be the same height ... but also decrease height of
sounds"; then "increase the size of the settings headers ... its soo small
right now"). `LAYOUT` in `SettingsDeck.luau`: size 0.94, TIME OF DAY 0.31 of
the first build's width (0.41 before), SOUND 0.27 (0.28), LANGUAGE 0.26
(0.31), the three one height (on a phone down to the store page's foot:
"make the vert of the settings bottom go down to the bottom of the store";
on a PC 0.9 of the room down to BACK's old row), DRIVING
1.9 controls tall (1.2), the headings 1.25 times the first build's.

**VARY is gone** (the owner, 2026-12-09: "remove the vary menu for
settings"): the knobs, the `SettingsVary` attribute and its redraw in
`Menu/init` are removed; Settings is drawn at `LAYOUT` as above.

**The top** is the store's: on a phone the body starts where the store's
header does (two reference pixels lower until the lines were made one, see
"One set of lines on a phone"; `Store.place`), and on a phone it ends where the
store's page does. BACK stands at its left, foot level, as the store's.
Measured on the emulated phone: body 531 x 261 at 108, 14 (236 tall
before; the store's header 13), nothing past its panels; the headings 16 px
(13).

**The clock** ("move the time up so slider has more space", then "make the
time of day clokc more visually better"): the time it is set to stands in
gold at the end of TIME OF DAY's heading, and the slider has the row
between − and +, kept a knob's half clear of each. The day's colours lie in
a dark groove; the rest of the day after the time set is dimmed, so the bar
reads as the day so far; the knob is larger and wears the sky's colour where
it stands; the heading's icon is the sun, or the moon at night. − and + are
drawn as bars: the display face's − is a short hyphen.

**Holding the slider looks through Settings** (2026-12-09: "when using the
slider to select time of day, dim the settings menu or make it more
glassy/transparant so i can see how it looks in game"): while a finger or the
mouse holds the slider, everything on the screen but the slider's row and the
time in the heading fades 88% of the way out in 0.18 s, and the menu's dim
and blur lift (`SettingsDeck.peeked`, set by the menu); letting go brings it
all back in 0.25 s. − and + do not peek. The numbers are `PEEK` in
`SettingsDeck`. Type-checked; not yet driven in Play (Studio's input tool
stopped reaching the game that day).

**The DRIVING sheet** (the owner, 2026-12-15: "driver menu in settings - span
whole settings tab, replace the time of day panel on that one to show the
animated drive kind of thing from the drift menu layouts. to the right of it
redo the whole panel to seem cleaner and include the tune options if user
selects hajwala mode"). Open, it stands in the whole body's place (the three
panels are hidden, not covered), in two panels:
- **Left, the drive** (0.4 of the body's width: TIME OF DAY's share left the
  tabs' names 10 reference pixels high): the DRIVING heading, the three
  drives as tabs (`DriveChoices.choices`), and the picture of the one looked
  at (client `DriveDemo`, the road up the panel, the car kept high on it).
  The picture goes dark toward its foot, as the drive menu's second layout
  does, under the drive's tier in gold, its name with its Arabic, the line
  about it (`about`) and DRIVE. A tap on a tab only looks: the tab goes
  light, the picture and words fade to that drive's, and the drive in use
  keeps its name in gold. DRIVE, in the store's button colour, takes the
  drive looked at; it is the dark block reading DRIVING, faint, when that
  drive is the one in use, and faint for HAJWALA on foot (there is no car to
  swap). The picture plays only while the sheet is up.
- **Right, what the drive in use can be set to:** the DISPLAY heading with ✕,
  a line, then the options (SPEEDO, CAMERA, PC LAYOUT on a PC; WHEEL was
  among them at first), a line, and the four switches.
- **In the kit car** the DISPLAY heading becomes two tabs, DISPLAY and TUNE,
  and TUNE comes up by itself when HAJWALA is taken (and when the sheet opens
  in the kit car). TUNE is the kit car's three numbers (`KitTune.sliders`,
  through `KitCar.tuning()`, the same numbers the driving row's TUNE panel
  holds): each its name and number over − a rail + in Settings' own blocks,
  the rail filled in the store's button colour, a tick where the car's own
  number is; then a line, and RESET and APPLY at the page's foot. Rear grip
  and front weight wait for APPLY (one build of the car for both), arrow bite
  is live. The two pages are there because all eight rows on one page left
  each 26 reference pixels high on a phone.
The first build of that day had the drives as blocks over the options and
took a drive on a tap; the owner: "not bad but it needs to be overall
sectioned better and some sort of confirm/drive button. also put a short
description for each over the animation with opacity dimming effect kind of
like in layout 2".
The sizes are `DRIVE` in `SettingsDeck.luau`. The new words are `settings.drive`,
`settings.display`, `settings.tune`, `settings.apply` and `settings.reset` (Arabic UNREVIEWED); the
tune rows' names are KitTune's, English only.

Measured on the emulated phone (750 x 381), in the starter Kamri 07, by taps,
three captures: the sheet 190 and 334 px wide in the body's 533 x 262, the
picture 175 x 224; HAJWALA taken brought TUNE up reading 0.36, 72%, +3; + twice
on rear grip, a tap on front weight's rail and + on arrow bite read 0.38, 48%,
+4, the bite's attribute 4 at once and APPLY lit; APPLY built the car again
(a new model, the kit's `WeightDist` 48, 103 body pieces and both plates on
it) with Settings still up; RESET read 0.36, 72%, +3; TANTEEL then TAKHMEES
gave our own car back with the clip mode on and the DISPLAY heading back; ✕
brought the three panels back. 0 errors from the game. Not checked: a PC
screen, a finger's drag, Arabic.

The second build, the same way, two more captures: the panels 213 and 312 px
wide, the tabs 62 x 23, the picture 197 x 191; a tap on HAJWALA's tab showed
its picture and words with DRIVE lit and our own car still under us; DRIVE
brought the kit car and TUNE; TANTEEL's tab then DRIVE gave our own car back.
One error in that run, from the kit's own script as its car was taken away
("#GRAVCOMP is not a valid member of Part"), not seen in the runs before.
The line about a drive was given two lines' room after the captures (not
captured again).

Then the owner: "make it basically match more of layout 2 hud shift menu where
its the whole pannel and where there is text etc its darked out". The picture
is now the whole left panel, edge to edge (it was a box under the heading and
the tabs): dark from its head under the DRIVING heading and the tabs, dark
from its foot under the tier, the name, the line and DRIVE, the car kept in
the clear band between (`DRIVE.along`, `headShade`, `shade`). One capture on
the emulated phone, TAKHMEES looked at: the picture 213 x 262 px, the words
readable on both dark ends, the two-line description close under the name.

Then: "show tune button only for hajwala mode and auto shift to it in hajwala
mode". TUNE had followed the drive in use, so in the kit car it stayed up with
another drive's tab picked, and HAJWALA's tab did not bring it until DRIVE.
Now the right panel follows the tab looked at: the DISPLAY and TUNE tabs are
there only on HAJWALA's tab, where TUNE comes up by itself; on the other two
it is the DISPLAY heading and the options. Before the kit car is taken TUNE
shows its own numbers (`KitCar.tuneDefaults`) and they can be set ahead:
APPLY is faint (there is no car to send to) and DRIVE takes the car and sends
what was set. Measured on the emulated phone by taps, no captures: HAJWALA's
tab from our own car brought TUNE reading 0.36, 72%, +3; + twice on front
weight then DRIVE gave the kit car with `WeightDist` 74 (it is built again
once it has arrived, as APPLY does); TANTEEL's tab took TUNE away with the kit
car still under us. The kit's own "#GRAVCOMP is not a valid member of Part"
error came once more, as that first kit car was taken away for the built one.

Then: "remove the \"wheel\" options under drive settings. also the back button
from driving menu should take u back to general settings menu". The WHEEL row
(REAL / HALF / QUARTER) is gone from DISPLAY, which is now SPEEDO, CAMERA
(PC LAYOUT on a PC) and the four switches; the setting itself (client
`SteeringWheels`) is untouched, keeps what it was set to, and is still a row
in the older Settings behind `SettingsLook`. BACK with the sheet up shuts the
sheet (as ✕ does) and leaves Settings up; BACK again leaves Settings.
Checked on the emulated phone by taps, no captures: two choice rows and the
four switches on DISPLAY; BACK from the sheet brought the three panels back
with the menu still open, a second BACK closed it; 0 errors.

### The HUD's small drive menu (`drop`)

The owner, 2026-12-15, of the top row's DRIVE button: "it should be a smaller
more simple menu ui than in the settings itself", six generated concepts (N
to S on the drive menu concepts page), then "for the hud drive menu go
implement N for me to try". `drop` is now the first of `DriveChoices.looks`
(client `DriveMenu` `drop`, numbers in `DriveChoices.drop`): a glass panel of
three rows hanging under the DRIVE button, each a drive's name in gold with
its level's bars, the one in use a light raised block. Nothing behind it is
dimmed, blurred or put away. A tap on a row takes that drive and shuts the
menu; a tap anywhere else shuts it. No Arabic, no description and no TUNE on
it. A small LAYOUT chip under the panel steps to the six pages (attribute
`DriveMenuLook`), whose own LAYOUT button steps round to `drop` again (the
owner: "let me switch between that one and the other ones"); the chip goes
once a layout is picked.

Measured on the emulated phone (750 x 381), one capture: the panel 156 x 134
px under the button, rows 35 px high and 42 apart; a tap on TAKHMEES set
`ClipMode` kitTap and shut the menu, a tap on HAJWALA gave the kit car, the
menu opened again from the kit car with HAJWALA picked, a tap outside shut
it; 0 errors. Specs 18,847 passed, 16 failed (the known ones).

### The drive menu narrowed, and its TUNE (2026-12-15)

(Trimmed 2026-12-16: the parked layouts, the old picture versions in
`DriveDemoPast` and the LAYOUT, ICON, MOTION, ANIM and tick switches are
removed; `thirds`, the wheel icon, the eased motion and the green tick are
what the code has. The top row's DRIFT, FWD, CLIPS and KIT tabs went the
same day. TUNING.md "The trim" has the steps; the earlier code is on
`backup/hajwala-main-2026-12-16`.)

The owner, the dropdown tried beside the six pages on a LAYOUT chip: "lets
narrow doewn to layout 3, icon 1". `DriveChoices.looks` is `thirds` alone
(third of the seven then on the chip: three tall leaning pictures) and the
icon the first, the steering wheel (`icons.pick`). The other layouts, `drop`
among them, are in `DriveChoices.parked` with their code kept; the LAYOUT and
ICON buttons are off (`DriveChoices.choosing`; true brings them back).

Then: "when i click tune in the hud menu - it should take me to the
settings/drivings tune menu for hajwala", and "when i nav to the driving tune
menu through this route- the back button shouldn't appear". TUNE on the menu
shuts it and opens Settings on the DRIVING sheet at that drive, its TUNE page
up, in the kit car or not (the sheet sets the numbers ahead and its DRIVE
takes the car). `DriveMenu.onTune` is set in `init.client.luau`: it leaves
`<drive id>@<clock>` in the LocalPlayer attribute `SettingsSheet` and opens
Settings; a SettingsDeck built within 2 s of it (`SHEET_ASK`) opens the
sheet. A sheet opened this way has no BACK; the ✕ leaves. The kit car's own
floating sliders (client `KitSliders`) are no longer reached from the menu.

Measured on the emulated phone by taps, no captures: DRIVE opened `thirds`
with LAYOUT and ICON hidden; HAJWALA's picture then its TUNE opened Settings
with the sheet up, HAJWALA's tab picked, the TUNE page showing and BACK
hidden, from our own car; 0 errors. Specs 18,855 passed, 16 failed (the known
ones; `DriveChoices.spec` now asks for one layout while `choosing` is off).

Then three more that day:

- "increasae the text size in the settings driving menu": the sheet's words
  are larger (SettingsDeck `DRIVE`: `word` 0.5 of a control for row names,
  block labels, switch names and DISPLAY / TUNE / RESET / APPLY, 0.4 to 0.42
  before; `tabName` 0.5, `tier` 0.74, `about` 0.7, `lineName` 0.54,
  `lineValue` 0.64). CAMERA's eight blocks in one line were 24 px wide on a
  phone, too narrow for any readable name, so a row of more than five
  (`perLine`) stands on two lines of blocks with 1.7 rows' room (`twoLines`).
- "make a variation of the same thing where the pannels are not slanted but
  straight": the drive menu's second look `upright` is `thirds` with no lean
  (`DriveChoices.upright`). The LAYOUT button is back for the two
  (`choosing = true`); the ICON button stays off (`icons.choosing`).
- "align the page title better to the right of the roblox logo and stuff on
  top just like the headers for settings": a drive page's title stands at the
  top row's left edge (`TopBar.rowLeft`), where Settings' name does.

Three captures on the emulated phone: `upright` (its first try drew the
pictures half a column off, a picture with no lean not being placed by its
middle: fixed), the title level with and at the same x as Settings' name, and
the sheet's DISPLAY page with CAMERA on two lines of four. The TUNE page was
not looked at with the larger words. 0 errors.

**The animation's versions to pick from (2026-12-15).** The owner: "the
animations themselves- let me see all you have generated and pick which is
best". The drive pictures' animation went through five versions on
2026-12-14; the four older ones are back as kept copies (client
`DriveDemoPast/V1` to `V4`, each client `DriveDemo` as it was at that commit,
with that commit's numbers beside it in `Demo1` to `Demo4`), and the menu's
ANIM button under LAYOUT steps them (LocalPlayer attribute `DriveAnim`,
`DriveChoices.anims`; unset is 6, the one in use):

| ANIM | From | What it is |
|---|---|---|
| 1 | 8501f39 | the first: plain car, marks on every tyre all the way |
| 2 | e8d21b8 | a desert highway, a detailed small car, marks only where it slides, smoke |
| 3 | 28618da | the road runs under the car without end |
| 4 | e6d36ea | the easy drive calmer, the hard one wilder, road studs going by |
| 5 | cc98903 | a camera that goes after the car, thrown smoke, a leaning cabin, scrub going by |

| 6 | 2026-12-15 | in use: 4's movement on a still camera, drawn better and lighter (below) |

**Version 6 (2026-12-15).** The owner, after looking: "how it looked in 3 or
4 was good without the camera jerk either... work on imrpoving allthe
animations - not the movement but the animation as a whole", then "make sure
they arent to heavy though for performance". (A first answer, HAJWALA's move
made a plain slow swing, was not it and is taken back.) The moving camera is
kept as `DriveDemoPast/V5`; `DriveDemo` now has: the camera still on the road
(`demo.cam` all 0), HAJWALA's move as in 4 (`demo.slide`), a soft dark under
the car, the low sun on its paint from the screen's left however it is turned
(`car.lit`, `shade`), smoke as fewer, larger, longer puffs that leave the tyre
sun-coloured and pale (`smoke.warm`; 24 discs for 36), and a little over half
the mark strokes (`mark.step` 3.2, `keep` 1.6). The three pictures on the
emulated phone: 1,237 instances against 1,733 for version 5. Frame time could
not tell them apart in Studio on the Mac (both at the 60 a second cap); not
measured on a phone. One capture.

Then the owner: "general ambience and lighting wise anim 2 is the best....
try to combine that". Version 6 has version 2's ground and light again
(`demo.road`: its warmer sand, asphalt and lines, the sun reaching 0.7 of the
way across at 0.8, against 0.45 at 0.86). One capture.

Then: "anim 3 got the best animations in terms of smoothness - use those for
ours". Version 3 and the current one run the same code for the moves; what
differed was the numbers, so version 6 has version 3's (`demo.weave` period
2.3, swing 0.17, nose 1.3; `demo.slide` period 2.8, nose 66, hold 2.4) and its
mark stroke every 2.6 px again. Not looked at in Play.

Then: "narrow down to anim 6 - move the layout button next to page title,
change the back button to the same x for settings in same place". Version 6
is the pick (`anims.choosing = false`: the ANIM button is off, the five older
ones parked in `DriveDemoPast`). On a drive page the LAYOUT button stands in
the title's row after the Arabic, and the way out is Settings' ✕
(`Chrome.close`) in place of BACK bottom left: measured at 647, 14 and 34 px
on the emulated phone, Settings' own place and size (`DriveChoices.page.close`),
the same in both layouts (in the straight one, measured at 630 before its
fix, it is not measured again). LAYOUT and the ✕ tapped: both work, 0 errors.
Not checked on a PC.

Then: "move the tiles up a bit kind of where the settings menu starts maybe
vertically. then make a variation where the car only moves when u select that
tile... make it asthetic and really nice looking. if you want make a couple
variations of it and put the switch button next to layout switch button". The
three pictures start at the ✕'s top, where Settings' body does (measured 14 px
on the emulated phone, 33 before; `page`'s `high`). A MOTION button after
LAYOUT in the title's row steps when the pictures move (LocalPlayer attribute
`DriveMotion`, `DriveChoices.motions`):

| MOTION | Name | What it does |
|---|---|---|
| 1 | `all` | every picture drives, as before (the default) |
| 2 | `picked` | only the one looked at drives; the others stand as they were left |
| 3 | `eased` | the same, but a picture pulls away over 0.7 s when looked at and rolls to a stand when left, and the standing ones are drawn deeper into the dusk (`still`) |

`DriveDemo`'s handle has `ease(on, seconds)` for it; a standing picture runs
nothing. In 3, measured: only TANTEEL's car moved at first, only HAJWALA's
after a tap on it. One capture. 2 was not looked at, nor the straight layout.

Then: "go with layout 1/2 and then polish motion 3/3 it looks good. also the
tick mark for currently selected make it different, the icon", and "make a
couple variants for the tick and have a color option for white/green".

- The slanted `thirds` is the layout; `upright` is parked and LAYOUT off.
- MOTION 3 (`eased`) is the pick and its button off. Polished: a picture left
  takes 1.1 s to roll to a stand (0.7 to pull away), and its smoke clears as
  it slows (`motions.stand`, `clear`; `DriveDemo` prop `clear`), so a standing
  picture is the car and its marks on a clean road. Measured: 13 puffs
  showing on the picture looked at, 0 on the two standing.
- The mark on the drive the car has, on TICK and a WHITE / GREEN button in
  the title's row (`DriveChoices.ticks`, attributes `DriveTick`,
  `DriveTickColor`): 1 `check` the ✓ on a disc as before, 2 `wheel` the DRIVE
  icon on a disc (the default), 3 `dot` a ring with a dot in it, 4 `ring` the
  ✓ in a ring. All eight built with 0 errors; one capture (3, green), where
  the ring stood 2 px out of the mark's place: fixed after it and not looked
  at again.

Then, of that first round of marks: "like actuall tick icons... also make
other green variations". The wheel and the radio dot are gone; every variant
is a tick, drawn from two round-ended strokes (`tickMark`; the font's ✓ until
then): 1 `disc` on a filled disc, 2 `ring` in a ring, 3 `bare` alone, 4
`square` on a filled round-cornered square, 5 `box` in an outlined one. The
colour button steps white and four greens (`ticks.color.values`: the UI's
owned green, emerald, lime, mint). All 25 built with 0 errors; one capture
(disc, green).

Then: "tick 1 green . also move the pannels a tint tiny bit lower". The mark
is the disc in the owned green (`ticks.pick` 1, `color.pick` 2, `choosing`
false: the TICK and colour buttons are off, the other shapes and greens kept
in the code), and the pictures start 6 reference px under Settings' body's top
(`thirds.down`). Not looked at in Play.

The older four cannot lean (`anims.leans`), so with one of them the slanted layout is drawn
straight. Only the drive menu steps them: Settings' DRIVING sheet keeps 6.
All five built with 0 errors on the emulated phone; one capture (ANIM 1).
When one is picked: set `anims.pick`, `anims.choosing = false`, and say
whether the others go.

**APPLY set ahead, and the picture panel's words (2026-12-15).** The owner:
"the apply butten doesnt seems to highlight properly. also increase the font
size for all a bit in the animation panel". On HAJWALA's TUNE page opened
while driving another drive, APPLY stayed dark whatever was moved (there was
no kit car to send to; only DRIVE took it). Now it lights when a number there
is not the car's own and there is a car to swap (`tuneAhead`), and a tap takes
the kit car, which sends what was set. Measured from TANTEEL: dark, then lit
after one tap on rear grip's +. APPLY itself was not tapped. The picture
panel's words: `DRIVE.tabName` 0.56, `tier` 0.86, `name` 1.26, `arabic` 1.02,
`about` 0.8, `go` 0.56. One capture (HAJWALA, the longest line, on two lines).

**Sliders take one finger (2026-12-15).** The owner: "for the sliders there
is some sort of double pickup if i slide on and my finger also touches the
other". A GuiObject's InputBegan also fires for a touch that slides onto it,
and every rail followed every moving touch. SettingsDeck `drag` now starts
only on a press that began on the rail, one rail at a time (`dragBy`), and
follows only that touch. In the emulator a press on REAR GRIP's rail dragged
down across the other two moved only it (0.36 to 0.37; front 72% and bite
+2.5 stayed). Not tried with a real finger on a phone. ARROW BITE steps by a half (default +2.5, TUNING.md).

### The way out as an ✕ (the store and Settings)

The owner, 2026-12-15: "the back button on store and settings instead of back
white bottom left. make it an \"X\" top right". Settled that day over three
rounds on a test chip:

- **Place:** beside the page's top right corner, under the cash ("positioning
  should be side"): after the store's tabs and as tall as they are, beside
  Settings' LANGUAGE panel.
- **Shape:** the ✕ alone, no block behind it ("should be a neutral shape so it
  works for both shop and settings", then "for the x - lets go with bare"):
  the slanted block is the store's tabs' shape and not Settings' panels'.
- **Deleted:** every other look (slanted blocks in the top row and beside the
  page; raised and flat discs and squares, light, dark, glass, ringed,
  orange), the switch to the page's left, both chips and their attributes.

`Chrome.close` (client `UI/Chrome.luau`, table `CLOSE`) draws it; it leaves
the screen. The other screens (MY CARS, the dealership, the drive menu, the
case) keep BACK.

Settings' DRIVING sheet has BACK as well, beside the body's top left corner
(the owner: "bring the \"back\" button back for the driving submenu in
settings but move it from bottom left to top left"): it goes to Settings'
three panels, and the ✕ leaves Settings from the sheet too.

The same day, on Settings:

- The sky pictures have a dark line along their top, which showed as a gap
  under the picked card's light rim ("settings menu day time image has a line
  gap on the top"): the cards start 6 rows down the picture (`SKY_TOP`).
- DRIVING on the LANGUAGE panel is the store's gold fade (`UI/Fade`
  `named("gold")`; `DRIVING_FADE`, SettingsDeck) with dark words and a dark
  wheel. The owner: "bring the color shifter from the shop buttons to that
  but have it only apply to that driving button", "change the driving text
  color as well for max contrast with each color" (`Fade.inkOn`: the dark ink
  or white by the contrast ratio against the fade's middle; dark on every
  fade but plum), then, of the nine fades and the dark block it was: "for the
  driving button go with gold". The test chip and its attribute `DrivingFade`
  are gone.

Measured on the emulated phone (750 x 381), two captures: the ✕'s box 34 px
at x 647 on Settings (the body ends 640), 617 on the store (the tabs end
610); the sheet's BACK at x 9 to 89, top level with the body's, a tap on it
back to the three panels; 0 errors. The store was not opened in the last two
rounds.

**A tap on Settings stays in Settings:** the body is solid (`Make.solid`), so
a tap on a panel's empty part or between two is not a tap outside that
closes the menu (the owner: "make sure when i click the blue pannel aprt it
doesnt count as me clicking behind and disappears").

`SettingsLook` still reaches the older screens: unset or "one" is this one;
"concept" brings the Settings drawn before (its DISPLAY / CONTROLS / AUDIO
tabs), "borderless" and "classic" as they were. Whether those go is the
owner's call (not asked yet).

What it does:
- **Buttons** as the store and the garage wear them (`Theme.raised`): the dark
  block over its lip, the light block for what is picked, the store's button
  colour (`Fade`) for a switch that is on and the volumes' fill. BACK is the
  menus' raised title block (`Chrome.title`); the screen's name stands beside
  it with its Arabic.
- **Time**: a tap on a picture picks that sky (`Sky.set`). The slider sets the
  clock from 6 AM to midnight, to the nearest five minutes (`Sky.setClock`).
  Past 18.47 h (half way between the presets, 17.68 and 19.25; 18.3 while Night was 18.9) it picks Night,
  and before it Sunset. − and + step half an hour. Its track is coloured from
  morning to midnight.
- **Sound**: the three volume attributes the game reads (`AudioEngine`,
  `AudioSfx`, `AudioUi`), shown as they are: unset is full, as the game reads
  them. (The Settings before showed 85.) MUTE ALL sets all three to 0 and
  turns into UNMUTE, which puts back what they were.
- **Language**: ENGLISH with the UK's flag and العربية with Saudi Arabia's,
  each in its own words. A tap sets the LocalPlayer attribute `Language`
  ("en" / "ar"), which `Loc.locale` now follows outside Studio too: before,
  only Roblox's language and Studio's `ForceLocale` counted. The menu
  rebuilds in it (`Menu/init`: the `Language` listener beside `SettingsLook`).
  Other screens take it when next drawn. The Settings words are new
  `settings.*` keys in `Strings.csv`, with Arabic marked UNREVIEWED. Arabic is
  drawn a fifth larger, because Roblox's fallback face reads small.
- **Driving**: SPEEDO and CAMERA as rows of blocks in shared columns (WHEEL
  too until 2026-12-15, "The DRIVING sheet" above).
  On a PC there is also PC LAYOUT. Then four switches: TIRE SMOKE, SPEED
  LINES, DRIVER ARMS and HIDE HUD.
- **Icons and flags**: `art/settings/make.py`. The icons are Tabler Icons
  (MIT), drawn white in 128 px cells five across (Roblox shrinks a sheet past
  1024 px, which moved the cells of the first, nine-across sheet). The flags
  are drawn there, the shahada set in Amiri. Both are rendered by headless
  Chrome and uploaded (`SettingsDeck`'s `ART`).

None of these settings are saved between sessions. They are attributes, as
the Settings before were.

## The daily case's opening dressed as the store (2026-12-09)

The owner: "daily case page opening screen format it in the same way we
polished store, settings and custom garage. also put the back button in the
same place". Built in `UI/Screens/CaseTop`, which dresses the owner's card from
outside, so `src/case/CaseCard.lua` is unchanged and a re-export from their
design tool keeps this:
- **The name** is DAILY CASE and its Arabic as bare words in the top row beside
  Roblox's buttons, as Settings has its name (24 reference px on a phone, 30 on
  a PC). It was a slanted block that was also the way out.
- **BACK** is `Chrome.back`, the light raised block, at the bottom left. On a
  phone its lip ends on the store page's foot, the line the store and Settings
  share: the store records it as it draws (`Store.lines`: the screen it was
  drawn for, the foot, BACK's height), and the case, reached only from the
  store's TODAY, reads it back. For any other screen size, and on a PC, BACK
  stands in the bottom left corner. BACK closes the opening as COLLECT does.
- **The card** (until 2026-12-25; now `CaseResult`, "The daily case opening"): EQUIP
  and COLLECT are the store's raised straight buttons
  (EQUIP the light one, COLLECT in the store's button colour, `Fade`), apart
  instead of overlapping (0.42 and 0.54 of the row, 0.04 between). The card is
  one dusk colour like Settings' panels (`#1B1423`, 0.12 see-through, a faint
  hairline), with no gradient and no shadow under it. The card's words are in
  the game's fonts instead of Roboto Condensed.

Checked in Play by building the card and the row directly on Studio's
750 x 323 screen (touch): BACK 80 x 35 at 10, 275 in the corner, the card
from x 464, EQUIP 90 x 58 and COLLECT 116 x 58 raised, no errors. With a
store line given, BACK's lip ended on it exactly. Not yet opened from TODAY
on the emulator or a phone.

## The drive menu (2026-12-14)

The owner, with the drive narrowed to three: "i want to make this its own
menu. have one menu button for it at the top - think of some ideas for the
icon. then for the menu itself. make a couple unique variations that are
aligned with the rest of our overall UI. cleanup the reamining test UI".

**The button:** DRIVE, a word block on the top row while driving our own car
or the kit car (`TopBar` spec `drive`). Its icon is not picked: the old
RESET cell (a circling arrow) stands in. Ideas given to the owner: a
steering wheel, a tyre with a curl of smoke, a ring like the Arabic five
(the donut takhmees is named for), an S-shaped tyre mark, three stacked
chevrons.

**The menu:** client `DriveMenu`, choices and sizes in `Shared.DriveChoices`,
built from `UI/Make`, `UI/Components/Button` and `Theme` in reference pixels
(`Theme.fit`). The picked drive is the light block (inversion); TUNE is the
one orange, on the kit car's choice, live once you are in that car (it shuts
the menu and opens `KitSliders`; DRIVE again shuts the sliders and opens the
menu). The two ready-made drives stand together and the tuned car apart, by
a hairline or a gap. Three layouts on its LAYOUT button (LocalPlayer
attribute `DriveMenuLook`), for the owner to pick; the button goes with the
other two once one is picked:

| Layout | What | On the emulated phone (750 x 323 under the top row) |
|---|---|---|
| `cards` | a panel in the middle over a dimmed road: three cards, the Arabic large on each, BACK | panel x 128 to 622, y 34 to 289; cards 133 x 142 and 165 x 142 |
| `rail` | a strip under the top row, the road clear: three slanted blocks and TUNE, English only | x 80 to 670, y 5 to 50 |
| `ladder` | a panel at the right edge: three rows, English and Arabic on each, TUNE, BACK | x 519 to 741, y 9 to 314; rows 204 x 44 |

Every button is 44 px tall there (`DriveChoices.press` 50 at scale 0.89; the
first build's were 27 to 39). No words were cut (`TextFits`).

**These three are deleted** (the owner, 2026-12-14: "delete layout 4,5,6"):
the table is what they were. The menu's six are in the sections below.

**Arabic:** the rule above keeps Arabic to titles. `cards` and `ladder` put a
choice's Arabic on it, because the three names are Arabic words; `rail` is
English only, by the rule. The owner picks.

**Taps (emulator):** DRIVE opens it with TANTEEL lit; TAKHMEES sets
`ClipMode` kitTap and lights; HAJWALA builds the kit car, the menu staying
open through the swap (`swapSeconds`; it shut at 1.5 s in the first build),
and lights; TUNE opens the sliders; DRIVE shuts them and reopens the menu;
TANTEEL gives your own car back and lights. No errors. Not checked: a real
phone, a desktop window, `rail` and `ladder` by taps (read only), another
player's view; the choice is not saved between sessions.

### The second round, and the button's icon (2026-12-14, later)

The owner, of the three layouts above: "all the pannels look really bad.
need you to make way better concepts that are overall 10x better. for the
icons actually put some and let me choose". The first three were plain
rounded boxes: none of the UI's own shapes. Three new ones stand before
them on LAYOUT (six in all; the first three are kept, 4 to 6), built from
the slanted card (`Make.card`), the glass panel with its gold rim
(`Panel.new`), raised blocks over a lip (`Make.raiseBox`, `Button`'s
`raised`) and the store's orange fade:

| Layout | What | On the emulated phone (750 x 323 under the top row) |
|---|---|---|
| `posters` | three slanted posters over the dimmed road, edge to edge: an emblem faint behind the Arabic, bars for how hard, the picked one the raised light block grown 5%, the tuned car's edged gold with TUNE under it | x 118 to 632, y 9 to 314; posters 183 x 160 and 210 x 153 |
| `gate` | a gear lever's gate on a glass panel: the two ready-made drives share a slot, the tuned car has a gold socket at the end of a line, the knob slides to the one tapped | panel x 91 to 659, y 44 to 279 |
| `tiles` | raised tiles in the top right corner under the cash, the left menu's kind, nothing dimmed: a title bar, the three drives and TUNE in one row | x 427 to 739, y 4 to 176 (the gas pedal's top is 168 px down; a column there covered it) |

Shared by the three: the title with the chosen icon in gold, bars for
`level` (1 to 3, lit gold), BACK as the raised dark block, TUNE the raised
orange fade (faded until you are in the tuned car). The dim went from 0.6
to 0.28 see-through: the dial, pedals and arrows read through it as clutter.

**The DRIVE button** is a disc with an icon now, as the row's other tools
(a word block where a look has no discs). Six icons to choose from on the
menu's ICON button (LocalPlayer attribute `DriveIcon`, 1 to 6;
`DriveChoices.icons`), from open sets, not drawn here (the owner,
2026-12-06: "find already existing ones"): 1 steering wheel, 2 gear lever's
gate, 5 gauge, 6 engine (Tabler, MIT); 3 a car with its tyre marks, 4 tyre
(Material Design Icons, Apache 2.0). Sheet
`assets/generated/ui/toprow/final/drive_icons.png`, SVGs in `src/`. Each
drive's emblem is one of the same six (`emblem`).

**Taps (emulator):** posters: TAKHMEES sets `ClipMode` kitTap, HAJWALA
builds the kit car and lights TUNE, TUNE opens the sliders; ICON steps the
disc's icon. Gate: TUNE opens the sliders, TANTEEL gives your own car back
with the knob on it. Tiles: TAKHMEES sets kitTap, BACK shuts the menu.
Every button 41 to 44 px tall or more, no words cut. Seen in six captures
(the first showed TUNE behind its poster, the HUD through the dim and the
tiles column over the pedal: all three mended). Not checked: a real phone,
a desktop window, the knob's slide and the pop by eye.

### What each drive is, said (2026-12-14, later still)

The owner, of the second round: "better than the old ones ... but still not
fully there in terms of what it conveys. think of the words u can couple
easy middle pro or something. also a short desc about each somehow maybe
after you click it". In `posters`, `gate` and `tiles` (`DriveChoices`'
`tier` and `about` on each choice; a first wording, theirs to change):

| Drive | Tier, beside its bars | Said once it is the picked one |
|---|---|---|
| TANTEEL | EASY | Smooth side to side slides down the road. The steady one to learn on. |
| TAKHMEES | MEDIUM | Tap an arrow and the back swings round. Quick spins and donuts. |
| HAJWALA | PRO | The full loose car, nothing held for you. Set its grip, weight and steering in TUNE. |

The line is the one place the UI describes a thing in words (the rule is
otherwise none): the owner's ask, in the primary text colour at 14, not
small grey. Where it stands: `posters`, a glass strip under the posters
with the tier in gold before it and TUNE at its end (the posters are 150
tall for it, 172 before); `gate`, centred under the gate (the panel 312
tall, 264 before); `tiles`, a dark raised bar under the row, the foot's
three buttons narrower and from the left to stay off the gas pedal. Read
on the emulated phone: every line fits in each layout with each drive
picked, no words cut, buttons 44 px. One capture (posters, HAJWALA picked).

### Three more, and the first round deleted (2026-12-14, last)

The owner: "delete layout 4,5,6. for the ones we have further polish them.
then make more menu options as well that are more polished and simple and
easy to understand as a whole with the descriptions also". `cards`, `rail`
and `ladder` are gone from `DriveMenu` and `DriveChoices`. LAYOUT now steps
`posters`, `gate`, `tiles`, then three where the words are part of the
design, not added under it:

| Layout | What | On the emulated phone (750 x 323 under the top row) |
|---|---|---|
| `list` | the plain one: a glass panel of three rows, each with its bars and tier, its name, its Arabic and its line, so nothing needs a tap to be understood; the picked row the raised light block, TUNE on the tuned car's row | panel x 100 to 650, y 13 to 310; rows 522 x 52 |
| `steps` | the bars themselves, large: three raised blocks on one line, 112, 134 and 156 tall, so the order reads before a word does; the picked one's line and TUNE on a strip under them | x 123 to 627, y 15 to 308 |
| `detail` | names with their tier down the left as slanted tabs, the picked one large on the right: its name in both scripts, tier, line, emblem, TUNE if it has one | panel x 91 to 659, y 20 to 303 |

Polish to the first three: the strip that says the picked drive is one
piece shared by `posters` and `steps` (its line starts at one place
whichever tier is picked); the gate's columns stand evenly in its panel
(`at` 120, 290, 520; they sat 10 px left) and its Arabic is the primary
text colour on all three, the knob and the gold name marking the pick; the
shortest step was 96 and crowded its tier onto its Arabic.

**Taps (emulator):** list: TAKHMEES sets `ClipMode` kitTap. Steps: HAJWALA
builds the kit car and lights TUNE, TUNE opens the sliders. Detail: TUNE in
the pane opens the sliders, TANTEEL gives your own car back. No words cut
in any of the six; buttons 44 px or more. Five captures (list, steps twice,
detail, gate). Not checked: a real phone, a desktop window.

### The menu as a page, each drive a picture of its move (2026-12-14, last)

The owner, of all six: "these are too quick and baseless and unpolished. i
nned you to think of easy to understand asthetically pleasing menu options
with neuance". Set beside the settled Settings screen, what was wrong: the
six floated over the driving HUD, which read through them (the dial, the
pedals, the left tiles); nothing stood on one frame; and a drive was an
icon and a word, where Settings' tiles show the thing they choose (its
sky, its dial).

So three more, first on LAYOUT (1 to 3; the six before are 4 to 9, none
deleted unasked). Each is a **page** as Settings is: the HUD, the top row
and the controls away (`HudLab.setCovered`, `TopBar.setShown`,
`TouchControls`), the road blurred (`DriveChoices.page.blur`), DRIVE where
the top row was, the cash in its corner, the shared BACK (`Chrome.back`)
at the panel's foot, one panel between BACK's corner and the same room on
the right. And each drive is a **picture of its move** (client `DriveDemo`,
numbers in `DriveChoices.demo`): a strip of dusk road from above, a small
light car and the marks its tyres leave. TANTEEL weaves side to side,
TAKHMEES turns once right round, HAJWALA goes sideways one way then the
other on all four tyres. The picked drive's plays over and over (2.6 s, a
moment, the marks fade); the others stand finished. Drawn to say the move,
not measured off the game. `GuiService.ReducedMotionEnabled` leaves all
three standing.

What sets the third apart (the owner: "i wanna make kit achasis different
from the other 2 ... as u can tune") is a gold TUNABLE tag, and in `split`
the page's own two halves.

| Layout | What | On the emulated phone (750 x 323 under the top row), read off the captures |
|---|---|---|
| `moves` | three tall strips of road side by side, the car driving up each as it does in the game; its tier on a pill, its name in both scripts at its foot; the picked one outlined and ticked as Settings' tile is; its line, and TUNE, under them | panel x 108 to 642, y 5 to 310; strips 165 x 221 |
| `stage` | the three as raised blocks down the left (the picked one the light block, as Settings' language is), its move playing large on the right over its line | blocks 173 wide; road 324 x 221 |
| `split` | two panels, as Settings has: READY TO DRIVE with the two tunes of your own car, YOUR OWN TUNE (gold rim) with the tuned car and its TUNE; every drive's line always there, nothing to tap to learn | panels 315 and 211 wide |

TUNE on a page is always live: pressed before you are in the car it tunes,
it fetches the car and opens the sliders once you are in it
(`tuneWhenIn`). On the six before it stays shaded until then.

**Traps met.** A `UIGradient` on a `CanvasGroup` tints everything in the
group (the light car came out road-coloured: the asphalt is a frame of its
own). See-through strokes laid end to end bead where they lap: the marks
are solid, in a group of their own that is see-through as one sheet.
Sideways, a car's two back tyres run in one line, so the slide marks all
four.

**Checked (emulator).** Moves: TAKHMEES sets `ClipMode` kitTap; HAJWALA
builds the kit car and shows TUNE, TUNE opens the sliders and the HUD
comes back, the blur gone. Split: TANTEEL's words give your own car back.
No words cut on the three; no errors in the log. BACK is the shared one,
37 px tall on this phone as on every page. Twelve captures were taken to
get there (the old posters, then each page as it was built). Not checked:
a real phone, a desktop window, the page in Arabic, TUNE pressed from
another drive (it waits for the seat), the motion by eye at full rate.

### Layout 1 picked, and its picture detailed (2026-12-14, last)

The owner: "ok layout 1, please polish it more and make it 100x more
deatailed cleaner and better". `moves` it is (the other eight are still on
LAYOUT: nothing was said of deleting them). What changed, all of it in
`DriveDemo` and `DriveChoices.demo` / `.page`, so `stage` and `split` wear
the same picture:

| Piece | Before | Now |
|---|---|---|
| The road | one flat dusk fill, faint dashes | a desert highway: sand at both sides, asphalt darker at its edges and faintly where wheels have worn it, a yellow line at its left edge and a white at its right, white dashes, the low sun's light from the left |
| The car | a light box, two dark bands | its shadow thrown from the sun, four tyres, a body darker down its sides, glass with the roof over it (a windscreen, a rear window, side windows), head and tail lamps, mirrors, its lamps' light on the road ahead |
| Its front tyres | none | steered the way the car is going, not the way it faces: the opposite lock a slide is held on (up to 38 degrees) |
| The marks | every tyre, all the way, one width | only where the car slides, heavier the more it does |
| Smoke | none | soft discs off the back tyres while it slides, swelling and clearing; three behind a standing car |
| The picked drive's line | a line of words under the strips | a strip set into the page: its bars and tier in gold, a hairline, the line, TUNE at its end |
| A strip's words | both names light | the picked one's Arabic in gold; a little dark under the pills |
| Motion | the pick's pop | the strips come up one after another as the page opens (50 ms apart), and dip under a finger |

**Checked (emulator).** HAJWALA builds the kit car and TUNE shows in the
strip; no words cut; no errors in the log; 1,385 instances in the menu.
TUNE measured 41 px tall in the 62 strip, so the strip is 66 (50, 44 px):
that last change was not looked at again. Three captures. Not checked: a
real phone, the motion by eye at full rate (the arrival, the dip, the
smoke moving), the frame rate on a phone with the picture playing.

### Layout 1 again: the road runs under the car (2026-12-14, after)

The owner, of the detailed pictures: "nah needs to be way way better...
like overall please keep iterating until perfection. the animations and
everything outside includin goverall positioning making sure no overlapping
not too big etc." What was wrong, seen in a capture and a recording, and
what it is now:

| Piece | Before | Now |
|---|---|---|
| A picture's motion | the car drove up the strip once (2.6 s), stood, its marks faded, and it began again; a pick built the page again, so every picture started over | the view follows the car: it keeps its place (0.6 of the strip from its foot) and the road runs under it, dashes, marks and smoke with it, so a move has no end to cut to (`DriveDemo`: a move is where the car is at a time; marks are a kept set of strokes laid as it goes, the oldest reused) |
| Which play | the picked one; the others stood finished | all three, so the moves are compared at a glance; the two not picked are tinted back (`page.back`) |
| TAKHMEES | once round a ring part way up the strip | down its lane, once round a ring (0.19 of the breadth) and on; the road all but stops under it meanwhile (`spin.slow` 0.85) |
| HAJWALA | sideways one way, then the other, on a smooth swing | thrown across and held, then thrown back (`slide.hold` 2.4), four tyres' marks, the front pair's 0.6 as wide |
| The car | 27 long at scale 1.5: a quarter of the road's width | scale 1.8 (`car.per` 92): half the road's width, as a real one is |
| Sand and sun | sand 178, 126, 92 under an orange light 0.7 of the way across: an orange stripe down each picture's left | sand 150, 112, 98 to 110, 90, 102, the light 0.45 of the way |
| Smoke | discs 0.72 see-through: bubbles | 0.88, 16 of them, left on the road as it runs away |
| A pick | the whole page drawn again | shown where the page stands (`DriveMenu`'s `live`): the outline, the tick (pops from 0.4), the tint, the gold Arabic and the line change over 0.15 s; nothing rebuilt |
| The said strip | the picked drive's bars and tier again (a second time on one screen), a hairline, the line, a wide empty middle | the line alone, 16, and TUNE at its end on HAJWALA. A light bar on its edge under the picked drive was tried and ran into TUNE: removed |
| A strip under a finger | dipped to 0.94 from its top left corner | to 0.975 about its middle |
| The drive you tune, not picked | a gold outline (it read as half picked) | the same outline as the other |
| Opening and shutting | the blur and the dim at once | the road blurs and dims over 0.2 s, the three strips and the said strip come up 45 ms apart; shutting, the blur clears over 0.15 s |

**Measured (emulator, the three playing).** 59.4 frames a second over 3 s
(worst frame 35 ms), 1,302 instances in the menu, TUNE 44.4 px tall, the
line fits (HAJWALA's on two lines beside TUNE), no errors in the log;
`stage`, `split` and `posters` still draw (no errors). Seen: four captures
and two recordings cut to frames (the loop, a pick, the opening). Not
checked: a real phone (the frame rate with three pictures playing above
all: `play = true` in `moves` is the switch, one line to play only the
picked one), a desktop, Arabic, shutting by eye.

### Layout 1: a tap looks, DRIVE takes it (2026-12-14, after that)

The owner: "polish even more take multiple viewpoints and itterate over
the whole design make it as seemless as possible as usable and easy to
understand the entire way it works also". Read as four people at the page:

| Who | What stood in their way | Now |
|---|---|---|
| Someone new, looking round | a tap took the drive at once: a look at HAJWALA's line swapped the kit car in under the page | a tap only looks (outline, light, the line); nothing changes on the road |
| Someone deciding | nothing on the page said "done": the only way out was BACK | the page's button at the said strip's end, where a thumb is: DRIVE (the one orange thing) takes the drive looked at and shuts the page |
| Someone coming back | the tick and the outline were one thing | the tick is the drive the car has now, the outline the one looked at; on the driven one the button reads IN USE (as the car menu's card does) and is off |
| A thumb at the foot of the screen | ICON and LAYOUT stood beside the strip's end | they are at the head of that column, under the cash |

TUNE is the light block before DRIVE on HAJWALA (one orange a screen);
pressed there it takes the kit car and opens its sliders once you are in
it, as before. HAJWALA's line lost "in TUNE" (the button is beside it) and
fits two lines beside both buttons. `stage` and `split` still take a drive
on a tap.

**Checked (emulator).** Looking at HAJWALA left the seat in our own car;
TAKHMEES then DRIVE shut the page with the blur gone, and opening it again
showed TAKHMEES ticked and IN USE; DRIVE 44.4 px tall; the line fits; no
errors. Two captures. Not checked: a real phone, TUNE pressed from another
drive (the wait for the seat), a desktop.

### Layout 1: a further pass (2026-12-14, late)

The owner: "again getting better each time but you need to itterate and
keep going and improving". What a recording and a capture showed, and what
was done:

| Piece | Before | Now |
|---|---|---|
| TANTEEL against HAJWALA | TANTEEL's nose swung 50 degrees: the easy drive looked as wild as the hard one | TANTEEL slower and shallower (`weave`: 2.9 s, 0.15, nose 1.2, about 40 degrees); HAJWALA quicker and further (`slide`: 2.5 s, 72 degrees, `hold` 2.6) |
| The strip looked at | outline and light only | it stands forward too: 1.03 (`page.grow`; the UI's 1.06 lapped its neighbours), eased over 0.15 s |
| The road's edges | still lines while the middle ran | a stud on each edge line every dash's stride, going by with the road (`road.stud`) |
| Sound | the strips were silent | a look sounds as a tab does, DRIVE as a switch (`Theme.sound`); unheard by Claude |
| A PC's pointer | nothing | the strip's outline lights and ticks, as a button does |

**Measured (emulator).** 59.9 frames a second, 1,415 instances, no errors.
One capture and one recording cut to frames. Not checked: a real phone,
the sounds by ear, a desktop's pointer.

### Three layouts from the generated concepts, and the picture's motion (2026-12-14, night)

The owner asked for generated concepts of this menu and was shown thirteen
in three rounds (A to M: `assets/generated/ui/screens/drive/`, jobs in
`tools/concepts/drive_menu*_jobs.json`). Then: "implement k j and f. also
make the animation way way better". The three are first on the LAYOUT chip
(`DriveMenuLook`), each a page on layout 1's rule (a tap looks, DRIVE
takes it and shuts the page, IN USE on the drive the car has, TUNE on the
one you tune). The nine before them stay after them.

| Look | Concept | What it is | Its numbers |
|---|---|---|---|
| `tabs` | K | three tabs along the panel's head, the light block sliding to the one looked at (its dark words stand still inside it: a copy of every tab's words, held in place and cut to the block); one wide picture under them, the drive's Arabic name, its line and the buttons on the picture's foot | `DriveChoices.tabs` |
| `thirds` | J | no panel: three tall pictures leaning 8 degrees side by side, each drive's tier, name and line on its foot; the one looked at is bright, a four-line outline glides to it, its words step up and DRIVE comes up from under the picture's foot; TUNE at the tuned column's head | `DriveChoices.thirds` |
| `slider` | F | one wide picture with the name large on its right; under it a slider with a stop a drive, the knob dragged (the drive nearest is looked at, it settles on that stop when let go) or a stop tapped | `DriveChoices.slider` |

**How the pictures lean.** Roblox cannot cut a picture to a slant. A
CanvasGroup does cut what it holds to itself when it is turned, so each
picture's canvas is turned 8 degrees and the scene in it turned back
(`DriveDemo`'s `lean`): the road stands upright between leaning sides.
One more CanvasGroup round all three cuts their heads and feet level.
The words and buttons are not in those groups (they would be drawn
twice over and go soft). The UI's own slanted block leans 13 degrees; at
that a column's words had 116 px, so the columns lean 8 and the buttons
keep their 13.

**Where one picture gives way to another** (`tabs`, `slider`): all three
are made once, only the one shown plays (`DriveDemo`'s handle,
`setPlay`), and the next comes in from the side it stands on in the list
as the last goes out the other, 36 px and 0.2 s (`page.swap`).

**The picture's motion** (`DriveDemo`, numbers in `DriveChoices.demo`):

| Piece | Before | Now |
|---|---|---|
| The view | clamped to the car: it stood on one spot and turned | a camera: across the road after the car, 0.16 s late and 0.32 of the way; the car runs 0.42 of its length ahead of its place while its tyres hold and falls back in a slide (`cam`) |
| Smoke | 16 plain discs left where they were laid: a row of bubbles | 36 of the UI's soft spot (`Make.art.spot`, no edge), thrown back off the tyre and aside, slowing, each a different size, thicker the harder the slide (`smoke`) |
| The car | turned as one piece | its cabin leans the way it slides (`car.roll`) |
| The sand | still beside a running road | scrub and stones going by (`scrub`) |
| Speed | one for all three | HAJWALA's road runs 1.3 times as fast (each move's `speed`) |
| The page | arrived by a slide | its panel also opens from 0.97 about its middle (`page.openFrom`) |

Tried and put right on captures: two plain discs one in the other for a
puff (rings); the road's middle at 0.42 and 0.62 of the wide picture (a
footer strip of sand; sand over the top third), now the middle with a
deeper dark at the foot; the columns' car at 0.6 and 0.7 of a column (at
the stepped-up words; at TUNE), now 0.66.

**Measured (emulator).** `thirds`, all three playing: 60 frames a second,
2,058 instances, no errors. The flow: TAKHMEES then DRIVE shut the page
and the blur; opened again TAKHMEES read IN USE with its button up and the
other two's under the foot. Specs 18,836 passed, the 16 known failed. Eight
captures and two recordings cut to frames. Not checked: a real phone's
frame rate, a finger's drag on the slider (a mouse's was), taps close to a
leaning side, the sounds by ear.

### The three concept layouts made small (2026-12-14, late night)

The owner, of tabs, thirds and slider filling the page: "make the
animaitons smaller and overall make the whole menu smaller. this should be
a simple kind of menu where a user can easily switch modes seemlessly".

- **A small panel in the page's middle.** `page` takes a third argument,
  the most the panel may be; BACK and the two test chips keep their places
  by the whole page. Sizes in `DriveChoices.tabs.size` (520 by 256),
  `.slider.size` (520 by 284) and `.thirds.size` (560 by 280); the page was
  about 619 by 410 on the emulated phone.
- **The pictures are smaller with it,** and their car is 1.1 times its
  usual size in tabs and slider (it was 1.25).
- **Words sized to fit:** the line 14 in tabs and slider (`about`), the
  slider's name 28 and Arabic 20, a third's name 21.
- **Tabs: TUNE at the picture's head,** over DRIVE: beside DRIVE it left
  the line too narrow for two rows.
- **Unchanged:** a tap looks and DRIVE takes it; layouts 4 to 12.
- **Checked** in the emulator with four captures (tabs on two drives,
  slider, thirds): 0 errors from the game. Not checked: a real phone.

### Six layouts on the button, and the TUNE panel (2026-12-14, late night)

The owner: "improve the tuning menu for the a chasis a lot to match the
rest of the settings. remove layouts 7 and onwards for now".

- **Layouts 7 to 12 are off the LAYOUT button** (posters, gate, tiles,
  list, steps, detail: `DriveChoices.parked`); their code stays in client
  `DriveMenu`, and a name moved back to `looks` offers it again.
- **The kit car's TUNE panel** (client `KitSliders`) is drawn with the UI
  kit: `Panel.new`, a title, rows of a label and a gold value over an
  amber rail with a cream knob, - and + blocks, RESET and APPLY in its
  head. TUNING.md "The TUNE panel in the UI's look" has how it works and
  what was checked.

## Code map (moved from CLAUDE.md, 2026-12-09)

CLAUDE.md's Layout table and "Where the settings live" carried every folder's
history and every look attribute in one line each. They moved here word for
word, as bullets, so CLAUDE.md can keep one line per entry and point here.
Some of it repeats the sections it names; those sections have the full story.
Where an entry and its section disagree, the section is newer.

### `src/client` (StarterPlayerScripts/Client)

Input, camera, HUD, the vehicle controller, effects, car looks
(`CarCosmetics`), and:
- **The menu** (`Menu/`): CARS, the store's TODAY, PLATES and PASSES,
  SETTINGS. The daily case is on TODAY, whose toolbox opens it, and has had no
  tab of its own since 2026-11-19, though `Menu/Daily` still owns the opening.
  The store's pages draw through `UI/Screens/Store`.
- **Loading ahead** (`Ahead`, `AheadPlan`; numbers in `Shared.PreloadConfig`):
  fetches the showrooms, their cars and pictures before the first tap, and
  `Ahead.settle` keeps the black up until what is shown is drawn. A new room,
  pack or picture one tap from a menu goes into `AheadPlan`'s list. TUNING.md
  "Loaded before it is asked for".
- **The packs' showroom** (`PackShow`): STARTER and VIP, opened from PASSES
  and from the dealership ("The packs and their showroom").
- **The dealership's showroom** (`Dealer`): the + card in MY CARS opens the
  garage's view as a showroom with a car you do not own on the turntable,
  drawn by `UI/Screens/DealerLot` (BUY, RENT, TEST DRIVE), one layout
  (LINEUP, 2026-12-10), one card (PLATE) and one room (the Atrium View).
  The LocalPlayer attribute `DealerRoom` set to `bayGoldenView` stands it
  in the Golden View, the room kept in store (no chip). See "The
  dealership: LINEUP alone".
- **The driving HUD** (`HudLab/`): SUNSET is the version in use (`SunsetHud`,
  `SunsetControls`, `SunsetTop`); the older versions stay switchable.
- **The row of buttons beside Roblox's own** (`TopBar`):
  - On a phone STORE, GARAGE and, while driving, the wrench (straight to the
    garage with the car you drive, 2026-12-07) are small square icon tiles in
    a column under Roblox's round button (the attribute `TileWords` = true:
    the larger ones with words), and the row keeps the tools and EXIT as
    discs: the owner's picks of 2026-11-22, and still being chosen between.
  - The LocalPlayer attribute `TopRow`: unset or "tile_foot" / "tile_ring" /
    "tile_clean" (painted, built 1:1 from concepts), then four quiet ones
    built straight in the game, "tile_glass" / "tile_line" / "tile_discs" and
    "tile_split" (which stands STORE as a block beside the cash and leaves
    GARAGE alone in the column). "finished" / "colours" / "sizes" are the
    three looks picked earlier that day with both places on the row, "plain"
    the row before.
  - Since 2026-12-07 the default is `tile_dusk_tint`: borderless 42×42
    dark-dusk squircles with compact `STORE` / `CARS` / `TUNE` labels, a
    subtle warm amber wash on `STORE`, no dot. The `ROW` and `COLOR` chips are
    gone; every other look and scheme is reached by the `TopRow` /
    `TileColors` attributes alone.
  - Since 2026-12-08 the tiles are drawn as raised orange buttons in a line of
    three, STORE, CARS and TUNE, at 90%, with EXIT a red-iconed disc on the
    row: the owner's picks. Every other shape, look and colour is reached by
    `TopMenu`, `TileLively`, `TilePalette` and the rest. See "The menu as a
    square".
  - The store's tabs follow the look, and a desktop draws a tile look as
    "finished". See "The driving row's three looks" and "The left column's
    tiles".
- **The daily case's opening**: the owner's own scripts, `src/case/`
  (`ReplicatedStorage.CaseOpening` and `CaseCard`), played in the place's
  `workspace.CaseScene` by OPEN on CASE, inside `CaseLook` (its painted room,
  the sun as its lamp), with `CaseWheel` the reel of cards over the box
  (`Shared.CaseReel`), `CaseFx` playing the show round it (black in and out,
  sound, light) and `UI/Screens/CaseResult` saying what dropped
  (`CaseConfig.show`). In Studio the LocalPlayer attributes `CaseRate`,
  `CaseSeek` and `CaseTier` hold, move and recolour it. See "The daily case
  opening".
- **The daily case's call on STORE**: `StoreBubble`.
- **A PC's left-menu tiles' place and size**: the LocalPlayer attribute
  `PcTiles`: unset or "line" (52 px, left edge on Roblox's logo button),
  "middle" (52 px centred under it), "small" (44 px, the button's own size).
  See "A PC's tiles drawn, not pictured".
- **Who hides Roblox's own touch controls** (`TouchControls`): a drive, the
  menu, the garage and the welcome each say so. Never set `ModalEnabled`
  directly.
- **The overhaul's UI** (`UI/`): `Loc` strings, `Motion`, `Sound`, and:
  - `Chrome`: the title block and the cash every screen wears. The block says
    BACK on every menu since 2026-11-22, and the LocalPlayer attribute
    `ChromeTitle` = "name" brings each screen's own name back. The cash is a
    pill with the struck gold coin since 2026-12-06, chosen again with the
    drift score on a panel while driving (2026-12-08) and kept as the pill
    (2026-12-09; the panel went). Its other looks are by `CashLook` (raised, raised_dark,
    raised_white, raised_gold, bare, odo, glass, line, roblox, paint, ring,
    gold, cream, slant). See "The cash as a pill, and its looks".
  - `Components/`: Button, ItemCard, ItemRow, CarCard, PosterCard, TabBar,
    Modal, Toast, RevealPlayer...
  - `Screens/`: Garage, Store, StoreShelf; Cars, the car menu, a painted road
    across the whole screen with each car a painting from `Make.painted`, so a
    new car needs one (see "The car menu"); WelcomeCars, the welcome's starter
    cars as a scene; WelcomePlate, the first plate rolled beside the car in
    that scene, the plate fitted on its bumper.
  - The theme is `src/shared/UI/Theme.luau`, the strings
    `src/shared/UI/Strings.csv`; see also docs/ui-direction.md.
- **The garage view and panel** (`Garage/`): `Garage/Looks` are the older
  layouts the menu's CARS and SETTINGS still draw through; `Garage/Rev` is the
  held REV.

**The dealership, the packs' cars and the switch** (2026-12-23, branch
`temp-monetary`; the owner: "add the missing car images. for the camry and
merc - make the button for vip/starter pack styled like the custom shop button
for the vip customizations. also show the bumper on/off button for it";
`DealerLot`, `Dealer.luau`):
- **Pictures** for the Hailuks, Kabris, Karolla and Altema (`Make.painted`, so
  the car menu and MY CARS have them too). Jobs:
  `tools/concepts/cars3_art_jobs.json`, each from a capture of our own car;
  `cars3_cut.py` tidies the cut-outs' edges and two shadows.
- **The PACK button** of the Kamri Lux and the Shabah is the garage's gold one
  (straight, `Theme.raised.gold`, a light across it every 3.5 s, `GILT`), and
  opens the pack's showroom as before. Owned, it is the orange DRIVE.
- **BUY, RENT and TEST DRIVE take that button's shape** (2026-12-24, "format
  the buy rent testdrive buttons better, more like the shabah vip button more.
  shape wise and optimize"): straight rounded blocks, no longer leaning, so the
  gaps between them are even and the switch, the pair and BUY read as one row.
  The colours stay (orange, cream, dark); TEST DRIVE has the switch's hairline,
  as the dark block was lost on the floor. A price on a button has the tiles'
  coin after it (`coinAfter`), and shrinks with the words when they shrink to
  fit. BUY's words on a phone are half its height (`buyWords`; at 0.4 they were
  no larger than RENT's). One pair of buttons moves for a car with a switch;
  there were two.
- **BUMPER (Kamri Lux) and DRIFT KIT (Karolla)**, the garage's switch
  (`EXTRA`). On a PC left of the PACK button or DRIVE; with RENT and TEST DRIVE
  there, left of them, the row running out to the name's edge. On a phone in
  the card's lower row, or over the rail beside the card while RENT and TEST
  DRIVE have that row. A tap shows it on the car at once and the camera looks
  at the piece as the garage's does. On a car you own it is saved
  (`CosmeticsAction` "equip"); on any other it is only tried, and is as it was
  when the car is picked again, unless you buy, rent or test drive it: then it
  is saved as shown. The Shabah has no piece that comes off.
- A phone's PACK button stands at the card's foot for a car with no switch.
- The Shabah is under LUXURY (`GarageConfig.dealer.styles`).

**The dealership on a PC, the left side** (2026-12-17, the owner: "see what
you can do to polish and refine the dealership page", then "mainly the left
side stuff"; `DealerLot`):
- The name's letters, the body chip and the stat's pieces stand on one line
  over the gold rule. Before, the name's label stood on it, so the letters
  floated 12 over the pieces and the chip hung 12 under the letters (at 66;
  `NAME_BASE` 0.19 of the size, measured). A long name that comes down in
  size is lifted to keep its feet there.
- The stat is larger as a whole piece (`PC.statH` 40 to 45, `statW` 205 to
  230): its word was 16 beside a name of 66. A quarter larger (50, 256) was
  too much (the owner: "make the stat slightly smaller").
- The stat's ten pieces sit on whole screen pixels, one width and one gap
  (the owner: "some issues in the spacing of those tabs"): laid in reference
  pixels under the page's scale they fell between pixels (a gap of 2 was
  1.25 real px). `statLine`'s `snap` places them as shares of the stat's
  size, since an offset is a whole number of reference pixels; measured 12
  wide and 2 apart at 1064 x 510.
- The TOP SPEED number's leaning corner is no longer cut by its label.
- Tried and undone the same day at the owner's word: the tabs and the tiles
  on one grid (one gap of 12, one width, one left edge). The tabs stay 12
  apart from the panel's pad and the tiles 8 apart; do not line them up
  again.
- Measured and left: the name, the line and BACK share a left edge; the
  stat, the line and BUY a right one; the list's foot is level with the
  buttons'; the part of a fourth row is on purpose (`PC.rows` 3.3).

**Settings' DRIVING sheet, the back arrow** (settled 2026-12-17; the owner:
"instead of a full word back button just make it a white same kind of button
with just a back icon lined up outside", "i mean left side, also dont make
the button slanted", then of five places and a size on chips: "back middle
80%"): `Chrome.backIcon`, BACK's light raised block as an upright rounded
square (`Make.raiseBox`) with the arrow drawn from two bars, beside the
body's left at its middle, 80% of BACK's height (`SettingsDeck`
`BACK_SIZE`). `backIcon` takes that size (`shown`) and sets the UIScale
itself, so its press area is worked out from the drawn block: scaled from
outside, the area was only the block's own 37 (a phone's 34) of the 44 the
other buttons give. The other places (top, bottom, on the body's edge, the
screen's edge), the chips and their attributes are deleted.

**A PC's side tiles in the screen's own terms** (settled 2026-12-17; the
owner: "make sure they are dynamically sized and not too small, also spacing
let me move them and tell u where to put again in dynamic terms, same with
sizing", then, from a pad of buttons beside the column: "left - 1.6% width,
top 9.4% height, size 7.2% height, gap 16% of a tile"; `TopBar` `PC_TILE`):
a tile's side is 7.2% of the screen's height and never under 52 px (52 at
720, 78 at 1080; it was 52 px at any size), the gap 16% of a side, the first
face's top left 1.6% of the width and 9.4% of the height in, its word and
icon scaled with it. Two limits of ours: the 52 px floor, and the first face
never nearer than 12 px under Roblox's own button, which stays 44 px at y 12
on any window (on a 510 window 9.4% is 48, on the button; measured there:
tiles 52, the first face at 17, 68). The pad and its attributes are deleted.
A phone's tiles are not changed.

**Settings' SCORE COUNTER switch** (2026-12-17, the owner: "instead of tire
smoke put score counter display on off"): the DISPLAY sheet's TIRE SMOKE
switch is SCORE COUNTER (`settings.score`, the LocalPlayer's `HudScore`, on
by default). Off, `SunsetHud` hides the drift score counter and the cash
that flies from it to the coin; the score and the cash are still earned.
The smoke has no switch and stays on (`FxSmoke` is still read by
`TireSmoke` and set by the old `Settings` screen behind `SettingsLook`).

**One margin round a PC's HUD** (2026-12-17, the owner: "each element should
be polished and refined and have optimal placement"): the key guide's left
and foot and the dial's right and foot are 16 screen px in, the tiles' faces'
own left (`KeyGuide` EDGE_X / EDGE_Y, `PcDials` EDGE; the dial's margin no
longer grows with its scale). Before, at 1064 x 510: tiles 16, guide 24 in
and 28 up, dial 24 in and 20 up. After: guide 16 and 16, dial 16 and 15.3,
their feet level within 1 px. The cash (14 in) and the tiles are the phone's
too and were left.

**`PcKeysHidden`** (LocalPlayer, a player's choice, not a look): true when a
PC player folded the driving key guide (`HudLab/KeyGuide`) to its J KEYS
pair with the J HIDE pair or the J key (2026-12-16); it outlives a HUD
rebuild. Phones have no key guide.

**`PcDial`** (LocalPlayer, a player's choice): a PC's speedometer, bottom
right in place of the centred half dial (`HudLab/PcDials`, built by
SunsetHud when the screen is not touch and `ForceTouch` is off; phones keep
`HudSpeedo`'s half dials). Picked in Settings' SPEEDOMETER row only. Two
values (settled 2026-12-17, the owner: "sweep and strip both good, default
to sweep and let strip be an option in settings display"): "sweep" (unset:
SWEEP, an open ring in seven thick pieces, one to a thousand, the last red,
filling in one sweep that warms cream, gold, red; a white dart at its end;
the speed 60 in the middle, the gear between the ring's ends) and "strip"
(STRIP: 24 leaning bars under the speed, gold from 5, red from 6, each going
out over a moment after a shift; the gear at the row's left; nothing behind
it). No disc and no print on either; art by `tools/concepts/open_dials.py`.
Measured at 1064 x 510 (dial scale 0.85): SWEEP 167 px, STRIP 168 x 75.
Deleted that day with their code and art scripts: the fourteen round dials
of 2026-12-16 (STREET, DUSK, CARBON, SAND; RING, GLOW, ARCH, BARS, BLADE;
TACH, CORNER, CREAM, FLAT BARS, FLAT GLOW: "not a huge fan of the ones we
have right now"), the open CORNER (a quarter ring round the screen's corner,
not picked), the N key and the click on the dial that cycled them.

**Look attributes** (LocalPlayer). They pick between looks the owner is
choosing from, or bring an earlier one back:
- `PackLook`: what TODAY's shut pack banner says, "line" (unset), "name",
  "pictures" or "wheel" ("The packs and their showroom"; the LOOK chip).
- `StoreFront`: "new", TODAY as the packs' paintings across the screen; unset,
  the stage page with the packs in its banner ("The packs and their showroom").
- `StoreToday`: unset or "stage", the store on one sideways rail with TODAY,
  the owner's pick of 2026-11-18, the case standing free and a tap on a drop
  opening it on your car (see "The store's TODAY as stage"); "strip" /
  "polish" / "push" / "open" are the looks before it.
- `StoreCase` (read as the menu starts): "tab" brings the store's CASE tab
  back; "fan" brings it back as a fan of tier cards that TODAY's toolbox flies
  to; both dropped by the owner 2026-11-19. Unset, the store has no CASE tab
  and a tap on TODAY's toolbox opens today's case in its room.
- `StoreSet`: "sheet", a tap on TODAY's set opens its sheet, as it did until
  2026-11-19. Unset, the banner opens downward where it stands, listing the
  set's parts with BUY SET (see "The set's banner opens where it stands").
- `GarageFrame` (a phone's garage):
  - Unset or "tiles": two thumbs' grid of tiles at the left and the pins
    frame's panel at the right, the owner's picks of 2026-11-27, each side
    made from that frame's own code.
  - `GaragePolish` is its polish: unset or "glass" (the owner's pick of
    2026-12-06: the tiles and the panel smokier, the room through them);
    "plain" / "rim" / "gold" / "gloss" the others, reached by the attribute
    alone since the LOOK chip went.
  - Its cards show each item the store's way (`UI/Components/ItemPicture`,
    shared with the store's drops); `GarageArt` = "flat" brings the discs
    back.
  - `GarageTiles` "rows3" / "balls" / "buywide" are three variations of its
    right panel the owner turned down, reached by the attribute alone.
  - `GarageRail` = "clean2x" (settled 2026-12-07): a borderless 2×3 parts
    grid nudged slightly down, with a warm `MY CARS` anchored bottom-left
    flush beside a clean smoked-dusk `REV` pill that triggers a short rev-up
    and exhaust flames on each tap; no wrench drill sound on exhaust tips or
    flames; a top-docked `< BACK` + `KAMRI [FWD]` via `GarageChrome` =
    "left_rev"; upgraded `Make.painted` car and full-scale GCC plate cards via
    `GarageCards` = "polished"; tester chips removed. The stylized `GarageRev`
    presets `ember_*` / `rim_*` / `tacho` are kept in `Garage/Rev.luau` for a
    future Turbo Pack.
  - `GarageRail` = "wide" and `GarageTiles` = "opened" bring back the sides
    built first that day from concepts: MY CARS wide over hairlined tiles, and
    one opened sheet with a colour, a priced swatch and the action at its
    foot. See "A phone's garage as tiles and an opened sheet".
  - "sheets": two straight sheets, the categories with what is fitted under
    the left thumb and the items under the right, the pick of 2026-11-20,
    whose right sheet has two versions behind `GarageSheets` "head" / "plain".
    See "A phone's garage as two sheets".
  - "pins": the categories pinned to the car, the pick of 2026-11-19;
    "thumbs" / "side" / "row" are the frames before it. Since 2026-12-06
    LAYOUT walks only "tiles" and "pins" (pins with the tiles' item pictures),
    the rest by the attribute alone.
  - `GarageScroll` is how its panel says it scrolls: unset or "both", a third
    row peeking beside a gold bar, the owner's pick of 2026-11-20; "peek" /
    "arrow" / "bar" the three it was picked from. See "A phone's garage as
    pins on the car".
- A PC's garage (no attribute since 2026-12-17; `PcGarage` and its LAYOUT
  chip are gone). The owner, 2026-12-16: "the custom garage on pc looks
  horrible ... find old layouts we had from other branches + the current
  phone ... let me cycle them"; narrowed 2026-12-17 to SHOWCASE, FOOT BAR
  and PHONE + COLUMN, then "lets go with layout 3": PHONE + COLUMN alone
  (`UI/Screens/Garage` `PC_GARAGE`, `Garage.pc`, id `pcPhoneCol`). The
  phone's tiles frame (its parts, BACK, REV, items panel and colours): the
  parts as a column of raised words down the left (`tilesColumn`), BACK at
  its foot and REV beside it, the items two across (a plate or a car one)
  in a panel at the phone's share of the width on the right. The head and
  the cash stay at the PC menus' scale and places, the body is drawn
  `PC_GARAGE.roomH` (470) reference pixels tall.
  The left side (settled 2026-12-17, the owner: "left 4 , right 1", of six
  left sides and four right sides tried that day on LEFT, TILES and RIGHT
  chips; the others, the chips and the attributes `PcGarageLook`,
  `PcGarageTiles` and `PcGaragePanel` are removed with their code, in git
  after 231291b): no sheet and no tiles. The screen's left
  edge is shaded (`PC_GARAGE.shade` 0.4 see-through at the edge, clear 70
  past the column, top to foot). MY CARS heads the column as a raised
  tile where PAINT was ("move my cars to the left and have it where the
  paint button is, move the other buttons down a bit"), a hairline under
  it, then the parts as words with their icons, the picked one a raised
  block in the pick's colours; a row under the pointer lightens; BACK at
  the foot, REV beside it (`tilesColumn`). The right side is the one
  sheet as it was (`tilesCards`).
  The car's name stands in the car's room at its top left, level with MY
  CARS' tile beside it, 26 high with a dark edge (the owner, the same day:
  "move the kar name elsewhere maybe top left next to my cars button kind
  of area"; `PC_GARAGE.nameGap`, `nameSize`, the spot "beside"). The head
  row holds nothing of the garage's on a PC.
  The camera (2026-12-17, the owner: "adjust the camera positioning for
  each one ... make sure its perfect from every angle with enough space"):
  the turning car's sweep fits its room with a twentieth of the room's
  width at each side and its middle on the room's (GarageConfig
  `layoutNudge`, `layoutLift`, `layoutFraming` 1.13, `layoutFitW`;
  measured numbers in TUNING.md); a narrower window draws the car smaller
  in proportion, and where a wall stops the eye short the lens widens.
  Removed 2026-12-17, all code with them (in git before that day): SHOWCASE
  (the column with a panel 344 wide, three across) and FOOT BAR (the parts
  as one bar under the car, BACK top left, REV in the middle), both in
  5ee3443; before them the phone's garage sized up (PHONE), SHADE, DOCK,
  BEFORE (the PC frame until 2026-12-16), POLISH (`Looks/Early`, deleted),
  SIDE and PINS drawn at the body's scale (`pcFrame`), BOTTOM STRIP, MIX
  2+8 (PINS with SHOWCASE's panel; its dressed pins and clickable car parts
  reverted), FOOT GRID, TABS ON TOP, DOCK RIGHT, SLANT BAR, ICON DOCK and
  the BOTTOM chip that walked the bottom menus. The phone's own frames are
  untouched.
- `StorePasses`: "cards", PASSES as two cards in the store's panel, as it was
  until 2026-11-19. Unset, two leaning posters over the game, still pictures,
  nothing moving or leaving its card (see "PASSES as leaning posters").
- `CarsLook` (the car menu): "stage" alone, the menu before the overhaul's
  (`Screens/CarsStage.luau`). A phone always has the ribbon (`Screens/Cars.luau`),
  a PC the page (`Screens/CarsDesk.luau`). For a day (2027-01-02) a LAYOUT chip
  let a phone have the page too; the owner took the ribbon ("keep the origional
  phone layout but just add the new car previews ... keep the dealership button")
  and the chip and the page's phone sizes went.
- In Studio:
  - `StoreDayAhead`: a number, the shelf of that many days on, to see other
    kinds of drop.
  - `StoreRate`: the "fan" look's clock, 0.1 a tenth of the speed.
  - `WelcomeCars`: "cards".
  - `WelcomePlate`: "panel"; "row", the scene's pane with its cards four
    across.
  - `WelcomeBack`: "corner" / "tab" / "title", where the plate step's way back
    to the cars stands; a Studio chip beside SKIP walks them.
  - `WelcomeRate`: the welcome scene's clock, 0.1 a tenth of the speed, 0
    still, for judging or capturing its motion.

### Where the settings live

- **Car:** `src/shared/CarConfig.luau` and `CarCatalog.luau` (each car's
  `drivetrain.layout`).
  - The drive is `CarConfig.arcade` (`VehicleSim/Arcade.luau`, which replaces
    the tyre model and its drift assists); its side variants are in
    `ArcadeFeels.luau` (I in Studio, the top row's DRIFT tab on a phone while
    `ArcadeFeels.phoneButton`).
  - First person: the DRIVER camera view, `CarConfig.camera.firstPerson`;
    each car's eye and turning steering wheel in `CarCockpits.luau`; the
    working dash gauges in `CarDashes.luau`.
  - How paint catches the light: `PaintLooks.luau` (each garage finish as
    painted outdoors and the sunset sun's hour; B cycles its variants in
    Studio).
  - Drift modes per drivetrain: `DriftStyles.luau`, bought and fitted as
    tyres in the garage (`CosmeticsConfig` category `tyre`); placeholders
    since the arcade drive, which ignores them (see "Tyres are
    placeholders"); O / Shift+O in Studio; L reloads them. The line that
    keeps a held slide on the highway is `CarConfig.line`.
  - Exhaust flame styles: `ExhaustStyles.luau` (garage flames, category
    `flame`; P in Studio).
- **Store and economy:**
  - `src/shared/StoreConfig.luau`: the shelf (the daily drops, the weekly
    sets, the reset hour, the Robux ladder); `Store.luau` deals it from the
    clock, the same on every server.
  - `ShopConfig.luau`: car prices, the three starter cars a new player picks
    from, the two packs (`packs`) and their prices. No cash is sold.
  - `PlateConfig.roll`: the first plate's free roll. Both are the welcome,
    `client/Welcome.luau`, which every Studio Play shows: SKIP (STUDIO),
    bottom left of its first screen, takes the default car.
  - `CaseConfig.luau`: the free daily case; `unlimited` holds its one-a-day
    limit off everywhere for testing, and must be false before launch.
  - Each item's `drop` / `robux` / `productId` in `CosmeticsConfig.luau`.
    Product and pass ids are 0 until the owner makes them in the Creator
    Dashboard.
  - `ref/` holds the owner's general design references (store, game design,
    feel, living world): read the matching one first; project docs and the
    owner's words win over them.
- **Garage and UI:**
  - `WorldConfig.garage` is the building and `src/shared/GarageConfig.luau`
    the view.
  - `GarageThemes.luau` holds the interior's looks. Since 2026-12-06 it is
    Majlis Garage (the owner's pick; the ROOM chip that walked the four is
    gone), with Old Garage, Body Shop and Collector behind Studio's T and the
    GarageTheme attribute. Each is Sundown's brick room with its doors shut
    and the sun let in from overhead, under Bay Lights' or Detail Bay's light
    (kept as `GarageThemes.base`, not looks); see TUNING.md "The indoor looks"
    onward. Every other look was removed that day, Sundown's table kept as the
    rooms' base and the dealership's light.
  - `GarageThemes.luau` also holds the view's lights, sky and grading; T
    cycles them in Studio while the view is open. A look's `env.sun` brings
    the real sun in through its doors while the view is open, since under
    ShadowMap lamps cannot shape a car (TUNING.md "The garage's sun").
    `bayAtriumView` (`GarageThemes.DEALER`; `bayGoldenView` is kept beside it in `DEALER_ROOMS`, reached by the `DealerRoom` attribute alone since the ROOM chip went, 2026-12-10) is the dealership's room, forced while it is open and not one
    of the garage's looks (`sunShowroom` and the dusk glass `showroom` before it stay, unused); `GarageConfig.dealer` is its framing and its cabin
    view.
  - `CosmeticsConfig.luau`: the items and how looks are drawn.
    `UITheme.luau`: the UI tokens.
  - A PC's pointer and keyboard are `src/client/Hover.luau` and
    `Garage/Looks/Keys.luau` (see "The PC pass").
  - The menu is SHOWROOM (`Menu/Looks/Showroom.luau`; a PC's size is
    `Showroom.PC`, 95%, picked 2026-11-10; no key legend), the plate shop the
    SHELF (`Menu/Plates.luau`), the garage SHOWCASE on a PC and GLASS on a
    phone (`Garage/Looks/Layouts.luau`): one look each since the owner's picks
    of 2026-11-09.

## The admin panel (2026-12-19)

The owner: "can u make me an admin pannel"; asked what and who, they picked give cash and items, and only their account.

- **Who:** `AdminConfig` (`creator`: the game's creator when a user owns it, read from the game so no id is written; `studio`: anyone in Studio; `userIds`: more admins, empty). The server checks it on every action (`Shared.Admin.allowed`, server `AdminService`) and marks allowed players with the attribute `Admin`, which only shows the button. A group-owned game has no creator user: list the owner in `userIds` (the group-rank calls are deprecated and were left out).
- **What:** `AdminAction` (action, target UserId?) runs `Shared.Admin.apply` in one durable write (`Economy.transact`): `addCash` / `setCash` (0 to 1,000,000,000, rounded down), `car` / `item` with `on` (taking an item also takes it off every car that wore it), `allCars` (starters are everyone's and skipped), `allItems` (not stock). Each change is printed as an `[Admin]` line on the server.
- **LIGHT** (client `LightSlider`, 2026-12-25) beside ADMIN on the pill puts up a one-line bar: NOW, a rail, REAL, its number, and the other hour. In the top row on a PC, just under it on a screen narrower than 1,000. Away while a room or the case has the view, except the dealership: there LIGHT stands alone, left of the cash, and the bar (narrower, no hour button, over the car's side) moves that room's own light, `DealerLight`. WORLD.md "The LIGHT slider".
- **The pill** (client `TesterPill`, 2027-01-02; the owner: "find better placement and formatting for the light and admin buttons"): ADMIN, LIGHT and LOADING (since the same day; it plays the loading screens in turn) are the parts of one small dark pill (58 x 28 each, 44 tall to a finger) under the cash, far edges level; the half whose panel is up is light. They were two 72 x 44 blocks at the left edge, over the steering, MY CARS' ribbon and the garage's buttons. Away with the top row (every menu and sheet, CLEAR UI), in the garage, the packs' showroom and the case's opening. On a screen narrower than 1,000 the LIGHT bar hangs in the middle, clear of it.
- **The panel** (client `AdminPanel`): ADMIN on the pill (F2 on a keyboard, anywhere). FOR cycles you and everyone in the server; their cash beside it. Tabs CASH (+10K, +100K, +1M, +10M, −10K, −100K; an amount box with ADD and SET TO), CARS and ITEMS (a chip per category) as lists with GIVE or TAKE per row, read off the target's own `Cash`, `Cars` and `Cosmetics` attributes. GIVE ALL is the page's one orange action; TAKE is outlined in the error red. Solid panel: at the usual 85% the welcome read through it. Scaled down to fit the screen.

## The player list on Tab (2026-12-28)

The owner: "in tab menu put player name and number plate".

- **A PC** (client `HudLab/PlayerBoard`): Tab opens and closes a list under the cash, each player's face, name and the plate itself, drawn by `PlateStyles` as it is on their car (the short format, 38 tall). You come first, on a lighter row with a thin gold edge; the rest by name. It shows with the HUD, goes under every screen and with CLEAR UI, and scrolls when the server is fuller than the room over the speedometer. Roblox's own list is off there: it can only write a plate as words.
- **A phone** keeps Roblox's own list, opened from Roblox's own menu, with the plate's words in a `Plate` column (`leaderstats`).
- **Which plate:** the player attribute `PlateShown`, set by the server's `PlateService` beside the car's own `Plate`: the plate on the car they are in, or the one they would drive on.

## Your own cars' pictures (2026-12-28)

The owner: "however the preview for the mods panels works, should be the same for
the "my cars" menu like live update of how that exact car i own looks". Every
picture of a car you own is that car as it is now, its paint, wheels, tint,
lamps, exhaust, mods and stance, on the outside MY CARS page (cards and the
picked car), the garage's MY CARS cards and the PC garage's MY CARS button. Cars
for sale (the dealership) keep their paintings.

- `client/UI/OwnCar.luau`: `OwnCar.draw(box, carId, shown)`. The car is built
  once under the world (`Garage/StandingCar`, the garage's own builder), dressed
  with `CarCosmetics.apply`, and copied into a still ViewportFrame at the
  paintings' angle. A list asks for the cars in sight and one list's length
  beyond, one at a time, about a second a car the first time; after that the
  copy is kept until that car's look changes (the player's `Looks` attribute),
  which redraws what is on the screen.
- **No picture of half a car** (2026-12-28, the owner: "sometimes when the vehicle
  previews load for some of the cars ther are these blocks"). A mesh that had not
  come yet was drawn as a plain box, and the picture was kept. While one is missing
  the painting stays, and the car is asked for again after
  `PreloadConfig.pictureAgainSeconds`.
- **It stands as the paintings do** (the same day: "make the car preview on thr
  right side look better like it did before like positioned better"). The eye is
  lower and nearer (0.3 up, a 20 degree lens; was 0.34 and 16), with a low warm sun
  on the nose and the side in cool shade; glass is less see-through (`GLASS`), or
  the picture's sky shows through the cabin. The car is fitted by its pieces'
  faces, not their boxes' corners (`FACE`), so it fills the box as a painting
  does; what still stands past it is drawn in a picture 1.15 times the box
  (`ROOM`). Its shadow is two rounds lying on the ground along the car.
- **A phone's ribbon** (2027-01-02, the owner: "the car previews look horrible on
  phone"). The picture had been fitted in the bar's own height, where the painting
  before it had stood out over the bar. Now its box is a share of the room's width
  (`OWN_TOUCH`, `Menu/Cars.luau`), and a card's car is larger (`TOUCH`,
  `CarCard.luau`): in the card's middle, between IN USE and the name ("move the
  cars a bit to the right by a bit in the boxes so that they are better centered";
  first it stood aside, 0.44 across), the name a little smaller and off the card's
  outline. At 874 x 402:

  | | Before | After |
  |---|---|---|
  | The picked car's box | 170 x 35 | 166 x 76 |
  | A card's car's box (card 133 x 73) | 77 x 44 | 93 x 39 |

  Its look is `phone`: `page`, with the four layers a third of a point aside and
  not half (`fine`), one pixel of a phone with three to a point. That last part is
  not seen on a real phone yet.
- **Two looks, one angle** (`LOOKS`, the last argument of `draw`; the same day:
  "visually imrpove the car previews there"). `garage`, the garage's cards and its
  button, is the look above, unchanged ("undo the changes you just made to the
  garage one"). `page`, the MY CARS page off the HUD's CARS, has a brighter warm sun
  on the bonnet and nose, the sunset sky mirrored in paint and glass (`SHINE`; a
  `Sky` in the ViewportFrame), a darker shadow close under the tyres, a soft light on
  the ground (`OWN` in `Menu/Cars`, `K.own*` in `CarCard`; first drawn bigger, then
  "make them a bit smaller and move them down a tiny bit": 0.88 of that, a little lower). An angle
  turned further to you was tried there and turned down ("keep the angle as it was
  before just improve it visually").
- **Never the painting on MY CARS off the HUD** (`waits` in `LOOKS`; 2027-01-02, the
  owner: "when i click the other boxes it goes back to showing the other images
  instead of these accurate renders"). Each picture was made when its card was first
  seen, 1 to 2 s a car, and a phone over `touchMemoryMb` made none for a new pick.
  Now `AheadPlan` makes your cars' pictures after the first jobs (from 50 s into a
  join, about 1.2 s a car, only while you stand still: worst frame 235 ms in
  Studio) and the rest when the menu opens; one not ready shows the small donut, for
  30 s at most; a car whose look changed keeps its last picture until the new one
  is made; and memory stops only the making ahead. A picture is shown once all its
  meshes can be drawn: the engine lets go of them about a minute after nothing uses
  them. Opened with eight cars ready: all up in 0.4 s, and a tap changes the car at
  once. Opened with none ready: about a second a car.
- Elsewhere (the garage, the packs) the painting shows until it is ready
  (`Make.painted` is still needed for a new car), and for good on a phone short of
  memory (`Ahead.short`).
- **Edges:** the engine draws a ViewportFrame with no smoothing, which at a
  card's 65 pixels is most of the picture. It is drawn four times, each half a
  pixel aside and laid over at 1, 1/2, 1/3 and 1/4 (`LAYERS`). Pieces under
  1.2 pixels are left out.
- **Generated meshes** (the Hailuks' cabin and grille, the Altema's and the
  Kabris's grilles, until they are uploaded) turn into plain boxes when the car
  they were made for goes. The picture leaves the cabin's out and stands a thin
  dark block for a grille (`pictured`).
- Plates are blank in them: a SurfaceGui is not drawn in a ViewportFrame.
- `PreloadConfig.pictureSeconds`: how long one waits for its meshes.
- **What it costs** (Studio on the owner's Mac, 16 cars owned, 2026-12-28; never
  measured on a phone):

| | Frames a second | Frames over 34 ms, worst | Memory |
|---|---|---|---|
| Driving, before | 60 | 0, 32 ms | 9,657 MB |
| MY CARS, first open, first 20 s | 54 | 47, 262 ms | |
| MY CARS, drawn (64 ViewportFrames, 6,208 pieces) | 60 | 0, 32 ms | 10,035 (+378) |
| Closed again | 60 | 0, 34 ms | 9,807 (+150) |
| MY CARS, second open | 55 | 11, 175 ms | |
| MODS, first open | 35 | 37, 219 ms | |
| MODS, second open | 57 | 2, 112 ms | |
| MODS, drawn; the pictures hidden | 60; 59 | no difference | 9,977; 9,811 (-166) |

  So a still picture costs no frames, drawing it does, and the memory is the
  thing to watch on a phone: first to go would be `LAYERS`, four views a car.

## The loading ring (2026-12-28)

`client/Busy.luau`: one small thing that turns while something is on its way
(the owner: "add a small tiny loading indicator between things like spawning
cars, switching cars, etc wherever there is a bit of a buffer"). In the middle of
a black screen, else over the car, 0.3 of the way down, on no background ("i dont
really like the background blue thing", "slightly more vertically centered").

It is the DONUT (`client/BusyDonut.luau`; "go with the donut one but refine and
polish it"): an orange car, 13 x 7 px from above with its two windows, sideways
round a 22 px circle, laying a white tyre mark as it goes. The mark grows from
nothing over the first 0.9 s, thins from 3 px to 1 and fades out over its last 45%.
A thin dark edge keeps it off sand, sky and a white car (none on black). White
because gold went under on sand ("color wise ... needs to stand out more"). Frames
only, no pictures: nothing to load. 201 instances, 3.3 ms to build once, 0.0004 ms
of script a frame while turning, 0.012 ms while the mark is being laid. The other
seven looks and their picker are in git at 6bbe203.

It comes after 0.25 s, so a quick wait shows nothing, and stays 0.35 s at least.

| Wait | Where it is asked for | Measured in Studio |
|---|---|---|
| Spawning, respawning, DRIVE THIS, a test drive | `SpawnMenu.requestSpawn`, `KitCar.pick` (until you sit in the new car) | 2.8 to 3.0 s |
| Into and out of the garage, the dealership, a pack's room | `GarageView`'s black | 0.7 to 0.9 s |
| Another car on the turntable | `GarageView.buildPreview` | 0.6 s |
| Your car's body still on its way | `KitCar` `dress`, if you sit in it | nothing normally; as long as the body takes |
| A mod whose mesh is not here yet | `CarKit` | not timed |
| Buying, renting, saving a look | `Busy.during` round the server call | only if slow |

A new wait: `local done = Busy.start()` ... `done()`, or `Busy.during(fn)`.

Trap: a UDim2's offset is a whole number of pixels. Its pieces are placed by
scale (`block`), or a curve steps and a small movement jumps.

## The loading screen (2027-01-02)
The owner: "it looks like we load right into the game i never see the loading
screen on my phone? ... preload some important stuff in the loading screen ...
a) still doesnt take that long (like ~5-7 seconds) and b) looks really
cool/asthetic".

There was none of ours: Roblox's went as soon as the place was there, and the
old cover stood only while the server was building. Now `src/first/Loading`
(ReplicatedFirst) draws it before anything else has arrived. No percentage, no
tips. Of eight concepts the owner took two ("implement 2 and 8 in game"), and a
join shows one of them by chance (`LoadingConfig.looks`):

- **Last light** (`Looks/LastLight`): the road to Riyadh at sunset. The sun goes
  down between the two towers as things come in; the same road after dark comes
  up over it, lamps and windows lit, and that is what fades to the game.
- **Old clip** (`Looks/OldClip`): a 2007 camcorder finds a tiny white car across
  the desert, zooms, loses focus, and has it close and sideways. Its own zoom bar
  (W to T) is the progress. The focus is a small blurred copy of each shot fading
  over it: the engine has no blur for images.
- **Painting** (`Looks/Painting`): the first screen, TODAY's painting with the
  progress as two tyre marks. Kept, not shown.

`Show` is the sheet a look is drawn on, `Kit` what they share; `init.client` only
decides when it ends. Only the look being shown has its pictures fetched. Each
new look has a pace of its own (5 s), so a stalled step does not stop the sun;
once everything is in, what is left of it plays out in `finish` (1.5 s for all of
it). Reduce Motion: no sinking sun, no hand shake, no zoom; the fades stay.

- **To see them again without joining:** LOADING, beside ADMIN and LIGHT under the
  cash (client `LoadingPreview`), plays one over the game, the next one at each
  press, also on a phone. In Studio a join shows the one named
  in the attribute `LoadingLook` on the script `ReplicatedFirst.Loading` (Edit,
  before Play). On ReplicatedStorage or the ReplicatedFirst service itself it is
  read too early and comes back nil.

- `Gate` is the module the screen and the game share. `LoadCover.mark(id)`
  says a step is done, `LoadCover.whenLifted(fn)` runs fn as it lifts: the
  welcome or MY CARS build themselves under it. `LoadingConfig` is in TUNING.md.
- Client `FirstLoad` fetches what the first minute needs: a new player's
  welcome pictures and the three starters' meshes, a returning player's own
  cars and their paintings, the spawn's textures. `AheadPlan` starts after it.
- The client's start-up takes a frame between its heavy modules (`breathe` in
  `init.client`), or the marks stand still on a phone.
- To look at it: tick the attribute `LoadingHold` on ReplicatedStorage in Edit,
  then Play; untick it on the client to let go. The LocalPlayer attribute
  `LoadingLog` (Studio) says when it lifted and what was in at which second.
- **A small buffer, not the whole game** (the owner, the same day: "the
  loading screen is taking a while ... mainly just things you see directly from
  spawn ... the city, fences, etc - we wont even be able to get there for a
  while"). It waits for the spawn and our scripts, gives the rest a second more,
  and goes (`least` 2.6, `most` 4.5). In order: the car pick's pictures from the
  screen's own first moment (`LoadingConfig.early`), the spawn and the sand
  round it, our scripts, the skyline; then, behind the game, the car menu's
  paintings, the store's first page, the packs (`AheadPlan`); and on the server
  the far sand, fence and trees, the city last (WORLD.md "The join").
- **Half the download:** a client runs nothing of ours until all of
  ReplicatedStorage is down, and 9 of its 15 MB were generated car meshes.
  Server `MeshPost` keeps what bodies are not built from, and the specs, in
  ServerStorage, and sends a Pearl shell when a car in that paint comes into
  view (on the car 1.1 s after it was put on, in Studio).
- **WorldReady is read every frame, not waited for by its signal.** A player
  joining a server that was ready already could miss it, and the screen then
  stood for all of `longest` (40 s then, 20 now).

| Studio, this Mac | Before | After |
|---|---|---|
| Our scripts running, from the screen's start | 10.0 s | 1.1 to 5.7 s |
| The screen lifts | 12.3 s, once 40 | 5.5 to 7.5 s |
| Code a player downloads first (source size) | 15.3 MB | 7.9 MB |

  With none of our scripts in the place Studio drew its first frame after 4.6 s
  that day, so the lift there is mostly Studio's. Not measured on a phone.
  With the two new looks seven runs lifted at 5.6, 6.4, 7.2, 7.2, 8.1, 9.7 and
  11.7 s; in the last two the first frame came only at 7.8 and 8.3 s. The
  ending adds up to 1.5 s after that, and the fade 0.6.
