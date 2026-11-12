#!/usr/bin/env python3
"""Writes tools/concepts/screens_jobs.json: four improved takes on each menu
screen we have built (the owner, 2026-11-12: "do the same for store, garage
etc maybe to see if we can enhance"). Image 1 of each job is the screen as
built today; the rest are technique references from materials/."""
import json
from pathlib import Path

M = "materials/Screenshot 2026-11-11 at {} PM.png"
NFS_STORE, NL_PACKS, NFS_GARAGE, NL_UPGRADES = M.format("6.21.55"), M.format("6.22.01"), M.format("6.22.05"), M.format("6.22.14")
RIVALS, BENTO, TIER_EVENT, POSTERS = M.format("6.22.18"), M.format("6.22.25"), M.format("6.22.30"), M.format("6.22.44")
MENU_TABS, MENU_CARDS, GALLERY, FORZA_HOME = M.format("6.23.46"), M.format("6.23.50"), M.format("6.23.55"), M.format("6.26.48")
ASPHALT8, ASPHALT9 = M.format("6.27.04"), M.format("6.27.07")
CUR = "assets/generated/ui/refs/current/{}.jpg"

SCREENS = {
    "garage": ("the GARAGE (car customising)", [NFS_GARAGE, NL_UPGRADES, ASPHALT9],
        "The player's white sedan 'Kamri' parked in a warm workshop (brick wall, tool chests, hanging lamps) is the hero. Content to keep: EXIT; title GARAGE, the car's name Kamri and a FWD chip; cash chip 2,000,000 with the gold palm coin; categories MY CARS, PAINT (picked), WHEELS, PLATES, LIGHTS, SUN STRIPS, EXHAUST; sub-tabs COLOUR (picked), FINISH, TINT; a row of paint items, each a colour swatch with a name and a price: Factory (ON CAR), Pearl White 4,000, Desert Sand 4,000, Sodium Orange 6,000, Dune Gold 10,000, Asphalt Black 4,000; a REV button; the primary action (BUY 6,000 in orange, or ON YOUR CAR when already fitted).",
        ["LAYOUT 3 'Category tiles': the garage's root as a row of big square icon tiles along the bottom (paint roller, wheel, plate, bulb, sun strip, exhaust pipe), like the garage reference; the picked category opens its items in the same strip.",
         "LAYOUT 4 'Side panel': one tall dusk panel on the right holding categories as icon tabs on its edge and the items as a 2-column grid; the car fills the left two thirds; REV and the action at the panel's foot."]),
    "store_today": ("the STORE, TODAY tab (the daily shelf)", [NFS_STORE, NL_PACKS, POSTERS],
        "Content to keep: header STORE with tabs TODAY (picked), PLATES, CASE, PASSES, cash chip 2,000,000; a wide poster for the week's SET 'Blackout' (three dark paint balls, ENDS IN 6h 32m, price 16,500 with a -35% chip); a poster for the free DAILY CASE (a red toolbox, FREE); a row NEW DROPS (refreshes in 6h 32m) of paint items with a swatch, name and price: Dusk Violet 10,000, Dusk Gradient 12,500, Night Fade 9,000, Riyadh Rose 10,000, Violet R$ 45, Midnight Purple R$ 99; the primary action OPEN TODAY'S CASE in orange.",
        ["LAYOUT 3 'Big feature': the week's set as one huge banner across the top half with its art breaking out of the frame and a timer in its corner; the drops as a tight row of tall poster cards below.",
         "LAYOUT 4 'Bento': the shelf as a mosaic of mixed-size tiles (the set biggest, the case tall, the drops small squares), like the bento reference, all on one screen without scrolling."]),
    "store_plates": ("the STORE, PLATES tab (licence plate shop)", [NFS_STORE, GALLERY, NL_UPGRADES],
        "Plates are white Saudi-style licence plates; draw only Latin letters and digits on them (e.g. B293 RDZ, 7 KSA, 1111), never Arabic. Content to keep: header STORE with tabs TODAY, PLATES (picked), CASE, PASSES, cash; the car seen from behind with the picked plate on it; the picked plate shown large; plate styles by country as four tabs (SAUDI picked, DUBAI, ABU DHABI, KUWAIT); a search button; a row of plate cards, each a plate and its price (fewer digits cost more: 4 digits 20,000, 3 digits 60,000, 2 digits 180,000, 1 digit 500,000); the primary action BUY in orange.",
        ["LAYOUT 3 'Plate wall': plates hung as a gallery wall grid filling the right side, the picked one outlined and lifted; the car small on the left wearing it.",
         "LAYOUT 4 'Number builder': the big plate centre stage with its characters as editable slots and the four country styles as chips under it; owned plates as a strip along the bottom."]),
    "store_case": ("the STORE, CASE tab (the free daily case)", [TIER_EVENT, NL_PACKS, POSTERS],
        "Content to keep: header STORE with tabs TODAY, PLATES, CASE (picked), PASSES, cash; a red metal toolbox as the case, centre stage; a 7-day streak track with day 1 to 6 as steps and a gold medal at day 7, today's step lit; the odds as five tier chips with their marks and percentages: COMMON 60%, UNCOMMON 25%, RARE 11%, EPIC 3.5%, LEGENDARY 0.5%; the primary action OPEN in orange (FREE today).",
        ["LAYOUT 3 'Tier cards': the five tiers as slanted cards with metal borders (bronze, silver, gold, like the tier event reference) along the bottom, each showing an example prize; the toolbox above.",
         "LAYOUT 4 'Calendar': the seven days as seven tall cards across the screen, today's card big with the toolbox in it, past days ticked, day 7 gold; the odds as one thin bar split by tier colour."]),
    "store_passes": ("the STORE, PASSES tab (two Robux passes)", [POSTERS, NL_PACKS, MENU_CARDS],
        "Content to keep: header STORE with tabs TODAY, PLATES, CASE, PASSES (picked), cash; two passes: '2x CASH' (every slide banks double, forever) R$ 129, and 'VIP' (VIP tag in chat, 15% off cars and parts, +1,500 cash with every daily case, the VIP paint) R$ 449; each perk as a short line with an icon; the primary action BUY R$ 449 in orange for the picked pass.",
        ["LAYOUT 3 'Side by side tall': two tall poster cards with big art (a stack of gold palm coins for 2x CASH, a gold car badge-free crown shape for VIP), perks as icon rows, the picked card lifted.",
         "LAYOUT 4 'Compare': one wide table-like panel, the two passes as columns, perks as rows with ticks, the price at each column's foot."]),
    "cars": ("the CARS menu (pick a car and drive it)", [ASPHALT9, GALLERY, NFS_GARAGE],
        "Content to keep: CARS title, close button, cash chip; the picked car big with its name Kamri, FWD chip, a star, IN USE; filters ALL, RWD, FWD, AWD, star; car cards each with a photo, name and price or OWNED / IN USE: Kamri (IN USE), Batrol 250,000, Kruzer 80 120,000, Lekzas 160,000, Krown Vik 45,000, Krown Vik Fleet 60,000; CUSTOMIZE as a secondary button; the primary action RESPAWN / DRIVE THIS / BUY in orange.",
        ["LAYOUT 3 'Showroom strip': the picked car huge in the middle on a turntable spot, the cars as a thumbnail strip along the bottom with an underline on the pick, like the Asphalt garage reference.",
         "LAYOUT 4 'Posters': the cars as tall poster cards in a scrolling row, each with the car breaking out of its frame and the name big at the top; the picked one lifted."]),
    "settings": ("SETTINGS", [FORZA_HOME, RIVALS, MENU_TABS],
        "Content to keep (players' settings only, exactly these): groups DRIVE and DISPLAY as two tabs; DRIVE: CAMERA (CHASE, CLOSE, FAR, DRIVER), WHEEL TURN (REAL, HALF, QUARTER), ARMS (on/off: the driver's arms in the DRIVER view); DISPLAY: TIME OF DAY (Sunset, Night) as two picture cards, CLEAR UI (on/off). Title SETTINGS, close button. No developer options, nothing else.",
        ["LAYOUT 3 'Tiles': each group as large picture tiles (a camera view thumbnail for each camera, the sky for each time of day), pick by inversion, like the Forza home reference.",
         "LAYOUT 4 'One list': a single narrow column of rows over the game, each row a label on the left and one segmented control or slider on the right, group headers between."]),
    "welcome": ("the WELCOME (choose your starter car)", [MENU_TABS, MENU_CARDS, POSTERS],
        "Content to keep: title CHOOSE YOUR STARTER CAR; three free starter cars: Kamri, Sonatta, Akord, each a white sedan photo with a FWD chip; one picked; the primary action DRIVE KAMRI in orange (PICK A CAR before a pick). The next step after this is a free plate roll, shown as a small step indicator 1 of 2.",
        ["LAYOUT 3 'Three wide cards over the road': the game's desert highway at sunset behind, three wide cards along the bottom, the picked car shown large above them.",
         "LAYOUT 4 'Lineup': the three cars parked side by side on the highway shoulder at sunset in 3D, names on slanted plates under each, tapping one rolls it forward."]),
}

DIRECTIONS = [
    ("refined", "LAYOUT 1 'Refined': keep the current layout and every element where it is, and raise the craft: clearer hierarchy, better spacing and alignment, richer item art, tier colours used well, consistent slanted shapes, a premium finish. It must still be buildable from rectangles, rounded corners, strokes, gradients, images and text."),
    ("hero", "LAYOUT 2 'Hero': the same content, but the main subject (the car, the case, the plate, the poster) far bigger and more cinematic, the UI pushed to the edges and slimmer."),
]

jobs = []
for key, (title, refs, content, extra) in SCREENS.items():
    dirs = DIRECTIONS + [(f"alt{i+3}", t) for i, t in enumerate(extra)]
    for letter, (slug, direction) in zip("ABCD", dirs):
        jobs.append({
            "name": f"{key}_{letter}",
            "aspect_ratio": "21:9",
            "out": f"assets/generated/ui/screens/{key}/{key}_{letter}_{slug}.png",
            "what": f"{title}: {direction.split(':')[0]}",
            "refs": [CUR.format(key)] + refs,
            "prompt": f"SCREEN: {title}, landscape phone 844x390. {content}\n\n{direction}",
        })

spec = {
    "defaults": {
        "model": "google/nano-banana-2.1",
        "resolution": "1K",
        "aspect_ratio": "21:9",
        "refs_note": "REFERENCE IMAGES, in order. Image 1 is this screen AS BUILT TODAY in our Roblox game 'Hajwala': keep its purpose, its content and its style family (dusk panels, slanted shapes, gold and orange), and improve it as the layout direction says. The remaining images are other racing games, attached ONLY as references for technique (layout, card shapes, hierarchy): do NOT copy their logos, words, colours, cars or artwork.",
        "style": "Output: one polished UI concept screenshot of the screen, sharp and readable, as it would look in the game on a landscape phone. UI STYLE (exact): ground deep dusk purple-black, panels dark dusk purple, slightly see-through, raised cards slightly lighter dusk purple, 1px hairlines muted violet, card corners 10px, panel corners 14px, buttons are slanted parallelograms leaning 12 degrees, ONE sunset orange primary action sunset orange per screen, sand gold sand gold for prices and the picked thing, cream text warm cream, secondary text soft beige, a small green tick green only for OWNED. Type: heavy italic geometric sans in ALL CAPS for titles, tabs and buttons, condensed bold numerals for prices. Selection is an inverted cream block with dark text, and the picked card grows a little. The money coin is a round gold coin with a palm tree on it (never a $ sign); Robux prices read R$. Roblox's two small round dark buttons sit in the top-left corner. RULES: no glow, no neon, no sparkles, no lens flares, no drop shadows, no blur; no small grey descriptive text, taglines or stats; no Arabic text; no real brands, badges or logos on cars or anywhere. Never write colour names, colour codes, labels for these rules, or any annotation as text in the image.",
    },
    "jobs": jobs,
}
Path("tools/concepts/screens_jobs.json").write_text(json.dumps(spec, indent=2, ensure_ascii=False) + "\n")
print(len(jobs), "jobs")
