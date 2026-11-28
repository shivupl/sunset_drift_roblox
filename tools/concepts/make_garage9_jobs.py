#!/usr/bin/env python3
"""Writes tools/concepts/garage9_jobs.json: eight more arrangements of the phone's garage.

The owner, 2026-11-27, with the garage8 round unpicked: "for the customization
garage - we still really need to explore more layout options - generate some".

So eight more, none of them garage8's (one strip in two steps, a dock and a
strip, a rail and a strip, a right drawer of tiles, one at a time, the store's
grammar, a palette of dots). The three rules of that round stand: the car big
and lit, one choice at a time where the layout allows it, everything tapped
40 px or more with one action. What these try that garage8 did not:
  a  the part you picked opens into its items in the same row (no second row)
  b  items as a list of rows with their names and prices, not tiles
  c  as many paints in view as will fit: two rows of nine
  d  the garage as steps with NEXT, for a player who wants to be led
  e  one folder: the parts are its tabs
  f  no sub-tabs at all: COLOUR, FINISH and TINT are parts like any other
  g  a slim rail at each edge, the whole middle the car's
  h  two blocks along the bottom, parts under one thumb, paints under the other

The method is garage8's (make_garage8_jobs.py: the two captures, the guide's
box colours, the style): every layout is given in the playfield's pixels and
painted as flat boxes onto a capture of the garage with its panels hidden.

First run, 2026-11-27: all eight kept the room, the car and their boxes. B, D
and G kept some of the guide's colours and were drawn once more with CLEAN.

    python3 tools/concepts/make_garage9_jobs.py     (also draws the guides: needs swift)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/garage9_jobs.json
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from make_garage8_jobs import BASES, CATS, PICKED, ROOT, STYLE, SUBS, box, run  # noqa: E402

OUT = "assets/generated/ui/screens/garage9/"
WHY = ("More garage layouts for a phone (the owner, 2026-11-27: 'for the customization garage - we still really need to "
       "explore more layout options - generate some')")

# key -> (which capture, its boxes), in the playfield's pixels.
LAYOUTS = {
    # One row: MY CARS shut, PAINT open into six paints, the other five shut after it.
    "a_opens_in_place": ("high", [box("cat", 8, 257, 46, 68), box("cat", 58, 257, 70, 68)] + run("item", 6, 132, 257, 54, 68, 4)
                         + run("cat", 5, 480, 257, 46, 68, 4) + run("sub", 3, 8, 209, 78, 40, 4)
                         + [box("info", 571, 153, 154, 40), box("action", 571, 197, 154, 52)]),
    "b_list_drawer": ("left", [box("cat", 476, 8, 249, 40)] + run("sub", 3, 476, 52, 79, 40, 4)
                      + run("item", 4, 476, 98, 249, 43, 3, down=True) + [box("action", 476, 285, 249, 42)]),
    "c_big_grid": ("high", run("cat", 7, 8, 187, 44, 40, 4) + run("sub", 3, 352, 187, 70, 40, 4)
                   + run("item", 9, 8, 233, 56, 44, 4) + run("item", 9, 8, 281, 56, 44, 4)
                   + [box("info", 553, 233, 172, 36), box("action", 553, 273, 172, 52)]),
    "d_steps": ("high", [box("nav", 8, 265, 60, 60), box("cat", 74, 265, 150, 60)] + run("item", 5, 236, 249, 62, 76, 4)
                + run("sub", 3, 236, 201, 78, 40, 4) + [box("action", 571, 197, 154, 56), box("nav", 571, 265, 154, 60)]),
    "e_folder": ("high", run("cat", 7, 8, 189, 64, 40, 3) + run("sub", 3, 486, 189, 76, 40, 4)
                 + run("item", 6, 16, 239, 80, 84, 6) + [box("info", 545, 237, 172, 24), box("action", 545, 265, 172, 58)]),
    # Nine parts and no yellow: COLOUR, FINISH and TINT stand in the dock.
    "f_no_sub_tabs": ("high", run("cat", 9, 8, 277, 58, 48, 3) + run("item", 7, 8, 201, 74, 68, 4)
                      + [box("info", 561, 205, 164, 44), box("action", 561, 257, 164, 68)]),
    "g_two_rails": ("high", run("cat", 7, 8, 8, 60, 42, 3, down=True) + run("item", 6, 661, 8, 64, 46, 5, down=True)
                    + run("sub", 3, 76, 285, 70, 40, 4) + [box("info", 285, 227, 200, 36), box("action", 310, 269, 150, 56)]),
    "h_two_blocks": ("high", run("cat", 4, 8, 233, 56, 44, 4) + run("cat", 3, 8, 281, 56, 44, 4)
                     + run("item", 5, 256, 233, 56, 44, 4) + run("item", 5, 256, 281, 56, 44, 4)
                     + run("sub", 3, 256, 187, 78, 40, 4) + [box("info", 561, 233, 164, 36), box("action", 561, 273, 164, 52)]),
}

# For the takes whose first picture kept the guide's colours (B's rows teal, D's tiles edged teal and its NEXT blue, G's
# name on a white box with the word CREAM under COLOUR).
CLEAN = (" NOTHING OF THE GUIDE'S COLOURS IS LEFT: every tile, row and button is deep aubergine smoked glass with a thin sand-gold "
         "hairline (or cream where picked, or the one orange button); no teal, no blue, no white box and no violet anywhere. The "
         "word CREAM is never written.")

NAME = (" The white box holds the picked paint and nothing else, with no box of its own behind it: the name SODIUM ORANGE in cream "
        "capitals with a gold coin and 6,000 beside it.")
BUY = " The orange box is the one action button, plain, sunset orange with dark lettering: BUY."

JOBS = [
    ("a_opens_in_place", "A, one row where the part you pick opens into its paints in place, the other parts folded to icons beside it",
     "'Opens in place'. ONE row along the bottom holds everything. Six of the seven parts are folded shut as narrow tiles of "
     "dark glass with an icon only and no word (the six narrow violet boxes): MY CARS (a key) first, at the row's left end; "
     "and after the paints, at the row's right end: WHEELS (a wheel), PLATES (a number plate), LIGHTS (a headlamp), SUN "
     "STRIPS (a windscreen strip), EXHAUST (an exhaust tip). The seventh part, PAINT, is OPEN: its own tile (the wider violet "
     "box, second from the left) is a cream block with a paint drop icon and the word PAINT, and straight after it, in the "
     "same row, the six teal boxes are its six paints: each a tile of dark glass filled by a glossy lacquer swatch with its "
     "price small under it: Factory (white, a small green tick instead of a price), Pearl White 4,000, Desert Sand 4,000, "
     "Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000. A thin sand-gold line runs under the PAINT tile and its "
     "six paints, tying them together." + SUBS + PICKED + NAME + BUY),
    ("b_list_drawer", "B, a drawer under the right thumb with paints as a list of rows, each with its name and price",
     "'List drawer'. Everything is in one column at the right; the car has the rest. Behind the column, one plain panel of "
     "deep aubergine smoked glass, a little wider than the boxes. At its top the violet box is the part being changed: a "
     "cream block with a paint drop icon, the word PAINT and a small down chevron at its right end (a tap lists the other "
     "parts). Under it the three yellow boxes are the three sub-tabs: COLOUR (picked: cream), FINISH and TINT (dark glass). "
     "The four teal boxes are four paints as a LIST, one wide row each: at the row's left a round glossy lacquer swatch, "
     "then the paint's name in cream capitals, and at the row's right end its price (a gold coin and the number): FACTORY "
     "(white; a small green tick instead of a price), PEARL WHITE 4,000, DESERT SAND 4,000, SODIUM ORANGE 6,000. The player "
     "has tapped SODIUM ORANGE: its row has a cream edge, and THE CAR IS NOW PAINTED SODIUM ORANGE, a warm solid orange. The "
     "orange box at the panel's foot is the one action button, sunset orange with dark lettering: BUY." + CLEAN),
    ("c_big_grid", "C, eighteen paints in view: two rows of nine swatches, the parts as a row of small icons over them",
     "'Big grid'. As many paints in view as fit. The eighteen teal boxes are eighteen paints in two rows of nine, each a "
     "small tile filled edge to edge by a glossy lacquer swatch with NO name and NO price on it: top row from the left "
     "white, pearl white, sand, orange, gold, black, deep green, red, night blue; bottom row silver, gunmetal, violet, "
     "bronze, sky blue, lime, maroon, teal, cream. The fourth of the top row, orange, is the picked one (a cream edge). "
     "Over the grid, at the left, the seven violet boxes are the seven parts as small square icon-only tiles in a row, no "
     "words: a key, a paint drop, a wheel, a number plate, a headlamp, a windscreen strip, an exhaust tip; the paint drop "
     "is the picked one (cream)." + SUBS + " THE CAR IS NOW PAINTED SODIUM ORANGE, a warm solid orange." + NAME + BUY),
    ("d_steps", "D, the garage as steps: one part at a time with NEXT, for a player who wants to be led through",
     "'Steps'. The garage leads the player through the parts one after another. Along the bottom, from the left: the first "
     "blue box is a round-cornered dark button with a left chevron (the step before). The violet box is where the player "
     "is: a cream block with a paint drop icon and the word PAINT, and under the word a row of seven tiny dots, the second "
     "one dark and the rest pale. The five teal boxes are five paints, each a tile of dark glass filled by a glossy lacquer "
     "swatch with its price under it: Factory (white, a small green tick instead of a price), Pearl White 4,000, Desert "
     "Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000." + SUBS + PICKED + " At the right, two buttons one over the other: "
     "the orange box is the one action button, sunset orange with dark lettering: BUY, a small coin and 6,000. Under it "
     "the second blue box is a dark glass button with the word NEXT and a right chevron." + CLEAN),
    ("e_folder", "E, one folder across the bottom: the parts are its tabs, the paints lie inside it",
     "'Folder'. One sheet of deep aubergine smoked glass lies across the bottom of the screen, edge to edge, like an open "
     "folder: it starts just under the row of violet and yellow boxes and runs to the screen's bottom edge. The seven "
     "violet boxes are seven TABS standing on the sheet's top edge, joined to it, each with a small icon above a small "
     "word: " + CATS + ". PAINT is the picked tab: cream, and it runs into the sheet with no line between; the others are "
     "darker. On the same line at the right, the three yellow boxes are the three sub-tabs as one three-part switch: "
     "COLOUR (picked: cream), FINISH, TINT. Inside the sheet the six teal boxes are six large paint tiles, each a glossy "
     "lacquer swatch with its name under it and its price under the name: Factory (white; a small green tick instead of a "
     "price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000." + PICKED
     + " Inside the sheet at the right: the white box is the picked paint's name, SODIUM ORANGE, small, with a coin and "
     "6,000; the orange box under it is the one action button, sunset orange with dark lettering: BUY."),
    ("f_no_sub_tabs", "F, no sub-tabs at all: COLOUR, FINISH and TINT are parts in the dock like any other, nine in a row",
     "'No sub-tabs'. One level less: there are NO sub-tabs anywhere on this screen. The dock on the screen's bottom edge "
     "(the nine violet boxes) holds nine parts, each a low tile with a small line icon above a small word: MY CARS (a key), "
     "COLOUR (a paint drop), FINISH (a small sparkle-free gloss highlight on a sphere), TINT (a car window), WHEELS (a "
     "wheel), PLATES (a number plate), LIGHTS (a headlamp), STRIPS (a windscreen strip), EXHAUST (an exhaust tip). COLOUR "
     "is the picked one (cream). The row above the dock (the seven teal boxes) is seven paints, each a tile filled by a "
     "glossy lacquer swatch with its price under it: Factory (white, a small green tick instead of a price), Pearl White "
     "4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000." + PICKED
     + NAME + BUY),
    ("g_two_rails", "G, a slim rail at each edge: parts down the left, paints down the right, the whole middle the car's",
     "'Two rails'. Two slim columns and nothing between them but the car. Down the screen's LEFT edge the seven violet "
     "boxes are the seven parts as small tiles one under another, each dark glass with a line icon above a small word: "
     + CATS + ". PAINT is the picked one (cream). Down the screen's RIGHT edge the six teal boxes are six paints one under "
     "another, each a tile filled edge to edge by a glossy lacquer swatch with nothing written on it: white, pearl white, "
     "sand, orange, gold, black. The fourth, orange, is the picked one (a cream edge). At the bottom left, beside the "
     "parts, the three yellow boxes are the three sub-tabs: COLOUR (picked: cream), FINISH and TINT (dark glass). Under "
     "the car in the middle: the white box is the picked paint's name with no box behind it, SODIUM ORANGE in cream "
     "capitals with a gold coin and 6,000; the orange box under it is the one action button, sunset orange with dark "
     "lettering: BUY. THE CAR IS NOW PAINTED SODIUM ORANGE, a warm solid orange." + CLEAN),
    ("h_two_blocks", "H, two blocks along the bottom: the parts as a small grid at the left, ten paints as a grid beside it",
     "'Two blocks'. Everything sits low, in two blocks side by side along the bottom. The LEFT block is the parts (the "
     "seven violet boxes, four over three): seven small tiles of dark glass, each with a line icon above a tiny word: top "
     "row MY CARS (a key), PAINT (a paint drop), WHEELS (a wheel), PLATES (a number plate); bottom row LIGHTS (a headlamp), "
     "SUN STRIPS (a windscreen strip), EXHAUST (an exhaust tip). PAINT is the picked one (cream). The RIGHT block is the "
     "paints (the ten teal boxes, five over five): each a tile filled edge to edge by a glossy lacquer swatch with nothing "
     "written on it: top row white, pearl white, sand, orange, gold; bottom row black, deep green, red, night blue, "
     "silver. The fourth of the top row, orange, is the picked one (a cream edge)." + SUBS
     + " THE CAR IS NOW PAINTED SODIUM ORANGE, a warm solid orange." + NAME + BUY),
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
        "name": "garage9_" + key,
        "out": OUT + "garage9_" + key + ".png",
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
    path = ROOT / "tools" / "concepts" / "garage9_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
