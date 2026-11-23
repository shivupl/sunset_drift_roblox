#!/usr/bin/env python3
"""Writes tools/concepts/tiles_jobs.json: the left column's two square tiles, eight ways.

The owner, 2026-11-22, of the second left-column round (make_leftcol2_jobs.py),
pointing at F, two small square tiles stacked under Roblox's round button:
"make more of this square tiles variations".

So the layout no longer changes: two square tiles, STORE over GARAGE, at the
left edge, 52 px each as in F (two takes a little smaller, since those drop a
part). What changes is the tile itself: how it is filled, where its colour
sits, its corners, whether it carries its word.

As in the round before, every tile is given its box in the game's pixels and
leftcol_guides.swift paints the boxes on a capture of the game as built. Two
things are new:
- The four tools are no longer the model's to draw. F's own picture had a
  fourth tool the game does not have, and three of four round-tool pictures
  miscounted. The base picture now carries the tools as the game's "sizes"
  look draws them (near-black discs: settings, camera, drift, and EXIT as a
  cross), from the game's own icon sheets, and the model adds two tiles only.
- Image 3 is a close-up of F's two tiles, for the family (size, the drawing
  of the icons, the lettering). It is the tiles alone, enlarged: the whole
  picture would have brought its fourth tool with it.

First run, 2026-11-22: the tools held in all eight and six tiles kept their
boxes; A and B came out half as big again and further left, and were drawn
once more with the SMALL sentence.

    python3 tools/concepts/make_tiles_jobs.py     (also draws the guides: needs swift and ffmpeg)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/tiles_jobs.json
"""
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/tiles/"
GUIDES = OUT + "guides/"
EMU = "assets/generated/ui/refs/current/emu/"
CAPTURE = EMU + "hud_drive_clean_1122.jpg"
TOP_ROW = EMU + "owner_top_row.png"
TOP_ICONS = "art/topbar/out/topbar_icons.png"
ROW_ICONS = "assets/generated/ui/toprow/final/row_icons.png"
LIKED = "assets/generated/ui/screens/leftcol2/leftcol2_f_square_tiles.png"
# F's two tiles in that picture (1584 x 672), with a little air round them.
LIKED_CROP = "150:230:168:92"
WHY = ("Square tile variations for the left column (the owner, 2026-11-22, of leftcol2's F: 'make more of this square "
       "tiles variations')")

# The column's corner and the top row's start, in the phone screen's pixels
# (make_leftcol2_jobs.py has where these come from).
X0, Y0 = 74, 64
ROW_X, ROW_Y = 272, 16
GAP = 6

# The tools as the "sizes" look has them: 36 px discs, 4 apart, EXIT after a
# wider gap. Cells: topbar_icons.png settings 4, view 2, reset (the drift
# switch's arrow) 1; row_icons.png's cross 2.
BASE = [
    {"kind": "icon", "sheet": "top", "cell": 4, "x": ROW_X, "y": ROW_Y, "w": 36, "h": 36},
    {"kind": "icon", "sheet": "top", "cell": 2, "x": ROW_X + 40, "y": ROW_Y, "w": 36, "h": 36},
    {"kind": "icon", "sheet": "top", "cell": 1, "x": ROW_X + 80, "y": ROW_Y, "w": 36, "h": 36},
    {"kind": "icon", "sheet": "row", "cell": 2, "x": ROW_X + 129, "y": ROW_Y, "w": 36, "h": 36},
]


def stack(w: int, h: int) -> list:
    return [
        {"kind": "store", "x": X0, "y": Y0, "w": w, "h": h},
        {"kind": "garage", "x": X0, "y": Y0 + h + GAP, "w": w, "h": h},
    ]


LAYOUTS = {
    "_base": BASE,
    "a_clean": stack(52, 52),
    "b_painted": stack(52, 52),
    "c_foot_line": stack(52, 52),
    "d_label_band": stack(52, 52),
    "e_cut_corner": stack(52, 52),
    "f_sunset_fade": stack(52, 52),
    # No word: the tile can be the size of Roblox's own button.
    "g_icon_only": stack(46, 46),
    # The word stands under its tile: a 44 px tile and a line of lettering.
    "h_word_under": stack(48, 56),
}

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it).

IMAGE 1 is the game's real driving screen as it is today. REPRODUCE IMAGE 1 EXACTLY. Same framing and camera; the same white sedan at the same size in the same place; the same road, sky, palms and street lamps; and every control it shows, each at the same size and in the same place: at the top left Roblox's own controls (a round near-black button with a tilted white square, then a near-black pill of three white line icons) and right of them the game's four small round near-black buttons (a gear, a camera, a circular arrow, a cross); the dark score block with 12,480 and x3 in the top middle; the cash chip with its gold coin and 2,000,000 at the top right; the round speedometer with 0 KM/H; the handbrake mark; the two pedals at the bottom right; the two steering arrows at the bottom left. All of these are FINISHED: copy them unchanged. Do not zoom in, crop, re-frame, move, enlarge, shrink, restyle, recolour or redraw any of them, and add no other button to the top row.

THE ONLY CHANGE: you ADD exactly TWO small buttons at the left edge, directly under Roblox's round button: STORE, and under it GARAGE. Two, no more: neither is drawn twice.

IMAGE 2 is a SIZE GUIDE: it is image 1 with two flat coloured boxes painted on it. The flat ORANGE box is exactly where STORE goes and exactly how big it is; the flat VIOLET box under it is GARAGE. Draw each finished button so it fills its box and no more: the same place, the same width, the same height. They are SMALL on purpose, about as wide as Roblox's round button above them: never bigger than their boxes. The flat boxes themselves must not be in your picture: no flat orange or flat violet rectangle remains.

IMAGE 3 is a close-up, enlarged, of two tiles the game's owner liked: a small square STORE tile with a shopping bag above its word, and a small square GARAGE tile with a small car seen from the side above its word. Your two buttons are of that family: as small as the guide's boxes, with the same simple flat icons (a shopping bag for STORE, a small car seen from the side for GARAGE) and the same heavy condensed italic capitals. How the tile is filled, edged and lettered is what changes, as THE DESIGN below says: follow THE DESIGN where it differs from image 3.

THE FINISH: one family with the cash chip in image 1: deep aubergine smoked glass, thin sand-gold hairlines, warm cream lettering, and warm sunset colour used with restraint: STORE is the warm one (sunset orange), GARAGE the cool one (violet). Clean and simple, hand-made and friendly. The two are SEPARATE shapes with clear air between them. Not dressed up as objects: no metal, no chrome, no bolts, no road signs. No effects: no sparkles, no particles, no lens flares, no neon, no halo shadows.

RULES: draw the design described under THE DESIGN below and only it; the only words you add are the ones THE DESIGN names, each once, spelled as given and readable; no small descriptive text, taglines, hints or captions; no Arabic text; no real car makes, badges or logos; nothing may overlap anything else or be cut by the screen's edge. Never write colour names, colour codes, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

WORDS = " Each tile has its icon above its word: the words are STORE and GARAGE."
# For the takes whose first picture drew the tiles half as big again and further left (A and B).
SMALL = (" SIZE: each tile is barely wider than Roblox's round button and stands directly UNDER that button, its left edge in "
         "line with the button's left edge, exactly on the guide's boxes; both tiles end above the middle of the screen.")

JOBS = [
    ("a_clean", "A, the liked tiles tidied: dark glass, an outline in each one's colour, a coloured icon over a cream word",
     "'Clean'. The tiles of image 3, drawn cleanly: two square tiles with softly round corners of deep aubergine glass. "
     "STORE has a thin sunset orange outline and an orange bag; GARAGE a thin violet outline and a violet car. No glow "
     "outside the tiles; inside each, the faintest warmth of its colour at the foot. The words are cream." + WORDS + SMALL),
    ("b_painted", "B, painted tiles: STORE orange going to rose, GARAGE rose going to violet, cream icon and word",
     "'Painted'. Two square tiles with softly round corners, painted and matte, not dark: STORE is warm sunset orange at "
     "its top going to rose at its foot, GARAGE rose at its top going to violet at its foot. Icons and words are warm "
     "cream. A thin sand-gold hairline round each. No outline in colour, no glow." + WORDS + SMALL),
    ("c_foot_line", "C, dark tiles with no outline, a short line of colour along each one's foot",
     "'Foot line'. Two square tiles with softly round corners of deep aubergine smoked glass exactly like the cash chip, "
     "with no coloured outline at all. The only colour is a short thick line along the inside of each tile's foot: "
     "sunset orange in STORE, violet in GARAGE. Icons and words are warm cream. Calm and quiet." + WORDS),
    ("d_label_band", "D, the word on a band of colour across each tile's foot, the icon large above it",
     "'Label band'. Two square tiles with softly round corners of deep aubergine glass with a thin sand-gold hairline. "
     "The lower third of each tile is a solid band of its colour, edge to edge, carrying the word in dark aubergine "
     "lettering: a sunset orange band with STORE, a violet band with GARAGE. Above the band, on the dark glass, the icon "
     "is large and warm cream." + WORDS),
    ("e_cut_corner", "E, tiles with one corner cut off at the game's lean",
     "'Cut corner'. Two square tiles of deep aubergine glass whose TOP RIGHT corner is cut off at a slant, a small "
     "straight diagonal cut, while the other three corners are softly round: a small nod to the leaning cash chip, in a "
     "tile that itself stands straight. STORE has a thin sunset orange outline that follows the cut and an orange bag; "
     "GARAGE a thin violet outline and a violet car. The words are cream." + WORDS),
    ("f_sunset_fade", "F, each tile a small dusk: its colour at the top fading down into dark glass",
     "'Sunset fade'. Two square tiles with softly round corners and a thin sand-gold hairline. Each is filled like a "
     "small dusk sky: its colour at the very top, fading smoothly down into deep aubergine by the middle, dark at the "
     "foot. STORE fades from sunset orange, GARAGE from violet. The icon sits in the coloured upper part in warm cream; "
     "the word sits on the dark lower part in warm cream." + WORDS),
    ("g_icon_only", "G, icon only: smaller tiles the size of Roblox's button, no words",
     "'Icon only'. Two square tiles with softly round corners, each exactly the size of Roblox's round button above "
     "them, of deep aubergine glass with a thin outline in its colour (sunset orange, violet). Each holds ONE large icon "
     "that fills most of the tile: an orange shopping bag in the first, a violet car seen from the side in the second. "
     "There are NO words on or near these two tiles: add no word at all."),
    ("h_word_under", "H, app-icon tiles: a small painted tile with its word standing bare under it",
     "'Word under'. Each button is a small square tile with generously round corners, like an app's icon, with its word "
     "standing bare directly under it, small, in warm cream, with no box behind the word; tile and word together fill "
     "the guide's box. STORE's tile is painted warm sunset orange going to rose with a cream bag; GARAGE's rose going to "
     "violet with a cream car. The words are STORE and GARAGE."),
]


def main() -> None:
    guides = ROOT / GUIDES
    guides.mkdir(parents=True, exist_ok=True)
    layouts = guides / "layouts.json"
    layouts.write_text(json.dumps(LAYOUTS, indent=1) + "\n")
    done = subprocess.run(
        ["swift", str(ROOT / "tools/concepts/leftcol_guides.swift"), str(ROOT / CAPTURE), str(ROOT / TOP_ROW),
         str(layouts), str(guides), str(ROOT / TOP_ICONS), str(ROOT / ROW_ICONS)],
        check=True, capture_output=True, text=True,
    )
    print(done.stdout.strip())
    # F's two tiles alone, three times their size.
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", "-i", str(ROOT / LIKED), "-vf", f"crop={LIKED_CROP},scale=iw*3:ih*3:flags=lanczos",
         str(guides / "liked_tiles.png")],
        check=True,
    )
    assert [key for key, _, _ in JOBS] == [key for key in LAYOUTS if key != "_base"], "a job without its layout"
    jobs = [{
        "name": "tiles_" + key,
        "out": OUT + "tiles_" + key + ".png",
        "refs": [GUIDES + "base.jpg", GUIDES + "guide_" + key + ".jpg", GUIDES + "liked_tiles.png"],
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in JOBS]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "21:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "tiles_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
