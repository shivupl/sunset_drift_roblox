#!/usr/bin/env python3
"""Writes tools/concepts/garage3_jobs.json: the customization garage's UI on a phone.

The owner, 2026-11-19: "i think my customization garage needs work big time (both UI
and garage itself) lets first work on just the UI for now (mobile) i like a 2 thumb
layout like this: [the tiles-left / list-right garage] but its not so polished if that
makes sense. [the panel-on-the-right garage with item cards] this looks a lot more
plished but layout not ideal for mobile. needs to be east to click intuitive etc.
generate some refferences".

So: every take is a two-thumb layout (categories under the left thumb, the items under
the right, the car clear between them) finished like the second screenshot (item cards
with a big swatch, a name strip and a price; one smoked panel; clean tabs). The room and
the car are left as they are: the garage itself is a later job.

Image 1 is the two-thumb garage, image 2 the polished one, image 3 the store's PASSES
page as built today, for the finish the newest screens have.

    python3 tools/concepts/make_garage3_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/garage3_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/garage3/"
EMU = "assets/generated/ui/refs/current/emu/"
REFS = [EMU + "owner_garage_thumbs_1119.png", EMU + "owner_garage_panel_1119.png", EMU + "built_store_passes_posters.jpg"]
WHY = ("Garage UI on a phone (the owner, 2026-11-19: 'i like a 2 thumb layout like this: [tiles left, list right] but its not so "
       "polished ... [panel with item cards] this looks a lot more plished but layout not ideal for mobile. needs to be east to "
       "click intuitive etc. generate some refferences')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the GARAGE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone held in two hands (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). The garage is where a player paints and fits out a car. The page shown is PAINT, COLOUR.

THREE REFERENCE IMAGES:
- IMAGE 1 is the garage in the TWO-THUMB LAYOUT the owner wants kept: what the left thumb taps (the categories) is at the left edge, what the right thumb taps (the items) is at the right edge, and the car stands clear in the middle. The owner finds its finish unpolished: small cramped list rows, plain flat tiles, pieces that do not line up.
- IMAGE 2 is the same garage in a layout the owner does NOT want on a phone (everything piled into one panel on the right) but whose FINISH the owner likes: big item CARDS, each a large round paint swatch on a softly lit dusk tile, a name strip under it and the price under that; the card of the paint on the car outlined in gold with a small green tick and ON CAR; one calm smoked aubergine panel; clean sub-tabs; even gaps. Bring this finish to image 1's layout.
- IMAGE 3 is the game's newest page, for the level of finish: leaning blocks with barely rounded corners, thin outlines that look like real gold, deep aubergine glass, one heavy italic condensed face in capitals, crisp and bright.

KEEP FROM IMAGES 1 AND 2, unchanged: the room (a brick workshop bay at sunset, an open door with the orange sky, hanging lamps, a red tool chest), the car (a plain white mid-size sedan on a low round turntable), and the TOP ROW (Roblox's own round controls at the far left, then a dark leaning block with a small back chevron and the word GARAGE, and at the far right the dark leaning cash chip with a gold coin and 2,000,000).

WHAT THE SCREEN HOLDS, exactly these and no others:
- Seven categories, each a simple line icon over its word: MY CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST. PAINT is the picked one: a warm cream tile with dark lettering.
- Three sub-tabs: COLOUR, FINISH, TINT. COLOUR is picked (cream).
- The paints, each a round swatch with its name and price beside a small gold coin: Factory (white, no price: it carries a small green tick and ON CAR), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000.
- The car's name KAMRI with a small FWD chip.
- Two buttons: REV (a cream leaning button) and the main action BUY 6,000 (the one sunset-orange leaning button on the screen).
- The state shown: the player has tapped SODIUM ORANGE. Its card is the picked one (its name strip turns cream with dark lettering, it stands a little larger, a gold outline), and THE CAR ON THE TURNTABLE IS NOW PAINTED SODIUM ORANGE, a warm solid orange, so the pick is seen on the car.

TWO-THUMB RULES: every tile, card and button is large, at least as wide as a thumb pad, with clear gaps, and sits within easy reach of the nearer bottom corner; nothing that is tapped sits in the middle of the screen over the car. The car stays fully visible between the two sides, never covered.

RULES: no Arabic lettering anywhere, on the title, plates, signs or coins (Latin letters and Western numerals only; the number plate shows plain Latin capitals and digits); the car is the game's own plain car: no real maker's grille, badge, emblem or wheel logo (a plain horizontal-bar grille); only the words named here; no other sentences, taglines, hints, stats or descriptions; exactly one orange button on the whole screen; no sparkles, no particles, no lens flares, no neon tubes, no glowing outlines; even margins, pieces lined up on shared edges; everything buildable from slanted shapes, outlines, gradients, pictures and text."""

JOBS = [
    ("garage_a_tiles_cards",
     "TAKE A, IMAGE 1'S LAYOUT WITH IMAGE 2'S CARDS: keep image 1's arrangement element for element. LEFT EDGE: the seven "
     "categories as a block of large square tiles two across (four rows, the last tile's place empty), each tile deep aubergine "
     "glass with a thin hairline, PAINT cream. RIGHT EDGE: one smoked aubergine panel the same height as the tile block, COLOUR, "
     "FINISH, TINT across its top, and under them the paints as image 2's CARDS two across (three rows seen: Factory and Pearl "
     "White; Desert Sand and Sodium Orange; Dune Gold and Asphalt Black; a small chevron at the foot says there are more). "
     "MIDDLE: KAMRI and FWD above the car, and under the car REV at the left and the orange BUY 6,000 at the right, side by side. "
     "The tile block and the panel are the same height and stand the same distance from their edges."),
    ("garage_b_actions_under_thumbs",
     "TAKE B, THE BUTTONS UNDER THE THUMBS TOO: LEFT EDGE: the seven categories as large square tiles two across, and directly "
     "under that block, the same width, the cream REV button. RIGHT EDGE: a smoked aubergine panel with COLOUR, FINISH, TINT "
     "across its top and the paints as image 2's cards two across (two rows seen and the top of a third), and directly under "
     "the panel, the same width as the panel and tall, the orange BUY 6,000 button, so the right thumb buys without moving. "
     "NOTHING is drawn under the car: the middle of the screen from top to bottom is only the car, with KAMRI and the FWD chip "
     "small and centred above it."),
    ("garage_c_big_rows",
     "TAKE C, A LIST THAT IS EASY TO HIT: LEFT EDGE: the seven categories as large square tiles two across. RIGHT EDGE: a smoked "
     "aubergine panel with COLOUR, FINISH, TINT across its top, and under them the paints as a single column of TALL ROWS, five "
     "seen (Factory, Pearl White, Desert Sand, Sodium Orange, Dune Gold) and the top of a sixth: each row a leaning strip with a "
     "large round swatch at its left, the paint's name in bold capitals, and its price in gold at the row's right end; Factory's "
     "row shows the green tick and ON CAR where its price would be; the SODIUM ORANGE row is the picked one, cream with dark "
     "lettering, and stands a little out to the left of the others. Rows are tall with clear gaps, far roomier than image 1's. "
     "Under the car: REV at the left and the orange BUY 6,000 at the right."),
    ("garage_d_swatch_wall",
     "TAKE D, PAINT PICKED BY COLOUR: LEFT EDGE: the seven categories as large square tiles two across. RIGHT EDGE: a smoked "
     "aubergine panel. At its head, large, the picked paint's name SODIUM ORANGE with its price 6,000 and gold coin under it. "
     "Under that COLOUR, FINISH, TINT. Under those a WALL OF LARGE ROUND SWATCHES three across, like tins of paint seen from "
     "above (white, pearl white, sand, orange, gold, black, green, and two more rows going on below), each swatch as wide as a "
     "thumb pad with a soft highlight; the orange one is ringed in gold and stands larger; the white Factory one carries a small "
     "green tick. No names or prices under the swatches: only the head of the panel names the picked one. At the foot of the "
     "panel, the panel's full width, the orange BUY 6,000 button. REV is a cream leaning button at the bottom left, under the "
     "tiles."),
    ("garage_e_bottom_corners",
     "TAKE E, EVERYTHING ROUND THE TWO BOTTOM CORNERS: the upper half of the screen is left to the room and the car, which is "
     "drawn larger. BOTTOM LEFT CORNER: the seven categories as large tiles in two rows (four in the lower row, three above), "
     "hugging the corner, PAINT cream. BOTTOM RIGHT CORNER: a low smoked aubergine panel hugging the corner: COLOUR, FINISH, TINT "
     "along its top, and one row of image 2's paint cards side by side that scrolls sideways (Desert Sand, Sodium Orange, Dune "
     "Gold seen whole and the edge of a fourth card at the panel's left), Sodium Orange picked. Above the panel's right end, "
     "at the right edge, the orange BUY 6,000 button; above the tiles at the left edge, the cream REV button. KAMRI and FWD "
     "small at the top centre, under the top row."),
    ("garage_f_side_rails",
     "TAKE F, TWO RAILS FROM TOP TO FOOT: LEFT EDGE: one smoked aubergine rail joined to the screen's left edge, running from "
     "under the top row to the foot of the screen, with the seven categories as two columns of large tiles inside it, PAINT "
     "cream, and the cream REV button at the rail's foot. RIGHT EDGE: a matching rail joined to the screen's right edge, the "
     "same height: at its head KAMRI with the FWD chip, then COLOUR, FINISH, TINT, then the paints as image 2's cards two "
     "across (two rows seen and the top of a third), and at the rail's foot, its full width, the orange BUY 6,000 button. "
     "Both rails have one inner side that leans, parallel to each other, each with a thin gold hairline along it, so the room "
     "and the car are framed between two leaning edges like a stage. Nothing else is drawn over the car."),
    ("garage_d2_swatch_wall_dark",
     "TAKE D AGAIN, PAINT PICKED BY COLOUR, IN THE GAME'S OWN FINISH (the first take redrew the room and the car and made every "
     "category tile cream, so nothing read as picked): the room, the car's shape and the top row are image 1's, unchanged. "
     "LEFT EDGE: the seven categories as large square tiles two across in DARK aubergine glass with cream icons and words; "
     "ONLY the PAINT tile is cream with dark lettering. Under the tiles, the same width, the cream REV button. RIGHT EDGE: a "
     "smoked aubergine panel. At its head, large, SODIUM ORANGE at the left and 6,000 with its gold coin at the right. Under "
     "that COLOUR, FINISH, TINT, COLOUR cream. Under those a WALL OF LARGE GLOSSY ROUND SWATCHES three across, like tins of "
     "paint seen from above, each on its own dark tile, each as wide as a thumb pad: white (a small green tick on its corner), "
     "pearl white, sand; orange (ringed in gold, larger), gold, black; then the tops of green and two more below. No names or "
     "prices under the swatches. At the foot of the panel, the panel's full width, the orange BUY 6,000 button. KAMRI with the "
     "FWD chip small above the car. Nothing is drawn under the car."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": REFS, "out": f"{OUT}{n}.png", "prompt": prompt} for n, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/garage3_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
