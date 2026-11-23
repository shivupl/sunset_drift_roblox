#!/usr/bin/env python3
"""Writes tools/concepts/garage8_jobs.json: the phone's garage again, for ease and clarity.

The owner, 2026-11-22: "ok now generate some better layouts for the garage
again, still not a fan of the ease and clairty on phone".

What the garage as built (two sheets, the pick of 2026-11-20) measures on the
emulated phone, 733 x 391 with 333 under the top bar
(assets/generated/ui/refs/current/emu/garage_sheets_1122.jpg):
  the two sheets      182 + 211 px of the 733: over half the width
  the car's stage     307 px wide, the car small and in the dark between them
  a category row      172 x 35 (a finger wants 44)
  a sub-tab           about 66 x 25
  items in view       four, two across; the rest is scrolling
  on screen at once   seven categories, three sub-tabs, a grid, the action,
                      REV and two Studio chips: three levels of choosing

So this round is not a new finish. Each layout is a different answer to three
rules: the car is big and lit, with the controls in a third of the screen or
less; one choice at a time, never three lists; and everything tapped is 40 px
or more, with ONE action button always in the same corner. Seven rounds went
before (garage2 to garage7, the two-thumb round); none of these repeats their
arrangements, and none puts a list at each thumb.

As in the tiles rounds, every layout is laid out in the game's pixels first
(LAYOUTS, in the playfield's pixels: x from the safe area's left, y from under
the top bar) and painted as flat boxes onto a capture of the garage with its
panels hidden (leftcol_guides.swift); the model fills the boxes and leaves the
room, the car and the top row alone. Two captures: garage_clean_high (the car
high in the middle: the old "row" frame's camera) for what lives along the
bottom, garage_clean_left (the car at the left: the "side" frame's) for the
drawer. Roblox's own buttons are not in these pictures: the emulator does not
draw them, and the garage's BACK block stands where the phone's wider pill
would be pasted.

REV is left out of all eight: where the small REV button goes does not decide
between them.

First run, 2026-11-22: all eight kept the room, the car and their boxes. D
left the guide's teal behind its paints and its white behind the name, and was
drawn once more with a sentence saying so.

    python3 tools/concepts/make_garage8_jobs.py     (also draws the guides: needs swift)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/garage8_jobs.json
"""
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/garage8/"
EMU = "assets/generated/ui/refs/current/emu/"
BASES = {"high": EMU + "garage_clean_high_1122.jpg", "left": EMU + "garage_clean_left_1122.jpg"}
WHY = ("Garage layouts for a phone, for ease and clarity (the owner, 2026-11-22: 'generate some better layouts for the "
       "garage again, still not a fan of the ease and clairty on phone')")

# The playfield starts this far into the phone's screen (the notch strip, the top bar).
OX, OY = 59, 58


def box(kind: str, x: float, y: float, w: float, h: float, **more) -> dict:
    return {"kind": kind, "x": x + OX, "y": y + OY, "w": w, "h": h, **more}


def run(kind: str, n: int, x: float, y: float, w: float, h: float, gap: float, down: bool = False, **more) -> list:
    """`n` boxes side by side (or one under another), `gap` apart."""
    return [box(kind, x + (0 if down else i * (w + gap)), y + (i * (h + gap) if down else 0), w, h, **more) for i in range(n)]


# The picked item's name and price, and the one action button: the same corner in every layout along the bottom.
INFO = box("info", 561, 205, 164, 44)
ACTION = box("action", 561, 257, 164, 68)

# key -> (which capture, its boxes).
LAYOUTS = {
    # Step one of the one-strip garage: seven big parts, nothing else.
    "a_pick_a_part": ("high", run("cat", 7, 12, 241, 96, 84, 6)),
    # Step two: the same strip is now the paints; the chip at its near end goes back.
    "b_pick_a_paint": ("high", [box("cat", 12, 249, 84, 76)] + run("item", 6, 104, 249, 68, 76, 6)
                       + run("sub", 3, 104, 201, 78, 40, 4) + [INFO, ACTION]),
    "c_dock_and_strip": ("high", run("cat", 7, 8, 277, 74, 48, 4) + run("item", 7, 8, 201, 74, 68, 4)
                         + run("sub", 3, 8, 153, 78, 40, 4) + [INFO, ACTION]),
    "d_rail_and_strip": ("high", run("cat", 7, 8, 8, 60, 42, 3, down=True) + run("item", 6, 80, 249, 70, 76, 6)
                         + run("sub", 3, 80, 201, 78, 40, 4) + [INFO, ACTION]),
    "e_right_drawer": ("left", [box("nav", 476, 8, 48, 48), box("cat", 530, 8, 141, 48), box("nav", 677, 8, 48, 48)]
                       + run("sub", 3, 476, 62, 79, 40, 4) + run("item", 3, 476, 108, 79, 72, 4)
                       + run("item", 3, 476, 186, 79, 72, 4) + [box("action", 476, 265, 249, 60)]),
    "f_one_at_a_time": ("high", [box("cat", 8, 265, 110, 60), box("nav", 176, 261, 64, 64), box("info", 248, 253, 237, 72),
                                 box("nav", 493, 261, 64, 64), box("action", 565, 257, 160, 68)]
                        + run("sub", 3, 246, 205, 78, 40, 4)),
    "g_store_grammar": ("high", run("cat", 7, 11, 6, 99, 40, 3) + run("item", 5, 8, 221, 100, 104, 8)
                        + run("sub", 3, 8, 173, 78, 40, 4) + [INFO, ACTION]),
    "h_palette": ("high", run("cat", 7, 8, 277, 74, 48, 4) + run("item", 11, 8, 225, 44, 44, 5.8, round=True)
                  + run("sub", 3, 8, 177, 78, 40, 4) + [INFO, ACTION]),
}

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the GARAGE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). The garage is where a player paints and fits out a car.

IMAGE 1 is the game's real garage as it is today, with its controls taken off. REPRODUCE IMAGE 1 EXACTLY: the same brick workshop bay, lamps and sunset doors; the same plain sedan on its round turntable at the same size, in the same place, from the same side; and the top row exactly as it is, each piece at the same size and place: the dark leaning block with a small chevron and the word BACK, any dark block beside it with the car's name, and the dark leaning cash chip with a gold coin and 2,000,000 at the top right. Do not zoom in, crop, re-frame, move, restyle or redraw any of it. Two changes only: (1) where THE DESIGN says a paint has been tapped, the car's body is repainted that colour and nothing else about the car changes; (2) you ADD the garage's controls.

IMAGE 2 is a SIZE GUIDE: it is image 1 with flat coloured boxes painted on it. Each flat box is exactly where one control goes and exactly how big it is, and its colour says what it is:
- flat VIOLET: a CATEGORY (a part of the car to change);
- flat TEAL: an ITEM (one paint);
- flat YELLOW: a SUB-TAB;
- flat BLUE: an ARROW button;
- flat WHITE: the PICKED item's name and price;
- flat ORANGE: the ACTION button.
Draw each finished control so it fills its box and no more: the same place, the same width, the same height. Count the boxes of each colour and draw exactly that many controls of that kind: no more, no fewer. The flat boxes themselves must not be in your picture: no flat violet, teal, yellow, blue, white or orange shape remains. Outside the boxes nothing is added: no extra panel, bar, label or button, and the rest of the room and the car stay clear.

THE FINISH: calm and clear before anything else. One family with the cash chip in image 1: deep aubergine smoked glass, thin sand-gold hairlines, the game's heavy condensed italic capitals in warm cream, softly round corners. What is PICKED is a cream block with dark lettering. A paint is shown as a swatch of real glossy car lacquer with one soft highlight. There is exactly ONE sunset-orange thing on the whole screen: the action button. Big, few, well spaced: generous air between controls, lettering large enough to read at arm's length. No effects: no sparkles, no particles, no lens flares, no neon, no glowing outlines, no halo shadows.

RULES: draw the design described under THE DESIGN below and only it; the only words you add are the ones THE DESIGN names, each once, spelled as given and readable; no small descriptive text, taglines, hints, stats or captions; no Arabic text other than what image 1's top row already shows; prices are a small gold coin and the number in gold; no real car makes, badges or logos; nothing may overlap anything else, cover the car or its wheels, or be cut by the screen's edge. Never write colour names, colour codes, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

CATS = "MY CARS (a key), PAINT (a paint drop), WHEELS (a wheel), PLATES (a number plate), LIGHTS (a headlamp), SUN STRIPS (a windscreen strip), EXHAUST (an exhaust tip)"
SUBS = (" The three yellow boxes are the three sub-tabs, small round-ended chips in a row: COLOUR (picked: cream), FINISH and "
        "TINT (dark glass).")
PICKED = (" The player has tapped SODIUM ORANGE: its control is the picked one (a cream edge), and THE CAR IS NOW PAINTED SODIUM "
          "ORANGE, a warm solid orange.")
INFO_ACTION = (" The white box holds the picked paint and nothing else, with no box of its own behind it: the name SODIUM ORANGE "
               "in large cream capitals with a gold coin and 6,000 beside it. The orange box is the one action button, big and "
               "plain, sunset orange with dark lettering: BUY.")

JOBS = [
    ("a_pick_a_part", "A, one strip, step one: seven big parts along the bottom, each showing what is fitted, nothing else on screen",
     "'One strip, step one: pick a part'. The whole interface is ONE row of seven big tiles along the bottom of the screen "
     "(the seven violet boxes), and nothing else: no tabs, no second row, no action button. Each tile is dark aubergine glass "
     "with a large simple line icon in its upper half and its word under the icon: " + CATS + ". In the top right corner of "
     "each tile, a small round preview of what the car has there now (PAINT: a white lacquer dot; WHEELS: a small grey alloy; "
     "PLATES: a tiny blank cream plate; LIGHTS: a pale lamp; SUN STRIPS: a small dark strip; EXHAUST: a small chrome tip; MY "
     "CARS: none). No tile is picked: all seven are the same dark glass. The car keeps the white paint of image 1."),
    ("b_pick_a_paint", "B, one strip, step two: the same strip is now six paints, a chip at its near end goes back, one BUY",
     "'One strip, step two: pick a paint'. The player tapped PAINT, and the same bottom row now holds paints. The violet box "
     "at the row's left end is the way back: a cream block with a small back chevron, a paint drop icon and the word PAINT. "
     "The six teal boxes are six paints, each a tile of dark glass filled almost to its edges by a glossy lacquer swatch, "
     "with only its price under the swatch (a gold coin and the number): Factory (white, a small green tick instead of a "
     "price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000." + SUBS
     + PICKED + INFO_ACTION),
    ("c_dock_and_strip", "C, a dock of the seven parts along the bottom edge, one strip of paints over it",
     "'Dock and strip'. Two rows along the bottom. The lower row, on the screen's bottom edge, is a dock of the seven parts "
     "(the seven violet boxes): each a low tile with a small line icon above its word: " + CATS + ". PAINT is the picked one "
     "(cream). The row above it (the seven teal boxes) is seven paints, each a tile filled by a glossy lacquer swatch with "
     "its price under it: Factory (white, a small green tick instead of a price), Pearl White 4,000, Desert Sand 4,000, "
     "Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000." + SUBS + PICKED + INFO_ACTION),
    ("d_rail_and_strip", "D, the seven parts as small tiles down the left edge, one strip of paints along the bottom",
     "'Rail and strip'. The seven parts stand down the screen's left edge as seven small tiles, one under another (the seven "
     "violet boxes), each dark glass with a line icon above a small word: " + CATS + ". PAINT is the picked one (cream). "
     "Along the bottom, the six teal boxes are six paints, each a tile filled by a glossy lacquer swatch with its price "
     "under it: Factory (white, a small green tick instead of a price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange "
     "6,000, Dune Gold 10,000, Asphalt Black 4,000. The paint tiles are DARK AUBERGINE glass round their swatches, never "
     "teal, and the picked paint's name stands on the room itself with no white box behind it: nothing of the guide's flat "
     "teal or flat white is left." + SUBS + PICKED + INFO_ACTION),
    ("e_right_drawer", "E, everything in one drawer under the right thumb: step through the parts with two arrows, six paints, BUY",
     "'Right drawer'. Everything is in one column at the right of the screen; the car has the rest. Behind the column, one "
     "plain panel of deep aubergine smoked glass from the top of the boxes to the bottom, a little wider than them. At its "
     "top, the part being changed, stepped through with two arrows: the two blue boxes are a left chevron and a right "
     "chevron on dark round-cornered buttons, and the violet box between them is a cream block with a paint drop icon and "
     "the word PAINT. Under it the three yellow boxes are the three sub-tabs: COLOUR (picked: cream), FINISH and TINT (dark "
     "glass). The six teal boxes are six paints, three across and two down, each a tile filled by a glossy lacquer swatch "
     "with its name small under it: Factory, Pearl White, Desert Sand, Sodium Orange, Dune Gold, Asphalt Black. The player "
     "has tapped SODIUM ORANGE: its tile has a cream edge, and THE CAR IS NOW PAINTED SODIUM ORANGE, a warm solid orange. "
     "The orange box at the panel's foot is the one action button, sunset orange with dark lettering: BUY, then a small "
     "coin and 6,000."),
    ("f_one_at_a_time", "F, one paint at a time: a left arrow, the paint's card, a right arrow, BUY",
     "'One at a time'. No list of paints at all: the player steps through them one by one and watches the car. Along the "
     "bottom, from the left: the violet box is the part being changed, a dark glass block with a paint drop icon, the word "
     "PAINT and a small down chevron (a tap opens the other parts). The two blue boxes are two large round arrow buttons of "
     "dark glass, a left chevron and a right chevron. Between them the white box is the paint now on show, a card of dark "
     "glass: a round glossy orange lacquer swatch at its left, the name SODIUM ORANGE in large cream capitals, a gold coin "
     "and 6,000 under the name, and a row of nine tiny dots under that with the fourth one cream. The orange box is the one "
     "action button, big, sunset orange with dark lettering: BUY. The three yellow boxes above the card are the three "
     "sub-tabs: COLOUR (picked: cream), FINISH and TINT (dark glass). THE CAR IS PAINTED SODIUM ORANGE, a warm solid "
     "orange."),
    ("g_store_grammar", "G, the store's grammar: the seven parts as word tabs under the top row, paints as cards along the bottom",
     "'Like the store'. The garage reads the way the game's store does: tabs of words at the top, cards at the bottom. The "
     "seven violet boxes just under the top row are seven tabs side by side, words only, no icons, leaning like the BACK "
     "block: MY CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST. PAINT is the picked one (cream with dark "
     "lettering); the others are dark glass. Along the bottom, the five teal boxes are five paint cards of dark glass, each "
     "with a large round glossy lacquer swatch, the paint's name under it and its price under the name: Factory (white; a "
     "small green tick and ON CAR instead of a price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold "
     "10,000." + SUBS + PICKED + INFO_ACTION),
    ("h_palette", "H, paint as a palette: eleven bare lacquer dots in one row, every colour in view, a dock of parts under it",
     "'Palette'. Paint is not cards: it is one row of eleven bare round dots of glossy car lacquer (the eleven teal "
     "circles), every colour in view at once with no names and no prices on them, from the left: white, pearl white, sand, "
     "orange, gold, black, deep green, red, night blue, silver, gunmetal. The fourth, orange, is the picked one: a cream "
     "ring round it. Under the dots, on the screen's bottom edge, a dock of the seven parts (the seven violet boxes): each "
     "a low tile with a small line icon above its word: " + CATS + ". PAINT is the picked one (cream)." + SUBS
     + " THE CAR IS NOW PAINTED SODIUM ORANGE, a warm solid orange." + INFO_ACTION),
]


def main() -> None:
    folders = {}
    for base, capture in BASES.items():
        guides = ROOT / OUT / ("guides_" + base)
        guides.mkdir(parents=True, exist_ok=True)
        mine = {key: boxes for key, (which, boxes) in LAYOUTS.items() if which == base}
        layouts = guides / "layouts.json"
        layouts.write_text(json.dumps(mine, indent=1) + "\n")
        done = subprocess.run(
            ["swift", str(ROOT / "tools/concepts/leftcol_guides.swift"), str(ROOT / capture), "-", str(layouts), str(guides)],
            check=True, capture_output=True, text=True,
        )
        print(base + ": " + done.stdout.strip())
        folders[base] = OUT + "guides_" + base + "/"
    assert [key for key, _, _ in JOBS] == list(LAYOUTS), "a job without its layout, or the other way round"
    jobs = [{
        "name": "garage8_" + key,
        "out": OUT + "garage8_" + key + ".png",
        "refs": [folders[LAYOUTS[key][0]] + "base.jpg", folders[LAYOUTS[key][0]] + "guide_" + key + ".jpg"],
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in JOBS]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "21:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "garage8_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
