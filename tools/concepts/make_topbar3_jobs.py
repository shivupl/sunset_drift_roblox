#!/usr/bin/env python3
"""Writes tools/concepts/topbar3_jobs.json: the top bar, clean and simple, the same on every page.

The owner, 2026-11-22, of the topbar2 round, with their phone's MY CARS page
beside it: "it should say 'back' or 'exit' not garage, also top bar should
stay the same almost. i need some level of uniformity throughout the pages
everywhere. stylewise somethig like this is not bad: [A's first take, the
blocks cut from one sunset] but also not great. need it to look less robotic
and not so slanted like everywhere else. think of more creative clean and
simple button layouts. fyi these suck: [F gantry signs, H tail-lamp bar, E car
stereo]".

So, read as:
- One bar on every page. Opening a menu no longer swaps the bar for a title
  block naming the page: STORE, GARAGE and the icons stay where they are, the
  open page is the picked one, and the way out is a button that says BACK.
  (Which of BACK / EXIT, and whether the car's EXIT and reset stay while a
  menu is open, are my reading: the jobs use BACK and drop the two car buttons
  in a menu.)
- The finish starts from A's first take (a sunset wash across the buttons)
  and goes softer: upright, rounded, not machine-cut leaning slabs.
- No bars dressed as objects (a stereo, a gantry, a lamp).
- Eight button LAYOUTS, clean and simple.

Image 1 is the bar as built (driving), image 2 the owner's phone on MY CARS
(Roblox's own buttons at their real size), image 3 A's first take.

    python3 tools/concepts/make_topbar3_jobs.py
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/topbar3_jobs.json
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/topbar3/"
EMU = "assets/generated/ui/refs/current/emu/"
REFS = [EMU + "hud_drive_1122.jpg", EMU + "owner_mycars_phone_1122.png",
        "assets/generated/ui/screens/topbar2/first_take/topbar2_a_dusk_blocks.png"]
WHY = ("Top bar, clean and simple and the same on every page (the owner, 2026-11-22, of the topbar2 round: 'top bar should "
       "stay the same almost ... less robotic and not so slanted ... more creative clean and simple button layouts')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one sharp picture made of THREE wide strips stacked one over the other, with a thin plain near-black gap between them. Each strip is the TOP THIRD of a landscape phone screen of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, cropped tight so the top menu bar is large and easy to read. Draw the game's screen only, never a phone around it.

THE POINT OF THIS PICTURE IS UNIFORMITY: the three strips are three different pages of the game and they wear ONE AND THE SAME top bar: the same buttons in the same places at the same sizes, so a player always finds STORE, GARAGE and the cash in the same spot. Only two things differ between strips: which button is the picked one, and whether the first button is there.

THE THREE STRIPS, top to bottom:
- STRIP 1, DRIVING. Behind the bar: the dusk desert sky, palm tops, street lamps and a highway, as in image 1.
- STRIP 2, THE GARAGE PAGE is open. Behind the bar: the same highway, softly blurred.
- STRIP 3, THE STORE PAGE is open. Behind the bar: the same highway, softly blurred and a little darker.

WHAT IS ON THE BAR, left to right. Draw only the top bar in each strip and no other interface: no pedals, no steering arrows, no speedometer, no cars for sale, no cards, no panels.
- At the far left of EVERY strip, unchanged, are Roblox's own controls exactly as in image 2: a round near-black button with a tilted white square, then a near-black pill holding white line icons. They are not ours: never restyle, recolour, enclose or move them.
- STRIP 1: the word STORE, the word GARAGE, a settings gear icon, a camera icon, the word EXIT, a circular arrow icon. At the far right the cash: a round gold coin with a palm tree on it and the number 2,000,000. Nothing is picked. Under the bar's middle, on its own, the drift score: the number 12,480 with its multiplier x3.
- STRIP 2: first a button with a small back chevron and the word BACK; then, in exactly the same places as in strip 1, STORE, GARAGE, the gear icon, the camera icon; and the same cash at the far right. GARAGE is the picked one. There is no EXIT, no circular arrow and no score in this strip.
- STRIP 3: the same as strip 2 (BACK, STORE, GARAGE, gear, camera, cash) but STORE is the picked one. Also, clearly lower than the bar and smaller than it, left aligned under the bar, the store page's own three tabs in a row: TODAY, PLATES, PASSES, with TODAY picked. They belong to the page, not to the top bar.
ONE ROW: in every strip the whole top bar sits on the SAME horizontal line as Roblox's controls, at their height, starting just right of them and ending at the right edge with the cash. Never put the bar on a second row under Roblox's controls. Never write a page's name as a title on the bar: the word GARAGE appears once in each strip, as the button. The bar is slim, no taller than Roblox's own buttons, and every button is a clear tap target for a thumb.

THREE REFERENCE IMAGES, in order. IMAGE 1 is the game today while driving: a row of flat dark leaning blocks. IMAGE 2 is the real phone with a page open: use it for Roblox's own controls and their size; its title block naming the page is what the owner wants gone. IMAGE 3 is an earlier idea the owner called "not bad but also not great": buttons coloured by one sunset, warm orange at the left through rose to deep aubergine at the right. Keep that warmth. What was wrong with it: it looked ROBOTIC, a row of identical machine-cut slabs, and too SLANTED, and it fell onto two rows.

THE FINISH, shared by every version: CLEAN AND SIMPLE, soft and friendly, UPRIGHT. Shapes stand straight with round corners or round ends, like Roblox's own pill beside them; nothing leans unless a design says so. Calm even spacing, few parts, no decoration. Colour comes from one soft sunset wash (warm orange, rose, deep aubergine) and deep aubergine smoked glass, with at most a thin sand-gold hairline. Lettering is the game's own heavy condensed italic capitals in warm cream; numerals are sand gold; what is picked is warm cream with dark lettering. No green, no bright orange button. The bar must NOT be dressed up as an object: no car stereo, no road signs on a gantry, no car lamp, no metal, no chrome, no bolts, no ribs. No effects: no sparkles, no particles, no lens flares, no neon, no glowing outlines, no halo shadows.

RULES: draw the design described under THE DESIGN below and only it; no small descriptive text, taglines, hints, captions or filler words beyond the content listed; no Arabic text anywhere; no real car makes, badges or logos; every word and number listed for a strip must be present once in that strip, spelled as given, and readable; nothing may overlap anything else or be cut by a strip's edge. Never write colour names, colour codes, strip names, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

JOBS = [
    ("a_sunset_pills", "A, every button its own round-ended pill, coloured by one sunset",
     "'Sunset pills'. Every button is its own pill with fully round ends, the same height as Roblox's pill, with an even small "
     "gap between pills. Word buttons are wider pills; the gear, camera and circular arrow are perfect circles. Read left to "
     "right the pills take their colour from one sunset, warm orange nearest Roblox's controls through rose to deep aubergine "
     "at the cash, each matte with a thin sand-gold hairline. The picked pill is warm cream with dark lettering. The cash is the "
     "last pill, the darkest, with the gold coin. The score in strip 1 is one more pill under the bar's middle, with 12,480 "
     "large and x3 in a small cream circle at its end. The store page's three small tabs in strip 3 are smaller pills."),
    ("b_one_capsule", "B, one long capsule with the buttons as its segments, the cash a second small capsule",
     "'One capsule'. All of the bar's buttons live in ONE long capsule with fully round ends, the same height as Roblox's pill, "
     "painted with one soft sunset wash along its length, warm orange at its left through rose to deep aubergine at its right, "
     "with a thin sand-gold hairline round it. Inside, the words and icons are parted only by short fine hairlines, evenly "
     "spaced. The picked one is a warm cream capsule set inside the long one, with dark lettering. The cash is a second, short "
     "capsule of deep aubergine at the far right, apart from the first. The score in strip 1 is a small capsule under the long "
     "one's middle, 12,480 with x3. The store page's three tabs in strip 3 are one smaller capsule of the same kind."),
    ("c_two_groups", "C, places at the left as one group, tools at the right as small discs beside the cash",
     "'Two groups'. The bar is split by what the buttons are, leaving the middle of the screen's top EMPTY for the sky. GROUP "
     "ONE, straight after Roblox's controls: the places, BACK (when there), STORE and GARAGE, as one rounded segmented block "
     "with a sunset wash and fine dividers, the picked one warm cream. GROUP TWO, at the right, just left of the cash: the "
     "tools, the gear, the camera and (in strip 1 only) EXIT and the circular arrow, as small separate circles and one small "
     "round-ended pill for EXIT, in deep aubergine glass. Then the cash as a round-ended pill at the far right. In strip 1 the "
     "score sits in the empty middle with no box, 12,480 in large sand-gold numerals with x3 on a small cream circle."),
    ("d_icon_tiles", "D, soft upright tiles, each word with a small line icon before it",
     "'Icon tiles'. Each button is an upright rounded rectangle with generously round corners, the same height as Roblox's "
     "pill. Every word button carries a small simple line icon before its word: a shopping bag before STORE, a small car "
     "seen from the side before GARAGE, a chevron before BACK, a door with an arrow before EXIT. The gear, camera and circular "
     "arrow are square tiles with round corners. The tiles are deep aubergine smoked glass washed with sunset along their lower "
     "half, warmer towards the left of the bar. The picked tile is warm cream with a dark icon and dark lettering. The cash is "
     "a tile at the right with the gold coin. The score in strip 1 is a wider tile under the bar's middle."),
    ("e_bare_words", "E, no boxes: bare words on a soft dusk fade, only the picked one filled",
     "'Bare words'. The unpicked buttons have NO shapes round them at all: the words and icons stand bare, evenly spaced, in "
     "warm cream, on a soft fade of deep aubergine that comes down from the screen's top edge so they read against the sky. "
     "The ONLY filled shape on the bar is the picked one: a warm cream round-ended pill with dark lettering. In strip 1, where "
     "nothing is picked, every word is bare. A short soft sunset line, orange to rose, underlines the whole group of words. "
     "The cash is bare too, the gold coin and the number. The score in strip 1 is bare under the middle, 12,480 in large "
     "sand-gold numerals with a small x3. The store page's three tabs in strip 3 are smaller bare words, TODAY underlined in "
     "cream."),
    ("f_gentle_lean", "F, today's blocks softened: a barely-there lean, round corners, the sunset wash",
     "'Gentle lean'. The nearest to the game's other pages, which lean: separate blocks, but each leans only very slightly, "
     "about a quarter of image 1's lean, with generously round corners so none looks machine cut, and a calm even gap between "
     "them. Their colour is one sunset passing through them, warm orange nearest Roblox's controls through rose to deep "
     "aubergine at the cash, matte, with a thin sand-gold hairline along each top edge. The picked block is warm cream with "
     "dark lettering. The cash is the last block. The score in strip 1 is one wider block under the bar's middle with x3 on a "
     "small cream chip."),
    ("g_glass_dock", "G, one calm bar of smoked glass with a sunset line along its foot",
     "'Glass dock'. ONE straight bar of deep aubergine smoked glass with round corners, a little see-through, runs from just "
     "right of Roblox's controls to the right edge, the same height as Roblox's pill. The words and icons sit bare inside it "
     "with generous even spacing and no dividers. Along the bar's foot runs one thin line of sunset, orange at the left "
     "through rose to violet at the right. The picked one is a warm cream round-cornered block inside the bar with dark "
     "lettering. The cash sits at the bar's right end, parted from the buttons by empty glass. The score in strip 1 is a small "
     "block of the same glass under the bar's middle, with its own sunset line."),
    ("h_soft_tabs", "H, soft tabs hanging from the screen's top edge, round below, the picked one a little longer",
     "'Soft tabs'. Each button is an upright tab that hangs from the very top edge of the screen: square where it meets the "
     "edge and generously round at its two lower corners, with a small even gap between tabs. The tabs take their colour from "
     "one sunset, warm orange nearest Roblox's controls through rose to deep aubergine at the cash, matte. The picked tab is "
     "warm cream with dark lettering and hangs a little longer than the others. The cash is the last tab at the right. The "
     "score in strip 1 is a wider tab in the top middle that hangs longest, with 12,480 large and x3 in a small cream circle. "
     "Roblox's own controls stay as they are, floating, at the left."),
]

# Second takes. C, D and G came out as image 3 again (its leaning blocks on two
# rows) instead of their own idea, so these go without image 3 and say what
# went wrong. F (gentle lean) came out as image 3 too and is left: the owner
# asked for less lean, not a little of it.
IMAGE_3 = STYLE[STYLE.index("IMAGE 3 is an earlier idea"):STYLE.index("THE FINISH, shared")]
STYLE_TWO = (STYLE.replace("THREE REFERENCE IMAGES", "TWO REFERENCE IMAGES")
             .replace(IMAGE_3, "The colour to use is one soft sunset: warm orange through rose to deep aubergine. An earlier "
                               "try at this bar looked ROBOTIC: identical machine-cut LEANING slabs, on TWO rows. Do not draw "
                               "that: nothing leans, and there is one row.\n\n"))
RETAKES = [
    ("c2_two_groups", "C second take, places at the left as one group, tools at the right as small discs",
     "'Two groups'. The bar is split by what the buttons are, leaving the middle of the screen's top EMPTY for the sky, and "
     "BOTH groups sit on the one row, level with Roblox's controls. GROUP ONE starts just right of Roblox's pill, on its "
     "line, never under it: the places, BACK (when there), STORE and GARAGE, as one round-ended segmented block with a sunset "
     "wash and fine dividers, the picked one warm cream. GROUP TWO is at the right of the same row, just left of the cash: the "
     "gear and the camera as small separate circles of deep aubergine glass, and in strip 1 also EXIT as a small round-ended "
     "pill and the circular arrow as a circle. The cash is a round-ended pill at the far right of the same row. In strip 1 the "
     "score sits lower, in the middle, with no box: 12,480 in large sand-gold numerals with x3 on a small cream circle."),
    ("d2_icon_tiles", "D second take, soft upright tiles, each word with a small line icon before it",
     "'Icon tiles'. Each button is an UPRIGHT rounded rectangle, its sides vertical, with generously round corners, the same "
     "height as Roblox's pill, all on the one row. Every word button carries a small simple line icon before its word: a "
     "shopping bag before STORE, a small car seen from the side before GARAGE, a chevron before BACK, a door with an arrow "
     "before EXIT. The gear, camera and circular arrow are square tiles with round corners. The tiles are deep aubergine "
     "smoked glass washed with sunset along their lower half, warmer towards the left of the bar. The picked tile is warm "
     "cream with a dark icon and dark lettering. The cash is a tile at the right end of the same row with the gold coin. "
     "Each button appears once. The score in strip 1 is a wider tile lower down, under the bar's middle."),
    ("g2_glass_dock", "G second take, one calm straight bar of smoked glass with a sunset line along its foot",
     "'Glass dock'. NOT separate blocks: ONE single continuous straight bar of deep aubergine smoked glass, its ends "
     "vertical with round corners, a little see-through, runs from just right of Roblox's controls to the screen's right "
     "edge, the same height as Roblox's pill. The words and icons sit bare inside that one bar with generous even spacing "
     "and no dividers and no boxes of their own; the word BACK is written out after its chevron. Along the bar's foot runs "
     "one thin line of sunset, orange at the left through rose to violet at the right. The picked one is a warm cream "
     "round-cornered upright block inside the bar with dark lettering. The cash sits inside the bar at its right end. The "
     "score in strip 1 is a small upright block of the same glass lower down, under the bar's middle."),
]


def main() -> None:
    jobs = [{
        "name": "topbar3_" + key,
        "out": OUT + "topbar3_" + key + ".png",
        "refs": REFS,
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in JOBS]
    jobs += [{
        "name": "topbar3_" + key,
        "out": OUT + "topbar3_" + key + ".png",
        "refs": REFS[:2],
        "style": STYLE_TWO,
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in RETAKES]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "16:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "topbar3_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
