#!/usr/bin/env python3
"""Writes tools/concepts/store8_jobs.json: the set's banner on TODAY, opened.

The owner, 2026-11-19, of TODAY's DESERT GOLD banner and a sketch of it as a taller
panel: "for the upper thing when u click it it should expand down kind of into
something like this [the sketch] and display all the items that come in that pack
and push the other shop items out of the way. make some refference photos for now".

Five ways the opened banner could look, each an edit of the page as built
(refs/today_now.jpg), and one half-way frame. The owner picked set_c ("this: [set_c]"),
so the last job is the picture its build needs: the panel's painting alone.

    python3 tools/concepts/make_store8_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/store8_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REFS = "assets/generated/ui/store8/refs/"
SCREENS = "assets/generated/ui/screens/store8/"
NOW = REFS + "today_now.jpg"
SKETCH = REFS + "owner_open.png"
WHY = ("the set's banner on TODAY, opened (the owner, 2026-11-19: 'when u click it it should expand down... and display "
       "all the items that come in that pack and push the other shop items out of the way')")

EDIT = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game, on a landscape phone (a wide 21:9 frame).

THIS IS AN EDIT OF IMAGE 1, the store's TODAY page as it is now. Keep image 1 exactly wherever the task does not name a change: the top row (STORE, TODAY, PLATES, PASSES and the cash 2,000,000), the heavy italic capital lettering, the dusk purple and sand gold colours, the slanted left and right ends of the banner, the look of the four NEW DROPS cards, the blurred highway behind everything.

THE MOMENT: the player has just tapped the DESERT GOLD banner. The banner has opened: it has grown DOWNWARD into a taller panel that shows the four items the set holds, and it has pushed the rest of the page out of its way.

THE SET'S FOUR ITEMS, each drawn with its picture, a small label and its name, in the lettering of image 1's cards:
1. label PAINT, name DUNE GOLD: a brushed swatch of warm metallic gold paint.
2. label RIMS, name GOLD: a gold alloy wheel in its tyre.
3. label SUN STRIP, name TARAT: a short amber banner strip with a thin dark edge, as stuck across the top of a windscreen; plain, NOTHING written on it.
4. label LIGHTS, name AMBER: one car headlight glowing amber.

RULES: only the words named here and those already in image 1, nothing else written; no sentences, no descriptions, no taglines, no stats; no Arabic lettering anywhere; no real brands or badges on the car; no sparkles, no particles, no lens flares; at most one orange button on the whole screen."""

DROPS_DOWN = ("NEW DROPS has been pushed down by the panel: its label and only the top slice of its four cards still show "
              "along the bottom edge of the screen, cut off by the screen's edge. ")
CASE_STAYS = "The DAILY CASE at the right, its red toolbox and the seven day marks, is exactly as in image 1. "

JOBS = [
    dict(name="set_a", refs=[NOW], out=SCREENS + "set_a.png",
         prompt="THE TASK: the panel keeps image 1's banner as its top part, unchanged: the same width, the same slanted "
         "ends, ENDS IN 5h 52m, DESERT GOLD, the price 24,000 with -35%, the same painting of the white sedan on the dusk "
         "desert road. Its lower edge has dropped so the panel is about two and a half times as tall, reaching about four "
         "fifths of the way down the screen. The four overlapping discs under the title are gone; in the panel's new lower "
         "part, on dark dusk purple, the four items stand as four equal cards in one row across the panel's width, in the "
         "style of image 1's drop cards but edged in sand gold. Under the cards' row, at the panel's bottom right, one "
         "slanted sunset-orange button reading BUY SET with a gold coin and 24,000. At the panel's top right corner, a small "
         "dark slanted chip with a white chevron pointing up. " + DROPS_DOWN + CASE_STAYS),
    dict(name="set_b", refs=[NOW], out=SCREENS + "set_b.png",
         prompt="THE TASK: the panel has grown downward AND to the right: it now runs from the page's left margin almost to "
         "the screen's right edge and down to about four fifths of the screen's height, one wide painting of the dusk "
         "desert road with palms and dunes, with slanted ends like image 1's banner. The sedan is larger, at the panel's "
         "centre right, and now WEARS the set: painted warm metallic gold, gold wheels, headlights glowing amber, an amber "
         "strip across the top of its windscreen. Top left of the panel, as in image 1: ENDS IN 5h 52m, DESERT GOLD, the "
         "price 24,000 with -35%; the four overlapping discs are gone. Along the panel's bottom left, the four items as "
         "four small equal cards in one row. At the panel's bottom right, one slanted sunset-orange button reading BUY SET "
         "with a gold coin and 24,000. The DAILY CASE has been pushed off to the right: its title and day marks are gone "
         "and only a cut-off slice of the red toolbox shows at the screen's right edge. " + DROPS_DOWN),
    dict(name="set_c", refs=[NOW], out=SCREENS + "set_c.png",
         prompt="THE TASK: the panel keeps the banner's width and slanted ends, and has grown downward to where the bottom of "
         "the NEW DROPS cards was in image 1, so it is the whole height of the page's left side. The painting of the dusk "
         "desert road fills the whole panel; the white sedan is larger, in the panel's right half. Down the panel's left "
         "side, under ENDS IN 5h 52m and DESERT GOLD, the four items are a column of four slim rows on a dark translucent "
         "plate: each row a round disc with the item's picture, then its name in heavy italic capitals; thin hairlines "
         "between the rows; no labels beside them. Along the panel's bottom: the price 24,000 with -35% at the left, and at "
         "the right one slanted sunset-orange button reading BUY SET. The four overlapping discs are gone. NEW DROPS has "
         "been pushed off the bottom of the screen: all that is left of it is one small dark slanted tab at the bottom edge "
         "of the screen, under the panel, reading NEW DROPS with a small chevron pointing down. " + CASE_STAYS),
    dict(name="set_d", refs=[NOW, SKETCH], out=SCREENS + "set_d.png",
         prompt="Image 2 is the owner's sketch of the opened panel; follow its ARRANGEMENT (not its item cards, which are "
         "another shelf's). THE TASK: the panel is the painting itself, grown downward to about four fifths of the screen's "
         "height, keeping the banner's width: the dusk desert road with palms and dunes, the white sedan large at the "
         "right middle, as in image 2. At the panel's top left, a dark translucent rounded plate as in image 2, holding: "
         "the small word SET, DESERT GOLD, ENDS IN 5h 52m, and under them the price 24,000 with -35%. The four overlapping "
         "discs are gone. Across the panel's lower part, as in image 2: a small dark slanted label reading IN THIS SET, and "
         "under it the four items as four equal cards in one row across the panel's whole width, in the style of image 1's "
         "drop cards, edged in sand gold, the painting showing between and above them. At the panel's top right, one "
         "slanted sunset-orange button reading BUY SET with a gold coin and 24,000. " + DROPS_DOWN + CASE_STAYS),
    dict(name="set_e", refs=[NOW], out=SCREENS + "set_e.png",
         prompt="THE TASK: the banner itself is exactly as in image 1, in the same place and at the same size, with its "
         "painting, ENDS IN 5h 52m, DESERT GOLD, the four overlapping discs and the price 24,000 with -35%. What has "
         "changed is that a TRAY has slid down out from under it, like a drawer pulled out of the banner's lower edge: a "
         "dark dusk purple tray a little narrower than the banner, joined to the banner's lower edge, with a thin sand gold "
         "edge and a slanted lower right corner. On the tray, the four items as four equal cards in one row, in the style "
         "of image 1's drop cards, and at the tray's right end one slanted sunset-orange button reading BUY SET with a gold "
         "coin and 24,000. Thin sand gold lines run from each of the banner's four discs down to its card on the tray. "
         + DROPS_DOWN + CASE_STAYS),
    dict(name="set_mid", refs=[NOW], out=SCREENS + "set_mid.png",
         prompt="THE TASK: this is the HALF-WAY frame of the banner opening, a fraction of a second after the tap, before it "
         "has finished. The banner's lower edge has dropped only half of the way: the panel is about one and a half times "
         "as tall as image 1's banner, its top part unchanged (ENDS IN 5h 52m, DESERT GOLD, the painting of the white "
         "sedan). The four overlapping discs under the title are in motion: they have come apart and are sliding down and "
         "outward into a row across the panel's new lower part, each one half grown into a small card, the first two "
         "further along than the last two; no names on them yet. There is NO button yet. The price 24,000 with -35% is "
         "sliding down with the panel's lower edge. NEW DROPS is being pushed down: its label and cards have moved down by "
         "about half a card's height, so the cards' lower halves are cut off by the bottom edge of the screen. "
         + CASE_STAYS),
]

# The build of set_c. The panel's painting with everything laid over it taken off (as
# today2/push_banner.png was made for the closed banner), cut to the panel's slant by
# tools/concepts/banner.swift.
ART = dict(name="set_c_art", refs=[REFS + "set_c_panel.png", "assets/generated/ui/today2/push_banner.png"],
           out="assets/generated/ui/store8/set_c_art.png", aspect_ratio="3:2", resolution="2K",
           style="Output: one painting filling the whole rectangular frame edge to edge. No text, no numbers, no "
           "interface, no border, no frame, no watermark.",
           prompt="Image 1 is a panel from a game's store screen: a painting of a dusk desert highway with a white sedan, "
           "with a title, a list of four rows, a price and a button laid over it. Image 2 is the same game's painting of "
           "that scene with nothing over it, and shows the exact style, colours and light to paint in. Paint the picture "
           "of image 1's panel ALONE, in the style of image 2. REMOVE everything laid over it: the words, the four rows "
           "with their discs and names, the dark plate behind them, the dark band along the bottom, the price, the "
           "button, the gold frame and outline, the slanted edges. Paint the road, sand and sky that are behind them. "
           "The composition is image 1's: the white sedan in the UPPER RIGHT part of the picture, about a third of the "
           "picture wide, a three-quarter front view with its nose pointing left, sliding with a little dust at its rear "
           "wheel; behind it tall palms and soft dunes under a pink and purple dusk sky; the dark asphalt road with its "
           "double yellow line running from the lower right corner up toward the left. The whole left half of the "
           "picture and its whole lower third are open road, sand and sky with nothing important in them. The sedan is "
           "the same car as image 2: no badge, no emblem, a blank grille centre, no number plate lettering. No real "
           "brands. No sparkles, no lens flares.")

jobs = []
for j in JOBS + [ART]:
    j = dict(j)
    j.setdefault("style", EDIT)
    j["what"] = f"{WHY}: {j['name']}"
    jobs.append(j)
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": ""},
        "jobs": jobs}
(ROOT / "tools/concepts/store8_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
