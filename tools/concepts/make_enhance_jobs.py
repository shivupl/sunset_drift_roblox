#!/usr/bin/env python3
"""Writes tools/concepts/enhance_{topbar,a,b,c}_jobs.json: enhanced takes on
every menu page, from captures made in Studio's device emulator.

The owner, 2026-11-12: "using the mobile emulator ... go through every single
menu page and create enhance variant generations using nano bannana 2.1 ...
reffer also back to the origional 'mats folder'. overall make sure that things
match from page to page and feel a little more alive and unique. not so
opaquely plain ... quality is like that of need for speed or forza horizon."
Of the ten top bar styles they liked top_G (one rail) and top_H (hanging tabs)
best, "but could still use some work".

So every page gets two takes that share one written look (LOOK, below), and
each take wears one of the two liked top bars, so the owner sees each bar on
every page: "polish" keeps the page's layout and wears G's rail, "push"
recomposes it and wears H's tabs. Image 1 of a job is the page as built today
(refs/current/emu), image 2 the bar's style, the rest come from materials/.
Split into files of at most ten jobs (the brief: ask before a batch over ten;
the owner asked for this round in the words above).

    python3 tools/concepts/make_enhance_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/enhance_topbar_jobs.json
"""
import json
from pathlib import Path

M = "materials/Screenshot 2026-11-11 at {} PM.png"
HUD_A, HUD_B = M.format("6.19.04"), M.format("6.20.53")
NFS_STORE, NL_PACKS, NFS_GARAGE, NL_UPGRADES = M.format("6.21.55"), M.format("6.22.01"), M.format("6.22.05"), M.format("6.22.14")
BENTO, TIER_EVENT, POSTERS = M.format("6.22.25"), M.format("6.22.30"), M.format("6.22.44")
MENU_TABS, MENU_CARDS, GALLERY, FORZA_HOME = M.format("6.23.46"), M.format("6.23.50"), M.format("6.23.55"), M.format("6.26.48")
ASPHALT9 = M.format("6.27.07")
CUR = "assets/generated/ui/refs/current/emu/{}.jpg"
BAR = "assets/generated/ui/refs/topbar/{}.jpg"
OUT = "assets/generated/ui/screens/enhance/{}.png"
MODEL = "google/nano-banana-2.1"

# The look every page shares, so the pages match each other.
LOOK = (
    "THE LOOK, the same on every screen of this game so that the screens match each other. "
    "Surfaces are smoked dusk-violet glass, never flat opaque slabs: a little see-through so the scene behind glows through them, "
    "with a soft gradient from a lighter top to a darker foot, a thin sand-gold hairline along the top edge and a very faint diagonal pinstripe in the glass. "
    "Shapes lean: titles, tabs, chips and buttons are slanted blocks with softly rounded corners, and big panels have softly rounded corners. "
    "What is picked is a warm cream block with dark lettering. There is exactly one sunset-orange button on a screen, the main action. "
    "Prices and numbers are sand gold beside a round gold coin with a palm tree on it. A small green tick marks owned things and nothing else is green. "
    "Lettering is bold condensed italic capitals in warm cream; numerals are condensed bold italic. "
    "The light is a low sunset from the left: long shadows, paint catching the light, warm against the violet. "
    "Depth comes from layering, the subject in front of its panel or breaking out of it, and from real painted art in the hero spots; never from glow effects. "
)
RULES = (
    "RULES: no neon, no sparkles, no lens flares, no glowing outlines, no halo shadows; "
    "no small descriptive text, taglines, hints, captions or filler words beyond the content listed; no Arabic text anywhere; "
    "no real car makes, badges or logos (cars are plain family sedans and SUVs with blank grilles); "
    "every word and number listed must be present once, spelled as given, and readable; nothing may overlap anything else or be cut by the screen's edge. "
    "Never write colour names, colour codes, the names of these rules or any annotation as text in the image."
)
BARS = {
    "G": ("G_menu", "Image 2 is the top bar's style for this game, cut from another screen: one slim continuous rail of smoked glass with a fine outline, the screen's title with a small back arrow at its left end and the coin counter set into its right end. Use that style for this screen's top bar. "),
    "H": ("H_menu", "Image 2 is the top bar's style for this game, cut from another screen: slanted see-through tabs that hang from the very top edge of the screen, the screen's title with a small back arrow as one tab and the coin counter as another at the right. Use that style for this screen's top bar. "),
}
TOP = (
    "THE TOP OF THE SCREEN: Roblox's own two white controls sit in the top left corner (a round white button with a tilted dark square, then a white pill with three dark icons). "
    "They are missing from image 1 only because the capture leaves them out: draw them, plain and unchanged, they are not ours. "
)

def style(bar: str) -> str:
    return (
        "Output: one polished UI screenshot of this screen of 'Hajwala', a mobile game about Saudi highway drifting at sunset, on a landscape phone: sharp, readable, "
        "with the finish of a top console racing game's menus. "
        + LOOK + TOP + BARS[bar][1] + RULES
    )

REFS_NOTE = (
    "REFERENCE IMAGES, in order. Image 1 is this screen AS BUILT TODAY in the game: keep its purpose and all of its content, and enhance it as described. "
    "Image 2 is the top bar's style. The remaining images are other racing games, attached ONLY for technique (materials, depth, lighting, composition, card shapes): "
    "do NOT copy their logos, words, colours, cars or artwork."
)

POLISH = "TAKE 'Polish': keep this screen's layout and every element where it is in image 1, and raise the finish to THE LOOK: materials, depth, light, texture, spacing, hierarchy, richer art in the hero spot. "
PUSH = "TAKE 'Push': the same content, recomposed to be bolder and more alive: "

# key: (screen, materials refs, content, the push take's direction)
PAGES = {
    "welcome": ("the WELCOME, where a new player chooses a free starter car", [MENU_CARDS, POSTERS],
        "CONTENT: the title CHOOSE YOUR STARTER CAR; three free starter cars as cards, each a white family sedan seen three-quarter front with its name and a small FWD chip: KAMRI, SONATTA, AKORD; KAMRI is picked; the main action DRIVE KAMRI in orange. This screen has no tabs and no coin counter; its top bar holds only Roblox's controls. Image 1 is still in the game's old grey style: restyle it fully.",
        "the three sedans parked side by side on the shoulder of the desert highway at sunset as the scene itself, a slanted name plate under each, the picked one rolled forward into the light; the title across the top and the action at the bottom right."),
    "cars": ("the CARS menu, where a player picks a car to drive", [ASPHALT9, GALLERY],
        "CONTENT: the title CARS with a back arrow; the coin counter 2,000,000; the picked car, a white sedan named KAMRI, big on a round turntable in a desert dusk scene with palms, with a FWD chip, a star to favourite it and an IN USE chip; a cream CUSTOMIZE button and the orange main action RESPAWN; filters ALL (picked), RWD, FWD, AWD and a star; a row of car cards, each a car photo with its name and a price or state: KAMRI (IN USE, ticked), BATROL 250,000, KRUZER 80 120,000, LEKZAS 160,000, KROWN VIK 45,000. No card is cut by the screen's edge.",
        "the picked car far bigger, seen from a low cinematic angle with its wheels planted on the turntable and the sunset behind it, its name huge beside it; the other cars as a slim strip of small cards along the bottom."),
    "store_today": ("the STORE, on its TODAY tab", [NFS_STORE, POSTERS],
        "CONTENT: the title STORE with a back arrow, joined to four tabs TODAY (picked), PLATES, CASE, PASSES; the coin counter 2,000,000; a card for the week's SET named DESERT GOLD showing four round paint swatches, ENDS IN 6d 16h, the price 24,000 with a -35% chip; a painted scene of a white sedan on a desert road at sunset; a row headed NEW DROPS (refreshes in 16h 30m) of five paint cards, each a brushed paint swatch with a name and a price: COPPER 9,000, BLUE FLAME 10,000, ELECTRIC BLUE 9,000, MINT 7,500, MIDNIGHT PURPLE R$ 99; a DAILY CASE card with a red metal toolbox and the word FREE; the orange main action OPEN TODAY'S CASE.",
        "the week's set as one wide banner with the car breaking out of its frame and the timer in its corner, the daily case as a tall card beside it, the five drops as a tight row of taller poster cards beneath; the frame wider, using the phone's whole width."),
    "store_plates": ("the STORE, on its PLATES tab, a licence plate shop", [GALLERY, NFS_STORE],
        "Plates are white rectangular licence plates carrying only Latin letters and digits. CONTENT: the title STORE with a back arrow, joined to four tabs TODAY, PLATES (picked), CASE, PASSES; the coin counter 2,000,000; the picked plate shown large, reading AJX 5484, with its name AJX 5484 and a small KSA chip under it; four plate styles as tabs KSA (picked), DUBAI, ABU DHABI, KUWAIT; a search field with a magnifier; plate cards each showing a plate with its name and a price or state: DEFAULT (ON CAR, ticked), BNN 9 500,000, KSA 77 180,000, RDZ 293 60,000; the main action is the quiet ON YOUR CAR. No card overlaps its neighbour and no row is cut.",
        "the picked plate mounted on the back of the white sedan in close-up as the hero on the left, lit by the sunset; the plates for sale hung as a tidy wall of plates on the right, the picked one lifted."),
    "store_case": ("the STORE, on its CASE tab, the free daily case", [TIER_EVENT, NL_PACKS],
        "CONTENT: the title STORE with a back arrow, joined to four tabs TODAY, PLATES, CASE (picked), PASSES; the coin counter 2,000,000; a red metal toolbox as the case, the same one as on the TODAY tab, with DAILY CASE and a chip FREE EVERY DAY; a streak track of seven steps numbered 1 to 7, step 1 lit and step 7 a special prize; two sub-tabs CASE (picked) and SCRAP; the odds as five tier cards, ALL FIVE whole and readable, each with its mark, its name and its percentage: LEGENDARY 0.50%, EPIC 3.5%, RARE 11%, UNCOMMON 25%, COMMON 60%; the orange main action OPEN TODAY'S CASE.",
        "the red toolbox large and centre stage on a workbench in warm light, its lid a little open; the seven-day track as a row of seven steps across the top; the five tiers as five slim slanted cards in one row along the bottom, rarest first, each with its percentage."),
    "store_passes": ("the STORE, on its PASSES tab, two passes bought with Robux", [POSTERS, NL_PACKS],
        "CONTENT: the title STORE with a back arrow, joined to four tabs TODAY, PLATES, CASE, PASSES (picked); the coin counter 2,000,000; two pass cards. The first: 2x CASH, PASS, a painting of a sedan drifting in tyre smoke, one line EVERY SLIDE BANKS DOUBLE, FOREVER, the price R$ 129. The second: VIP, PASS, a painting of a tan sedan under a warm light, four lines VIP TAG IN CHAT; 15% OFF CARS AND PARTS; +1,500 CASH WITH EVERY DAILY CASE; THE ROYAL MAROON PAINT, the price R$ 449. The orange main action BUY R$ 129 for the picked pass, the first.",
        "the two passes as two tall poster cards side by side filling the frame, each painting large with the car breaking out of the card's top, the perks as short lines with small icons under it, the picked card lifted with the action under it."),
    "settings": ("SETTINGS", [FORZA_HOME, MENU_TABS],
        "CONTENT, exactly these and nothing else: the title SETTINGS with a close button; TIME OF DAY as two picture cards, SUNSET (picked) and NIGHT; CAMERA with four choices CHASE (picked), CLOSE, FAR, DRIVER; SPEEDOMETER with three choices BARS (picked), DIAL, ARC; WHEEL TURN with three choices REAL (picked), HALF, QUARTER. The top bar over it holds STORE, GARAGE, a lit gear, a camera, EXIT and the coin counter 2,000,000. Image 1 is still in the game's old grey-and-green style: restyle it fully, with no green anywhere.",
        "each setting as a row of large picture tiles (a small view of the car for each camera, a small gauge for each speedometer, the sky for each time of day), the picked tile cream-framed, all on one screen with no scrolling."),
    "garage_thumbs": ("the GARAGE in its two-columns layout, where a player customises the car", [NFS_GARAGE, ASPHALT9],
        "CONTENT: the title GARAGE with a back arrow; the coin counter 2,000,000; the player's white sedan on a round turntable in a warm brick workshop with hanging lamps and tool chests, its name KAMRI with a FWD chip over it; on the left seven category tiles two across, each an icon over its word: MY CARS, PAINT (picked), WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST, and a quiet LAYOUT tile; on the right one panel with three sub-tabs COLOUR (picked), FINISH, TINT over a list of paint rows, each a round swatch, a name and a price: FACTORY (ON CAR, ticked, the picked row), PEARL WHITE 4,000, DESERT SAND 4,000, SODIUM ORANGE 6,000, DUNE GOLD 10,000, ASPHALT BLACK 4,000, GANTRY GREEN 6,000; under the car a cream REV button beside the main action, which reads ON YOUR CAR and is quiet.",
        "the car larger and lit like a showroom, the category tiles as a slim single column of icon tiles on the far left, the right panel slimmer with bigger swatches; REV and the action joined as one piece under the car."),
    "garage_side": ("the GARAGE in its side-panel layout, where a player customises the car", [NL_UPGRADES, NFS_GARAGE],
        "CONTENT: the title GARAGE with a back arrow; the coin counter 2,000,000; the player's white sedan on a round turntable in a warm brick workshop, filling the left of the screen; a quiet LAYOUT button; a panel down the right side holding the car's name KAMRI with a FWD chip, three sub-tabs COLOUR (picked), FINISH, TINT, a grid three across of paint cards, each a round swatch with a name and a price: FACTORY (ON CAR, ticked, picked), PEARL WHITE 4,000, DESERT SAND 4,000, SODIUM ORANGE 6,000, DUNE GOLD 10,000, ASPHALT BLACK 4,000, and at its foot a cream REV button beside the main action ON YOUR CAR, quiet; seven category tiles standing on the panel's left edge, each an icon over its word: MY CARS, PAINT (picked), WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST.",
        "the side panel as see-through glass so the workshop shows through it, the paint cards larger, two across, with the swatches as glossy painted spheres; the category tiles as round icon buttons floating beside the panel."),
    "garage_row": ("the GARAGE in its bottom-row layout, where a player customises the car", [ASPHALT9, NFS_GARAGE],
        "CONTENT: the title GARAGE with a back arrow and beside it the car's name KAMRI with a FWD chip; the coin counter 2,000,000; the player's white sedan on a round turntable in a warm brick workshop, the hero in the middle; down the left seven categories as words: MY CARS, PAINT (picked), WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST, and a quiet LAYOUT button at the foot; along the bottom three sub-tabs COLOUR (picked), FINISH, TINT over one row of five whole paint cards, each a round swatch with a name and a price: FACTORY (ON CAR, ticked, picked), PEARL WHITE 4,000, DESERT SAND 4,000, SODIUM ORANGE 6,000, DUNE GOLD 10,000, with a small arrow for more; at the bottom right a cream REV button over the main action ON YOUR CAR, quiet.",
        "the categories as a row of icon tiles joined to the bottom strip's left end, so the left side of the screen is free and the car is larger; the paint cards as taller cards with glossy painted spheres."),
    "hud": ("the DRIVING screen", [HUD_A, HUD_B],
        "CONTENT: a white sedan seen from behind on a desert highway at sunset. KEEP EXACTLY as in image 1, in the same places and the same see-through style: the two bare steering chevrons at the bottom left, the two see-through pedal plates at the bottom right with the HAND handbrake icon over them, and the half ring of rev bars with the speed and the gear inside it, reading 128 KM/H and gear 3. REDESIGN ONLY THE TOP BAR, in the style of image 2: STORE, GARAGE, a gear, a camera, EXIT, a circular arrow; the drift score 12,480 with its multiplier x3 built into the bar; the coin counter 2,000,000.",
        "the top bar slimmer still and the drift score the liveliest thing on the screen, large in the top middle with its multiplier on a leaning cream tab; nothing else changes."),
}

def page_jobs():
    jobs = []
    for key, (title, mats, content, push) in PAGES.items():
        for take, bar, direction in (("polish", "G", POLISH), ("push", "H", PUSH + push)):
            cur = "hud_drive" if key == "hud" else key
            bar_ref = BAR.format(("G_drive" if bar == "G" else "H_drive") if key == "hud" else BARS[bar][0])
            jobs.append({
                "name": f"{key}_{take}",
                "out": OUT.format(f"{key}_{take}_{bar}"),
                "what": f"Enhance round, {title}: {take}, top bar {bar} (refs: emulator capture, bar style, materials)",
                "refs": [CUR.format(cur), bar_ref] + mats,
                "style": style(bar),
                "prompt": f"SCREEN: {title}. {content}\n\n{direction}",
            })
    return jobs

# The top bar itself: the two liked styles worked further. Each picture is the
# bar while driving over the bar on a menu, as round one's were.
TOPBAR_STYLE = (
    "Output: one sharp picture made of two wide strips stacked one over the other, with a thin plain dark gap between them. Each strip is the TOP THIRD of a landscape phone screen of the mobile racing game 'Hajwala', cropped tight so the top menu bar is large and easy to read. "
    "UPPER STRIP: driving, as image 1, with the dusk desert sky, palm tops and street lamps behind the bar. LOWER STRIP: the garage, a dim brick workshop with warm hanging lamps behind the bar. Draw ONLY the top bar in each strip and no other interface. "
    "KEEP unchanged at the left end of both strips Roblox's own controls: a round white button with a tilted dark square, then a white pill holding three dark icons. They are not ours. "
    "Upper strip, right of them, left to right: the words STORE and GARAGE (GARAGE is the lit one), a settings gear, a camera, the word EXIT, a circular arrow; the drift score, the number 12,480 with its multiplier x3; and at the far right the coin counter, a round gold coin with a palm tree and the number 19,674. "
    "Lower strip, in exactly the same style, heights and places: a back arrow with the title GARAGE just right of Roblox's controls, and the same coin counter 19,674 at the far right, nothing else. The two strips must plainly be the same game. "
    "The bar is slim, no taller than Roblox's own buttons, and every button is a clear tap target. " + LOOK + RULES
)
TOPBAR_NOTE = (
    "REFERENCE IMAGES, in order. Image 1 is a real screenshot of the game while driving, with its present top bar of flat dark blocks. "
    "Images 2 and 3 are two earlier concept styles for this bar that the game's owner liked best: image 2 one continuous rail, image 3 tabs hanging from the top edge. "
    "The owner said both could still use some work: take them further as described."
)
TOPBAR = [
    ("rail", "VERSION 'Rail, worked further', from image 2. ONE bar only, never a second bar under it. A single slim rail of smoked glass with a fine outline runs from Roblox's controls to the right edge. Its buttons are soft keys set into it, the lit one a cream key with dark lettering. The drift score is set into the middle of the same rail as a slightly deeper window with sand gold numerals 12,480 and x3 on a small leaning cream tab. The coin counter is set into the rail's right end. The lower strip's rail carries the back arrow and GARAGE at its left end and the coin counter at its right, its middle clear glass."),
    ("tabs", "VERSION 'Hanging tabs, worked further', from image 3. Slanted see-through glass tabs hang from the very top edge of the screen, square at the top and softly rounded below, each with a sand gold line along its foot. The lit tab, GARAGE, is cream and hangs a little lower. The drift score is a wider tab in the top middle that hangs lowest, with 12,480 in large sand gold numerals and x3 on a leaning cream tab at its corner. The coin counter is a tab at the right end. In the lower strip the back arrow and GARAGE are one tab and the coin counter another."),
    ("hung_rail", "VERSION 'Hung rail', a cross of images 2 and 3. One continuous slim rail of smoked glass is flush with the very top edge of the screen and hangs from it, its foot softly rounded with a sand gold line. Leaning hairlines part its words and icons. The lit one, GARAGE, is a cream tab that drops a little below the rail's foot. The drift score is a tab that hangs from the rail's middle, lower than the rail, with 12,480 in sand gold and x3 on a cream tab. The coin counter closes the rail's right end and carries a small plus button on its end. The lower strip's rail carries the back arrow and GARAGE at the left and the coin counter with its plus at the right."),
    ("keys", "VERSION 'Rail of leaning keys', from image 2 with image 3's lean. A slim smoked glass rail with a fine outline, and inside it the buttons as leaning keys set edge to edge, each with a sand gold line along its foot; the icons (gear, camera, circular arrow) share one key split by hairlines. The lit key, GARAGE, is cream. The drift score sits in the rail's middle on a darker leaning window with sand gold segment numerals 12,480 and a small x3. The coin counter is the rail's right end, with a small round plus button after the number. The lower strip is the same rail with the back arrow and GARAGE as its first key and the coin counter with its plus at the right."),
]

def topbar_jobs():
    return [{
        "name": f"bar_{slug}",
        "out": OUT.format(f"topbar_{slug}"),
        "what": f"Enhance round, the top bar worked further from the owner's two liked styles (top_G, top_H: 'looked the best ... but could still use some work'): {slug}",
        "refs": [CUR.format("hud_drive"), "assets/generated/ui/screens/topbar/top_G_radio.png", "assets/generated/ui/screens/topbar/top_H_tabs.png"],
        "prompt": prompt,
    } for slug, prompt in TOPBAR]

def write(name: str, defaults: dict, jobs: list):
    assert len(jobs) <= 10, name
    Path(f"tools/concepts/{name}_jobs.json").write_text(json.dumps({"defaults": defaults, "jobs": jobs}, indent=2, ensure_ascii=False) + "\n")
    print(name, len(jobs), "jobs")

base = {"model": MODEL, "resolution": "1K", "aspect_ratio": "21:9"}
write("enhance_topbar", {**base, "refs_note": TOPBAR_NOTE, "style": TOPBAR_STYLE}, topbar_jobs())
pages = page_jobs()
for i, part in enumerate(("a", "b", "c")):
    chunk = pages[i * 8:(i + 1) * 8]
    if chunk:
        write(f"enhance_{part}", {**base, "refs_note": REFS_NOTE}, chunk)
