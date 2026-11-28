#!/usr/bin/env python3
"""Writes tools/concepts/garage11_jobs.json: the phone's garage as the owner has it now, made better.

The owner, 2026-11-27, with a picture of the garage on their phone (the
"thumbs" frame: the parts as tiles two across at the left, the car in the
middle under its name, a sheet of paints at the right, REV and the action
along the bottom) and a picture of the garage10 round: "take this current
layout i have and generate some better variations of this using a similar
style to the ones you were using here".

So this round keeps that layout's bones in every picture: parts at the left,
the car between, the paints in a sheet at the right, REV where it is. What
changes is what garage10's pictures had and this layout has not: paints as
swatches instead of one-line rows, the action in the sheet beside what it
buys, things that open where they stand, tiles that say what is fitted, and
(in five of the eight) the parts sorted into garage10's five groups.

What the layout measures today on the emulated phone, 733 x 391 with 333 under
the top bar (assets/generated/ui/refs/current/emu/garage_thumbs_1127.jpg, in
the playfield's pixels):
  the parts          8 tiles of 59 x 76, two across, at 8,5 (122 x 317); the
                     eighth is the Studio LAYOUT chip
  the car's name     270,5  121 x 29
  the sheet          531,5  190 x 319
  a sub-tab          57 x 25 (a finger wants 44)
  a paint's row      180 x 37, seven in view of twenty-six
  REV                197,283  92 x 40
  the action         294,283  170 x 40: 240 px from the row it acts on
  parts + sheet      312 of the 733 px

The eight:
  A  tidied: the same bones; MY CARS a wide tile over six parts, the sheet a
     grid of twelve swatches with tabs a finger fits and BUY at its foot
  B  a row that opens: the list kept, the tapped paint's row opening where it
     stands to hold BUY; each part's tile says what is fitted
  C  one column: six sorted tiles down the left edge, the sheet an accordion
     (COLOUR open, FINISH and TINT folded rows)
  D  two levels at the left: a column of parts and, beside the picked one, a
     column of its kinds; the sheet holds paints and BUY only
  E  groups, folded: five big sorted tiles and MY CARS, the sheet PAINT's
     three rows, each saying what is fitted
  F  groups, open: COLOUR opened in the sheet, a head that goes back
  G  slim: the sheet narrowed to two swatches across, the name and BUY along
     the bottom beside REV, where the action stands today
  H  a sorted rail: the left as five rows that say what is fitted, the sheet
     nine priced swatches

The method is garage8's (make_garage8_jobs.py): each layout in the playfield's
pixels, painted as flat boxes on a capture of the garage with its panels
hidden (garage_thumbs_clean_1127.jpg: the "thumbs" frame with Rail, Panel and
Action off, the car's name and REV left on).

First run, 2026-11-27: every picture kept the room, the car, its name and REV.
Six were drawn once more with a sentence each (RETAKE): C stood its tiles two
across and made up a seventh (VISOR); D, E, F and H drew their left tiles up to
1.7 times as wide as their boxes (measured against the BACK block, which is as
wide as the present rail: 124 px against 122), so the car looked more crowded
than it would be; A wrote each colour's name on its swatch.

    python3 tools/concepts/make_garage11_jobs.py     (also draws the guides: needs swift)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/garage11_jobs.json
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from make_garage8_jobs import EMU, ROOT, box, run  # noqa: E402
from make_garage10_jobs import CLEAN, ORANGE_CAR, WHITE_CAR, swap  # noqa: E402
from make_garage10_jobs import STYLE as STYLE10  # noqa: E402

OUT = "assets/generated/ui/screens/garage11/"
CAPTURE = EMU + "garage_thumbs_clean_1127.jpg"
WHY = ("The owner's present garage on a phone, made better (the owner, 2026-11-27: 'take this current layout i have and "
       "generate some better variations of this using a similar style to the ones you were using here')")

# garage10's style, with this layout's own pieces named as image 1's: the car's name under the top row, and REV.
STYLE = swap(STYLE10, ", any dark block beside it with the car's name,",
             ", the car's name SONATTA with its small dark FWD chip standing on the room just under the top row, the small "
             "cream leaning block with the word REV low in the middle (image 1's own button, not a picked thing: keep it "
             "exactly as it is and add no second one),")

# The sheet's inside: 178 px from x 537 (the sheet today is 190 px from 531).
SX, SW = 537, 178
TABS = run("sub", 3, SX, 11, 56, 40, 5)
BUY_FOOT = box("action", SX, 270, SW, 48)


def grid(kind: str, across: int, down: int, x: float, y: float, w: float, h: float, gap: float) -> list:
    return [b for r in range(down) for b in run(kind, across, x, y + r * (h + gap), w, h, gap)]


# MY CARS wide over six parts, two across: the present rail without its LAYOUT chip.
LEFT7 = [box("cat", 8, 5, 122, 48)] + grid("cat", 2, 3, 8, 59, 59, 85, 4)
# One column of six sorted tiles.
LEFT6 = run("cat", 6, 8, 5, 48, 48, 5.8, down=True)
# Six big tiles, two across: MY CARS and the five groups.
LEFT_BIG = grid("cat", 2, 3, 8, 5, 59, 103, 4)

LAYOUTS = {
    "a_tidied": LEFT7 + TABS + grid("item", 3, 4, SX, 57, 56, 48, 5) + [BUY_FOOT],
    "b_row_opens": LEFT7 + TABS + run("item", 3, SX, 57, SW, 40, 4, down=True)
    + [box("info", SX, 189, SW, 40), box("action", SX + 6, 233, SW - 12, 40), box("item", SX, 281, SW, 40)],
    "c_one_column": LEFT6 + [box("sub", SX, 11, SW, 40)] + grid("item", 4, 2, SX, 57, 41.5, 44, 4)
    + [box("sub", SX, 157, SW, 40), box("sub", SX, 201, SW, 40), BUY_FOOT],
    "d_two_levels": run("cat", 6, 8, 5, 59, 48, 5.8, down=True) + run("sub", 3, 71, 58.8, 59, 48, 5.8, down=True)
    + grid("item", 3, 4, SX, 11, 56, 48, 5) + [box("info", SX, 226, SW, 36), BUY_FOOT],
    "e_groups_folded": LEFT_BIG + [box("cat", SX, 11, SW, 40)] + run("sub", 3, SX, 57, SW, 56, 5, down=True),
    "f_groups_open": LEFT_BIG + [box("cat", SX, 11, SW, 40)] + grid("item", 3, 3, SX, 57, 56, 64, 5) + [BUY_FOOT],
    "g_slim": LEFT7 + [box("sub", 617, 11, 104, 40)] + grid("item", 2, 5, 617, 57, 50, 44, 4)
    + [box("info", 297, 283, 150, 40), box("action", 453, 283, 150, 40)],
    "h_sorted_rail": [box("cat", 8, 5, 122, 44)] + run("cat", 5, 8, 54, 122, 50, 4.5, down=True) + TABS
    + grid("item", 3, 3, SX, 57, 56, 64, 5) + [BUY_FOOT],
}

SHEET = (" At the screen's RIGHT, behind the boxes there, stands one plain panel of deep aubergine smoked glass with a thin "
         "sand-gold hairline and softly round corners, from just above the top box to just below the bottom one, a little "
         "wider than them: the sheet.")
FREE = " The tiles at the left stand free on the room: there is no panel behind them."
PARTS7 = ("At the screen's LEFT, the seven violet boxes are the garage's parts. The wide one at the top is MY CARS: a wide low "
          "tile of dark aubergine glass with a key icon at its left and the words MY CARS. Under it the six tall tiles stand "
          "two across and three down, each dark aubergine glass with a simple line icon in its upper half and its word under "
          "the icon, row by row: PAINT (a paint drop) and WHEELS (a wheel); PLATES (a number plate) and LIGHTS (a headlamp); "
          "SUN STRIPS (a windscreen strip) and EXHAUST (an exhaust tip). PAINT is the picked one: a cream tile with dark icon "
          "and lettering." + FREE)
FITTED7 = (" In the top right corner of each of the six tall tiles, a small round picture of what the car has there now: PAINT a "
           "white lacquer dot, WHEELS a small grey alloy wheel, PLATES a tiny blank cream plate, LIGHTS a small pale lamp, SUN "
           "STRIPS a small dark strip, EXHAUST a small chrome tip.")
GROUPS6 = ("MY CARS (a key), PAINT (a paint drop), WHEELS (a wheel), LIGHTS (a headlamp), EXTRAS (a windscreen strip), EXHAUST "
           "(an exhaust tip)")
SWITCH = (" At the sheet's top the three yellow boxes are a three-part switch: COLOUR (picked: cream with dark lettering), FINISH "
          "and TINT (dark glass).")
TWELVE = ("the twelve teal boxes are twelve paints, three across and four down, each a small tile filled edge to edge by a "
          "glossy lacquer swatch with nothing written on it: white (a small green tick on it: it is on the car), pearl white, "
          "sand, orange, gold, black, deep green, red, night blue, violet, silver, gunmetal grey. The orange one is the picked "
          "one (a cream edge).")
NINE = ("the nine teal boxes are nine paints, three across and three down, each a tile of dark glass with a glossy lacquer "
        "swatch filling its upper part and only its price under the swatch (a small gold coin and the number): white (a small "
        "green tick instead of a price: it is on the car), pearl white 4,000, sand 4,000, orange 6,000, gold 10,000, black "
        "4,000, deep green 6,000, red 6,000, night blue 6,000. The orange one is the picked one (a cream edge).")
BUY_SHEET = (" At the sheet's foot the orange box is the one action button, sunset orange with dark lettering: BUY, a small coin "
             "and 6,000.")
BIG_TILES = ("At the screen's LEFT, the six violet boxes there are six tall tiles, two across and three down, each dark "
             "aubergine glass with a simple line icon at its top, its word under the icon, and in its lower part a round "
             "picture of what the car has there now, row by row: MY CARS (a key; a tiny white sedan) and PAINT (a paint drop; a "
             "white lacquer dot); WHEELS (a wheel; a grey alloy wheel) and LIGHTS (a headlamp; a pale lamp); EXTRAS (a "
             "windscreen strip; a dark strip) and EXHAUST (an exhaust tip; a chrome tip). PAINT is the picked one: a cream "
             "tile with dark icon and lettering." + FREE)

JOBS = [
    ("a_tidied", "A, tidied: the same bones; MY CARS wide over six parts, twelve swatches in the sheet, BUY at its foot",
     "'Tidied'. " + PARTS7 + SHEET + SWITCH + " Under the switch " + TWELVE + BUY_SHEET + ORANGE_CAR + CLEAN),
    ("b_row_opens", "B, a row that opens: the list kept; the tapped paint's row opens where it stands to hold BUY; tiles say what is fitted",
     "'A row that opens'. " + PARTS7 + FITTED7 + SHEET + SWITCH + " Under the switch is a list of paints, one wide row each. "
     "The first three teal boxes are three rows, each with a round glossy lacquer swatch at its left, the paint's name in "
     "cream, and at its right end its price (a small gold coin and the number): Factory (white; a small green tick instead "
     "of a price), Pearl White 4,000, Desert Sand 4,000. The player tapped the fourth paint and ITS ROW HAS OPENED WHERE IT "
     "STANDS: the white box and the orange box under it are one block with a cream edge round the two of them. The white "
     "box is the opened row's head: a round glossy orange lacquer swatch, the name SODIUM ORANGE in cream capitals, a gold "
     "coin and 6,000. The orange box, inside the same block, is the one action button, sunset orange with dark lettering: "
     "BUY. Under the opened block the last teal box is one more row like the first three: Dune Gold 10,000." + ORANGE_CAR
     + CLEAN),
    ("c_one_column", "C, one column: six sorted tiles down the left edge; the sheet an accordion, COLOUR open, FINISH and TINT folded",
     "'One column'. Down the screen's LEFT edge, the six violet boxes are six small square tiles in one column, each dark "
     "aubergine glass with a simple line icon above a small word, from the top: " + GROUPS6 + ". PAINT is the picked one: a "
     "cream tile with dark icon and lettering." + FREE + SHEET + " Inside the sheet, from the top: the first yellow box is "
     "an OPEN row: the word COLOUR in cream capitals at its left and a small down chevron at its right end. Under it the "
     "eight teal boxes are its contents: eight paints, four across and two down, each a small tile filled edge to edge by a "
     "glossy lacquer swatch with nothing written on it: white (a small green tick on it: it is on the car), pearl white, "
     "sand, orange, gold, black, deep green, red. The orange one is the picked one (a cream edge). Under them the second "
     "yellow box is a FOLDED row: the word FINISH at its left, and at its right end a small glossy grey sphere and a small "
     "right chevron. The third yellow box is a folded row the same: TINT, a small dark car window, a right chevron."
     + BUY_SHEET + ORANGE_CAR + CLEAN),
    ("d_two_levels", "D, two levels at the left: a column of parts and, beside PAINT, a column of its kinds; the sheet holds paints and BUY only",
     "'Two levels'. Down the screen's LEFT edge, the six violet boxes are six low tiles in one column, each dark aubergine "
     "glass with a simple line icon above a small word, from the top: " + GROUPS6 + ". PAINT is the picked one: a cream "
     "tile with dark icon and lettering. Directly beside that column, starting level with PAINT, the three yellow boxes "
     "are a SECOND column: the three kinds of thing PAINT holds, each a tile the same size as the first column's with a "
     "small round picture above its word: COLOUR (a white lacquer dot), FINISH (a glossy grey sphere), TINT (a small dark "
     "car window). COLOUR is the picked one: cream with dark lettering. Nothing else stands in the second column: beside "
     "MY CARS and beside LIGHTS, EXTRAS and EXHAUST the room is clear." + FREE + SHEET + " The sheet has NO tabs and no "
     "switch: it holds paints, one name and one button. At its top " + TWELVE + " Under them the white box holds the "
     "picked paint and nothing else, with no box of its own behind it: the name SODIUM ORANGE in cream capitals with a "
     "gold coin and 6,000 beside it. At the sheet's foot the orange box is the one action button, sunset orange with dark "
     "lettering: BUY." + ORANGE_CAR + CLEAN),
    ("e_groups_folded", "E, groups, folded: five big sorted tiles and MY CARS, each saying what is fitted; the sheet is PAINT's three rows",
     "'Groups, folded'. " + BIG_TILES + SHEET + " At the sheet's top the wide violet box is its heading, not a button: a "
     "paint drop icon and the word PAINT in cream capitals with a thin sand-gold line under it and no box round it. Under "
     "it the three yellow boxes are PAINT's three kinds as three wide FOLDED rows of dark glass with a thin sand-gold line "
     "between them, each with its name in large cream capitals at its left and at its right end a small round picture of "
     "what the car has there now followed by a small right chevron: COLOUR (a white lacquer dot), FINISH (a glossy grey "
     "sphere), TINT (a small dark car window). No row is picked, and the rest of the sheet under the rows is empty dark "
     "glass." + WHITE_CAR + CLEAN),
    ("f_groups_open", "F, groups, open: COLOUR has opened in the sheet; its head says where you are and goes back to PAINT's rows",
     "'Groups, open'. " + BIG_TILES + SHEET + " The player tapped COLOUR and it has opened to fill the sheet. At the "
     "sheet's top the wide violet box says where the player is and goes back: a cream block with a small left chevron at "
     "its left, then the small word PAINT above the large word COLOUR, in dark capitals. Under it " + NINE + BUY_SHEET
     + ORANGE_CAR + CLEAN),
    ("g_slim", "G, slim: the sheet narrowed to two swatches across; the name and BUY along the bottom beside REV, where the action stands today",
     "'Slim'. " + PARTS7 + " At the screen's RIGHT, behind the yellow and teal boxes, stands one narrow panel of deep "
     "aubergine smoked glass with a thin sand-gold hairline and softly round corners, from just above the yellow box down "
     "to the bottom of the screen's playfield, a little wider than them: a slim sheet. At its top the yellow box is a "
     "small drop-down button: the word COLOUR in cream capitals and a small down chevron. Under it the ten teal boxes are "
     "ten paints, two across and five down, each a small tile filled edge to edge by a glossy lacquer swatch with nothing "
     "written on it: white (a small green tick on it: it is on the car), pearl white, sand, orange, gold, black, deep "
     "green, red, night blue, violet. The orange one is the picked one (a cream edge). Under the last pair, a small down "
     "chevron in cream. Along the bottom of the screen, to the right of image 1's REV block: the white box holds the "
     "picked paint and nothing else, with no box of its own behind it: the name SODIUM ORANGE in cream capitals with a "
     "gold coin and 6,000 under it; and the orange box beside it is the one action button, a leaning block like REV, "
     "sunset orange with dark lettering: BUY." + ORANGE_CAR + CLEAN),
    ("h_sorted_rail", "H, a sorted rail: the left as five rows that say what is fitted, MY CARS over them; the sheet nine priced swatches",
     "'Sorted rail'. At the screen's LEFT, the six violet boxes are six wide low rows one under another, each dark "
     "aubergine glass. The top one is MY CARS: a key icon at its left and the words MY CARS. The five under it are the "
     "car's five groups, each with a simple line icon at its left, its name in cream capitals, and at its right end a "
     "small round picture of what the car has there now: PAINT (a paint drop; a white lacquer dot), WHEELS (a wheel; a "
     "grey alloy wheel), LIGHTS (a headlamp; a pale lamp), EXTRAS (a windscreen strip; a dark strip), EXHAUST (an exhaust "
     "tip; a chrome tip). PAINT is the picked one: a cream row with dark icon and lettering. The rows stand free on the "
     "room: there is no panel behind them." + SHEET + SWITCH + " Under the switch " + NINE + BUY_SHEET + ORANGE_CAR + CLEAN),
]

# What the first run got wrong, said outright (see the docstring). The BACK block of image 1 is the ruler: it is as
# wide as the present rail.
RETAKE = {
    "a_tidied": " The swatches carry NO words at all: no colour's name is written on or under any swatch.",
    "c_one_column": (" COUNT THEM: the left has exactly SIX tiles and they stand in ONE single column, one under another, never "
                     "two across; there is no seventh tile and nothing named VISOR. Each is a small square, less than half as "
                     "wide as image 1's BACK block."),
    "d_two_levels": (" SIZE: every tile in both columns at the left is NARROW: half as wide as image 1's BACK block, so the two "
                     "columns together are exactly as wide as that BACK block and no wider. Each tile is an icon ABOVE a small "
                     "word, never an icon beside a word."),
    "e_groups_folded": (" SIZE: the six tiles at the left are NARROW and tall: each is only half as wide as image 1's BACK "
                        "block, so the two columns together are exactly as wide as that BACK block and no wider, and stand "
                        "well clear of the car's turntable."),
    "f_groups_open": (" SIZE: the six tiles at the left are NARROW and tall: each is only half as wide as image 1's BACK "
                      "block, so the two columns together are exactly as wide as that BACK block and no wider, and stand "
                      "well clear of the car's turntable."),
    "h_sorted_rail": (" SIZE: the six rows at the left are SHORT: each is exactly as wide as image 1's BACK block and no "
                      "wider, ending well before the car's turntable."),
}


def main() -> None:
    guides = ROOT / OUT / "guides"
    guides.mkdir(parents=True, exist_ok=True)
    layouts = guides / "layouts.json"
    layouts.write_text(json.dumps(LAYOUTS, indent=1) + "\n")
    done = subprocess.run(
        ["swift", str(ROOT / "tools/concepts/leftcol_guides.swift"), str(ROOT / CAPTURE), "-", str(layouts), str(guides)],
        check=True, capture_output=True, text=True,
    )
    print(done.stdout.strip())
    assert [key for key, _, _ in JOBS] == list(LAYOUTS), "a job without its layout, or the other way round"
    folder = OUT + "guides/"
    jobs = [{
        "name": "garage11_" + key,
        "out": OUT + "garage11_" + key + ".png",
        "refs": [folder + "base.jpg", folder + "guide_" + key + ".jpg"],
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt + RETAKE.get(key, ""),
    } for key, what, prompt in JOBS]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "21:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "garage11_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
