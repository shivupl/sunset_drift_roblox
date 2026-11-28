#!/usr/bin/env python3
"""Writes tools/concepts/garage10_jobs.json: the phone's garage sorted into groups that open and shut.

The owner, 2026-11-27, of the garage9 round: "need better more sorted -
expandable options for mobile - fresh".

My reading: the sixteen layouts so far (garage8, garage9) moved the same flat
list about: seven parts in a row or a rail, three sub-tabs somewhere near. The
garage really holds eleven kinds of thing (CosmeticsConfig's categories and
the plates), and nothing sorts them. So this round sorts them first, into five
groups, and makes every group something that opens and shuts:

  PAINT    colour (26 items), finish (5), tint (4)
  WHEELS   rims (12), tyres (10)
  LIGHTS   head (7), tail (4)
  EXTRAS   sun strips (9), plates
  EXHAUST  tips (6), flames (4)

MY CARS is not a part of the car: it leaves the list (the car's name block in
the top row is the way to it), except in design 1, which keeps it as a tile.

Four designs, each drawn twice, shut and open, since a thing that expands has
to be seen both ways:
  1  side tiles at the right edge; a tile opens a tray beside the column
  2  a spec sheet of the car: five rows, each saying what is fitted; a row
     unfolds into its options and the other four tuck into a row of icons
  3  one menu of everything, sorted in five columns; pick an option and it
     folds down to a strip with a block that brings the menu back
  4  two drop-downs under the top row (group, then option) over one strip

The method is garage8's (make_garage8_jobs.py): each layout in the playfield's
pixels, painted as flat boxes on a capture of the garage with its panels
hidden. The guide's colours mean, here: violet a GROUP, yellow an OPTION
inside a group, teal an item, white the picked item's name and price, orange
the action.

    python3 tools/concepts/make_garage10_jobs.py     (also draws the guides: needs swift)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/garage10_jobs.json
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from make_garage8_jobs import BASES, ROOT, box, run  # noqa: E402
from make_garage8_jobs import STYLE as STYLE8  # noqa: E402

OUT = "assets/generated/ui/screens/garage10/"
WHY = ("Garage layouts for a phone, sorted into groups that open and shut (the owner, 2026-11-27, of the garage9 round: "
       "'need better more sorted - expandable options for mobile - fresh')")


def swap(text: str, old: str, new: str) -> str:
    assert text.count(old) == 1, old
    return text.replace(old, new)


# garage8's style with the guide's legend reworded for groups and options.
STYLE = swap(STYLE8, "- flat VIOLET: a CATEGORY (a part of the car to change);",
             "- flat VIOLET: a GROUP (a sorted group of the car's parts), or a control that names one;")
STYLE = swap(STYLE, "- flat YELLOW: a SUB-TAB;", "- flat YELLOW: an OPTION inside a group (one kind of part);")
STYLE = swap(STYLE, "Outside the boxes nothing is added: no extra panel, bar, label or button, and the rest of the room and the car stay clear.",
             "Outside the boxes nothing is added but the one plain panel THE DESIGN names behind them, if it names one: no other "
             "panel, bar, label or button, and the rest of the room and the car stay clear.")

# The strip, the name and the action of the two designs that end in a strip.
INFO = box("info", 571, 205, 154, 44)
ACTION = box("action", 571, 257, 154, 68)
COLUMN_X = [8 + i * 145 for i in range(5)]
# How many options each of the menu's five columns lists: PAINT 3, the rest 2.
MENU_ROWS = [3, 2, 2, 2, 2]

LAYOUTS = {
    "1a_tiles_shut": ("left", run("cat", 6, 677, 8, 48, 48, 6, down=True)),
    "1b_tiles_open": ("left", run("cat", 6, 677, 8, 48, 48, 6, down=True) + [box("sub", 438, 16, 225, 40)]
                      + run("item", 4, 438, 62, 52, 44, 5.67) + run("item", 4, 438, 112, 52, 44, 5.67)
                      + [box("sub", 438, 164, 225, 40), box("sub", 438, 210, 225, 40), box("action", 438, 270, 225, 48)]),
    "2a_sheet_folded": ("left", run("cat", 5, 476, 8, 249, 56, 6, down=True)),
    "2b_sheet_unfolded": ("left", [box("cat", 476, 8, 249, 40)] + run("sub", 3, 476, 52, 79, 40, 4)
                          + run("item", 4, 476, 98, 58, 48, 5.67) + run("item", 4, 476, 152, 58, 48, 5.67)
                          + [box("action", 476, 208, 249, 48)] + run("cat", 4, 476, 281, 58, 44, 5.67)),
    "3a_menu_open": ("high", [box("cat", x, 159, 139, 28) for x in COLUMN_X]
                     + [box("sub", x, 193 + r * 44, 139, 40) for x, n in zip(COLUMN_X, MENU_ROWS) for r in range(n)]),
    "3b_menu_folded": ("high", [box("cat", 8, 265, 150, 60)] + run("item", 6, 166, 249, 62, 76, 4) + [INFO, ACTION]),
    "4a_drops_shut": ("high", [box("cat", 8, 6, 100, 38), box("sub", 112, 6, 124, 38)] + run("item", 7, 8, 249, 70, 76, 6)
                      + [box("info", 561, 205, 164, 44), box("action", 561, 257, 164, 68)]),
    "4b_drops_open": ("high", [box("cat", 8, 6, 100, 38), box("sub", 112, 6, 124, 38)] + run("cat", 5, 8, 48, 130, 38, 2, down=True)
                      + run("item", 7, 8, 249, 70, 76, 6) + [box("info", 561, 205, 164, 44), box("action", 561, 257, 164, 68)]),
}

FITTED = ("PAINT: a white lacquer dot; WHEELS: a small grey alloy wheel; LIGHTS: a small pale lamp; EXTRAS: a small dark "
          "windscreen strip; EXHAUST: a small chrome tip")
ORANGE_CAR = " THE CAR IS NOW PAINTED SODIUM ORANGE, a warm solid orange."
WHITE_CAR = " Nothing has been tapped yet: the car keeps the white paint of image 1, and there is NO orange button on this screen."
NAME = (" The white box holds the picked paint and nothing else, with no box of its own behind it: the name SODIUM ORANGE in cream "
        "capitals with a gold coin and 6,000 beside it.")
BUY = " The orange box is the one action button, plain, sunset orange with dark lettering: BUY."
CLEAN = (" NOTHING OF THE GUIDE'S COLOURS IS LEFT: every tile, row and button is deep aubergine smoked glass with a thin sand-gold "
         "hairline (or cream where picked, or the one orange button); no teal, no yellow, no violet, no white box anywhere.")
SWATCHES8 = ("eight paints, four across and two down, each a small tile filled edge to edge by a glossy lacquer swatch with nothing "
             "written on it: white (a small green tick on it: it is on the car), pearl white, sand, orange, gold, black, deep "
             "green, red. The orange one is the picked one (a cream edge).")
STRIP = ("each a tile of dark glass filled by a glossy lacquer swatch with its price under it: Factory (white, a small green tick "
         "instead of a price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000")

JOBS = [
    ("1a_tiles_shut", "1, shut: six small tiles down the right edge and nothing else, the car has the whole screen",
     "'Side tiles, shut'. The whole garage is six small square tiles in one column down the screen's RIGHT edge (the six "
     "violet boxes), and nothing else: no panel, no strip, no button. Each tile is dark aubergine glass with a simple line "
     "icon above a small word, from the top: MY CARS (a key), PAINT (a paint drop), WHEELS (a wheel), LIGHTS (a headlamp), "
     "EXTRAS (a windscreen strip), EXHAUST (an exhaust tip). None is picked: all six are the same dark glass." + WHITE_CAR
     + CLEAN),
    ("1b_tiles_open", "1, open: PAINT's tile has opened a tray beside the column; COLOUR is open in it, FINISH and TINT are folded rows",
     "'Side tiles, open'. The same column of six small tiles down the right edge (the six violet boxes): MY CARS (a key), "
     "PAINT (a paint drop), WHEELS (a wheel), LIGHTS (a headlamp), EXTRAS (a windscreen strip), EXHAUST (an exhaust tip), "
     "each a line icon above a small word. The player tapped PAINT: its tile is now cream with dark lettering, and a TRAY "
     "has opened beside it: one plain panel of deep aubergine smoked glass standing directly left of the column, touching "
     "it, from the top of the boxes to the bottom, a little wider than the yellow, teal and orange boxes it holds. Inside "
     "the tray, from the top: the first yellow box is an OPEN row: the word COLOUR in cream capitals at its left and a "
     "small down chevron at its right end. Under it the eight teal boxes are its contents: " + SWATCHES8 + " Under them "
     "the second yellow box is a FOLDED row: the word FINISH at its left, and at its right end a small glossy grey sphere "
     "and a small right chevron. The third yellow box is a folded row the same: TINT, a small dark car window, a right "
     "chevron. At the tray's foot the orange box is the one action button, sunset orange with dark lettering: BUY, a small "
     "coin and 6,000." + ORANGE_CAR + CLEAN),
    ("2a_sheet_folded", "2, folded: a spec sheet of the car, five rows, each showing what is fitted there now",
     "'Spec sheet, folded'. One plain panel of deep aubergine smoked glass at the right of the screen, from the top of the "
     "boxes to the bottom, a little wider than them: the car's spec sheet. It holds five wide rows one under another (the "
     "five violet boxes), with a thin sand-gold line between them. Each row has a simple line icon at its left, then the "
     "group's name in large cream capitals, and at its right end a small round picture of what the car has there now "
     "followed by a small right chevron. From the top: PAINT (a paint drop), WHEELS (a wheel), LIGHTS (a headlamp), EXTRAS "
     "(a windscreen strip), EXHAUST (an exhaust tip). What is fitted, at each row's right end: " + FITTED + ". No row is "
     "picked: all five are the same dark glass." + WHITE_CAR + CLEAN),
    ("2b_sheet_unfolded", "2, unfolded: PAINT has unfolded to fill the sheet; the other four groups tuck into a row of icons at its foot",
     "'Spec sheet, unfolded'. The same panel of deep aubergine smoked glass at the right, from the top of the boxes to the "
     "bottom, a little wider than them. The player tapped PAINT and it has unfolded to fill the sheet. At the top, the wide "
     "violet box is a cream block with a paint drop icon, the word PAINT in dark capitals and a small down chevron at its "
     "right end. Under it the three yellow boxes are PAINT's three options as a three-part switch: COLOUR (picked: cream), "
     "FINISH and TINT (dark glass). Under them the eight teal boxes are " + SWATCHES8 + " Under them the orange box is the "
     "one action button, sunset orange with dark lettering: BUY, a small coin and 6,000. Then a thin sand-gold line, and "
     "at the sheet's foot the four small violet boxes are the other four groups tucked away as four small square tiles of "
     "dark glass, an icon each and no word: a wheel, a headlamp, a windscreen strip, an exhaust tip." + ORANGE_CAR + CLEAN),
    ("3a_menu_open", "3, open: one menu of everything, sorted in five columns, each option showing what is fitted",
     "'One menu, open'. A sheet of deep aubergine smoked glass lies across the bottom of the screen, edge to edge, from "
     "just above the row of violet boxes down to the screen's bottom edge; the car stands clear above it. On the sheet "
     "everything the garage can change is sorted in FIVE COLUMNS. The five violet boxes are the five column headings, not "
     "buttons: each a small line icon and the group's name in cream capitals with a thin sand-gold line under it and no "
     "box round it: PAINT (a paint drop), WHEELS (a wheel), LIGHTS (a headlamp), EXTRAS (a windscreen strip), EXHAUST (an "
     "exhaust tip). Under each heading the yellow boxes are that group's options, one row each: a row of dark glass with "
     "the option's name at its left and a small round picture of what is fitted at its right end. Under PAINT, three "
     "rows: COLOUR (a white lacquer dot), FINISH (a glossy grey sphere), TINT (a dark car window). Under WHEELS, two: RIMS "
     "(a grey alloy wheel), TYRES (a black tyre). Under LIGHTS, two: HEAD (a pale headlamp), TAIL (a red tail lamp). Under "
     "EXTRAS, two: SUN STRIPS (a dark strip), PLATES (a tiny blank cream plate). Under EXHAUST, two: TIPS (a chrome tip), "
     "FLAMES (a small orange flame). No row is picked." + WHITE_CAR + CLEAN),
    ("3b_menu_folded", "3, folded: the menu has folded down to one strip of paints; a block at its near end says where you are and brings the menu back",
     "'One menu, folded'. The player picked COLOUR in the menu, and the menu has folded away to ONE row along the bottom. "
     "The violet box at the row's left end says where the player is and brings the menu back: a cream block with a small "
     "up chevron at its left, the small word PAINT above the large word COLOUR, in dark capitals. The six teal boxes are "
     "six paints, " + STRIP + ". The player has tapped SODIUM ORANGE: its tile has a cream edge. There are NO tabs and no "
     "other row anywhere." + ORANGE_CAR + NAME + BUY + CLEAN),
    ("4a_drops_shut", "4, shut: two drop-downs under the top row say group and option; one strip of paints along the bottom",
     "'Two drop-downs, shut'. Just under the top row, at the left, two small drop-down buttons side by side say what is "
     "being changed: the violet box is a dark glass button with a paint drop icon, the word PAINT and a small down chevron; "
     "the yellow box beside it is a cream button with the word COLOUR and a small down chevron. Along the bottom, the "
     "seven teal boxes are seven paints, each a tile of dark glass filled by a glossy lacquer swatch with its price under "
     "it: Factory (white, a small green tick instead of a price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange "
     "6,000, Dune Gold 10,000, Asphalt Black 4,000, Gantry Green 6,000. The player has tapped SODIUM ORANGE: its tile has "
     "a cream edge." + ORANGE_CAR + NAME + BUY + CLEAN),
    ("4b_drops_open", "4, open: the first drop-down is open, listing the five groups sorted, each with what is fitted",
     "'Two drop-downs, open'. Just under the top row, at the left, two small drop-down buttons side by side: the first "
     "violet box, at the top, is a cream button with a paint drop icon, the word PAINT and a small UP chevron (it is "
     "open); the yellow box beside it is a dark glass button with the word COLOUR and a small down chevron. The first "
     "button's list hangs open directly under it: the five violet boxes one under another are five rows of one plain "
     "panel of deep aubergine smoked glass, each row a line icon, the group's name in cream capitals and at its right end "
     "a small round picture of what is fitted: PAINT (a paint drop; a white lacquer dot; this row is the picked one, with "
     "a small cream tick), WHEELS (a wheel; a grey alloy), LIGHTS (a headlamp; a pale lamp), EXTRAS (a windscreen strip; a "
     "dark strip), EXHAUST (an exhaust tip; a chrome tip). Along the bottom, the seven teal boxes are seven paints, each "
     "a tile of dark glass filled by a glossy lacquer swatch with its price under it: Factory (white, a small green tick "
     "instead of a price), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black "
     "4,000, Gantry Green 6,000. The Sodium Orange tile has a cream edge." + ORANGE_CAR + NAME + BUY + CLEAN),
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
        "name": "garage10_" + key,
        "out": OUT + "garage10_" + key + ".png",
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
    path = ROOT / "tools" / "concepts" / "garage10_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
