#!/usr/bin/env python3
"""Dealership concepts, round four (2026-12-10).

The owner, pointing at round three's dealership concepts A to D: "you made
these variants, using the context you have now generate more ideas for the
ui layout". So eight more layouts, E to L, drawn by the same hand as round
three (same style text, same references), each a different answer to the
round-three brief: see every car and its stats easily, spin the lit car,
buy it. What the game has gained since round three is in them: RENT and
TEST DRIVE beside BUY, and stat numbers for every car (GarageConfig.dealer).
Image 2 is round three's C, which the owner liked the look of, given as the
look only. Writes dealer4_jobs.json beside this file.
"""
import json
from pathlib import Path


REFS = "assets/generated/ui/screens/dealer3/refs/"
OUT = "assets/generated/ui/screens/dealer4/"

# The style, sale list, pick, stats and light are round three's, word for word,
# so the two rounds sit side by side; read from its generator text.
src = Path(__file__).with_name("make_dealer3_jobs.py").read_text()
ns: dict = {}
exec(src.split("jobs = []")[0], ns)
STYLE, SALE, PICK, STATS, LIGHT, TOP_D = ns["STYLE"], ns["SALE"], ns["PICK"], ns["STATS"], ns["LIGHT"], ns["TOP_D"]

REFS4 = [REFS + "now_garage.jpg", "assets/generated/ui/screens/dealer3/dealer3_C_compare.png", REFS + "now_settings.jpg", REFS + "now_cars.jpg"]
NOTE = ("REFERENCE IMAGES: image 1 is this game's garage as it looks now and image 3 its settings: copy their look exactly. "
        "Image 2 is an earlier dealership concept the owner liked for its look, its showroom and its light on the car: match that finish, "
        "but do NOT copy its layout, this is a different layout. Image 4 shows the game's own cars. ")
ACTS = ("THE ACTIONS for the picked car: the big gradient button BUY 120,000, and beside or above it two smaller light cream raised buttons RENT and TEST DRIVE. ")
ALLSTATS = ("EVERY CAR'S STATS, TOP SPEED / ACCEL / GRIP / DRIFT: KAMRI SE 7/7/6/5, KROWN VIK 7/6/5/8, KROWN VIK FLEET 7/6/6/7, TAHU 6/4/7/6, "
            "KRUZER 80 7/5/6/8, LEKZAS 8/8/6/8, KRUZER 300 7/6/8/6, BATROL 7/6/8/7. ")
HEAD = "WHAT THE SCREEN IS FOR: see every car for sale and how they compare, spin the picked one to look it over, then buy, rent or test drive it. "

jobs = []

def job(name, what, prompt):
    jobs.append({"name": name, "what": what, "refs": REFS4, "prompt": NOTE + "\n\n" + HEAD + prompt, "out": OUT + name + ".png"})

job("dealer4_E_table", "E Spec table: every car a row with its four stats as columns, like a sortable list; the car on the right",
    SALE + ALLSTATS + PICK + LIGHT + ACTS + TOP_D +
    "LAYOUT E, THE SPEC TABLE. LEFT, a tall dusk panel about half the screen wide: a header row of small upright capitals NAME, SPEED, ACCEL, GRIP, DRIFT, PRICE, the SPEED label picked in cream with a small down arrow; "
    "under it eight slim raised rows, one per car, sorted by top speed: a tiny car picture, the name, then four short five-segment bars in the sunset gradient, one per stat column, then the price with the coin. "
    "The KRUZER 80 row is picked: a warm cream block with dark lettering. "
    "RIGHT: the KRUZER 80 big on its turntable in the showroom, its name KRUZER 80 and a small AWD chip floating above it, and under the car RENT, TEST DRIVE and the big BUY 120,000 in one row. "
    "BACK bottom left under the table.")

job("dealer4_F_statcards", "F Stat cards: a row of tall cards along the foot, each showing its own four mini bars, so all cars compare at a glance",
    SALE + ALLSTATS + PICK + LIGHT + ACTS + TOP_D +
    "LAYOUT F, STAT CARDS. The upper half is the showroom with the KRUZER 80 big in the middle on its turntable; at its right, floating, the name KRUZER 80, the AWD chip, and RENT, TEST DRIVE and the big BUY 120,000 stacked. "
    "The lower part is one row of eight tall raised cards side by side, right of the BACK block, filling the width: each card a little car picture at its top, the name, four tiny stat bars stacked in the sunset gradient with no labels, and the price with the coin. "
    "The KRUZER 80 card is picked: a little taller than the others, cream, dark lettering. A small key at the left end of the row names the bars once: SPD, ACC, GRP, DRF.")

job("dealer4_G_shelves", "G Two shelves: sedans on one shelf, SUVs on the other, in a left panel; stats under the car",
    SALE + PICK + STATS + LIGHT + ACTS + TOP_D +
    "LAYOUT G, TWO SHELVES. LEFT, a dusk panel about two fifths of the screen wide holding two labelled shelves, one above the other: SEDANS with four raised tiles in a row (KAMRI SE, KROWN VIK, KROWN VIK FLEET, LEKZAS) and SUVS with four raised tiles in a row (TAHU, KRUZER 80, KRUZER 300, BATROL), "
    "each tile a car picture, the name and the price with the coin; the KRUZER 80 tile picked with the sunset gradient. "
    "RIGHT: the KRUZER 80 big on its turntable; under it, across the right side, a slim dusk strip holding the four stat rows in two columns of two, the price 120,000, then RENT, TEST DRIVE and the big BUY 120,000. "
    "BACK bottom left under the shelves.")

job("dealer4_H_ladder", "H Price ladder: the cars spaced along a price line across the top, cheapest to dearest; the car centre, stats left, actions right",
    SALE + PICK + STATS + LIGHT + ACTS +
    "At the top left, right of Roblox's controls, DEALERSHIP bare in cream italic capitals; the cash pill top right. "
    "LAYOUT H, THE PRICE LADDER. Just under the top row, across the full width, a thin sand-gold line with eight small raised tiles sitting on it in price order, each a small car picture with the name under it and the price over it, KAMRI SE at the left end, BATROL at the right end; "
    "the KRUZER 80 tile is picked with the sunset gradient and a small cream marker on the line under it; the part of the line the player's 2,000,000 can afford is the full gold, all of it here. "
    "Below: the KRUZER 80 big on its turntable in the middle of the showroom. LEFT a slim dusk card: KRUZER 80, AWD chip, the four stat rows. RIGHT a slim dusk card: 120,000 with the coin, RENT and TEST DRIVE side by side, the big BUY under them. BACK bottom left.")

job("dealer4_I_floor", "I Showroom floor: three cars on three turntables in the room, the picked one in front; arrows and a dot row to move along",
    SALE + PICK + STATS + LIGHT + ACTS + TOP_D +
    "LAYOUT I, THE SHOWROOM FLOOR. The 3D showroom fills the whole screen and holds THREE cars on three turntables: the KRUZER 80 big in front in the centre, the TAHU smaller and further back on the left, the LEKZAS smaller and further back on the right, both a little darker. "
    "Big round raised arrow buttons at the left and right edges at mid height. Under the KRUZER 80 a row of eight small dots, the fifth one a cream dash. "
    "Over the lower right, a slim dusk card: KRUZER 80 large, AWD chip, the four stat rows, then RENT and TEST DRIVE and the big BUY 120,000. BACK bottom left. Nothing else on screen.")

job("dealer4_J_poster", "J Poster: the car's name huge behind the car, stats as four big numbers, cars as a thin film strip",
    SALE + PICK + LIGHT + ACTS +
    "At the top left, right of Roblox's controls, a small DEALERSHIP in cream italic capitals; the cash pill top right. "
    "LAYOUT J, THE POSTER. Behind the car, filling the width of the room's back wall, the name KRUZER 80 in enormous cream italic capitals, half see-through, like a print on the wall. "
    "The KRUZER 80 big in front of it on its turntable. Under the car, centred, a row of four big stat numbers each with its small label under it and a short sunset bar: 7 TOP SPEED, 5 ACCEL, 6 GRIP, 8 DRIFT. "
    "Right side: AWD chip and 120,000 with the coin stacked, then RENT, TEST DRIVE, BUY 120,000 stacked. "
    "Along the very foot, right of BACK, a thin film strip of eight small car pictures with no words, the KRUZER 80 one framed in cream.")

job("dealer4_K_dock", "K Dock: the car fills the screen; one long dock across the foot holds the name, stats, actions and a button to open every car",
    SALE + PICK + STATS + LIGHT + ACTS + TOP_D +
    "LAYOUT K, THE DOCK. The showroom and the KRUZER 80 on its turntable fill the whole screen above the foot, nothing over the car. "
    "Across the foot, right of the BACK block, one long dusk dock in three parts: on the left the name KRUZER 80 with the AWD chip and 120,000 under it; in the middle the four stat rows in two columns of two; on the right RENT, TEST DRIVE and the big BUY 120,000 in a row. "
    "Above the dock's left end, a raised tab ALL CARS 8 with a small grid icon, and beside it two round raised arrow buttons to step to the previous and next car.")

job("dealer4_L_rail", "L Picture rail: a column of car pictures down the left edge, the car centre, round stat dials on the right",
    SALE + PICK + LIGHT + ACTS + TOP_D +
    "LAYOUT L, THE RAIL. Down the left edge, under DEALERSHIP and above BACK, a narrow dusk rail with eight small square raised tiles, one per car, each only the car's picture and its price small under it, the KRUZER 80 tile picked with the sunset gradient. "
    "In the middle the KRUZER 80 big on its turntable, its name KRUZER 80 large above it with the AWD chip. "
    "RIGHT: a dusk panel with four round dials in a two by two grid, each a ring filled in the sunset gradient part way round with the number big in its middle and its label under it: TOP SPEED 7, ACCEL 5, GRIP 6, DRIFT 8; "
    "under the dials 120,000 with the coin, RENT and TEST DRIVE side by side, and the big BUY at the foot.")

Path(__file__).with_name("dealer4_jobs.json").write_text(json.dumps({
    "defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9", "style": STYLE},
    "jobs": jobs}, indent=1, ensure_ascii=False) + "\n")
print(len(jobs), "jobs")
