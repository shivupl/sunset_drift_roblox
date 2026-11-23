#!/usr/bin/env python3
"""Writes tools/concepts/leftcol2_jobs.json: the left column again, eight ways, at true size.

The owner, 2026-11-22, of the first left-column round (make_leftcol_jobs.py):
"cool now can you generate some more left column variations, be mindful of
size and whatnot tho".

What was wrong with the first round's sizes: each picture re-framed the screen
(a bigger car, the steering arrows drawn as two small chevrons higher up), so a
column could look modest in the picture and still be far too big for the game.
Its blocks came out near 160 x 55 px each on a 733 x 391 screen and its stacks
ran down to two thirds of the screen's height.

So this round is laid out in the game's own pixels first. LAYOUTS below gives
every button's box on the phone's screen; leftcol_guides.swift paints those
boxes on a capture of the game as built, and the model is asked to finish the
buttons inside them and to leave everything else as it is.

The room the column has (measured in the 733 x 391 emulator, 2026-11-22; y
from the screen's top, x from its left edge, the 59 px notch strip included):
  top        y 64   6 px under the top row (y 14 to 54), where the ROW chip is
  bottom     y 185  the two lean (natl) buttons, when they show, start at 193;
                    the steering arrows at 269
  left       x 74   in line with Roblox's round button
  a button   40 px tall or more (the top row's own height), never under that
Every layout here ends by y 174 and is at most 126 px wide.

The top row is laid out for the owner's phone, whose Roblox pill has three
icons: the game's row starts at x 272 there (213 in the safe area) and has
343 px of room.

First run, 2026-11-22: A, C and D held their boxes; B drew GARAGE twice, F, G
and H drew a fourth tool, and E's tiles came out half as big again as their
boxes. Those five were drawn again after the COUNT THEM paragraph and E's size
sentence were added (A, C and D are from the prompt without them): B and E
came right; F, G and H still miscounted or grew, and were drawn a third time
with the round tools drawn round in the guide and their own size sentences.

    python3 tools/concepts/make_leftcol2_jobs.py     (also draws the guides: needs swift)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/leftcol2_jobs.json
"""
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/leftcol2/"
GUIDES = OUT + "guides/"
EMU = "assets/generated/ui/refs/current/emu/"
CAPTURE = EMU + "hud_drive_clean_1122.jpg"
TOP_ROW = EMU + "owner_top_row.png"
WHY = ("Left column variations at true size (the owner, 2026-11-22, of the first left-column round: 'generate some more "
       "left column variations, be mindful of size and whatnot tho')")

# The column's corner and the top row's start, in the phone screen's pixels.
X0, Y0 = 74, 64
ROW_X, ROW_Y, ROW_H = 272, 14, 40


def lean_tools() -> list:
    """The row as built: three leaning chips and EXIT, 40 tall (TopBar's own widths)."""
    return [
        {"kind": "tool", "x": ROW_X, "y": ROW_Y, "w": 36, "h": ROW_H},
        {"kind": "tool", "x": ROW_X + 40, "y": ROW_Y, "w": 34, "h": ROW_H},
        {"kind": "tool", "x": ROW_X + 78, "y": ROW_Y, "w": 34, "h": ROW_H},
        {"kind": "exit", "x": ROW_X + 125, "y": ROW_Y, "w": 50, "h": ROW_H},
    ]


def disc_tools() -> list:
    """The "sizes" look's row: three 36 px discs and EXIT as a pill (drawn round in the guide:
    as square boxes the model counted four tools, three times out of four)."""
    y = ROW_Y + 2
    return [
        {"kind": "disc", "x": ROW_X, "y": y, "w": 36, "h": 36},
        {"kind": "disc", "x": ROW_X + 40, "y": y, "w": 36, "h": 36},
        {"kind": "disc", "x": ROW_X + 80, "y": y, "w": 36, "h": 36},
        {"kind": "pill", "x": ROW_X + 129, "y": y, "w": 50, "h": 36},
    ]


def places(store: tuple, garage: tuple) -> list:
    return [
        {"kind": "store", "x": store[0], "y": store[1], "w": store[2], "h": store[3]},
        {"kind": "garage", "x": garage[0], "y": garage[1], "w": garage[2], "h": garage[3]},
    ]


# key -> the boxes of its buttons. The two places first.
LAYOUTS = {
    "a_row_blocks": places((X0, Y0, 104, 40), (X0, Y0 + 46, 104, 40)) + lean_tools(),
    "b_two_colours": places((X0, Y0, 104, 40), (X0, Y0 + 46, 104, 40)) + lean_tools(),
    # The upper block stands 10 px right of the lower: their leaning ends make one line.
    "c_stair": places((X0 + 10, Y0, 104, 40), (X0, Y0 + 46, 104, 40)) + lean_tools(),
    "d_by_importance": places((X0, Y0, 112, 46), (X0, Y0 + 52, 90, 34)) + disc_tools(),
    "e_side_by_side": places((X0, Y0, 54, 54), (X0 + 60, Y0, 54, 54)) + disc_tools(),
    "f_square_tiles": places((X0, Y0, 52, 52), (X0, Y0 + 58, 52, 52)) + disc_tools(),
    "g_discs_beside": places((X0, Y0, 112, 44), (X0, Y0 + 50, 112, 44)) + disc_tools(),
    "h_discs_under": places((X0, Y0, 60, 58), (X0 + 66, Y0, 60, 58)) + disc_tools(),
}

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it).

IMAGE 1 is the game's real driving screen as it is today, with the game's own six buttons taken off. REPRODUCE IMAGE 1 EXACTLY. Same framing and camera; the same white sedan at the same size in the same place; the same road, sky, palms and street lamps; and every control it shows, each at the same size and in the same place: Roblox's own controls at the top left (a round near-black button with a tilted white square, then a near-black pill of three white line icons), the dark score block with 12,480 and x3 in the top middle, the cash chip with its gold coin and 2,000,000 at the top right, the round speedometer with 0 KM/H, the handbrake mark, the two pedals at the bottom right, and the two steering arrows at the bottom left. Do not zoom in, crop, re-frame, move, enlarge, shrink, restyle or redraw any of it. The ONLY change you make is to ADD the game's six buttons.

IMAGE 2 is a SIZE GUIDE: it is image 1 with flat coloured boxes painted on it. Each flat box marks exactly where one button goes and exactly how big it is:
- the flat ORANGE box is the STORE button;
- the flat VIOLET box is the GARAGE button;
- the three small flat WHITE shapes in the top row are the three tools, in this order from the left: a settings gear, a camera, a circular arrow;
- the wider flat WHITE shape after them is EXIT.
Draw each finished button so it fills its box and no more: the same place, the same width, the same height. These buttons are SMALL on purpose: never make one bigger than its box, never let one spread over the road. The flat boxes themselves must not be in your picture: no flat orange, flat violet or flat white shape remains anywhere.

COUNT THEM: the game adds exactly SIX buttons and no more. The left column has exactly TWO (STORE once, GARAGE once). The top row, right of Roblox's controls, has exactly FOUR: one gear, one camera, one circular arrow, then EXIT. No empty button, no fourth icon, no button drawn twice.

THE SIX BUTTONS. STORE has a simple shopping bag icon and the word STORE. GARAGE has a simple icon of a small car seen from the side and the word GARAGE. The three tools have an icon only, no word. EXIT has the word EXIT only. All six are SEPARATE shapes with clear air between them: never joined, never on a shared plate or bar.

THE FINISH: one family with the cash chip in image 1: deep aubergine smoked glass, thin sand-gold hairlines, the game's heavy condensed italic capitals in warm cream, and warm sunset colour used with restraint: STORE is the warm one (sunset orange), GARAGE the cool one (violet). Clean and simple, hand-made and friendly. The buttons must NOT be dressed up as objects: no car stereo, no road signs, no car lamp, no metal, no chrome, no bolts. No effects: no sparkles, no particles, no lens flares, no neon, no glowing outlines, no halo shadows.

RULES: draw the design described under THE DESIGN below and only it; no small descriptive text, taglines, hints, captions or filler words; no Arabic text; no real car makes, badges or logos; the words STORE, GARAGE and EXIT each appear once, spelled as given, and readable; each button appears once; nothing may overlap anything else or be cut by the screen's edge. Never write colour names, colour codes, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

LEAN_TOOLS = (" The three tools are three separate small dark aubergine leaning chips (the cash chip's lean and glass) with cream "
              "icons; EXIT is one more such chip with its word.")
DISC_TOOLS = (" The three tools are three separate small circles of dark aubergine glass with cream icons, like Roblox's round "
              "button beside them; EXIT is a small round-ended pill of the same glass with its word.")

JOBS = [
    ("a_row_blocks", "A, the built row's blocks moved to the left edge: two dark leaning blocks, icon and word, a line of sunset under each",
     "'Row blocks'. STORE and GARAGE are two low dark aubergine LEANING blocks exactly in the cash chip's glass and lean, "
     "the same width, stacked one under the other with a small gap. Each has its icon before its word on one line, in "
     "cream, and a thin line of colour along its foot: sunset orange under STORE, violet under GARAGE. Calm: the colour "
     "is only in the two lines." + LEAN_TOOLS),
    ("b_two_colours", "B, the same two blocks painted: STORE orange going to rose, GARAGE rose going to violet",
     "'Two colours'. STORE and GARAGE are two low LEANING blocks with the cash chip's lean, the same width, stacked one "
     "under the other with a small gap. Each has its icon before its word on one line. They are painted, not dark: STORE "
     "warm sunset orange going to rose, GARAGE rose going to violet, matte, with cream lettering and a thin sand-gold "
     "hairline." + LEAN_TOOLS),
    ("c_stair", "C, the two blocks as a stair: the upper stands a little right of the lower, so their leaning ends make one line",
     "'Stair'. STORE and GARAGE are two low dark aubergine LEANING blocks in the cash chip's glass, the same width, "
     "stacked with a small gap, and the upper one (STORE) stands a little further right than the lower one (GARAGE), "
     "exactly as the guide's boxes do, so that the leaning left ends of the two blocks fall on one slanted line, like two "
     "steps. Each has its icon before its word on one line; the icons are coloured (a sunset orange bag, a violet car) "
     "and the words cream." + LEAN_TOOLS),
    ("d_by_importance", "D, sized by importance: a painted STORE, a smaller dark GARAGE under it",
     "'By importance'. The two places are deliberately not the same size, exactly as the guide's boxes are not. STORE is "
     "the larger: a low block with softly round corners painted warm sunset orange going to rose, with a cream shopping "
     "bag icon before its word. Under it, after a small gap, GARAGE is clearly smaller and quieter: a low block of deep "
     "aubergine glass with a thin violet outline, a violet car icon before its word in cream." + DISC_TOOLS),
    ("e_side_by_side", "E, two small square tiles side by side in one short row under Roblox's controls",
     "'Side by side'. STORE and GARAGE are two small square tiles with round corners NEXT TO each other in one short row "
     "directly under Roblox's controls, with a small gap between them, so the left edge below them stays empty road all "
     "the way down to the steering arrows. The tiles are SMALL, exactly the guide's two boxes: each only a little wider "
     "than Roblox's round button, and the two together clearly narrower than Roblox's controls above them. Each tile has "
     "its icon above its word. STORE is deep aubergine glass with a "
     "thin sunset orange outline, a soft orange glow rising inside from its foot and an orange icon; GARAGE the same with "
     "violet. The words are cream." + DISC_TOOLS),
    ("f_square_tiles", "F, two small square tiles stacked, the first liked take at a size that fits",
     "'Square tiles'. STORE and GARAGE are two SMALL square tiles with round corners, stacked one under the other with a "
     "small gap, each exactly its guide box: barely wider than Roblox's round button above it, which is small. Both tiles "
     "are in the picture, STORE above GARAGE, and both end in the top half of the screen. Each tile has its icon above its word. STORE is deep "
     "aubergine glass with a thin sunset orange outline, a soft orange glow rising inside from its foot and an orange "
     "icon; GARAGE the same with violet. The words are cream." + DISC_TOOLS),
    ("g_discs_beside", "G, two discs the size of Roblox's round button, the word standing bare beside each",
     "'Discs'. STORE and GARAGE are two circles stacked one under the other with a small gap, each the same size as "
     "Roblox's round button above them and no bigger: deep aubergine glass with a thin outline in its colour (sunset "
     "orange for STORE, violet for GARAGE) and a cream icon inside. Each circle's word stands bare to the right of it, "
     "in cream, with no box behind the word; circle and word together fill the guide's box. Everything round, nothing "
     "leaning." + DISC_TOOLS),
    ("h_discs_under", "H, two discs side by side, each with its word under it",
     "'Discs in a row'. STORE and GARAGE are two SMALL circles NEXT TO each other in one short row directly under Roblox's "
     "controls, in the top quarter of the screen, each the size of Roblox's round button and no bigger, exactly the "
     "guide's boxes: STORE's circle is painted warm sunset orange going to "
     "rose with a cream bag icon, GARAGE's rose going to violet with a cream car icon. Each circle's word stands bare "
     "directly under it, small, in cream, with no box behind it; circle and word together fill the guide's box. The left "
     "edge below them stays empty road down to the steering arrows." + DISC_TOOLS),
]


def main() -> None:
    guides = ROOT / GUIDES
    guides.mkdir(parents=True, exist_ok=True)
    layouts = guides / "layouts.json"
    layouts.write_text(json.dumps(LAYOUTS, indent=1) + "\n")
    done = subprocess.run(
        ["swift", str(ROOT / "tools/concepts/leftcol_guides.swift"), str(ROOT / CAPTURE), str(ROOT / TOP_ROW),
         str(layouts), str(guides)],
        check=True, capture_output=True, text=True,
    )
    print(done.stdout.strip())
    assert [key for key, _, _ in JOBS] == list(LAYOUTS), "a job without its layout, or the other way round"
    jobs = [{
        "name": "leftcol2_" + key,
        "out": OUT + "leftcol2_" + key + ".png",
        "refs": [GUIDES + "base.jpg", GUIDES + "guide_" + key + ".jpg"],
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in JOBS]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "21:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "leftcol2_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
