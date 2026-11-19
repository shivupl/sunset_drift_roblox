#!/usr/bin/env python3
"""Writes tools/concepts/store3_jobs.json: full-store references.

The owner, 2026-11-18, of the store: "next the store ( all pages) need
improvement, i like this concept: [the store's TODAY page as it is now, on the
one-rail strip] a lot and this also looks nice but needs to be a bit more
appealing/vibrant: [enhance2 store_passes_C, the passes as two leaning poster
cards]", then: "generate some full store reffences first".

So TODAY as it stands is the standard (the owner preferred it to its three
enhance2 takes), and every other page is drawn up to it. Image 1 of every job
is that page; a page's own capture is image 2 (what it holds, not how it
looks); PASSES also gets the liked take as image 3.

    python3 tools/concepts/make_store3_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/store3_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EMU = "assets/generated/ui/refs/current/emu/"
OUT = "assets/generated/ui/screens/store3/"
TODAY = EMU + "owner_store_strip.png"
PASSES_C = "assets/generated/ui/screens/enhance2/store_passes_C.png"
WHY = ("Full-store references (the owner, 2026-11-18: 'the store ( all pages) need improvement, i like this "
       "concept [TODAY on the strip] a lot ... [passes C] needs to be a bit more appealing/vibrant ... "
       "generate some full store reffences first')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone around it).

IMAGE 1 IS THE STANDARD. It is the store's TODAY page as the game draws it today, and the owner likes it a lot. Every page of the store must look like it belongs beside it: the same store, the same hand. Read these things off image 1 and keep them:
- The top row: at the far left Roblox's own controls (a round black logo button and a black rounded bar with three white icons); then the store's row of dark leaning blocks: a title block STORE with a small back chevron, then the four tabs TODAY, PLATES, CASE, PASSES, the open tab a cream block with dark lettering; at the far right a dark leaning cash chip with a gold coin and 2,000,000 in gold. Same place, same size, on every page.
- The game stays behind the store: the desert highway at dusk, softly blurred and dimmed, never a flat backdrop.
- Lettering: one heavy italic condensed face in capitals, cream on dark; prices in gold numerals with a small gold coin, or R$ for Robux prices.
- The pieces: a wide leaning BANNER with a painted sunset scene inside it (palms, dunes, a car), a small dark tag on its top edge and a dark price tag on its bottom edge; TALL ITEM CARDS in a row, deep aubergine with a soft lift of colour behind the item, a thin gold outline, the name under the item and a darker price foot; a HERO CARD with a thick gold outline, its title at the top, one real-looking object in the middle and one gold word under it; one sunset-orange leaning BUTTON with dark lettering, the only orange thing on the page.
- The store is one sideways rail: the next page's dark pane waits, dimmed, at the right edge (and the previous page's at the left edge when there is one).

WHERE IT SHOULD BE BETTER THAN IMAGE 1: richer colour and light (a warm sunset glow in the painted scenes, clean deep aubergine glass with a light top edge and a soft shadow under each card, gold that looks like gold), crisp edges, even margins on a strict grid, and every object drawn with real material and a contact shadow. Vivid, never garish.

RULES: no real car brands or badges (the cars are plain sedans and SUVs of the game's own); no Arabic lettering anywhere, on plates, coins or signs (Latin letters and Western numerals only); no small grey descriptive blurbs or taglines; no neon over everything, no sparkles, no lens flares; do not draw the small LAYOUT chip of image 1; tap targets big enough for a thumb; everything buildable from rectangles, rounded corners, outlines, gradients, pictures and text."""

PLATES_WHAT = ("THE PAGE: PLATES (the tab PLATES is the cream one). Image 2 is this page today: use it only for what the page holds, "
               "not for its look, which is too plain. It holds: four region tabs KSA, DUBAI, ABU DHABI, KUWAIT (KSA picked); a search "
               "box reading ELB 6; the plate being looked at, ELB 6, drawn large as a white Saudi-shaped licence plate (Latin letters "
               "and numerals only), with its name ELB 6 and a small KSA chip; plate cards to choose from (DEFAULT with a green tick "
               "ON CAR, ELB 6 at 500,000 coins, and four more plates such as HJW 77, DRFT 1, KSA 500, VEJ 7310 with prices); and "
               "the orange BUY 500,000.")
CASE_WHAT = ("THE PAGE: CASE (the tab CASE is the cream one). Image 2 is this page today: use it only for what the page holds, not for "
             "its look, which is too plain (a flat drawn toolbox). It holds: the free DAILY CASE, a red steel toolbox drawn as the "
             "real object of image 1's hero card; a streak of seven days as seven small marks, the first filled, the seventh a "
             "diamond; a chip FREE - EVERY DAY; two small tabs CASE and SCRAP (CASE picked); the five tiers with their chances: "
             "LEGENDARY 0.5% (gold), EPIC 3.5% (purple), RARE 11% (blue), UNCOMMON 25% (teal), COMMON 60% (grey); and the orange "
             "OPEN TODAY'S CASE.")
PASSES_WHAT = ("THE PAGE: PASSES (the tab PASSES is the cream one). Image 2 is this page today (what it holds). Image 3 is a take of "
               "it the owner calls nice 'but needs to be a bit more appealing/vibrant': the two passes as leaning poster cards. It "
               "holds two passes: 2x CASH, PASS (a tan sedan drifting in tyre smoke on the highway at sunset; one line with a small "
               "icon: EVERY SLIDE BANKS DOUBLE, FOREVER; R$ 129) and VIP, PASS (a champagne-gold luxury sedan; four lines with small "
               "icons: VIP TAG IN CHAT, 15% OFF CARS AND PARTS, +1,500 CASH WITH EVERY DAILY CASE, THE ROYAL MAROON PAINT; R$ 449). "
               "The picked pass (2x CASH) carries the orange BUY R$ 129; the other shows its price only.")

JOBS = [
    ("today_A", [TODAY],
     "THE PAGE: TODAY, image 1 itself. Keep its layout, element for element, so the two pictures could be laid over each other: "
     "the DESERT GOLD banner (ENDS IN 1d 15h on its top tag, four round set pieces, 24,000 with the -35% chip), the NEW DROPS row "
     "of six tall cards (RIYADH ROSE 10,000, BLUE FLAME 10,000, ELECTRIC BLUE 9,000, COPPER 9,000, MIDNIGHT PURPLE R$ 99, ROSE "
     "GOLD R$ 99), the DAILY CASE hero card with the red toolbox and FREE, the orange OPEN TODAY'S CASE, and the PLATES pane "
     "waiting at the right edge. Change only the finish, as described above: this is the same page on its best day."),
    ("today_B", [TODAY],
     "THE PAGE: TODAY, image 1 itself, with the same content (the DESERT GOLD banner with ENDS IN 1d 15h, its four set pieces, "
     "24,000 and -35%; NEW DROPS: RIYADH ROSE 10,000, BLUE FLAME 10,000, ELECTRIC BLUE 9,000, COPPER 9,000, MIDNIGHT PURPLE R$ 99, "
     "ROSE GOLD R$ 99; the DAILY CASE hero card with the red toolbox, FREE and the orange OPEN TODAY'S CASE; the PLATES pane at "
     "the right edge). Keep the arrangement but make it more alive: the banner's car in the set's gold paint, sliding with a "
     "little tyre smoke under a vivid orange and violet sky; each drop card showing its paint as a glossy sprayed swatch that "
     "catches the light, with the rarer cards' outlines a touch brighter; the toolbox sitting in a warm pool of light with a "
     "thin line of gold light at its lid."),
    ("plates_A", [TODAY, EMU + "built_store_strip_plates.jpg"],
     PLATES_WHAT + " TAKE A, IN TODAY'S ARRANGEMENT: a wide leaning banner across the top left like DESERT GOLD's, its painting the "
     "rear of a white sedan on the highway at sunset wearing the ELB 6 plate large and readable on its bumper, the name ELB 6 in "
     "big cream capitals with the KSA chip, and 500,000 on the banner's bottom price tag; under it the region tabs and the search "
     "box on one line, then a row of six tall plate cards in the drop cards' style (each a small white plate on aubergine, its "
     "name, a price foot; the picked one outlined brighter); at the right a hero card like DAILY CASE's holding the picked plate "
     "big, with the orange BUY 500,000 under it. The CASE pane waits at the right edge, the TODAY pane at the left edge."),
    ("plates_B", [TODAY, EMU + "built_store_strip_plates.jpg"],
     PLATES_WHAT + " TAKE B, THE PLATE AS THE HERO: at the left a tall hero card with a thick gold outline like DAILY CASE's, far "
     "wider than it: the ELB 6 plate very large, as a real pressed-metal plate with embossed characters, bolt holes and a soft "
     "shadow, on a painted strip of sunset road; under it ELB 6, the KSA chip and the orange BUY 500,000. At the right, on the "
     "same grid: the region tabs across the top, the search box under them, then two rows of three plate cards in the drop cards' "
     "style with their prices. The CASE pane waits at the right edge, the TODAY pane at the left edge."),
    ("case_A", [TODAY, EMU + "store_case_now.jpg"],
     CASE_WHAT + " TAKE A, IN TODAY'S ARRANGEMENT: a wide leaning banner across the top left like DESERT GOLD's, its painting a "
     "dim brick workshop with a wooden bench under one hanging lamp, the red toolbox on the bench at the banner's right, DAILY "
     "CASE in big cream capitals at its left, the FREE - EVERY DAY chip on its top tag and the seven streak marks on its bottom "
     "tag; under it a row of five tall tier cards in the drop cards' style, each with a glossy paint swatch glowing in its "
     "tier's colour, the tier's name and its chance on the foot; the small CASE and SCRAP tabs above the row; at the right a "
     "hero card holding the toolbox big with FREE under it and the orange OPEN TODAY'S CASE under the card. The PASSES pane waits "
     "at the right edge, the PLATES pane at the left edge."),
    ("case_B", [TODAY, EMU + "store_case_now.jpg"],
     CASE_WHAT + " TAKE B, THE TOOLBOX AS THE HERO: one wide pane. At the left, filling half of it, the red toolbox large and real "
     "on the workbench in the workshop's lamp light, its lid a finger open with warm gold light and a few motes coming out; "
     "DAILY CASE above it in big cream capitals, the seven streak marks along the bottom, FREE in gold. At the right: the small "
     "CASE and SCRAP tabs, then the five tiers as a ladder of five leaning rows, each with its tier's colour as a bar at the "
     "left, the tier's name and its chance in gold at the right, LEGENDARY at the top; under them the orange OPEN TODAY'S CASE. "
     "The PASSES pane waits at the right edge, the PLATES pane at the left edge."),
    ("passes_A", [TODAY, EMU + "store_passes_now.jpg", PASSES_C],
     PASSES_WHAT + " TAKE A, IMAGE 3 MADE VIVID: keep image 3's arrangement (two big leaning poster cards side by side, the "
     "picked one forward and a little larger, the title over the painting, the lines under it, the price, the orange button), "
     "under image 1's top row. Raise the colour: the 2x CASH poster a blazing orange and magenta sunset with golden tyre smoke "
     "and a few gold coins flung up in the slide; the VIP poster a deep royal maroon and gold dusk with the champagne sedan "
     "under a warm rim light; each poster's top edge a bright line in its own colour (orange for 2x CASH, gold for VIP); the "
     "titles large and crisp. The paintings fill the upper half of each card to its edges. The CASE pane waits at the left edge."),
    ("passes_B", [TODAY, EMU + "store_passes_now.jpg", PASSES_C],
     PASSES_WHAT + " TAKE B, TWO HERO CARDS: the two passes as two tall cards with thick gold outlines like image 1's DAILY CASE "
     "card, side by side and filling the page, the picked one (2x CASH) a little larger with a brighter outline. Each: its "
     "painting across the top half to the card's edges (2x CASH in vivid orange and magenta sunset smoke; VIP in royal maroon "
     "and gold), the title large over the painting's lower edge with PASS small beside it, the lines with their gold icons, "
     "the price in gold at the foot. The orange BUY R$ 129 hangs under the picked card the way OPEN TODAY'S CASE hangs under "
     "the DAILY CASE card. The CASE pane waits at the left edge."),
    ("passes_C_vivid", [PASSES_C],
     "AN EDIT, NOT A NEW PAGE: for this job image 1 is not the TODAY page; it is the PASSES page as a take the owner calls nice "
     "'but needs to be a bit more appealing/vibrant'. Keep image 1 exactly: every card, word, number, icon and position, the "
     "top row, the road behind. CHANGE ONLY THE COLOUR AND LIGHT: the muddy brown cast goes; the sky behind and in both "
     "paintings becomes a vivid sunset (hot orange at the horizon through magenta to violet above); the smoke in 2x CASH lit "
     "gold and pink from behind; the VIP painting a rich maroon and gold dusk with a bright warm rim light on the sedan; the "
     "cards' glass a cleaner deep aubergine with a light top edge; the gold of the prices and icons brighter and warmer; the "
     "orange button a touch more saturated. The empty dark slab under the VIP card is removed."),
    ("passes_D_split", [TODAY, EMU + "store_passes_now.jpg", PASSES_C],
     PASSES_WHAT + " TAKE D, TWO BANNERS: the two passes as two wide leaning banners like image 1's DESERT GOLD banner, one above "
     "the other, each filling the page's width: its painting across the banner (2x CASH: the tan sedan sideways in gold-lit "
     "smoke under an orange and magenta sky; VIP: the champagne sedan under a maroon and gold dusk), the title huge at the "
     "left over the painting with PASS small under it, the lines with their gold icons in a dark leaning block at the right, "
     "the price on the banner's bottom tag. The picked banner (2x CASH) has the brighter outline and the orange BUY R$ 129 at "
     "its right end. The CASE pane waits at the left edge."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": refs, "out": f"{OUT}{n}.png", "prompt": prompt}
        for n, refs, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/store3_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
