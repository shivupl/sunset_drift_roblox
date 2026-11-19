#!/usr/bin/env python3
"""Writes tools/concepts/store5_jobs.json: idea images of the store's CASE page.

The owner, 2026-11-19, with TODAY and PLATES built to their picks: "rearrange
the pages to put cases before plates, then make some generated idea images of
the cases page whcih basically just builds off of the case on the main page if
that makes sense".

So the page starts from TODAY's own daily case: the red toolbox standing free on
its pool of warm light. Image 1 of every job is TODAY as the game draws it now
(the look, and the toolbox itself); image 2 is the CASE page as it is now (what
it holds, not how it looks). CASE is now the page beside TODAY on the rail, so
several takes place the toolbox where the slide from TODAY would carry it.

    python3 tools/concepts/make_store5_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/store5_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REFS = "assets/generated/ui/store7/refs/"
OUT = "assets/generated/ui/screens/store5/"
WHY = ("CASE page ideas (the owner, 2026-11-19: 'make some generated idea images of the cases page whcih "
       "basically just builds off of the case on the main page')")

STYLE = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only).

IMAGE 1 IS THE GAME NOW: the store's TODAY page. Draw the store's CASE page so it looks like the very next page of the same store. Keep from image 1, exactly: the top row (the dark leaning STORE block with its back chevron, then the four tabs in this order: TODAY, CASE, PLATES, PASSES, with CASE now the cream tab and TODAY a dark one; the cash chip with the gold coin and 2,000,000 at the right), the softly blurred desert highway at dusk behind everything, the lettering (one heavy italic condensed face in capitals, cream on dark, gold for prices and numbers), the cards' style (deep aubergine glass, a small word at the top left, a thin line of colour along the top, a darker foot), the one sunset-orange leaning button with dark lettering.

THE PAGE BUILDS OFF IMAGE 1'S DAILY CASE: the red steel toolbox at image 1's right, standing free with no card round it, on a pool of warm golden light with a soft shadow, under the words DAILY CASE. On the CASE page that same toolbox, the same object in the same paint, is the hero.

Image 2 is the CASE page as it is today: use it only for WHAT THE PAGE HOLDS, never for its look (its flat drawn toolbox and plain tiles are what is being replaced). It holds: the name DAILY CASE; a small chip FREE - EVERY DAY; a streak of seven days as seven small marks numbered 1 to 7, the first one filled and the seventh a diamond; two small tabs CASE and SCRAP with CASE picked; the five tiers and their chances: LEGENDARY 0.50% (gold), EPIC 3.5% (purple), RARE 11% (blue), UNCOMMON 25% (teal), COMMON 60% (grey); and the orange button OPEN TODAY'S CASE.

The store is one sideways rail: the TODAY page's dark pane waits, dimmed, at the left edge, and the PLATES page's at the right edge.

RULES: only the words listed above, nothing else written; exactly one orange button; no Arabic lettering; no real brands; no small grey descriptive blurbs or taglines; no neon over everything, no sparkles, no lens flares; tap targets big enough for a thumb; everything buildable from rectangles, rounded corners, outlines, gradients, pictures and text."""

JOBS = [
    ("case_1_grown",
     "TAKE 1, THE TOOLBOX GROWN: the toolbox stands free at the LEFT of the page, about twice the size it has in image 1, shut, on a wide pool of warm light, with DAILY CASE in big cream capitals above it, the FREE - EVERY DAY chip beside the name and the seven streak marks in a row under it. At the right: the small CASE and SCRAP tabs, then the five tiers as five tall cards in one row in the style of image 1's drop cards, each holding a glossy wet swatch of paint glowing in its tier's colour, the tier's name under it and its chance on the darker foot, a thin line of the tier's colour along the card's top. Under the cards, at the right, the orange OPEN TODAY'S CASE."),
    ("case_2_open",
     "TAKE 2, THE LID UP: the toolbox stands free in the MIDDLE of the page, large, its lid tipped open and warm golden light pouring out of it. Out of the light rise the five tiers as five cards fanned in a shallow arc above the box, like a hand of cards, LEGENDARY in the middle and highest: each card in the style of image 1's drop cards with its tier's colour glowing behind a glossy swatch, its name and its chance. DAILY CASE in big cream capitals at the top left with the FREE - EVERY DAY chip; the seven streak marks in a row at the bottom left; the small CASE and SCRAP tabs at the top right; the orange OPEN TODAY'S CASE at the bottom right."),
    ("case_3_banner",
     "TAKE 3, TODAY'S OWN ARRANGEMENT: the page is laid out exactly like image 1, piece for piece, so the rail slides between two pages of one shape. Where image 1 has the DESERT GOLD banner: a wide leaning banner of the same size and lean, its painting a dim brick workshop with a wooden bench under one hanging lamp, DAILY CASE in big cream capitals at its left, the FREE - EVERY DAY chip on the dark tab at its top corner and the seven streak marks on the dark tag at its foot. Where image 1 has NEW DROPS and its six cards: the small CASE and SCRAP tabs, then the five tiers as five tall cards in the same style, each with a glossy wet swatch glowing in its tier's colour, its name and its chance on the foot. Where image 1 has the toolbox: the same toolbox in the same place and size, standing free on its pool of light, FREE in gold under it and the orange OPEN TODAY'S CASE under that."),
    ("case_4_ladder",
     "TAKE 4, THE LADDER: the toolbox stands free at the LEFT, large, shut, on its pool of warm light, DAILY CASE in big cream capitals above it with the FREE - EVERY DAY chip. At the right the five tiers are a ladder of five leaning dark rows, one above the other, LEGENDARY at the top: each row has a bar of its tier's colour at its left end, the tier's small mark, the tier's name in cream and its chance in gold at the right end. The small CASE and SCRAP tabs sit above the ladder; the orange OPEN TODAY'S CASE is the ladder's foot, the same width as the rows. The seven streak marks run in a row along the bottom of the page under the toolbox."),
    ("case_5_inside",
     "TAKE 5, WHAT IS INSIDE: the toolbox stands free at the LEFT, large, its lid a finger open with a line of gold light, on its pool of warm light, DAILY CASE above it, the seven streak marks under it. At the right, on dark aubergine glass, five rows, one for each tier, LEGENDARY at the top: at the row's left the tier's mark and name in its colour with its chance in gold, and along the row three small things that tier can drop, drawn the way image 1's cards draw theirs: a glossy wet swatch of paint, a car wheel, an exhaust tip, a tail lamp, in colours that suit the tier. The small CASE and SCRAP tabs above the rows; the FREE - EVERY DAY chip beside the name; the orange OPEN TODAY'S CASE at the bottom right."),
    ("case_6_week",
     "TAKE 6, THE WEEK: the streak is the page's banner. Across the top left, a wide leaning dark banner of image 1's banner's size and lean holds the week as seven small red toolboxes in a row numbered 1 to 7: the first one lit and standing in warm light with a gold tick, the next five dim and shut, the seventh larger with a gold diamond over it. DAILY CASE in big cream capitals on the banner's left, the FREE - EVERY DAY chip on its top tab. Under the banner: the small CASE and SCRAP tabs and the five tiers as five tall cards in the style of image 1's drop cards, each with a glossy swatch glowing in its tier's colour, its name and its chance. At the right, where image 1 has it: the big toolbox standing free on its pool of light, FREE in gold under it and the orange OPEN TODAY'S CASE under that."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": [REFS + "today_now.jpg", REFS + "case_now.jpg"],
         "out": f"{OUT}{n}.png", "prompt": prompt} for n, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/store5_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
