#!/usr/bin/env python3
"""Writes tools/concepts/topbar4_jobs.json: the driving row and the store's tabs as separate buttons.

The owner, 2026-11-22, of the topbar3 round (pills, a capsule, bare words, two
groups, tiles, tabs): "again all suck, the buttons should be sepperate. can
you also look at other games (roblox and non roblox) for refference and
generate more... this looks perfectly fine, just the word change but the
other and main need a lot of work fix it".

Read as (mine, told to the owner): "this" is a menu's top row, the ‹ block and
the cash, which stays as it is with its word changed to BACK (built the same
day). "Main" is the driving row (STORE, GARAGE, gear, camera, EXIT, reset);
"the other" is the store's row of tabs. Those two are what this round draws,
as separate buttons, beside the block and the cash they must sit with.

What other games do, looked at in a browser that day (image search previews;
nothing of theirs is sent to the model or copied, only these observations):
- Driving Empire (Roblox): its tools (wrench, gear, camera) are small separate
  round dark discs the size of Roblox's own buttons, in line with them; the
  cash is a boxed chip with a + at the top right; the places to go are
  separate coloured square icon tiles stacked down the left edge; EXIT is a
  red pill by the pedals.
- Car Dealership Tycoon (Roblox): the same column of separate coloured square
  icon buttons down the left edge; cash at the top.
- Asphalt Legends Unite: places are separate tabs with an icon OVER its word,
  the picked one inverted to white; utilities are tiny chips in a corner.
- CSR Racing 2: BACK top left, currencies as chips with + top right, and the
  actions as separate icon-over-word buttons.
- Need for Speed No Limits: a few big rounded tiles with an icon and a word,
  each with its own colour.
What they share: every button is its own shape with an ICON; places to go are
bigger than tools; tools are icon-only and match the platform's round buttons;
buttons are grouped by purpose with air between groups; colour tells buttons
apart. Hajwala's row today is six same-sized dark slabs with no icons on its
words, no grouping and no colour, which is the "robotic" of the round before.

Image 1 is driving as built, image 2 the store as built (its ‹ BACK block and
cash are the parts to keep), image 3 a real phone's top edge for Roblox's own
controls.

    python3 tools/concepts/make_topbar4_jobs.py
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/topbar4_jobs.json
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/topbar4/"
EMU = "assets/generated/ui/refs/current/emu/"
REFS = [EMU + "hud_drive_1122.jpg", EMU + "built_store_back.jpg", EMU + "owner_top_row.png"]
WHY = ("Driving row and the store's tabs as separate buttons, after a look at other games (the owner, 2026-11-22, of the "
       "topbar3 round: 'again all suck, the buttons should be sepperate ... look at other games ... the other and main "
       "need a lot of work')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one sharp picture made of TWO wide strips stacked one over the other, with a thin plain near-black gap between them. Each strip is the TOP HALF of a landscape phone screen of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset. Draw the game's screen only, never a phone around it.

- STRIP 1, DRIVING, as image 1: the dusk desert highway seen from behind a plain white sedan, palms, street lamps, a sign gantry. The top half of the round speedometer may show at the lower right as in image 1. No pedals, no steering arrows.
- STRIP 2, THE STORE PAGE, as image 2: the same highway softly blurred behind, with the top of the store's banner and cards just entering at the strip's foot as in image 2.

WHAT STAYS EXACTLY AS IT IS, in both strips. These parts are finished and the game's owner likes them: copy them, do not redesign them.
- Roblox's own controls at the far left, as in image 3: a round near-black button with a tilted white square, then a near-black pill of white line icons. Never restyle, recolour, enclose or move them.
- The cash at the far right, as in images 1 and 2: one dark aubergine leaning chip with a round gold coin with a palm tree on it and the number 2,000,000 in sand-gold italic numerals.
- In strip 2 only, just right of Roblox's controls: the dark aubergine leaning block with a small chevron and the word BACK, exactly as in image 2.

WHAT YOU ARE DESIGNING: the game's own buttons, which today are a row of identical flat dark slabs (image 1) that the owner calls robotic.
- STRIP 1 has six buttons: STORE, GARAGE, a settings gear, a camera, EXIT, and a circular arrow (reset). STORE and GARAGE are the two PLACES a player goes to. The gear, the camera and the circular arrow are small TOOLS. EXIT leaves the car. Also in strip 1, in the top middle: the drift score, the number 12,480 with its multiplier x3.
- STRIP 2 has three buttons after the BACK block: the store's tabs TODAY, PLATES and PASSES, with TODAY the picked one. They are drawn in the same button style as strip 1's two places, so the two strips are plainly one game.

EVERY BUTTON IS SEPARATE: its own shape with clear air round it. Never join buttons into one bar, one capsule, one strip or one segmented control, and never put them on a shared backing plate.

WHAT GOOD GAMES DO, to follow: every button is its own shape; a place to go carries a simple ICON as well as its word (a shopping bag for STORE, a small car seen from the side for GARAGE) and is bigger than a tool; tools are icon-only and small; buttons are grouped by what they do with a clear gap between groups; a little colour tells buttons apart. The result should look hand-made and friendly, with a clear order of importance, never like six identical machine-cut parts.

THE FINISH: the same family as the BACK block and the cash chip beside them: deep aubergine smoked glass, a thin sand-gold hairline, the game's heavy condensed italic capitals in warm cream, sand-gold numerals, and warm sunset colour (orange, rose, violet) used with restraint. What is picked is warm cream with dark lettering. No green. Clean and simple: few parts, no decoration. The buttons must NOT be dressed up as objects: no car stereo, no road signs, no car lamp, no metal, no chrome, no bolts. No effects: no sparkles, no particles, no lens flares, no neon, no glowing outlines, no halo shadows.

RULES: draw the design described under THE DESIGN below and only it; no small descriptive text, taglines, hints, captions or filler words beyond the content listed; no Arabic text anywhere; no real car makes, badges or logos; every word and number listed for a strip must be present once in that strip, spelled as given, and readable; each button appears once; nothing may overlap anything else or be cut by a strip's edge. Never write colour names, colour codes, strip names, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

JOBS = [
    ("a_icon_tiles", "A, places as two tiles with an icon over the word, tools as small discs, all in the top row",
     "'Icon over word'. All in one row level with Roblox's controls. STORE and GARAGE are two separate upright tiles with "
     "round corners, a little taller than Roblox's pill, each with its icon ABOVE its word, in deep aubergine glass with a "
     "warm sunset wash rising from the foot. Then a clear gap. Then the three tools as three separate small circles, the "
     "size and shape of Roblox's round button but in aubergine glass with cream icons. Then a clear gap. Then EXIT as a small "
     "separate round-ended pill in muted rose. The score sits below the row in the middle with no box, 12,480 in large "
     "sand-gold numerals and x3 on a small cream chip. In strip 2 the three tabs are three separate tiles of the same kind "
     "with only their words, TODAY cream."),
    ("b_left_column", "B, places as square icon tiles down the left edge, tools as discs in the top row",
     "'Left column', the way many Roblox games do it. The top row stays almost empty. STORE and GARAGE are two separate "
     "square tiles with round corners, stacked one under the other down the LEFT edge of the screen, directly below "
     "Roblox's controls, each with a large icon and its word under the icon, in deep aubergine glass with a sunset wash, "
     "STORE warmer and GARAGE more violet. In the top row, just right of Roblox's controls, are only the three tools as "
     "three separate small circles like Roblox's round button, and after a gap EXIT as a small round-ended pill. The score "
     "sits in the top middle with no box. In strip 2 the three tabs are three separate tiles of the same kind in a row after "
     "the BACK block, TODAY cream."),
    ("c_two_colours", "C, places as two leaning blocks of the BACK block's family, each in its own sunset colour",
     "'Two colours'. STORE and GARAGE are two separate leaning blocks shaped exactly like the BACK block of image 2 (the "
     "same lean, the same round corners), each a little wider than its word and carrying its small icon before the word, "
     "but not dark: STORE is painted warm sunset orange going to rose, GARAGE rose going to violet, both matte with cream "
     "lettering and a thin sand-gold hairline. Then a clear gap. The three tools are three separate, smaller, dark "
     "aubergine leaning chips with cream icons. Then a gap and EXIT as a small dark leaning chip. The score sits below "
     "the row in the middle on a small dark leaning chip. In strip 2 the three tabs are three separate leaning blocks: "
     "TODAY cream with dark lettering, PLATES and PASSES in the rose and the violet."),
    ("d_chunky", "D, chunky pressable buttons with a darker lip along the foot, icon and word",
     "'Chunky'. Every button is a separate thick rounded rectangle with a darker lip along its foot, so it reads as a "
     "real button that can be pressed down. STORE and GARAGE are the two widest, each with its icon before its word, "
     "STORE in warm sunset orange-rose and GARAGE in violet, with cream lettering. After a clear gap the three tools are "
     "three separate small square buttons with round corners in deep aubergine with cream icons, each with its own lip. "
     "After a gap EXIT is a small button in muted rose. The score sits below the row in the middle with no box. In strip "
     "2 the three tabs are three separate chunky buttons of the same kind: TODAY cream with dark lettering, the other two "
     "deep aubergine."),
    ("e_discs_labels", "E, every button a round disc like Roblox's own with its word under it",
     "'Discs'. Every button is a separate circle the size of Roblox's round button, in deep aubergine glass with a thin "
     "sand-gold hairline and a cream icon inside: a shopping bag, a car, a gear, a camera, a door with an arrow, a "
     "circular arrow. Under the two places only, the words STORE and GARAGE sit small and bare beneath their circles; "
     "under the door, the word EXIT. The two places' circles are a little larger and carry a warm sunset wash. Clear even "
     "gaps, with a wider gap between the places and the tools. The score sits in the top middle with no box. In strip 2 "
     "the three tabs are three separate round-ended pills with their words, TODAY cream."),
    ("f_outlines", "F, light outline buttons: a gold outline, an icon and a word, the sky showing through",
     "'Outlines'. Every button is a separate shape drawn only as a thin sand-gold outline with softly round corners and a "
     "very faint dark tint inside, so the sky shows through it. STORE and GARAGE are the larger two, each with its icon "
     "before its word in warm cream. After a clear gap the three tools are three separate small outlined circles with "
     "cream icons. After a gap EXIT is a small outlined pill. Nothing is filled except what is picked. The score sits "
     "below the row in the middle with no box, in large sand-gold numerals. In strip 2 the three tabs are three separate "
     "outlined shapes of the same kind; TODAY, the picked one, is the only filled one, warm cream with dark lettering."),
    ("g_by_importance", "G, sized by importance: STORE biggest, GARAGE next, tools tiny, EXIT a small cross",
     "'By importance'. The buttons are separate and deliberately NOT the same size. STORE is the biggest: a wide leaning "
     "block in warm sunset orange-rose with a shopping bag icon and its word in cream. GARAGE is next, a little smaller, "
     "a leaning block in deep aubergine glass with a car icon and its word. Then a clear gap. The three tools are three "
     "tiny separate circles in dark glass with cream icons, set close together. EXIT is the smallest: a tiny separate "
     "circle with a cross and no word, at the end. The score sits below the row in the middle with no box. In strip 2 "
     "the three tabs are three separate leaning blocks, TODAY the biggest and cream, PLATES and PASSES smaller in deep "
     "aubergine."),
    ("h_blocks_finished", "H, today's separate dark blocks finished: icons, groups, a sunset line under each",
     "'Finished blocks', the nearest to the BACK block and the cash, which the owner likes as they are. The buttons stay "
     "separate dark aubergine leaning blocks exactly like the BACK block of image 2: the same glass, the same lean, the "
     "same hairline. What changes: STORE and GARAGE each gain their small icon before the word and a short line of sunset "
     "colour along their foot, orange under STORE and violet under GARAGE; they are a little wider than the rest. After a "
     "clear gap the three tools are three separate smaller blocks with icons only. After a gap EXIT is a small block. The "
     "score sits below the row in the middle on a small leaning chip. In strip 2 the three tabs are three separate blocks "
     "of the same kind, each with a line of sunset along its foot, TODAY cream with dark lettering."),
]


def main() -> None:
    jobs = [{
        "name": "topbar4_" + key,
        "out": OUT + "topbar4_" + key + ".png",
        "refs": REFS,
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in JOBS]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "16:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "topbar4_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
