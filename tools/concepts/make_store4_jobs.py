#!/usr/bin/env python3
"""Writes tools/concepts/store4_jobs.json: the store's side card and drop cards.

The owner, 2026-11-18, of the full-store references (store3): "plates something
like this looks good: [plates_A], only thing i want to change would be this
stuff for both pages: [the gold card at the right of PLATES, ELB 6 / SELECTED /
BUY] [the gold DAILY CASE card at the right of TODAY]. this area looks nicer:
[today_B's NEW DROPS row] but could be imrpoved even more i think. generate
some more images".

So plates_A and today_B stand, and every job here is an EDIT of one of them:
  P1..P4  plates_A with only its right-hand element redone, four ways.
  T1..T4  today_B with the same four right-hand elements (so the two pages
          match) and the NEW DROPS cards redone, a different way each.
  T5, T6  two more ways to draw the drop cards.

    python3 tools/concepts/make_store4_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/store4_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
S3 = "assets/generated/ui/screens/store3/"
OUT = "assets/generated/ui/screens/store4/"
PLATES = S3 + "plates_A.png"
TODAY = S3 + "today_B.png"
CHIP = "assets/generated/ui/case_layers/swatch_chrome.png"
WHY = ("Store side card and drop cards (the owner, 2026-11-18: 'plates something like this looks good ... only thing "
       "i want to change would be this stuff for both pages [the gold card at the right] ... [the drops row] looks "
       "nicer but could be imrpoved even more ... generate some more images')")

STYLE = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame).

THIS IS AN EDIT OF IMAGE 1, a page of that store the owner already likes. Keep image 1 exactly wherever the task below does not name a change: the top row (Roblox's controls, the STORE block, the four tabs, the cash chip), the wide leaning banner with its painting, every word and number, the lettering (one heavy italic condensed face in capitals, cream on dark, prices in gold), the blurred game behind, the dimmed panes of the neighbouring pages at the edges, the margins and the grid. The changed parts must look made by the same hand as the rest: deep aubergine glass, gold used sparingly, real materials with contact shadows, warm sunset light.

RULES: exactly one sunset-orange button on the page; no real car brands or badges; add no Arabic lettering; no small grey descriptive blurbs or taglines; no neon over everything, no sparkles, no lens flares; tap targets big enough for a thumb; everything buildable from rectangles, rounded corners, outlines, gradients, pictures and text."""

# The right-hand element, the same four ways on both pages.
SIDE_PLATES = {
    "poster": ("THE RIGHT-HAND ELEMENT BECOMES A LEANING POSTER. Remove the gold-outlined card (ELB 6, the plate, SELECTED) and "
               "the button under it. In their place, one tall poster that leans like the banner, with a thin light edge and no "
               "gold frame: its painting fills it edge to edge, a close view of the ELB 6 plate bolted to a white car's rear "
               "bumper in low sunset light, the plate large and sharp; ELB 6 and the small KSA chip over the painting's top; the "
               "orange BUY 500,000 with its coin is the poster's own foot, joined to it with the same lean. The word SELECTED is gone."),
    "stage": ("THE RIGHT-HAND ELEMENT LOSES ITS CARD. Remove the gold-outlined card (ELB 6, the plate, SELECTED). In its place "
              "nothing is boxed: the ELB 6 plate stands free over the blurred game as a real pressed-metal plate, large, turned a "
              "few degrees, with embossed characters, a soft pool of warm light under it and a clear shadow; ELB 6 and the KSA "
              "chip in cream above it, 500,000 with its coin in gold under it, and the orange BUY 500,000 below, the same size "
              "and place as now. The word SELECTED is gone."),
    "glass": ("THE RIGHT-HAND ELEMENT BECOMES ONE GLASS BLOCK. Remove the thick gold outline and the word SELECTED. The card is "
              "dark aubergine glass with a thin light top edge and a soft shadow, its top right corner cut off on a slant; the "
              "ELB 6 plate is drawn larger than before as a real pressed-metal plate that overlaps the card's top edge a little, "
              "with a glow of warm light behind it; ELB 6 and the KSA chip under the plate; the orange BUY 500,000 is no longer "
              "hanging below: it is the card's own bottom, full width, sharing the card's rounded lower corners."),
    "wide": ("THE RIGHT-HAND ELEMENT GOES. Remove the gold-outlined card and the button under it entirely. The banner now runs the "
             "full width of the page, its painting widened (more road and palms, the same car and plate), and carries the action: "
             "the orange BUY 500,000 with its coin is a leaning block set into the banner's bottom right corner where the price "
             "tag was. The region tabs, the search box and the row of plate cards also run the full width, the row now eight "
             "cards (add KSA 77 and HJL 900 in the same style, Latin letters only)."),
}
SIDE_TODAY = {
    "poster": ("THE RIGHT-HAND ELEMENT BECOMES A LEANING POSTER. Remove the gold-outlined DAILY CASE card and the button under "
               "it. In their place, one tall poster that leans like the DESERT GOLD banner, with a thin light edge and no gold "
               "frame: its painting fills it edge to edge, the red steel toolbox on a wooden workbench in a dim brick workshop "
               "under one warm hanging lamp; DAILY CASE over the painting's top in big cream capitals, FREE on a small dark tag; "
               "the orange OPEN TODAY'S CASE is the poster's own foot, joined to it with the same lean."),
    "stage": ("THE RIGHT-HAND ELEMENT LOSES ITS CARD. Remove the gold-outlined card. Nothing is boxed: the red toolbox stands "
              "free over the blurred game, large and real, on a soft pool of warm light with a clear shadow, its lid a finger "
              "open with gold light coming out; DAILY CASE in big cream capitals above it, FREE in gold under it, and the orange "
              "OPEN TODAY'S CASE below, the same size and place as now."),
    "glass": ("THE RIGHT-HAND ELEMENT BECOMES ONE GLASS BLOCK. Remove the thick gold outline. The card is dark aubergine glass "
              "with a thin light top edge and a soft shadow, its top right corner cut off on a slant; the red toolbox is drawn "
              "larger than before and overlaps the card's top edge a little, with a glow of warm light behind it; DAILY CASE "
              "under it in big cream capitals with FREE in gold; the orange OPEN TODAY'S CASE is no longer hanging below: it is "
              "the card's own bottom, full width, sharing the card's rounded lower corners."),
    "wide": ("THE RIGHT-HAND ELEMENT GOES. Remove the gold-outlined DAILY CASE card and the button under it entirely. The DESERT "
             "GOLD banner now runs the full width of the page, its painting widened. The daily case moves into the row under it "
             "as that row's first card, twice as wide as a drop card: the red toolbox at its left, DAILY CASE and FREE at its "
             "right, and the orange OPEN TODAY'S CASE along its foot. The six drop cards follow it in the same row."),
}
# The NEW DROPS cards. Same six drops, same names and prices as image 1.
DROPS = {
    "chip": ("THE NEW DROPS CARDS, REDRAWN. Each paint is shown as the game's own paint chip: a rounded pillow-shaped tile of "
             "glossy metallic lacquer in that paint (image 2 shows the chip's shape and gloss in chrome; colour it as each "
             "paint), tilted a little, catching one bright sunset highlight, with a contact shadow. BLUE FLAME, which is an "
             "exhaust flame and not a paint, is a chip with a blue-to-violet flame gradient. Behind each chip a soft glow of "
             "its own colour; the small rarity mark stays at the top left; the name and the darker price foot stay."),
    "tier": ("THE NEW DROPS CARDS, REDRAWN. Keep the sprayed paint swatch but make it the star: larger, wet and glossy with a "
             "bright streak of light across it, breaking a little over the card's top edge. Each card gets a thin bright line "
             "along its top in its rarity's colour (blue for the two rare ones, purple for the three epic ones, none for the "
             "common one) and a soft glow of the paint's own colour low in the card. The price foot becomes a small leaning "
             "dark tag that overlaps the card's bottom edge, like the banner's price tag."),
    "car": ("THE NEW DROPS CARDS, REDRAWN. Each paint is shown on a car: a small three-quarter front view of the game's plain "
            "sedan (no badge) painted in that paint, glossy, standing on a dark reflective floor inside the card with a soft "
            "pool of light. BLUE FLAME, an exhaust flame, shows the sedan's rear corner with a blue flame from its exhaust. The "
            "rarity mark stays at the top left, the name under the car, the darker price foot at the bottom."),
    "lean": ("THE NEW DROPS CARDS, REDRAWN. The six cards lean like the top row's tabs (parallelograms, all the same lean, "
             "sitting shoulder to shoulder with a thin gap). The upper two thirds of each is the paint itself, filling the "
             "card edge to edge as wet glossy lacquer with one long highlight; BLUE FLAME is a blue-to-violet flame. Under it "
             "a dark band with the name in cream and the price in gold on one line. The rarity mark sits at the top left."),
    "ball": ("THE NEW DROPS CARDS, REDRAWN. Each paint is shown as a polished sphere of that paint, like a painter's sample "
             "ball: glossy metallic lacquer with the sunset reflected in it, a bright highlight, a soft shadow under it, "
             "floating a little above the card's floor. BLUE FLAME is a sphere of blue-to-violet flame colour with a small "
             "flame licking off it. The cards get a faint glow of the paint's colour behind the sphere; the rarity mark, the "
             "name and the darker price foot stay."),
    "panel": ("THE NEW DROPS CARDS, REDRAWN. Each paint is shown on a painter's sample panel: a small curved piece of car "
              "bodywork (a moulded fender-shaped sample) sprayed in that paint, glossy, catching a long sunset reflection along "
              "its curve, with a contact shadow. BLUE FLAME is an exhaust tip with a blue flame. The rarer cards (the ones "
              "priced in R$) have a gold outline, the others a quiet aubergine one; the rarity mark, the name and the darker "
              "price foot stay."),
}

jobs = []
for i, key in enumerate(["poster", "stage", "glass", "wide"], 1):
    jobs.append({"name": f"plates_{i}_{key}", "what": f"{WHY}: plates, side element '{key}'", "refs": [PLATES],
                 "out": f"{OUT}plates_{i}_{key}.png",
                 "prompt": "IMAGE 1 is the store's PLATES page. THE TASK: change only its right-hand element.\n\n" + SIDE_PLATES[key]})
PAIRS = [("poster", "chip"), ("stage", "tier"), ("glass", "car"), ("wide", "lean"), ("poster", "ball"), ("glass", "panel")]
for i, (side, drop) in enumerate(PAIRS, 1):
    refs = [TODAY] + ([CHIP] if drop == "chip" else [])
    jobs.append({"name": f"today_{i}_{side}_{drop}", "what": f"{WHY}: today, side element '{side}', drop cards '{drop}'",
                 "refs": refs, "out": f"{OUT}today_{i}_{side}_{drop}.png",
                 "prompt": ("IMAGE 1 is the store's TODAY page. THE TASK: change two things only, its right-hand element and "
                            "its NEW DROPS cards (the six drops keep their names and prices: RIYADH ROSE 10,000, BLUE FLAME "
                            "10,000, ELECTRIC BLUE 9,000, COPPER 9,000, MIDNIGHT PURPLE R$ 99, ROSE GOLD R$ 99).\n\n"
                            + SIDE_TODAY[side] + "\n\n" + DROPS[drop])})

spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/store4_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
