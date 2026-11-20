#!/usr/bin/env python3
"""Writes tools/concepts/garage7_jobs.json: the customization garage redone for two thumbs.

The owner, 2026-11-20, of the garage6 round (the pins frame brought to life, and four
arrangements in MY CARS' look): "i mean they look better but i am talking full redo
type for a 2 thumb layout".

So eight whole redesigns, none keeping the pins frame: the left thumb picks the
category, the right thumb picks the item and buys, the car has the middle. Each is
a different idea of what the two sides are, in the finish garage6 found (glossy
lacquer, painted sunset, dusk washes), and none repeats garage3's, garage4's or
garage5's arrangements (tiles and cards, dials, drums, the wall, an L, the ring,
leaning bars, a deck, a scrubber, a rail, a dashboard, words, an accordion, pads).

Image 1 is the garage as built (for the room, the car and the top row only);
image 2 is MY CARS as built, for the finish.

    python3 tools/concepts/make_garage7_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/garage7_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/garage7/"
REFS = ["assets/generated/ui/refs/current/emu/built_garage_pins_both.jpg",
        "assets/generated/ui/refs/current/emu/built_cars_ribbon.jpg"]
WHY = ("Garage UI on a phone, a full redo for two thumbs (the owner, 2026-11-20, of the garage6 round: 'they look better but "
       "i am talking full redo type for a 2 thumb layout')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the GARAGE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone held in two hands (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). The garage is where a player paints and fits out a car. The page shown is PAINT, COLOUR.

THIS IS A FULL REDESIGN FOR TWO THUMBS. Throw away image 1's interface entirely: NO labels pinned to the car, NO thin lines pointing at the car, NO single tall panel at the right. Draw the NEW interface described under THE DESIGN below, and only it. The rule of the design: the LEFT thumb chooses the category, the RIGHT thumb chooses the item and buys. So the categories live on the LEFT side of the screen and the items and BUY on the RIGHT side, both low enough and near enough the edges for thumbs holding the phone, and the MIDDLE of the screen belongs to the car.

TWO REFERENCE IMAGES, for content and finish only, NOT for layout:
- IMAGE 1 is the garage today. Take from it ONLY the room (a brick workshop bay at sunset, open doors with the orange sky, hanging lamps), the car (a plain mid-size sedan on a low round turntable, three-quarter from the front) and the TOP ROW (a dark leaning block with a small back chevron and the word GARAGE at the top left, and at the far right the dark leaning cash chip with a gold coin and 2,000,000).
- IMAGE 2 is another menu of the same game, for the FINISH: a painted ribbon of desert sunset (low sun, dunes, palm silhouettes, orange through rose to aubergine), dusk-washed cards, deep aubergine smoked glass, thin gold hairlines, one heavy italic condensed face in capitals, cream for what is picked, leaning buttons.

IT MUST LOOK ALIVE AND FINISHED, like a big console racing game's garage: paint shown as real glossy car lacquer with a soft highlight, painted sunset inside frames, warm light, depth and overlap, one clear thing that is biggest. No effects: no sparkles, no particles, no lens flares, no neon, no glow outlines, no speed lines.

WHAT THE SCREEN HOLDS, each thing EXACTLY ONCE:
- Seven categories, each with a simple line icon and its word: MY CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST. PAINT is the picked one (cream with dark lettering).
- Three sub-tabs: COLOUR, FINISH, TINT. COLOUR is picked (cream).
- Seven paints: Factory (white; it is on the car: a small green tick and ON CAR, no price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000. Prices in gold beside a small gold coin.
- The car's name KAMRI with a small FWD chip.
- Two buttons: REV (a cream leaning button) and the main action BUY 6,000 (the one sunset-orange leaning button on the screen).
- The state shown: the player has tapped SODIUM ORANGE. It is the picked paint, and THE CAR ON THE TURNTABLE IS NOW PAINTED SODIUM ORANGE, a warm solid orange.

RULES: whatever is tapped is large (at least a thumb pad wide and tall) with clear gaps; the whole car, wheels included, stays visible and uncovered; nothing pokes out past the edge of the card or panel it sits in. No Arabic lettering anywhere (Latin letters and Western numerals only); the car's number plate is a plain blank cream rectangle with nothing on it. The car's grille is plain dark horizontal slats with NO emblem, badge or logo anywhere on the car. Only the words named here; no other sentences, taglines, hints, stats or descriptions. Exactly one orange button. Everything buildable from leaning shapes, circles, outlines, gradients, painted pictures and straight text."""

JOBS = [
    ("garage7_a_build_sheet",
     "THE DESIGN, A BUILD SHEET AND A PARTS BIN: LEFT SIDE: one tall leaning sheet of smoked glass headed by a narrow painted "
     "ribbon of sunset carrying KAMRI and the FWD chip. Under the head, the seven categories as seven wide rows, one under "
     "another, each row a thumb tall: its icon, its word, and at the row's right end a small round preview of what is fitted "
     "there now (PAINT: a glossy orange lacquer dot; WHEELS: a small grey alloy wheel; PLATES: a tiny blank cream plate; "
     "LIGHTS: a small pale lamp; SUN STRIPS: a small dark strip; EXHAUST: a small chrome tip; MY CARS: a tiny car outline). "
     "The PAINT row is cream. RIGHT SIDE: a matching leaning sheet: the three sub-tabs across its head, then the seven paints "
     "as large glossy lacquer sample cards two across, the Sodium Orange one with a gold edge and a cream name strip; along "
     "its foot the orange BUY 6,000, the sheet's full width. The cream REV is at the bottom centre left, clear of the car. "
     "The two sheets lean the same way and the car stands large between them."),
    ("garage7_b_leaning_doors",
     "THE DESIGN, TWO LEANING DOORS: the interface is two tall leaning parallelogram panels, like two garage doors slid "
     "aside, one at the far left and one at the far right, each running from under the top row to the bottom of the screen, "
     "both leaning the same way. Each door's top quarter is a painted sunset (low sun and palms on the left door, dunes "
     "going to violet on the right door) and the rest is smoked aubergine glass. THE LEFT DOOR holds the seven categories "
     "as large leaning buttons one under another, icon and word, PAINT cream; the door's painted top carries KAMRI and FWD. "
     "THE RIGHT DOOR holds, on its painted top, SODIUM ORANGE large in cream with 6,000 and its coin; under that the sub-tabs; "
     "then the seven paints as glossy lacquered round swatches two across with their prices, the orange one ringed in gold; "
     "at its foot the orange BUY 6,000 inside the door with an even gap. The cream REV stands alone at the bottom centre. "
     "Between the doors, wide and uncovered, the car."),
    ("garage7_c_horseshoe",
     "THE DESIGN, ONE HORSESHOE OF SUNSET: a single continuous band frames the car on three sides like a horseshoe: it runs "
     "down the left edge, along the bottom edge and up the right edge, and is painted as one sunset (the low sun at the "
     "bottom left corner, dunes and palms along the bottom, the sky deepening to violet up the right side), with a gold "
     "hairline along its inner edge. ON ITS LEFT LEG: the seven categories as large round icon keys in one column with each "
     "word beside its key, PAINT cream. ALONG ITS BOTTOM: at the left the cream REV, in the middle KAMRI with FWD and then "
     "SODIUM ORANGE with 6,000 and its coin, at the right the orange BUY 6,000. ON ITS RIGHT LEG: the sub-tabs at the top, "
     "then the seven paints as large glossy lacquered round swatches in one column with prices beside them, the orange one "
     "larger with a gold ring. Inside the horseshoe: only the room and the car, large."),
    ("garage7_d_workshop",
     "THE DESIGN, THE WORKSHOP ITSELF IS THE MENU: LEFT SIDE: a tall red mechanic's TOOL CHEST standing at the left edge, "
     "painted glossy red with chrome drawer handles; it has seven wide drawers one under another and each drawer's front is "
     "a category: its icon and word in cream on the drawer front. The PAINT drawer is pulled open toward the viewer, its "
     "front cream with dark lettering. RIGHT SIDE: a dark steel SHELF UNIT at the right edge with three shelves; standing "
     "on them, two or three to a shelf, seven open PAINT TINS seen from slightly above, each brim full of glossy lacquer of "
     "its colour, with its name and price on a small leaning label on the shelf's front edge under it; the Sodium Orange "
     "tin is lifted forward and larger with a gold ring round its rim. Above the shelves the sub-tabs; under the shelf unit "
     "the orange BUY 6,000 as a leaning button the unit's full width. KAMRI and FWD at the top centre. The cream REV at "
     "the bottom centre left. The car is large in the middle."),
    ("garage7_e_two_hands",
     "THE DESIGN, TWO HANDS OF CARDS: like holding playing cards in both hands. BOTTOM LEFT CORNER: the seven categories as "
     "seven tall cards FANNED in an arc that pivots on the bottom left corner of the screen, overlapping like a hand of "
     "cards, each dusk-washed with its icon large and its word along its top edge; the PAINT card is pulled up out of the "
     "fan, cream, upright and larger. BOTTOM RIGHT CORNER: the seven paints as seven tall cards fanned the mirror way, "
     "pivoting on the bottom right corner, each card almost wholly glossy lacquer of its colour with its name and price on a "
     "dark foot; the Sodium Orange card is pulled up out of the fan, upright and larger, with a gold edge. Just above the "
     "right fan: the sub-tabs, and above them the orange BUY 6,000. Just above the left fan: the cream REV. KAMRI and FWD "
     "at the top centre. The middle of the screen, from top to bottom, is the car's."),
    ("garage7_f_thumb_arcs",
     "THE DESIGN, KEYS LAID ALONG EACH THUMB'S SWEEP: two large quarter-circle decks of smoked glass, one filling the "
     "bottom left corner and one the bottom right corner, each with a gold hairline along its curved outer edge and a "
     "dusk wash rising from the corner. ON THE LEFT DECK the seven categories are large round icon keys set in two curved "
     "rows that follow the arc a thumb sweeps from that corner (four keys on the outer row, three on the inner), each word "
     "small under its key, the PAINT key cream. ON THE RIGHT DECK the seven paints are large glossy lacquered round "
     "swatches set the same way in two curved rows, each price under its swatch, the orange one larger with a gold ring; "
     "in the very corner of the right deck, under the thumb's base, the orange BUY 6,000. Along the curved top of the "
     "right deck, the three sub-tabs following the curve. The cream REV in the very corner of the left deck. KAMRI and FWD "
     "at the top centre, and SODIUM ORANGE with 6,000 small at the bottom centre between the decks. The car is large "
     "in the middle."),
    ("garage7_g_spray_rack",
     "THE DESIGN, BADGES AND SPRAY CANS: LEFT SIDE: the seven categories as a neat stack of bold leaning BADGES like "
     "workshop stickers, one under another down the left edge, each a different width, each with a thin gold outline, its "
     "icon and its word; the PAINT badge is cream, larger, and overlaps its neighbours a little. RIGHT SIDE: a dark steel "
     "RACK at the right edge holding seven SPRAY PAINT CANS standing upright, four on an upper rail and three on a lower "
     "rail, each can's body painted the glossy colour it sprays with a plain cap of the same colour and NO lettering or "
     "logo on it; under each can a small leaning label with its name and price. The Sodium Orange can is lifted out of the "
     "rack, larger, tilted a little, with a gold ring at its base. Above the rack the sub-tabs; under the rack, its full "
     "width, the orange BUY 6,000. KAMRI and FWD at the top centre. The cream REV at the bottom centre left. The car is "
     "large in the middle."),
    ("garage7_h_film_strips",
     "THE DESIGN, TWO STRIPS THAT SLIDE UNDER THE THUMBS: two vertical strips, one hugging the left edge and one the right "
     "edge, each about a sixth of the screen wide and running the full height under the top row, each a column of large "
     "square cards with small gaps, the top and bottom cards half cut off by the screen's edge so it is plain the strip "
     "slides up and down. Across the middle of each strip a cream-edged FRAME marks the picked card, and that card is "
     "larger than the rest, pushing a little toward the car. THE LEFT STRIP's cards are the categories: each dusk-washed "
     "with a large icon and its word; PAINT is in the frame, cream. THE RIGHT STRIP's cards are the paints: each almost "
     "wholly glossy lacquer of its colour with its name and price on a dark foot; SODIUM ORANGE is in the frame with a "
     "gold edge. Beside the right frame, toward the car, a small leaning tag: SODIUM ORANGE, 6,000 with its coin, and "
     "under it the orange BUY 6,000. Beside the left frame, toward the car, the three sub-tabs stacked. The cream REV at "
     "the bottom centre. KAMRI and FWD at the top centre. The car is large between the strips."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": REFS, "out": f"{OUT}{n}.png", "prompt": prompt} for n, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/garage7_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
