#!/usr/bin/env python3
"""Writes tools/concepts/store9_jobs.json: the store's PASSES page, more references.

The owner, 2026-11-19, of three of the store3 passes takes: "make some more
refferences, this type colors/poping: [passes_B] [passes_D_split] with this similar
shape type: [passes_A]". So: passes_A's two big leaning poster cards side by side,
painted and lit as vividly as passes_B (hot pink and orange smoke, gold outlines) and
passes_D_split (huge lettering over a blazing painting).

Image 1 of every job is the store as built today (its top row has no CASE tab now);
images 2 to 4 are the three takes the owner named.

    python3 tools/concepts/make_store9_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/store9_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/store9/"
NOW = "assets/generated/ui/refs/current/emu/built_store_set_shut.jpg"
S3 = "assets/generated/ui/screens/store3/"
SHAPE, POP_B, POP_D = S3 + "passes_A.png", S3 + "passes_B.png", S3 + "passes_D_split.png"
REFS = [NOW, SHAPE, POP_B, POP_D]
WHY = ("PASSES, more references (the owner, 2026-11-19: 'make some more refferences, this type colors/poping: [passes_B] "
       "[passes_D_split] with this similar shape type: [passes_A]')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone around it). The page shown is PASSES.

FOUR REFERENCE IMAGES:
- IMAGE 1 is the store as the game draws it today. Take from it the TOP ROW exactly: Roblox's own controls at the far left, then dark leaning blocks reading STORE (with a small back chevron), TODAY, PLATES, PASSES, and at the far right the dark leaning cash chip with a gold coin and 2,000,000. There are only these three tabs; on this page PASSES is the cream block with dark lettering and TODAY is dark. Take from it also the lettering (one heavy italic condensed face in capitals), and the game behind the store: the desert highway at dusk, softly blurred and dimmed.
- IMAGE 2 is the SHAPE the owner wants: the two passes as two big LEANING POSTER CARDS side by side, parallelograms whose left and right sides lean to the right, with barely rounded corners and a thin gold outline, the picked one forward and a little larger. (Its top row is an old one with a CASE tab: do not copy that row.)
- IMAGES 3 and 4 are the COLOUR AND POP the owner wants: paintings that blaze (hot pink, magenta and orange tyre smoke lit from behind, a vivid orange to violet sunset sky, a royal maroon and gold dusk), gold outlines that look like gold, very large crisp titles, strong contrast between the lit painting and the deep aubergine glass under it. As vivid as these, never duller. (Their card shapes are NOT wanted: image 3's cards are upright and rounded, image 4's are wide banners.)

WHAT THE PAGE HOLDS, exactly these two passes and these words:
- 2x CASH with the small word PASS: a tan mid-size sedan sliding sideways in thick tyre smoke on the highway at sunset. One line with a small gold icon: EVERY SLIDE BANKS DOUBLE, FOREVER. Price R$ 129.
- VIP with the small word PASS: a long champagne-gold luxury sedan, parked or rolling slowly, under warm light. Four lines with small gold icons: VIP TAG IN CHAT; 15% OFF CARS AND PARTS; +1,500 CASH WITH EVERY DAILY CASE; THE ROYAL MAROON PAINT. Price R$ 449.
- 2x CASH is the picked pass: it carries the one sunset-orange leaning button, BUY R$ 129. VIP shows its price only.

RULES: the cars are the game's own plain cars: no real maker's grille, badge, emblem or wheel logo anywhere (a plain horizontal-bar grille); no Arabic lettering anywhere, on plates, signs or coins (Latin letters and Western numerals only); only the words named here; no other sentences, taglines or stats; exactly one orange button on the whole screen; no sparkles, no particles, no lens flares, no neon tubes; even margins; everything buildable from slanted shapes, outlines, gradients, pictures and text."""

JOBS = [
    ("passes_e_posters",
     "TAKE E, IMAGE 2 IN IMAGE 3'S COLOURS: keep image 2's arrangement element for element (two leaning poster cards side by side "
     "filling the page under the top row, 2x CASH at the left forward and a little larger, VIP at the right; in each, the painting "
     "across the top half to the card's slanted edges, the title large, the lines, the price, and the orange BUY R$ 129 along the "
     "foot of the 2x CASH card). Repaint both paintings as vividly as image 3: the 2x CASH sedan throwing a huge cloud of hot pink, "
     "magenta and orange smoke lit from behind by the low sun; the VIP sedan in a pool of warm gold light against deep royal "
     "maroon. Each card's outline bright gold; the lower half of each card clean deep aubergine glass."),
    ("passes_f_bleed",
     "TAKE F, THE PAINTING IS THE CARD: image 2's two leaning poster cards side by side, but each card's painting fills the WHOLE "
     "card from its top edge to its foot and to both slanted sides, as vivid as images 3 and 4. The title stands very large over "
     "the painting's upper left, PASS small beside it. The lines sit on a dark translucent leaning plate across the card's lower "
     "third, the painting still glowing round it. The price is a small dark leaning tag on the card's bottom left corner, as the "
     "price tags of image 4. The orange BUY R$ 129 is at the bottom right corner of the 2x CASH card, inside its slanted side. "
     "2x CASH: the smoke fills the card's right half in hot pink and orange. VIP: maroon and gold dusk, the sedan large."),
    ("passes_g_bigtype",
     "TAKE G, IMAGE 4'S LETTERING ON IMAGE 2'S CARDS: image 2's two leaning poster cards side by side. In each, the title is HUGE "
     "as in image 4 (2x CASH and VIP in cream italic capitals about a third of the card's width tall, PASS small under its right "
     "end), standing half over the painting and half over the glass below it. The painting fills the top three fifths of each "
     "card, as vivid as image 4: 2x CASH an orange and magenta sunset with gold-lit smoke; VIP a maroon and gold dusk. Under "
     "the title the lines in a tidy column with gold icons, each on its own thin dark leaning strip as in image 4. The price in "
     "gold at the card's bottom left; the orange BUY R$ 129 at the bottom right of the 2x CASH card."),
    ("passes_h_breakout",
     "TAKE H, THE CAR COMES OUT OF THE CARD: image 2's two leaning poster cards side by side, each a little shorter so there is "
     "room above them. In each card the vivid painting fills the top half (colours of image 3), and the CAR IS LARGER THAN ITS "
     "CARD: the 2x CASH sedan slides out past the card's top edge and right side, its roof and its pink and orange smoke rising "
     "above the card's gold outline; the VIP sedan's nose and roof stand out past its card's top edge. The cars cast a soft "
     "shadow on the card. Title large at each card's upper left, lines and price on the deep aubergine glass below, the orange "
     "BUY R$ 129 along the foot of the 2x CASH card."),
    ("passes_i_split",
     "TAKE I, EACH CARD SPLIT BY A SLANT: image 2's two leaning poster cards side by side, each wider than tall. Inside each card "
     "one slanted line, parallel to the card's sides, divides it: the LEFT three fifths is the painting to the card's edges (as "
     "vivid as images 3 and 4: 2x CASH in hot pink and orange smoke, VIP in maroon and gold), with the title very large over its "
     "lower left; the RIGHT two fifths is deep aubergine glass holding the lines with their gold icons, the price in gold, and "
     "for 2x CASH the orange BUY R$ 129 at its foot. The dividing line is a thin bright gold hairline."),
    ("passes_j_pair",
     "TAKE J, ONE PAIR: image 2's two leaning poster cards made as wide as the page allows and set so close that they share one "
     "slanted seam down the middle, like two halves of one long leaning board, 2x CASH the left half and VIP the right, a thin "
     "gold hairline between them and one gold outline round both. The painting runs across the top three fifths of each half, "
     "as vivid as image 4: at the left a blazing orange and magenta sunset with the sedan in gold-lit pink smoke, at the right "
     "a maroon and gold dusk with the champagne sedan; the two skies meet at the seam. Titles very large at each half's upper "
     "left. Below, on deep aubergine glass, each half's lines and price. The 2x CASH half is brighter and its outline thicker; "
     "the orange BUY R$ 129 is at its foot."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": REFS, "out": f"{OUT}{n}.png", "prompt": prompt} for n, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/store9_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
