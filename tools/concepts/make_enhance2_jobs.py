#!/usr/bin/env python3
"""Writes tools/concepts/enhance2_jobs.json: the second enhance round.

The owner, 2026-11-18, after seeing their case opening in Claude Design beside
the game: "genuinely why does it look so much better in claude design ... can
you try to use image ai gen to overall enhance the entire ui from this case
opening to the store menu customization garage, dealership etc. ... make
multiple variations of each".

Each page gets three takes from its current capture (image 1):
  A  faithful   same layout and camera; only light, material and finish raised,
                the things that read as "Claude Design" (one motivated key light,
                filmic tone, reflections, contact shadows, a cleaner card).
  B  cinematic  same elements, the shot and light pushed to a console racing
                game's menu (Forza Horizon / Need for Speed finish).
  C  bold       a fresh arrangement of the same page.
The case opening has a fourth (D: warm workshop in place of magenta).

    python3 tools/concepts/make_enhance2_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/enhance2_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EMU = "assets/generated/ui/refs/current/emu/"
CASE = "assets/generated/ui/refs/case_handoff/"
OUT = "assets/generated/ui/screens/enhance2/"
WHY = ("Enhance round two (the owner, 2026-11-18: 'why does it look so much better in claude design ... "
       "enhance the entire ui ... make multiple variations of each')")

STYLE = """Output: one polished in-game screenshot of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (wide 21:9 frame), finished like the menus of a top console racing game. Image 1 is the game as it looks now: keep its content, its words and what each control does.

WHAT MAKES IT LOOK EXPENSIVE (apply all of it): one motivated key light with soft real shadows and contact shadows under every object; filmic tone mapping with deep clean blacks, no clipped whites and no muddy colour cast over the whole frame; reflections of the room in metal, glass and car paint, a clear-coat highlight on paint; ambient occlusion in corners; a gentle depth of field that keeps the subject crisp; fine surface detail (worn edges, brushed metal, fabric weave) at close range. Interface: crisp and calm on a strict grid with generous margins; panels are dark glass (#241B30, a soft top-to-bottom gradient, a 1 px light edge on top, a soft shadow under); ONE heavy italic condensed display face in capitals for titles, tabs and buttons, a plain sans for small text, bold condensed numerals for prices; colours: dusk #1A1423, cream text #FFF4E8, sand gold #E8B86D for prices and the picked thing, ONE sunset-orange #FF7A3D primary button per screen; buttons lean like parallelograms; selection is shown by inversion (a cream block with dark text), never a green ring.

KEEP: Roblox's own controls at the top left (a round dark logo button and a dark rounded bar with three icons) exactly where image 1 has them, and the top row's title block with its back chevron at the left and the gold coin cash chip at the top right reading 2,000,000. RULES: no real car brands or badges on any car (the cars are the game's own: plain white or tan sedans and SUVs); no Arabic lettering anywhere you add (leave image 1's Arabic out rather than redraw it); no small grey descriptive blurbs, taglines or stats; no neon glow over everything, no sparkles, no lens flares, no light rays drawn for decoration; tap targets large enough for a thumb; everything must be buildable from rectangles, rounded corners, outlines, gradients, pictures and text."""

TAKES = {
    "A": "TAKE A, FAITHFUL: the same layout, camera and composition as image 1, element for element. Change only the finish: light, materials, shadows, tone and the polish of each panel and button, so the two pictures could be laid over each other.",
    "B": "TAKE B, CINEMATIC: the same elements as image 1, but the shot and the light pushed as far as a console racing game's menu would: a lower, longer-lens camera, a strong low sun or key light raking across the subject, rich warm-and-cool contrast, the interface tightened around the subject so the scene breathes.",
    "C": "TAKE C, BOLD: the same page and the same content, rearranged into a fresh layout that a top racing game might use for it (a different place for the list, the hero and the action), still with the top row as described.",
}

PAGES = [
    ("case", [EMU + "case_owner_card.png", CASE + "proto_6_card.png", CASE + "proto_3_open.png"],
     "THE PAGE: the free DAILY CASE opening. A red steel toolbox on a wooden workbench in a dark brick workshop under one hanging lamp; the lid is open and a car-paint swatch (a rounded card of glossy metallic paint) hovers above it; the result card at the right reads the item's name in big cream capitals (SILVER), its rarity word and chip (COMMON), and two buttons: EQUIP (cream) and COLLECT (orange). Image 1 is the game now: the whole frame is drowned in magenta, the latches glow white, the card is a flat grey slab with dim text. Images 2 and 3 are the same scene as the owner's design prototype renders it: that is the quality bar (its card: dark glass, crisp white title, the rarity in its colour beside a small filled chip; its light: dark room, the lamp's warm pool on the bench, purple light only from inside the box). Show the moment after the reveal."),
    ("store_today", [EMU + "owner_store_strip.png"],
     "THE PAGE: the store's TODAY tab, on one sideways rail. Left: this week's set banner (DESERT GOLD, the sedan in gold paint, the set's pieces as round icons, the price with its discount chip, the time left); under it the six daily drops as tall cards (a paint swatch, the name, the price in coins or R$); beside them the DAILY CASE card with the red toolbox, FREE and the orange OPEN TODAY'S CASE; the plates page begins at the right edge. Image 1 is the owner's phone (draw the game's screen only, not the phone)."),
    ("store_plates", [EMU + "built_store_strip_plates.jpg"],
     "THE PAGE: the store's PLATES tab: region tabs (KSA, DUBAI, ABU DHABI, KUWAIT), a search box, the big plate preview at the left with its name ELB 6, a grid of plate cards with their price, and the orange BUY 500,000. Draw plates as plain white licence plates with Latin letters and numbers only."),
    ("store_passes", [EMU + "store_passes_now.jpg"],
     "THE PAGE: the store's PASSES tab: two pass cards side by side, 2x CASH (a drifting sedan in smoke, one benefit line, R$ 129, the orange BUY R$ 129) and VIP (a gold-lit sedan, four short benefit lines with small icons, R$ 449)."),
    ("cars", [EMU + "built_cars_road.jpg"],
     "THE PAGE: the car menu: the picked car (SONATTA, a white family sedan) large on a turntable on a desert road at sunset, its name huge, its drive chip FWD, a star, IN USE; filters ALL RWD FWD AWD and a star; CUSTOMIZE (cream) and RESPAWN (orange); a strip of car cards along the bottom with names and prices."),
    ("dealership", [EMU + "dealer2_floor_front.jpg"],
     "THE PAGE: the dealership showroom: a white SUV (BATROL) on a round turntable in a glass showroom with the desert sunset outside, its name huge at the right, AWD, the price 250,000 and the orange BUY 250,000, a drag-to-turn arc under the car, a strip of other cars to buy along the bottom."),
    ("garage", [EMU + "garage_thumbs.jpg", EMU + "built_garage_sundown_wheel.jpg"],
     "THE PAGE: the garage (customization): the player's white sedan (KAMRI) on a turntable in a brick workshop bay with evening light through open doors; at the left a column of category tiles (MY CARS, PAINT, WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST); at the right a list for the open category with tabs (COLOUR, FINISH, TINT) and rows (a round swatch, the name, the price), the fitted row shown by inversion; REV and ON YOUR CAR at the bottom. Image 2 is the same garage on the WHEELS category."),
    ("mycars", [EMU + "built_mycars.jpg"],
     "THE PAGE: MY CARS: the player's own car (AKORD) large on the road at sunset with its name, drive chip and IN USE; CUSTOMIZE and RESPAWN; the strip at the bottom holds the owned car's card and a + DEALERSHIP card that leads to cars for sale."),
    ("settings", [EMU + "settings_after.jpg"],
     "THE PAGE: SETTINGS over the live game: time of day as two picture cards (Sunset, Night), the speedometer style as three gauge cards, and choice rows for CAMERA (CHASE, CLOSE, FAR, DRIVER), SPEEDOMETER (BARS, DIAL, ARC), WHEEL TURN (REAL, HALF, QUARTER) and HUD LAYOUT; the picked choice in each row shown by inversion."),
]

jobs = []
for page, refs, what in PAGES:
    for k, take in TAKES.items():
        jobs.append({
            "name": f"{page}_{k}",
            "what": f"{WHY}: {page}, take {k}",
            "refs": refs,
            "out": f"{OUT}{page}_{k}.png",
            "prompt": what + "\n\n" + take,
        })
jobs.append({
    "name": "case_D",
    "what": f"{WHY}: case, take D (warm workshop)",
    "refs": PAGES[0][1],
    "out": f"{OUT}case_D.png",
    "prompt": PAGES[0][2] + "\n\nTAKE D, WARM WORKSHOP: the same scene and card, but lit as the game's sunset world: warm tungsten lamp light and the last orange daylight through a small high window, cool blue in the shadows, and the reveal coloured by the item's own rarity (grey-silver light for COMMON) instead of a fixed purple; nothing magenta.",
})

spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/enhance2_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
