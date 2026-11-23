#!/usr/bin/env python3
"""Writes tools/concepts/gradtiles_jobs.json: the two square tiles painted as gradients, eight ways.

The owner, 2026-11-22, of the square-tile round (make_tiles_jobs.py): "do more
in the gradiant type style". My reading: the painted tiles of that round (B,
STORE orange going to rose and GARAGE rose going to violet, and H, the same
paint as app icons), not the dark glass ones.

The layout and the method are that round's: two 52 px tiles stacked under
Roblox's round button, each given its box on a capture of the game as built,
the game's own round tools already in the picture, the model adding the two
tiles only. Image 3 is a close-up of that round's B. What changes here is the
gradient: its direction, its colours, whether it runs through both tiles, and
what shares the tile with it.

First run, 2026-11-22: all eight kept the tools; A, B, E and H were right and
C a little big. D came out as A (no dark foot), G as A (the two hues not kept
apart) and F half as big again: image 3 held them to itself. Those three were
drawn again without image 3, the family told in words (TOLD, STYLE_TOLD).

    python3 tools/concepts/make_gradtiles_jobs.py     (also draws the guides: needs swift and ffmpeg)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/gradtiles_jobs.json
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from make_tiles_jobs import BASE, CAPTURE, LIKED_CROP, ROOT, ROW_ICONS, TOP_ICONS, TOP_ROW, stack  # noqa: E402

OUT = "assets/generated/ui/screens/gradtiles/"
GUIDES = OUT + "guides/"
# The painted take of the round before; its tiles stand where F's did.
LIKED = "assets/generated/ui/screens/tiles/tiles_b_painted.png"
WHY = ("Gradient tile variations for the left column (the owner, 2026-11-22, of the square-tile round: 'do more in the "
       "gradiant type style')")

LAYOUTS = {
    "_base": BASE,
    "a_clean": stack(52, 52),
    "b_diagonal": stack(52, 52),
    "c_one_sunset": stack(52, 52),
    "d_dark_foot": stack(52, 52),
    "e_ring": stack(52, 52),
    "f_bands": stack(52, 52),
    "g_own_hues": stack(52, 52),
    # No word: the tile can be the size of Roblox's own button.
    "h_icon_only": stack(46, 46),
}

# Colours are named, never written as codes: the model prints codes it is given.
TEMPLATE = """Output: one in-game screenshot of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it).

IMAGE 1 is the game's real driving screen as it is today. REPRODUCE IMAGE 1 EXACTLY. Same framing and camera; the same white sedan at the same size in the same place; the same road, sky, palms and street lamps; and every control it shows, each at the same size and in the same place: at the top left Roblox's own controls (a round near-black button with a tilted white square, then a near-black pill of three white line icons) and right of them the game's four small round near-black buttons (a gear, a camera, a circular arrow, a cross); the dark score block with 12,480 and x3 in the top middle; the cash chip with its gold coin and 2,000,000 at the top right; the round speedometer with 0 KM/H; the handbrake mark; the two pedals at the bottom right; the two steering arrows at the bottom left. All of these are FINISHED: copy them unchanged. Do not zoom in, crop, re-frame, move, enlarge, shrink, restyle, recolour or redraw any of them, and add no other button to the top row.

THE ONLY CHANGE: you ADD exactly TWO small buttons at the left edge, directly under Roblox's round button: STORE, and under it GARAGE. Two, no more: neither is drawn twice.

IMAGE 2 is a SIZE GUIDE: it is image 1 with two flat coloured boxes painted on it. The flat ORANGE box is exactly where STORE goes and exactly how big it is; the flat VIOLET box under it is GARAGE. Draw each finished button so it fills its box and no more: the same place, the same width, the same height. They are SMALL on purpose: each is barely wider than Roblox's round button and stands directly UNDER that button, its left edge in line with the button's left edge; both end above the middle of the screen. Never bigger than their boxes. The flat boxes themselves must not be in your picture: no flat orange or flat violet rectangle remains.

@FAMILY@

THE FINISH: the sunset's own colours and no others: sand gold, sunset orange, rose, violet, deep indigo, with the game's deep aubergine as the dark. STORE is the warm tile, GARAGE the cool one. Matte paint, smooth gradients, crisp edges. Clean and simple, hand-made and friendly. The two are SEPARATE shapes with clear air between them. Not dressed up as objects: no metal, no chrome, no bolts, no road signs. No effects: no sparkles, no particles, no lens flares, no neon, no glow round the tiles, no halo shadows.

RULES: draw the design described under THE DESIGN below and only it; the only words you add are the ones THE DESIGN names, each once, spelled as given and readable; no small descriptive text, taglines, hints or captions; no Arabic text; no real car makes, badges or logos; nothing may overlap anything else or be cut by the screen's edge. Never write colour names, colour codes, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

FAMILY_SEEN = """IMAGE 3 is a close-up, enlarged, of two tiles the game's owner liked: a small square STORE tile painted as a gradient of sunset orange going to rose, with a cream shopping bag above its word, and a small square GARAGE tile painted rose going to violet, with a cream car seen from the side above its word. Your two buttons are of that family: as small as the guide's boxes, softly round corners, painted as smooth matte GRADIENTS of the sunset's colours, with the same simple flat icons (a shopping bag for STORE, a small car seen from the side for GARAGE) and the same heavy condensed italic capitals. How the gradient runs and what shares the tile with it is what changes, as THE DESIGN below says: follow THE DESIGN where it differs from image 3."""

# For the takes that image 3 held too close to itself (D lost its dark foot, G its two hues, F its size):
# the same family in words, no picture of it.
FAMILY_TOLD = """THE TWO BUTTONS are small square tiles with softly round corners, painted as smooth matte GRADIENTS of the sunset's colours, each with one simple flat icon (a shopping bag for STORE, a small car seen from the side for GARAGE) and lettering in the game's heavy condensed italic capitals. How the gradient runs and what shares the tile with it is described under THE DESIGN: follow it exactly, it is what makes this version different."""

STYLE = TEMPLATE.replace("@FAMILY@", FAMILY_SEEN)
STYLE_TOLD = TEMPLATE.replace("@FAMILY@", FAMILY_TOLD)
TOLD = {"d_dark_foot", "f_bands", "g_own_hues"}

WORDS = " Each tile has its icon above its word, both in warm cream: the words are STORE and GARAGE."

JOBS = [
    ("a_clean", "A, the liked painted tiles tidied: top to bottom, a sand-gold hairline",
     "'Clean'. The tiles of image 3, drawn cleanly. Each gradient runs straight down: STORE from sunset orange at its top "
     "to rose at its foot, GARAGE from rose at its top to violet at its foot. A thin sand-gold hairline round each." + WORDS),
    ("b_diagonal", "B, the gradient on the diagonal, brighter, no hairline",
     "'Diagonal'. Each gradient runs corner to corner, from the top left to the bottom right, and is a little brighter "
     "than image 3: STORE from sand gold at its top left through sunset orange to rose at its bottom right; GARAGE from "
     "rose at its top left through violet to deep indigo at its bottom right. No outline or hairline at all: the paint "
     "goes to the edge." + WORDS),
    ("c_one_sunset", "C, one sunset through both tiles: gold at the top of STORE to indigo at the foot of GARAGE",
     "'One sunset'. The two tiles together are ONE sky, cut in two by the gap between them: the colour runs straight down "
     "without a jump, from sand gold at the very top of STORE, through sunset orange, to rose at STORE's foot; GARAGE "
     "carries on from that same rose at its top, through violet, to deep indigo at its foot. The colour at STORE's foot "
     "and at GARAGE's top is the same rose. A thin sand-gold hairline round each." + WORDS),
    ("d_dark_foot", "D, the gradient above, the word on a dark aubergine foot",
     "'Dark foot'. Each tile is in TWO PARTS, a painted top and a DARK foot. The upper two thirds of each tile is the gradient, holding the icon in warm cream: sunset orange "
     "going to rose in STORE, rose going to violet in GARAGE. The lower third of each tile is a solid band of deep "
     "aubergine, almost black, edge to edge, with a straight crisp line where it meets the gradient, carrying the word "
     "in warm cream. The gradient never reaches the foot of the tile. A thin sand-gold hairline round each tile. The "
     "words are STORE and GARAGE."),
    ("e_ring", "E, dark glass tiles with the gradient as a thick ring and in the icon",
     "'Ring'. The gradient is the tile's EDGE, not its fill. Each tile is deep aubergine smoked glass with a thick "
     "border painted as a gradient: STORE's border runs from sand gold at the top to sunset orange and rose at the "
     "foot, GARAGE's from rose at the top to violet and indigo at the foot. The icon inside is painted with the same "
     "gradient as its border. The word under the icon is warm cream. The words are STORE and GARAGE."),
    ("f_bands", "F, the gradient in flat bands, like a poster's sunset",
     "'Bands'. Each gradient is cut into four flat horizontal BANDS of equal height, like the sun in an old travel "
     "poster, each band one flat colour with a crisp edge: STORE's bands from the top are sand gold, sunset orange, "
     "deep orange and rose; GARAGE's are rose, orchid, violet and deep indigo. No outline. The tiles stay SMALL: "
     "exactly the guide's two boxes, each barely wider than Roblox's round button." + WORDS),
    ("g_own_hues", "G, two hues kept apart: STORE gold to orange, GARAGE violet to indigo",
     "'Own hues'. A YELLOW-GOLD tile and a BLUE-VIOLET tile. Each keeps to its own colour and they share none, so the two are told apart at a glance: STORE "
     "runs from sand gold at its top to deep sunset orange at its foot, with no rose or violet in it; GARAGE runs from "
     "violet at its top to deep indigo at its foot, with no orange or rose in it. A thin sand-gold hairline round each."
     + WORDS),
    ("h_icon_only", "H, icon only: smaller gradient tiles the size of Roblox's button, no words",
     "'Icon only'. Two square tiles with softly round corners, each exactly the size of Roblox's round button above "
     "them. STORE is painted sunset orange going to rose, GARAGE rose going to violet. Each holds ONE large warm cream "
     "icon that fills most of the tile: a shopping bag in the first, a car seen from the side in the second. There are "
     "NO words on or near these two tiles: add no word at all."),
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
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", "-i", str(ROOT / LIKED), "-vf", f"crop={LIKED_CROP},scale=iw*3:ih*3:flags=lanczos",
         str(guides / "liked_tiles.png")],
        check=True,
    )
    assert [key for key, _, _ in JOBS] == [key for key in LAYOUTS if key != "_base"], "a job without its layout"
    jobs = []
    for key, what, prompt in JOBS:
        job = {
            "name": "gradtiles_" + key,
            "out": OUT + "gradtiles_" + key + ".png",
            "refs": [GUIDES + "base.jpg", GUIDES + "guide_" + key + ".jpg"],
            "what": WHY + ": " + what,
            "prompt": "VERSION " + prompt,
        }
        if key in TOLD:
            job["style"] = STYLE_TOLD
        else:
            job["refs"].append(GUIDES + "liked_tiles.png")
        jobs.append(job)
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "21:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "gradtiles_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
