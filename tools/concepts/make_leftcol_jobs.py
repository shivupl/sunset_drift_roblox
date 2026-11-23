#!/usr/bin/env python3
"""Writes tools/concepts/leftcol_jobs.json: STORE and GARAGE down the left edge, eight ways.

The owner, 2026-11-22, of the topbar4 round, pointing at B (the two places as
square tiles down the left edge, the tools as small discs in the top row):
"actually something like this would also be great ... can you make some more
left col variations. btw these are also great: [H finished blocks, C two
colours, G by importance]".

So eight left columns, each the whole driving screen this time, because a
column has to live with the steering arrows under it (bottom left) and the
store's pop-outs, which slide in from the left edge half way down. What the
three other liked takes had is carried in: H's dark leaning blocks with an
icon and a line of sunset, C's two colours (STORE orange, GARAGE violet), G's
sizes by importance.

Image 1 is driving as built (the whole screen), image 2 a real phone's top
edge for Roblox's own controls. B itself is sent only to the take that
refines it: a picture sent as a style reference gets copied whole.

    python3 tools/concepts/make_leftcol_jobs.py
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/leftcol_jobs.json
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/leftcol/"
EMU = "assets/generated/ui/refs/current/emu/"
REFS = [EMU + "hud_drive_1122.jpg", EMU + "owner_top_row.png"]
B = "assets/generated/ui/screens/topbar4/topbar4_b_left_column.png"
WHY = ("Left column variations for the driving screen (the owner, 2026-11-22, of topbar4's B: 'something like this would "
       "also be great ... make some more left col variations', with H, C and G 'also great')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). It is the DRIVING screen: the whole screen, as in image 1.

WHAT STAYS EXACTLY AS IN IMAGE 1. Copy these, do not redesign or move them: the scene (a dusk desert highway seen from behind a plain white sedan, palms, street lamps, a sign gantry); the round speedometer low on the right with 0 KM/H; the two pedals at the bottom right; the two steering arrows at the bottom left; and the cash at the top right, one dark aubergine leaning chip with a round gold coin with a palm tree on it and the number 2,000,000.
Also unchanged, at the top left, Roblox's own controls exactly as in image 2: a round near-black button with a tilted white square, then a near-black pill of white line icons. Never restyle, recolour, enclose or move them.

WHAT YOU ARE DESIGNING: the game's own six buttons, which in image 1 are a row of identical dark slabs along the top. Replace that row with this arrangement:
- THE TWO PLACES, STORE and GARAGE, leave the top row and stand at the LEFT EDGE of the screen, directly below Roblox's controls, as the design below describes. Each has a simple icon (a shopping bag for STORE, a small car seen from the side for GARAGE) and its word. They are the biggest buttons on the screen and they are SEPARATE: two shapes with clear air between them, never joined, never on a shared plate.
- THE THREE TOOLS, a settings gear, a camera and a circular arrow (reset), stay in the top row just right of Roblox's controls: three separate small buttons with icons only.
- EXIT, which leaves the car, is one more small separate button after the tools.
- In the top middle, with no box: the drift score, the number 12,480 with its multiplier x3, in sand-gold italic numerals.
ROOM: the two places end well ABOVE the steering arrows, with clear road between them and the arrows; nothing touches or covers the arrows, the car, the speedometer or the pedals. The left column is narrow: no wider than Roblox's controls above it.

THE FINISH: one family with the cash chip: deep aubergine smoked glass, thin sand-gold hairlines, the game's heavy condensed italic capitals in warm cream, and warm sunset colour used with restraint: STORE is the warm one (sunset orange), GARAGE the cool one (violet). Clean and simple, hand-made and friendly, never six identical machine-cut parts. The buttons must NOT be dressed up as objects: no car stereo, no road signs, no car lamp, no metal, no chrome, no bolts. No effects: no sparkles, no particles, no lens flares, no neon, no glowing outlines, no halo shadows.

RULES: draw the design described under THE DESIGN below and only it; no small descriptive text, taglines, hints, captions or filler words beyond the content listed; no Arabic text beyond what the scene's own road sign shows in image 1; no real car makes, badges or logos; every word and number listed must be present once, spelled as given, and readable; each button appears once; nothing may overlap anything else or be cut by the screen's edge. Never write colour names, colour codes, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

B_NOTE = ("\n\nIMAGE 3 is an earlier take of this left column that the game's owner liked: its two square tiles under Roblox's "
          "controls, its small round tools and its EXIT pill in the top row. This design is that one, refined as described.")

JOBS = [
    ("a_square_tiles", "A, the liked take refined: two square tiles, smaller, with room above the steering arrows", True,
     "'Square tiles', image 3 refined. STORE and GARAGE are two upright square tiles with round corners, stacked one under "
     "the other at the left edge, each about as wide as Roblox's round button and pill together are tall twice over: small "
     "enough that the lower tile ends in the upper half of the screen. Each tile is deep aubergine glass with a thin "
     "outline in its own colour (sunset orange for STORE, violet for GARAGE), a soft glow of that colour rising inside from "
     "the foot, a large icon in that colour, and the word under the icon in cream. The three tools are three small "
     "circles like Roblox's round button, in dark glass with cream icons; EXIT is a small round-ended pill in dark glass."),
    ("b_leaning_blocks", "B, two leaning blocks painted orange and violet, icon beside word, stacked", False,
     "'Leaning blocks'. STORE and GARAGE are two wide, low LEANING blocks with softly round corners, the same lean as the "
     "cash chip, stacked one under the other at the left edge with a small gap. Each has its icon before its word on one "
     "line. They are painted, not dark: STORE warm sunset orange going to rose, GARAGE rose going to violet, matte, with "
     "cream lettering and a thin sand-gold hairline. The three tools are three separate small dark aubergine leaning "
     "chips with cream icons; EXIT is a small dark leaning chip with its word."),
    ("c_dark_rows", "C, two dark leaning blocks with an icon and a line of sunset under each, stacked", False,
     "'Dark rows'. STORE and GARAGE are two wide, low dark aubergine LEANING blocks exactly in the cash chip's glass, "
     "stacked one under the other at the left edge with a small gap. Each has its icon before its word on one line, in "
     "cream, and a short line of colour along its foot: sunset orange under STORE, violet under GARAGE. The three tools are "
     "three separate smaller dark leaning blocks with icons only; EXIT is a small dark leaning block with its word. Calm "
     "and quiet: the colour is only in the two lines and the two icons."),
    ("d_by_importance", "D, sized by importance: a large orange STORE tile, a smaller GARAGE tile under it", False,
     "'By importance'. The two places are deliberately not the same size. STORE is the larger: an upright tile with round "
     "corners painted warm sunset orange going to rose, with a large cream shopping bag icon and its word under the icon. "
     "Under it, after a small gap, GARAGE is clearly smaller: a tile of deep aubergine glass with a violet outline, a "
     "violet car icon and its word. The three tools are three tiny separate circles in dark glass with cream icons, set "
     "close together; EXIT is a small round-ended pill."),
    ("e_side_by_side", "E, the two places side by side in one short row under Roblox's controls", False,
     "'Side by side'. Instead of a tall column, STORE and GARAGE sit NEXT TO each other in one short row directly under "
     "Roblox's controls, at the left edge: two separate upright tiles with round corners, each with its icon above its "
     "word, with a small gap between them. Together they are no wider than Roblox's controls above them, so the left "
     "edge below them stays empty road all the way down to the steering arrows. STORE is deep aubergine glass with a "
     "sunset orange outline, glow and icon; GARAGE the same with violet. The three tools are three small circles like "
     "Roblox's round button; EXIT is a small round-ended pill."),
    ("f_edge_tabs", "F, two tabs that stick out from the screen's left edge, round on their right side only", False,
     "'Edge tabs'. STORE and GARAGE are two tabs that grow out of the screen's very left edge, like the edges of drawers: "
     "each is flat where it meets the edge and generously round at its two right corners, wide and low, stacked one under "
     "the other with a small gap. Each has its icon before its word on one line. STORE is painted warm sunset orange going "
     "to rose, GARAGE violet, matte, with cream lettering. The three tools are three small circles like Roblox's round "
     "button in dark glass; EXIT is a small round-ended pill in dark glass."),
    ("g_discs", "G, two round discs with the word beside each, stacked", False,
     "'Discs'. STORE and GARAGE are two circles stacked one under the other at the left edge, each a little larger than "
     "Roblox's round button and no more: deep aubergine glass with a thin outline in its colour (sunset orange for STORE, "
     "violet for GARAGE), a soft glow of that colour inside and a cream icon. Each circle's word stands bare to the right "
     "of it, in cream. The three tools are three smaller circles of the same kind without colour; EXIT is a small "
     "round-ended pill. Everything round, nothing leaning."),
    ("h_picture_tiles", "H, two small picture tiles: each place painted as a tiny sunset scene, the word along its foot", False,
     "'Picture tiles'. STORE and GARAGE are two upright tiles with round corners and a thin sand-gold hairline, stacked one "
     "under the other at the left edge, each no wider than Roblox's controls. Each tile is a tiny PAINTING in the game's "
     "sunset colours, with its word in cream along a dark band at the tile's foot: the STORE tile shows a red metal toolbox "
     "on warm orange ground; the GARAGE tile shows a plain white sedan in a brick workshop doorway against a violet dusk "
     "sky. The three tools are three small circles like Roblox's round button in dark glass with cream icons; EXIT is a "
     "small round-ended pill in dark glass."),
]


def main() -> None:
    jobs = [{
        "name": "leftcol_" + key,
        "out": OUT + "leftcol_" + key + ".png",
        "refs": REFS + ([B] if with_b else []),
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt + (B_NOTE if with_b else ""),
    } for key, what, with_b, prompt in JOBS]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "21:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "leftcol_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
