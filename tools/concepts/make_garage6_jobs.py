#!/usr/bin/env python3
"""Writes tools/concepts/garage6_jobs.json: the customization garage's UI on a phone, livelier.

The owner, 2026-11-20, after picking the pins frame for the garage (2026-11-19) and
the ribbon of sunset for MY CARS (that day): "ok now can you generate fresh
lively/improved uis for my customization garage."

Eight takes. Four keep the built pins frame's arrangement and bring it to life;
four are fresh arrangements in the language the owner has just picked for MY CARS
(a painted ribbon of sunset, cards washed with dusk). Life by what a still screen
carries: painted scenes, glossy paint, light, depth, colour. No effects.

Image 1 is the garage as built (pins on the car, the panel at the right); image 2
is MY CARS as built that day, for the finish the owner picked.

    python3 tools/concepts/make_garage6_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/garage6_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/garage6/"
REFS = ["assets/generated/ui/refs/current/emu/built_garage_pins_both.jpg",
        "assets/generated/ui/refs/current/emu/built_cars_ribbon.jpg"]
WHY = ("Garage UI on a phone, livelier (the owner, 2026-11-20: 'can you generate fresh lively/improved uis for my "
       "customization garage')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the GARAGE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone held in two hands (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). The garage is where a player paints and fits out a car. The page shown is PAINT, COLOUR.

TWO REFERENCE IMAGES:
- IMAGE 1 is the garage today. Take from it the room (a brick workshop bay at sunset, open doors with the orange sky, hanging lamps), the car (a plain mid-size sedan on a low round turntable, seen three-quarter from the front, nose to the left), and the TOP ROW (a dark leaning block with a small back chevron and the word GARAGE, and at the far right the dark leaning cash chip with a gold coin and 2,000,000). Leave out the small LAYOUT and SCROLL boxes.
- IMAGE 2 is another menu of the same game, the look the owner has just picked: a long leaning bar painted as a ribbon of desert sunset (low sun, dunes, palm silhouettes, orange through rose to aubergine), a small card washed with the same dusk colours, deep aubergine smoked glass, thin gold hairlines, one heavy italic condensed face in capitals, cream for what is picked, leaning buttons. Paint to that finish.

THE PROBLEM TO SOLVE: image 1 works but is plain: flat dark boxes, flat discs of colour. Make the garage's interface feel ALIVE and finished, like a big racing game's. Alive means what a still picture can carry: paint that looks like real glossy car lacquer with a soft highlight, painted sunset inside frames, warm light, depth and overlap, colour beside the aubergine, one clear thing that is biggest. It does NOT mean effects: no sparkles, no particles, no lens flares, no neon, no glow outlines, no speed lines.

WHAT THE SCREEN HOLDS, each thing EXACTLY ONCE:
- Seven categories, each a simple line icon with its word: MY CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST. PAINT is the picked one (cream with dark lettering).
- Three sub-tabs: COLOUR, FINISH, TINT. COLOUR is picked (cream).
- Seven paints: Factory (white; it is on the car: a small green tick and ON CAR, no price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000. Prices in gold beside a small gold coin.
- The car's name KAMRI with a small FWD chip.
- Two buttons: REV (a cream leaning button) and the main action BUY 6,000 (the one sunset-orange leaning button on the screen).
- The state shown: the player has tapped SODIUM ORANGE. It is the picked paint, and THE CAR ON THE TURNTABLE IS NOW PAINTED SODIUM ORANGE, a warm solid orange.

RULES: it is played with two thumbs, so whatever is tapped is large (at least a thumb pad wide) with clear gaps; the car stays fully visible and uncovered; nothing pokes out past the edge of the card or panel it sits in. No Arabic lettering anywhere (Latin letters and Western numerals only); the car's number plate is a plain blank cream rectangle with nothing on it. The car's grille is plain dark horizontal slats with NO emblem, badge or logo anywhere on the car. Only the words named here; no other sentences, taglines, hints, stats or descriptions. Exactly one orange button. Everything buildable from leaning shapes, circles, outlines, gradients, painted pictures and straight text."""

PINS = ("THE ARRANGEMENT TO KEEP (image 1): six categories are LABELS PINNED TO THE CAR, each a small dark leaning label with "
        "its icon and word standing beside the part it changes, joined to that part by a thin gold line with a dot: SUN "
        "STRIPS over the windscreen, LIGHTS by the headlamp, PLATES by the front bumper, PAINT by the roof (cream, picked, "
        "larger), EXHAUST behind the tail, WHEELS by the front wheel. MY CARS is a small square tile at the bottom left with "
        "the cream REV beside it. At the right edge one tall PANEL: the sub-tabs across its head, the paints as cards two "
        "across, and at its foot the picked paint's name and price with the orange BUY 6,000. KAMRI and FWD at the top "
        "centre. ")

JOBS = [
    ("garage6_a_pins_sunset_head", PINS +
     "THE TAKE, THE PANEL WEARS THE SUNSET: the panel's head is a painted ribbon of sunset like image 2's bar (low sun, "
     "dunes, a palm), the full width of the panel and about a fifth of its height, carrying the word PAINT large in cream "
     "with its icon; the three sub-tabs stand along the ribbon's foot. Each paint card below is washed with dusk (orange at "
     "its top falling to aubergine) and holds a glossy lacquered sphere of its colour with a soft highlight, its name and "
     "price under it; the Sodium Orange card is cream-edged in gold and a little larger. A gold hairline round the panel."),
    ("garage6_b_pins_paint_chips", PINS +
     "THE TAKE, REAL PAINT CHIPS: inside the panel the paints are not discs but PAINT SAMPLE CARDS, like a body shop's: each "
     "a tall leaning card almost wholly filled with glossy car lacquer of its colour, with a curved highlight across it as "
     "light falls on a curved panel, and a narrow dark foot carrying its name and price. Two across. The Sodium Orange chip "
     "is pulled forward: larger, overlapping its neighbours a little, with a gold edge and a small cream tag reading SODIUM "
     "ORANGE. The Factory chip has the green tick and ON CAR. The panel itself is quiet smoked glass with a gold hairline."),
    ("garage6_c_pins_hero_swatch", PINS +
     "THE TAKE, THE PICKED PAINT IS THE HERO: the top third of the panel, under the sub-tabs, is one large SHOWCASE of the "
     "picked paint: a broad glossy sweep of Sodium Orange lacquer across the panel's whole width with a soft highlight, "
     "SODIUM ORANGE in large cream capitals over it and 6,000 with its coin. Under the showcase the seven paints are a "
     "compact grid of smaller glossy round swatches, four across, each with its price under it, the orange one ringed in "
     "gold. At the panel's foot, its full width, the orange BUY 6,000. The panel's glass is washed faintly with dusk rose "
     "at its top."),
    ("garage6_d_pins_show_fitted", PINS +
     "THE TAKE, THE PINS SHOW WHAT IS ON THE CAR: every pinned label is a slightly larger leaning card in two parts: its "
     "icon and word, and beside them a small round preview of what is fitted there now: PAINT shows a glossy orange dot, "
     "WHEELS a small grey alloy wheel, LIGHTS a small pale headlamp glow shape, PLATES a tiny blank cream plate, SUN STRIPS "
     "a small dark strip, EXHAUST a small chrome tip. The picked pin, PAINT, is cream with a gold edge. The lines to the "
     "car are gold. The panel at the right is slimmer than image 1's, its cards washed with dusk as image 2's small card "
     "is, each with a glossy round swatch."),
    ("garage6_e_ribbon_bar",
     "THE ARRANGEMENT, FRESH, THE SAME BAR AS IMAGE 2: there is NO panel at the right. The six category labels stay pinned "
     "to the car as in image 1 (PAINT cream, gold lines), and the car stands large in the middle of the screen. Low across "
     "the screen, from the left margin to the right, ONE LONG LEANING BAR painted as a ribbon of sunset exactly like image "
     "2's bar. On it, left to right: at its left end the word PAINT large in cream with the three sub-tabs COLOUR (cream), "
     "FINISH, TINT under it; along its middle the seven paints as a row of glossy lacquered round swatches, each with its "
     "price under it, the Sodium Orange one larger with a gold ring; at its right end, on the dark part, SODIUM ORANGE with "
     "6,000 and the orange BUY 6,000. Under the bar at the far left the small MY CARS tile and the cream REV. KAMRI and FWD "
     "at the top centre."),
    ("garage6_f_dusk_carousel",
     "THE ARRANGEMENT, FRESH, A CAROUSEL OF DUSK CARDS: LEFT EDGE: the seven categories as one column of leaning cards, "
     "each washed with dusk (orange at its top falling to aubergine) with its icon and word; the PAINT card is cream and "
     "stands a little out to the right. BOTTOM: the paints as a row of leaning cards like image 2's small card, each "
     "washed with dusk and holding a glossy lacquered sphere of its colour over its name and price; the Sodium Orange card "
     "is in the middle of the row, larger and raised, with a gold edge; the cards to either side step down in size. Above "
     "the row at its left, the three sub-tabs. BOTTOM RIGHT CORNER: the orange BUY 6,000, and above it the cream REV. "
     "KAMRI and FWD at the top centre. The car stands large in the middle, clear of both."),
    ("garage6_g_paint_poster",
     "THE ARRANGEMENT, FRESH, ONE POSTER FOR THE PICKED PAINT: the six category labels stay pinned to the car as in image 1 "
     "(PAINT cream, gold lines). At the right edge, in place of the panel, ONE tall leaning POSTER about a fifth of the "
     "screen wide: a painted close-up of a car's curved wing in glossy Sodium Orange lacquer catching the sunset, with "
     "SODIUM ORANGE in large cream capitals at its top, 6,000 with its coin under that, and the orange BUY 6,000 inside its "
     "foot with an even gap on both sides. Immediately left of the poster, one slim vertical column of the seven paints as "
     "glossy round swatches, the orange one larger with a gold ring and a small gold pointer toward the poster. Above the "
     "column, small, the sub-tabs COLOUR (cream), FINISH, TINT. Bottom left: the MY CARS tile and the cream REV. KAMRI and "
     "FWD at the top centre."),
    ("garage6_h_workbench_shelf",
     "THE ARRANGEMENT, FRESH, PAINT TINS ON A SHELF: the six category labels stay pinned to the car as in image 1 (PAINT "
     "cream, gold lines). Along the bottom of the screen, from left to right, one low painted workshop SHELF of dark wood "
     "with a gold hairline along its front edge; standing on it in a row, seven open PAINT TINS seen from slightly above, "
     "each brim full of glossy lacquer of its colour with a highlight, its name and price on a small leaning label on the "
     "shelf's front edge under it. The Sodium Orange tin is a little larger, lifted forward, with a gold ring round its "
     "rim. At the shelf's left end the sub-tabs COLOUR (cream), FINISH, TINT stacked small; at its right end the orange "
     "BUY 6,000 as tall as the tins. The cream REV and the MY CARS tile at the left edge above the shelf. KAMRI and FWD at "
     "the top centre. Nothing at the right edge: the car is large and centred."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": REFS, "out": f"{OUT}{n}.png", "prompt": prompt} for n, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/garage6_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
