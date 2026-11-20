#!/usr/bin/env python3
"""Writes tools/concepts/garage5_jobs.json: the garage's UI on a phone, more clean layouts.

The owner, 2026-11-19, of the garage4 round (dials, drums, the workshop wall, pins,
an L, a strip and flag, the turntable's ring, leaning bars): "looks cool, make more
different clean layouts for phone please."

So eight more arrangements, each new and each CLEAN: few pieces, one grid, wide empty
room for the car. A deck along the bottom, a camera app's scrubber, one paint at a
time, the store's own rail, a dashboard, words alone, an accordion, two thumb pads.

Image 1 is the owner's two-thumb garage (the room, the car, the top row, the pieces);
image 2 is garage4's two drums, for the finish and to show the interface rearranged.

    python3 tools/concepts/make_garage5_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/garage5_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/garage5/"
REFS = ["assets/generated/ui/refs/current/emu/owner_garage_thumbs_1119.png",
        "assets/generated/ui/screens/garage4/garage_h_two_drums.png"]
WHY = ("Garage UI on a phone, more clean layouts (the owner, 2026-11-19, of the garage4 round: 'looks cool, make more different "
       "clean layouts for phone please')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the GARAGE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone held in two hands (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). The garage is where a player paints and fits out a car. The page shown is PAINT, COLOUR.

THIS PICTURE IS ABOUT THE LAYOUT, AND IT MUST BE CLEAN. Draw the NEW ARRANGEMENT described under THE LAYOUT below, and only it. Neither reference image's arrangement is wanted: NOT image 1's block of square tiles at the left with a tall panel at the right, NOT image 2's two curved drums. Clean means: few pieces, all on one grid with shared edges and even gaps, generous empty room round the car, nothing overlapping anything, nothing repeated.

TWO REFERENCE IMAGES, for content and finish only, NOT for layout:
- IMAGE 1 is the garage today. Take from it the room (a brick workshop bay at sunset, an open door with the orange sky, hanging lamps, a red tool chest), the car's shape (a plain mid-size sedan on a low round turntable) and the TOP ROW (Roblox's own round controls at the far left, then a dark leaning block with a small back chevron and the single word GARAGE, and at the far right the dark leaning cash chip with a gold coin and 2,000,000).
- IMAGE 2 shows the finish (deep aubergine smoked glass, thin gold hairlines, one heavy italic condensed face in capitals, cream for what is picked, round paint swatches, prices in gold beside a small gold coin, leaning buttons) and shows that the whole interface may be rearranged.

WHAT THE SCREEN HOLDS, each thing EXACTLY ONCE:
- Seven categories, each a simple line icon with its word: MY CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST. PAINT is the picked one (cream with dark lettering).
- Three sub-tabs: COLOUR, FINISH, TINT. COLOUR is picked (cream).
- Seven paints, each a round swatch: Factory (white; it is on the car: a small green tick, no price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000.
- The car's name KAMRI with a small FWD chip.
- Two buttons: REV (a cream leaning button) and the main action BUY 6,000 (the one sunset-orange leaning button on the screen).
- The state shown: the player has tapped SODIUM ORANGE. It is the picked paint, and THE CAR ON THE TURNTABLE IS NOW PAINTED SODIUM ORANGE, a warm solid orange.

RULES: it is played with two thumbs, so whatever is tapped is large (at least a thumb pad wide) with clear gaps; the car stays fully visible and uncovered. No Arabic lettering anywhere (Latin letters and Western numerals only); the car's number plate is a plain blank cream rectangle with nothing on it. The car's grille is plain dark horizontal slats with NO emblem, badge or logo anywhere on the car. Only the words named here; no other sentences, taglines, hints, stats or descriptions. Exactly one orange button. No sparkles, particles, lens flares or neon. Everything buildable from slanted shapes, circles, outlines, gradients, pictures and straight text."""

JOBS = [
    ("garage_o_bottom_deck",
     "THE LAYOUT, ONE DECK ALONG THE BOTTOM: nothing at all on the left or right sides of the screen. Across the bottom edge, "
     "from the left margin to the right margin, one low deck of smoked glass in TWO ROWS. LOWER ROW, on the bottom edge: the "
     "seven categories as seven equal tabs side by side, each an icon beside its word, PAINT cream. UPPER ROW, resting on the "
     "lower: at its left end the three sub-tabs COLOUR, FINISH, TINT as three small chips; then the seven paints as seven "
     "equal cells side by side, each a large round swatch with its price under it, the Sodium Orange cell cream-edged and "
     "raised a little, its name SODIUM ORANGE over it; at the row's right end, as tall as the row, the orange BUY 6,000. "
     "The cream REV floats alone at the right edge above the deck. Everything above the deck is the room and the car, large "
     "and centred; KAMRI and FWD small under the top row, centred."),
    ("garage_p_camera_scrubber",
     "THE LAYOUT, LIKE A PHONE'S CAMERA: the simplest screen possible. BOTTOM CENTRE: the categories are a single line of "
     "WORDS with no boxes, spaced wide, like a camera app's modes: MY CARS, then PAINT in the exact middle on a cream leaning "
     "block, then WHEELS, PLATES, LIGHTS to its right, the words dimming toward both ends of the line (SUN STRIPS and EXHAUST "
     "fade off the right end). A small gold tick mark above the middle. Just above that line: the seven paints as one row "
     "of large round swatches with no panel behind them, centred, the orange one in the middle larger with a gold ring; over "
     "it, small: SODIUM ORANGE and 6,000 with its coin. RIGHT EDGE, vertically centred, where a camera's shutter is: the "
     "orange BUY 6,000 as one large button with a thin ring round it. LEFT EDGE, vertically centred, mirroring it: the cream "
     "REV. Above the swatch row at the right, three small chips: COLOUR (cream), FINISH, TINT. The rest is the car, large, "
     "with KAMRI and FWD small under the top row."),
    ("garage_q_one_at_a_time",
     "THE LAYOUT, ONE PAINT AT A TIME: LEFT EDGE: the seven categories as one clean column of words with a small icon before "
     "each, no boxes, evenly spaced from under the top row to the foot; PAINT sits on a cream leaning block. RIGHT SIDE: one "
     "single large SPEC CARD of smoked glass, about a quarter of the screen wide, vertically centred at the right edge: at its "
     "top the chips COLOUR (cream), FINISH, TINT; in its middle ONE very large round orange swatch; under it SODIUM ORANGE in "
     "large capitals and 6,000 with its coin; at its foot, the card's full width, the orange BUY 6,000. A slim chevron on the "
     "card's left side and one on its right side step to the previous and next paint, and a row of seven small dots under "
     "the swatch (the fourth one gold) shows where this paint is in the list. No list, no grid: only this one card. The "
     "cream REV at the bottom left beside the column. The car stands large between; KAMRI and FWD small above it."),
    ("garage_r_store_rail",
     "THE LAYOUT, THE SAME AS THE GAME'S STORE: the categories move UP into the top row as tabs. TOP ROW, left to right: "
     "Roblox's round controls, the GARAGE block with its chevron, then seven dark leaning tab blocks in a line reading MY "
     "CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST (words only, PAINT the cream one), then the cash chip at the "
     "far right. The left and right sides of the screen are EMPTY. BOTTOM EDGE: one low sideways rail of seven paint cards "
     "from the left margin toward the right, each card a large round swatch over its name and price, Sodium Orange picked "
     "(cream name strip, gold edge, raised a little); at the rail's left end, stacked small: COLOUR (cream), FINISH, TINT; "
     "at the rail's right end, in the bottom right corner, the orange BUY 6,000, as tall as the cards. The cream REV sits "
     "alone at the left edge above the rail. The car is large and centred above the rail with KAMRI and FWD small under "
     "the top row."),
    ("garage_s_dashboard",
     "THE LAYOUT, A DASHBOARD: one single low bar of smoked glass across the whole bottom of the screen, like a car's dash, "
     "its top edge a thin gold hairline that rises in a shallow curve at both ends. It has three parts divided by two thin "
     "slanted lines. LEFT THIRD: the seven categories as a compact grid of icon keys, four over three, each key an icon with "
     "its word under it, PAINT cream. MIDDLE THIRD: at its top KAMRI with the FWD chip; under it SODIUM ORANGE large with "
     "6,000 and its coin; under that, side by side, the cream REV and the orange BUY 6,000. RIGHT THIRD: the chips COLOUR "
     "(cream), FINISH, TINT along its top, and under them the seven paints as large round swatches in a grid of four over "
     "three, the orange one ringed in gold, the white one with a small green tick. Above the bar there is no interface at "
     "all except the top row: only the room and the car, large and centred."),
    ("garage_t_words_only",
     "THE LAYOUT, WORDS AND NO BOXES: an editorial screen made almost entirely of lettering on the room itself, with no "
     "tiles, no cards and no panels; a soft dark gradient at the left and right edges keeps the words readable. LEFT EDGE: "
     "the seven categories as a column of LARGE italic words, left-aligned, one under another, no icons, in dim cream; PAINT "
     "alone is bright, larger, with a short gold bar before it. RIGHT EDGE: at the top, small, COLOUR underlined in gold, "
     "then FINISH and TINT dim beside it. Under them the seven paints as a right-aligned column: each line is the paint's "
     "name with a round swatch at its right end; the lines are dim except SODIUM ORANGE, which is bright and larger, with "
     "6,000 and its coin under it. Under the column, right-aligned, the orange BUY 6,000 button, and at the bottom left, "
     "left-aligned under the categories, the cream REV: the only two boxed things on the screen. KAMRI and FWD small at the "
     "top centre. The car is large in the middle."),
    ("garage_u_accordion",
     "THE LAYOUT, THE LEFT THUMB CHOOSES WHAT, THE RIGHT THUMB CHOOSES WHICH: LEFT EDGE: the seven categories as one column "
     "of wide leaning bars (icon and word), and the picked bar, PAINT, is OPENED like an accordion: directly under the cream "
     "PAINT bar, indented, three smaller bars COLOUR (cream), FINISH, TINT, joined to it by a thin gold line; the other "
     "category bars continue below them. So the sub-tabs live on the left, with the categories. RIGHT EDGE: only the paints, "
     "nothing else: seven large round swatches in a tidy grid two across with no tabs above them, each with its price under "
     "it, the orange one ringed in gold and larger, the white one with a small green tick; under the grid, its full width, a "
     "foot reading SODIUM ORANGE at the left and the orange BUY 6,000 at the right. The cream REV is at the bottom centre "
     "left, clear of the car. KAMRI and FWD small at the top centre. The car is large between the two sides."),
    ("garage_v_thumb_pads",
     "THE LAYOUT, TWO SMALL PADS WHERE THE THUMBS REST: the screen is almost empty. BOTTOM LEFT CORNER: one compact square "
     "pad of smoked glass with softly rounded corners, about a fifth of the screen wide, holding the seven categories as "
     "round ICON keys in a grid three across (no words on the keys); the PAINT key is cream; directly above the pad, one "
     "leaning cream label reads PAINT with its icon. BOTTOM RIGHT CORNER: a matching pad the same size holding the seven "
     "paints as round swatches three across, the orange one ringed in gold; directly above this pad, one leaning dark label "
     "reads SODIUM ORANGE and 6,000 with its coin. Between the two labels and their pads, nothing. Along the very bottom "
     "edge between the pads: at the left the cream REV, at the right the orange BUY 6,000, each beside its pad. Above the "
     "right label, three small chips COLOUR (cream), FINISH, TINT. The car is very large in the middle of the screen with "
     "KAMRI and FWD small under the top row."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": REFS, "out": f"{OUT}{n}.png", "prompt": prompt} for n, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/garage5_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
