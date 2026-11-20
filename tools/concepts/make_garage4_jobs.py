#!/usr/bin/env python3
"""Writes tools/concepts/garage4_jobs.json: the garage's UI on a phone, bolder layouts.

The owner, 2026-11-19, of the garage3 round (seven takes that all kept tiles at the
left and a panel at the right): "please be a bit more creative with the layouts -
worry mostly about the layouts".

So each take here is a different ARRANGEMENT for two thumbs, not a refinish of the
same one: dials round the corners, drums, an edge scrubber, the turntable's ring,
pins on the car, a leaning staircase, an L, the workshop's own wall.

Image 1 is the owner's two-thumb garage (the room, the car, the top row, the pieces);
image 2 is garage3's take A, for the finish only.

    python3 tools/concepts/make_garage4_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/garage4_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/garage4/"
REFS = ["assets/generated/ui/refs/current/emu/owner_garage_thumbs_1119.png",
        "assets/generated/ui/screens/garage3/garage_a_tiles_cards.png"]
WHY = ("Garage UI on a phone, bolder layouts (the owner, 2026-11-19, of the garage3 round: 'please be a bit more creative with "
       "the layouts - worry mostly about the layouts')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the GARAGE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone held in two hands (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). The garage is where a player paints and fits out a car. The page shown is PAINT, COLOUR.

THIS PICTURE IS ABOUT THE LAYOUT. It must be a NEW ARRANGEMENT, described under THE LAYOUT below. Do NOT draw the arrangement of the reference images (a block of square tiles at the left and a tall panel at the right): the owner has seen that and asked for something more inventive.

TWO REFERENCE IMAGES, for content and finish only, NOT for layout:
- IMAGE 1 is the garage today. Take from it the room (a brick workshop bay at sunset, an open door with the orange sky, hanging lamps, a red tool chest), the car (a plain mid-size sedan on a low round turntable) and the TOP ROW (Roblox's own round controls at the far left, then a dark leaning block with a small back chevron and the single word GARAGE, and at the far right the dark leaning cash chip with a gold coin and 2,000,000).
- IMAGE 2 is the finish: deep aubergine smoked glass, thin gold hairlines, one heavy italic condensed face in capitals, cream for what is picked, round paint swatches, prices in gold beside a small gold coin, leaning buttons.

WHAT THE SCREEN HOLDS, exactly these and no others:
- Seven categories, each a simple line icon with its word: MY CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST. PAINT is the picked one (cream with dark lettering).
- Three sub-tabs: COLOUR, FINISH, TINT. COLOUR is picked (cream).
- The paints, each a round swatch: Factory (white, on the car: a small green tick), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000.
- The car's name KAMRI with a small FWD chip.
- Two buttons: REV (a cream leaning button) and the main action BUY 6,000 (the one sunset-orange leaning button on the screen).
- The state shown: the player has tapped SODIUM ORANGE. It is the picked paint, and THE CAR ON THE TURNTABLE IS NOW PAINTED SODIUM ORANGE, a warm solid orange.

RULES: it is played with two thumbs, so whatever is tapped is large (at least a thumb pad wide) with clear gaps; the car stays fully visible. No Arabic lettering anywhere, on the title, plates, signs or coins (Latin letters and Western numerals only; the number plate is a plain blank cream rectangle). The car is the game's own plain car: no maker's grille, badge, emblem or wheel logo (a plain horizontal-bar grille). Only the words named here; no other sentences, taglines, hints, stats or descriptions. Exactly one orange button. No sparkles, particles, lens flares or neon. Everything buildable from slanted shapes, circles, outlines, gradients, pictures and text."""

JOBS = [
    ("garage_g_corner_dials",
     "THE LAYOUT, TWO DIALS ROUND THE BOTTOM CORNERS: there are no tile blocks and no tall panel. BOTTOM LEFT CORNER: a large "
     "quarter-circle dial of smoked glass centred on the screen's bottom left corner, like a quarter of a steering wheel; the "
     "seven categories are seven round keys set along its arc, from the left edge round to the bottom edge, each an icon with "
     "its word just outside the arc; PAINT is the cream key, larger. In the dial's hub, in the very corner, the cream REV "
     "button as a quarter circle. BOTTOM RIGHT CORNER: a matching larger quarter-circle dial centred on the bottom right "
     "corner, with TWO arcs: the inner arc holds the three sub-tabs COLOUR, FINISH, TINT as curved segments; the outer arc "
     "holds the paints as seven large round swatches from the right edge round to the bottom edge, Sodium Orange ringed in "
     "gold and larger, a small flag beside it reading SODIUM ORANGE and 6,000. In this dial's hub, in the very corner, the "
     "orange BUY 6,000 as a quarter circle. The whole upper and middle screen is the room and the car, drawn large; KAMRI and "
     "FWD small at the top centre."),
    ("garage_h_two_drums",
     "THE LAYOUT, TWO DRUMS TO SPIN: no tile blocks, no panel of cards. LEFT EDGE: a tall vertical drum, like the side of a "
     "wheel seen edge-on or a slot machine's reel, running from under the top row to the foot of the screen: the categories "
     "ride on it one above another; the picked one, PAINT, is in the middle, large and cream, and the others shrink and dim "
     "above and below it as they curve away (WHEELS and MY CARS next to it, PLATES and LIGHTS smaller beyond). RIGHT EDGE: a "
     "matching drum of paints: SODIUM ORANGE in the middle as a big round swatch on a cream leaning plate with its name and "
     "6,000; Desert Sand and Dune Gold smaller above and below it, Pearl White and Asphalt Black smaller and dimmer beyond, "
     "curving away. Above the right drum the three sub-tabs COLOUR, FINISH, TINT in a short row. A thin gold notch on each "
     "drum's inner side marks the middle. Bottom right corner, under the right drum's reach: the orange BUY 6,000. Bottom "
     "left corner: the cream REV. Between the drums the car, large, with KAMRI and FWD above it."),
    ("garage_i_edge_scrubber",
     "THE LAYOUT, TWO THIN STRIPS AND A HUGE CAR: almost no interface. LEFT EDGE: one slim vertical strip of smoked glass hugging "
     "the screen's left edge, holding the seven categories as icons only, one above another; the picked one, PAINT, pops out "
     "of the strip to the right as a cream leaning flag with its icon and the word PAINT. RIGHT EDGE: one slim vertical strip "
     "hugging the right edge, holding the paints as round swatches one above another, touching like beads on a string, to be "
     "scrubbed with the thumb; the picked one, orange, pops out of the strip to the left as a large flag: a big orange swatch, "
     "SODIUM ORANGE, 6,000 with its coin, and joined under it the orange BUY 6,000 button. At the head of the right strip the "
     "three sub-tabs as three small stacked chips: COLOUR (cream), FINISH, TINT. REV is a cream leaning button at the bottom "
     "left beside the strip. Everything else is the room and the car, which fills most of the screen; KAMRI and FWD at the "
     "bottom centre under the car, like a showroom plate."),
    ("garage_j_turntable_ring",
     "THE LAYOUT, THE PAINTS RIDE THE TURNTABLE: there is no panel on the right. The camera looks at the car from a little "
     "above, so the round turntable is a wide ellipse across the lower middle of the screen. Round the FRONT rim of the "
     "turntable, on the floor, the paints sit as seven large round swatches in a curve from the lower left round to the "
     "lower right, like markers set round a stage: white (small green tick), pearl white, sand, ORANGE in the middle at the "
     "front (largest, ringed in gold), gold, black, green. Under the orange one, bottom centre, a small leaning plate reads "
     "SODIUM ORANGE and 6,000. The three sub-tabs COLOUR, FINISH, TINT sit as a short row just above the curve's right end. "
     "LEFT EDGE: the seven categories as a single column of round keys with icons, their words beside them, PAINT cream. "
     "BOTTOM RIGHT CORNER: the orange BUY 6,000, large. BOTTOM LEFT CORNER: the cream REV. KAMRI and FWD at the top centre."),
    ("garage_k_pins_on_car",
     "THE LAYOUT, THE CATEGORIES ARE PINNED TO THE CAR: there are no category tiles at the left. The car is seen three-quarter "
     "from the front, large, in the left two thirds of the screen. Each category is a round dark glass PIN with its icon, "
     "floating beside the part it changes, joined to that part by a thin gold line: PAINT at the door (this pin is cream, "
     "larger, with the word PAINT), WHEELS at the front wheel, LIGHTS at the headlamp, PLATES at the front bumper, SUN STRIPS "
     "at the top of the windscreen, EXHAUST at the rear. MY CARS is not a pin: it is a small dark leaning button at the "
     "bottom left with a key icon. RIGHT EDGE, under the right thumb: a compact tray rising from the bottom right corner: "
     "COLOUR, FINISH, TINT across its top, then the paints as two columns of large round swatches (seven), orange ringed in "
     "gold, and under them the tray's foot reading SODIUM ORANGE 6,000 beside the orange BUY 6,000 button. The cream REV is "
     "at the bottom left beside MY CARS. KAMRI and FWD at the top centre."),
    ("garage_l_leaning_staircase",
     "THE LAYOUT, EVERYTHING FOLLOWS ONE LEAN: the whole interface is built on the game's slant. LEFT SIDE: the seven "
     "categories are seven wide leaning parallelogram bars stacked like a staircase, each bar stepping a little further right "
     "than the one below it, so the stack's right side is one long slanted line from the bottom left up toward the top; each "
     "bar holds its icon and word; PAINT is cream and juts out further than the rest. RIGHT SIDE: the mirror of it: a leaning "
     "slab whose left side is one long slanted line parallel to the staircase's, wide at the foot and narrower at the top; "
     "inside it the paints are leaning parallelogram chips in slanted rows of two, each chip a block of its paint colour "
     "with its name and price on it, Sodium Orange cream-edged and larger; COLOUR, FINISH, TINT as three leaning chips along "
     "the slab's top; the orange BUY 6,000 is the slab's foot, full width. The car stands in the leaning gap between the two "
     "slanted lines, as if between two open doors. REV is the lowest bar's neighbour at the bottom left. KAMRI and FWD at "
     "the top centre."),
    ("garage_m_the_l",
     "THE LAYOUT, AN L ROUND THE CAR: one continuous band of smoked glass shaped like the letter L. Its upright runs down the "
     "screen's LEFT EDGE from under the top row to the bottom left corner and holds the seven categories as a single column "
     "of large keys (icon over word), PAINT cream. Its foot runs along the BOTTOM EDGE from the bottom left corner to the "
     "bottom right corner and holds, from left to right: the three sub-tabs COLOUR, FINISH, TINT stacked as three small "
     "chips; then the paints as one row of large cards side by side (swatch, name, price), Factory to Gantry Green, Sodium "
     "Orange picked (cream name strip, raised above the row); and at the far right end, in the bottom right corner, the "
     "orange BUY 6,000, tall. The corner where the upright meets the foot is the cream REV. The car and the room fill the "
     "whole space above and to the right of the L, the car drawn large and set toward the upper right; KAMRI and FWD under "
     "the top row at the right."),
    ("garage_n_workshop_wall",
     "THE LAYOUT, THE WORKSHOP IS THE MENU: the interface is made of things in the room, drawn bold and clean so each is "
     "clearly a button. RIGHT SIDE: against the right wall stands a tall steel SHELF RACK with three shelves; on the shelves "
     "sit seven large PAINT TINS seen from the front, each tin's lid and label its paint colour, a small price tag hanging "
     "from each (4,000, 4,000, 6,000, 10,000, 4,000, 6,000; the white tin has a green tick instead); the orange tin is "
     "pulled forward, larger, lit, with a cream label reading SODIUM ORANGE. Three hanging cardboard tags on the rack's top "
     "rail read COLOUR (cream), FINISH, TINT. LEFT SIDE: on the left wall a PEGBOARD holds seven large tools as the "
     "categories, each on its own hook with a stencilled word under it: a key (MY CARS), a spray gun (PAINT, on a cream "
     "backing plate), a wheel rim (WHEELS), a number plate (PLATES), a headlamp (LIGHTS), a windscreen strip (SUN STRIPS), "
     "an exhaust tip (EXHAUST). BOTTOM RIGHT CORNER: the orange BUY 6,000 as the game's own leaning button; BOTTOM LEFT "
     "CORNER: the cream REV. The car stands between the pegboard and the rack; KAMRI and FWD at the top centre."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": REFS, "out": f"{OUT}{n}.png", "prompt": prompt} for n, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/garage4_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
