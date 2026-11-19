#!/usr/bin/env python3
"""Writes tools/concepts/store6_jobs.json: TODAY's daily case as the way into CASE.

The owner, 2026-11-19, of a crop of store5/case_5_inside (the name DAILY CASE
with its FREE - EVERY DAY chip, the toolbox a finger open, the seven-day streak
under it): "have something like this be on the main page: [the crop], when u
click it it takes /transforms into the next page if that makes sense - generate
ideas".

Two TODAY frames carry that element at the page's right (with and without the
orange button). Then three ways the tap could turn TODAY into CASE, each as a
half-way frame and the CASE page it lands on, chained from the first TODAY frame
so the store, the toolbox and the element stay the same through a flow:
  slide   the element is the same block on both pages and rides across the screen
  open    the lid tips up and the page comes out of the box
  grow    the toolbox grows to the page's hero while TODAY falls away

    python3 tools/concepts/make_store6_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/store6_jobs.json --workers 1 --gap 12 --only today_a today_b
    python3 tools/concepts/replicate_concepts.py tools/concepts/store6_jobs.json --workers 1 --gap 12 --only slide_mid slide_end open_mid open_end grow_mid grow_end
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REFS = "assets/generated/ui/store7/refs/"
S5 = "assets/generated/ui/screens/store5/"
OUT = "assets/generated/ui/screens/store6/"
START = OUT + "today_a.png"
WHY = ("TODAY's case as the way into CASE (the owner, 2026-11-19: 'have something like this be on the main page "
       "[DAILY CASE, FREE - EVERY DAY, the toolbox ajar, the streak], when u click it it takes /transforms into the "
       "next page ... generate ideas')")

RULES = """RULES: only the words named here and already in image 1, nothing else written; no Arabic lettering; no real brands; no small grey descriptive blurbs or taglines; no neon over everything, no sparkles, no lens flares; at most one orange button; everything buildable from rectangles, rounded corners, outlines, gradients, pictures and text."""

EDIT = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame).

THIS IS AN EDIT OF IMAGE 1, the store's TODAY page as the game draws it now. Keep image 1 exactly wherever the task does not name a change: the top row (the STORE block, the tabs TODAY, CASE, PLATES, PASSES with TODAY the cream one, the cash chip), the DESERT GOLD banner, the NEW DROPS line and its six cards, every word and number, the blurred road behind.

""" + RULES

FLOW = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame).

IMAGE 1 IS THE STORE'S TODAY PAGE, the frame this one follows. At its right stands the daily case: the words DAILY CASE with the chip FREE - EVERY DAY, the red toolbox a finger open with a line of gold light, standing free on a pool of warm light, and under it the streak of seven days (seven marks numbered 1 to 7, the first filled, the seventh a diamond). The player has just tapped that toolbox. Keep the same store: the same top row in the same place (the STORE block, the tabs TODAY, CASE, PLATES, PASSES, the cash chip reading 2,000,000), the same lettering, the same blurred desert highway behind, the same red toolbox (the same object, the same paint), the same card and glass style.

The CASE page holds, besides that element: two small tabs CASE and SCRAP with CASE picked; the five tiers and their chances: LEGENDARY 0.50% (gold), EPIC 3.5% (purple), RARE 11% (blue), UNCOMMON 25% (teal), COMMON 60% (grey); and the orange button OPEN TODAY'S CASE.

""" + RULES

ELEMENT = ("Image 2 is the element to put there: the words DAILY CASE in big cream italic capitals with a small outlined chip "
           "FREE - EVERY DAY beside them; under them the red toolbox standing free, its lid a finger open with a line of warm "
           "gold light showing along the gap, on a pool of warm light with a soft shadow; under the toolbox the streak of "
           "seven days: seven small marks joined by a thin line and numbered 1 to 7, the first a filled cream disc, the next "
           "five empty rings, the seventh an empty diamond.")

JOBS = [
    ("today_a", [REFS + "today_now.jpg", REFS + "case_element.png"], EDIT,
     "THE TASK: change only the daily case at image 1's right (the words DAILY CASE, the shut toolbox, FREE and the orange "
     "button). " + ELEMENT + " It takes the same place and about the same room as image 1's daily case, the toolbox a "
     "little larger. There is NO orange button and no word FREE under it: the toolbox itself is what is tapped. The CASE "
     "page's dark pane still waits, dimmed, at the right edge."),
    ("today_b", [REFS + "today_now.jpg", REFS + "case_element.png"], EDIT,
     "THE TASK: change only the daily case at image 1's right (the words DAILY CASE, the shut toolbox and FREE; the orange "
     "button stays). " + ELEMENT + " It takes the same place as image 1's daily case, a little smaller so that the orange "
     "OPEN TODAY'S CASE keeps its place and size under the streak. The word FREE on its own is gone (the chip says it). "
     "The CASE page's dark pane still waits, dimmed, at the right edge."),
    ("slide_mid", [START, S5 + "case_5_inside.png"], FLOW,
     "THIS FRAME: HALF WAY THROUGH A SLIDE. The whole daily case element (the words, the chip, the toolbox, the streak) is "
     "one block that belongs to both pages, and it is riding across the screen from the right toward the left: draw it in "
     "the MIDDLE of the frame, unchanged, a little larger than in image 1. To its left, TODAY's banner and drop cards are "
     "sliding off the left edge, half out of the frame and dimmed. To its right, the CASE page's own part is sliding in "
     "from the right edge, half in the frame: a dark aubergine glass panel with the small CASE and SCRAP tabs and five "
     "rows, one for each tier, as image 2 draws them (the tier's mark, name and chance at the row's left, three small "
     "things it can drop along the row). In the top row the cream tab is half way between TODAY and CASE. No orange button "
     "yet."),
    ("slide_end", [START, S5 + "case_5_inside.png"], FLOW,
     "THIS FRAME: THE CASE PAGE, ARRIVED, laid out as image 2. The daily case element (the words DAILY CASE with the FREE - "
     "EVERY DAY chip, the toolbox a finger open on its pool of light, the streak of seven under it) now stands at the LEFT "
     "of the page, the same block as in image 1, a little larger. At the right, on dark aubergine glass: the small CASE "
     "and SCRAP tabs, then five rows, one for each tier, LEGENDARY at the top, each with the tier's mark, name in its "
     "colour and chance in gold at its left and three small things that tier can drop along the row (a glossy wet swatch "
     "of paint, a car wheel, an exhaust tip, a tail lamp). The orange OPEN TODAY'S CASE at the bottom right. In the top "
     "row CASE is the cream tab. TODAY's pane waits dimmed at the left edge, the PLATES page's at the right edge."),
    ("open_mid", [START, S5 + "case_2_open.png"], FLOW,
     "THIS FRAME: HALF WAY THROUGH THE BOX OPENING INTO A PAGE. The toolbox has moved to the middle of the frame and grown, "
     "and its lid is half way up, warm golden light pouring out of the gap. Out of that light the five tier cards are "
     "flying up and outward, small and tilted, still close to the box, each glowing in its tier's colour, on their way to "
     "the fan image 2 shows. TODAY's banner and drop cards are falling back and fading at the left, dimmed and smaller. "
     "The words DAILY CASE and the chip have moved toward the top left; the streak of seven toward the bottom left. In "
     "the top row the cream tab is half way between TODAY and CASE. No orange button yet."),
    ("open_end", [START, S5 + "case_2_open.png"], FLOW,
     "THIS FRAME: THE CASE PAGE, ARRIVED, laid out as image 2. The toolbox stands free in the middle of the page, large, "
     "its lid tipped open and warm golden light pouring out. Above it the five tiers are five cards fanned in a shallow "
     "arc like a hand of cards, LEGENDARY in the middle and highest, each card deep aubergine with its tier's colour "
     "glowing behind its mark, its name and its chance. DAILY CASE in big cream capitals at the top left with the FREE - "
     "EVERY DAY chip under it; the streak of seven marks, numbered 1 to 7, the first filled and the seventh a diamond, at "
     "the bottom left; the small CASE and SCRAP tabs at the top right; the orange OPEN TODAY'S CASE at the bottom right. "
     "In the top row CASE is the cream tab. TODAY's pane waits dimmed at the left edge, the PLATES page's at the right edge."),
    ("grow_mid", [START, S5 + "case_4_ladder.png"], FLOW,
     "THIS FRAME: HALF WAY THROUGH THE TOOLBOX GROWING INTO THE PAGE'S HERO. The toolbox is moving from the right toward "
     "the left of the frame and growing: draw it left of the middle, about one and a half times its size in image 1, its "
     "lid still a finger open, its pool of light wider and brighter. The words DAILY CASE and the chip ride above it, the "
     "streak under it. TODAY's banner and drop cards are shrinking back and fading behind it at the left. From the right "
     "edge the tiers are arriving as leaning dark rows, one after another, staggered like steps coming in: the top two "
     "(LEGENDARY, EPIC) nearly in place, the lower three still further right and fainter, each with a bar of its tier's "
     "colour, its name and its chance. In the top row the cream tab is half way between TODAY and CASE. No orange button "
     "yet."),
    ("grow_end", [START, S5 + "case_4_ladder.png"], FLOW,
     "THIS FRAME: THE CASE PAGE, ARRIVED, laid out as image 2. The toolbox stands free at the LEFT, large, its lid a finger "
     "open with a line of gold light, on a wide pool of warm light, DAILY CASE in big cream capitals above it with the "
     "FREE - EVERY DAY chip, the streak of seven marks numbered 1 to 7 under it. At the right the five tiers are a ladder "
     "of five leaning dark rows, LEGENDARY at the top: each row a bar of its tier's colour at its left end, the tier's "
     "small mark, its name in cream and its chance in gold at the right end. The small CASE and SCRAP tabs above the "
     "ladder; the orange OPEN TODAY'S CASE is the ladder's foot, as wide as the rows. In the top row CASE is the cream "
     "tab. TODAY's pane waits dimmed at the left edge, the PLATES page's at the right edge."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": refs, "out": f"{OUT}{n}.png", "style": style, "prompt": prompt}
        for n, refs, style, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": ""},
        "jobs": jobs}
(ROOT / "tools/concepts/store6_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
