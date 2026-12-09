#!/usr/bin/env python3
"""Dealership and car menu concepts, round three (2026-12-09).

The owner: "ok now the dealership, need to make it visually easier to view
all the cars and options while seeing the stats. i like being able to
actually 360 the car and look at it but lighting and whatnot needs to be
improved big time. generate some additional concept images for both the
dealership and cars menu that are more in line with the asthetic we now have
going on. layout 3 for the dealership looks nice (components) but not what i
want bigger picture".

Images 1 and 2 are the game as it looks now (the garage in its picked
"orange pick" colours, Settings settled), so the concepts take today's look,
not the older slanted one; image 3 is the screen as it stands, to be
improved. Writes dealer3_jobs.json beside this file.
"""
import json
from pathlib import Path

REFS = "assets/generated/ui/screens/dealer3/refs/"
OUT = "assets/generated/ui/screens/dealer3/"

STYLE = (
    "Output: one polished UI screenshot of 'Hajwala', a mobile game about Saudi highway drifting at sunset, "
    "on a landscape phone, sharp and readable, with the finish of a top console racing game's menus. "
    "It must look drawn by the same hand as images 1 and 2, which are this game's garage and settings as they look NOW. "
    "THE LOOK, taken exactly from images 1 and 2: panels are deep dusk-violet, almost black, softly see-through, with gently rounded corners and a faint lighter edge; "
    "buttons and tiles are STRAIGHT rounded rectangles (never slanted, never parallelograms) that look raised, a darker lip showing under each one like a key; "
    "the picked tile or tab wears a warm sunset gradient from orange to pink-red, or is a warm cream block with dark lettering; "
    "the one main action is a big raised button with the orange to pink-red sunset gradient and cream lettering; "
    "the way back is a light cream raised block reading BACK with a small chevron, in the bottom left corner; "
    "the cash sits top right as a dark pill with a round gold coin with a palm tree on it and 2,000,000 in cream; "
    "prices are sand gold beside a small gold coin; titles and buttons are bold condensed italic capitals in cream; small labels are clean upright capitals. "
    "In the top left corner are Roblox's own two dark controls (a round near-black button and a near-black pill with three white line icons), plain and unchanged. "
    "RULES: no neon, no sparkles, no lens flares, no glowing outlines; no taglines, hints, captions or filler words beyond what is listed; no Arabic text; "
    "no real car makes, badges or logos: the cars are this game's own plain family sedans and big boxy SUVs with blank grilles, as images 3 and 4 show them, in white, silver and tan; "
    "no people; every word and number listed appears once, spelled as given, readable; nothing overlaps or is cut by the screen edge unless a row is said to run off it. "
    "Never write colour names, codes, rule names or annotations as text in the image."
)

SALE = (
    "THE CARS FOR SALE, drive and price: KAMRI SE (FWD) 35,000; KROWN VIK (RWD) 45,000; KROWN VIK FLEET (RWD) 60,000; "
    "TAHU (AWD) 90,000; KRUZER 80 (AWD) 120,000; LEKZAS (RWD) 160,000; KRUZER 300 (AWD) 200,000; BATROL (AWD) 250,000. "
    "KAMRI SE, KROWN VIK, KROWN VIK FLEET and LEKZAS are sedans; TAHU, KRUZER 80, KRUZER 300 and BATROL are big boxy SUVs. "
)
PICK = "The picked car is the KRUZER 80, a big boxy white SUV with a blank grille. "
STATS = (
    "ITS STATS, four rows, each a short label, a bar of ten small segments filled in the sunset gradient up to its value, and the number: "
    "TOP SPEED 7, ACCEL 5, GRIP 6, DRIFT 8. "
)
LIGHT = (
    "THE LIGHT ON THE CAR is the point of this screen and must be excellent, like a premium car reveal: "
    "a big soft key light from the upper left that wraps the body in long clean highlights along the roof and flanks, "
    "a warm sunset rim light from behind that outlines the car's edge, a gentle cool fill so the shadow side is still readable, "
    "a soft contact shadow under the tyres, and a crisp mirror-like reflection of the car in a polished dark floor. "
    "The paint reads glossy and solid, the windows dark tinted glass, the wheels detailed. "
    "THE CAR CAN BE SPUN all the way round by dragging it: show that only with a thin sand-gold ring on the floor round the turntable with a small cream grip dot on it, never with a sentence. "
)

DEALER_REFS = [REFS + "now_garage.jpg", REFS + "now_settings.jpg", REFS + "now_dealer.jpg", REFS + "now_cars.jpg"]
CARS_REFS = [REFS + "now_garage.jpg", REFS + "now_settings.jpg", REFS + "now_cars.jpg", REFS + "now_dealer.jpg"]
NOTE_D = ("REFERENCE IMAGES: images 1 and 2 are this game as it looks now: copy their look exactly. "
          "Image 3 is the dealership as it is today: same cars and the same idea of a car on a turntable you can spin, but its light is flat and dull and its layout is being replaced. "
          "Image 4 shows the game's own cars. ")
NOTE_C = ("REFERENCE IMAGES: images 1 and 2 are this game as it looks now: copy their look exactly. "
          "Image 3 is the car menu as it is today: same content, older slanted look, being redone. Image 4 shows the game's own cars in the showroom. ")

TOP_D = "At the top, right of Roblox's controls, the screen's name DEALERSHIP stands bare in large cream italic capitals with no box; the cash pill at top right. "

jobs = []

def job(name, what, refs, note, prompt):
    jobs.append({"name": name, "what": what, "refs": refs, "prompt": note + "\n\n" + prompt, "out": OUT + name + ".png"})

job("dealer3_A_gallery", "Dealership A, gallery: every car in a grid on the left, the lit car in the middle, stats and BUY on the right", DEALER_REFS, NOTE_D,
    "WHAT THE SCREEN IS FOR: browse every car for sale at a glance, spin the picked one to look it over, compare its stats, buy it. " + SALE + PICK + STATS + LIGHT + TOP_D +
    "LAYOUT A, THE GALLERY, three columns. LEFT: a dusk panel holding all eight cars for sale as a grid of small raised tiles, two across and four down, each a little picture of the car, its name and its price with the coin; the KRUZER 80 tile is the picked one with the sunset gradient. "
    "Above the grid a row of four small straight tabs: ALL (picked, cream), SEDAN, SUV, and a star. "
    "MIDDLE, the biggest area: the KRUZER 80 three-quarter front on a low round turntable in a modern dusk showroom, tall glass behind with the sunset and palms softly out of focus. "
    "RIGHT: a dusk panel with KRUZER 80 large, a small AWD chip, the four stat rows, the price 120,000 with the coin, and at its foot the big gradient button BUY. "
    "BACK bottom left under the grid.")

job("dealer3_B_lineup", "Dealership B, lineup: all eight cars along the foot at once, car big above, a slim stat card", DEALER_REFS, NOTE_D,
    "WHAT THE SCREEN IS FOR: browse every car for sale at a glance, spin the picked one to look it over, compare its stats, buy it. " + SALE + PICK + STATS + LIGHT + TOP_D +
    "LAYOUT B, THE LINEUP. The scene fills the screen: a clean studio showroom at dusk, a smooth curved back wall washed in warm sunset light fading to violet, a polished dark floor. "
    "The KRUZER 80 stands big in the middle on a low round turntable, side three-quarter. "
    "Along the whole foot of the screen, right of the BACK block, ONE row of eight small raised tiles, all eight cars visible at once with no scrolling, each a little car picture, its name and price; the KRUZER 80 tile is picked with the sunset gradient. "
    "On the right, floating over the scene, a slim dusk card: KRUZER 80, the AWD chip, the four stat rows, the price 120,000 with the coin, and the big gradient button BUY under it. "
    "The left of the car is kept clear.")

job("dealer3_C_compare", "Dealership C, compare: the picked car's stats against the car you drive, cars in a column on the right", DEALER_REFS, NOTE_D,
    "WHAT THE SCREEN IS FOR: browse every car for sale, spin the picked one, see how it compares with the car you drive now, buy it. " + SALE + PICK +
    "ITS STATS, four rows, each a short label, then a bar of ten small segments: the segments filled in the sunset gradient up to the KRUZER 80's value, and a thin cream tick on the bar marking YOUR KAMRI's value, then the number: "
    "TOP SPEED 7 (Kamri 6), ACCEL 5 (Kamri 6), GRIP 6 (Kamri 5), DRIFT 8 (Kamri 5). Above the rows a tiny key: a sunset swatch with KRUZER 80 and a cream tick with YOUR KAMRI. " + LIGHT + TOP_D +
    "LAYOUT C, COMPARE. LEFT: a dusk panel with KRUZER 80 large, the AWD chip, the stat rows with the key, the price 120,000 with the coin, and the big gradient button BUY at its foot. "
    "MIDDLE: the KRUZER 80 big on its turntable in a warm sunset showroom with brick and tall glass, the evening sun low behind the car. "
    "RIGHT: a tall dusk panel with a scrolling column of raised rows, each a little car picture, the name and the price: KAMRI SE, KROWN VIK, TAHU, KRUZER 80 (picked, sunset gradient), LEKZAS, KRUZER 300; the column runs off the panel's foot. "
    "BACK bottom left under the left panel.")

job("dealer3_D_garage", "Dealership D, as the garage: the garage's layout and tiles, the cars in the tile panel, stats under the name", DEALER_REFS, NOTE_D,
    "WHAT THE SCREEN IS FOR: browse every car for sale, spin the picked one, see its stats, buy it. It is the garage's sister screen and must look like image 1's layout. " + SALE + PICK + STATS + LIGHT +
    "LAYOUT D, LIKE THE GARAGE. Laid out exactly like image 1: on the right image 1's tall panel, here with three tabs at its top: ALL (picked, sunset gradient), SEDAN, SUV, and under them a grid of raised tiles two across, one per car, each a little car picture, its name and price with the coin, the KRUZER 80 tile picked with a cream outline; at the foot of that panel the car name KRUZER 80 with 120,000 and the big gradient button BUY 120,000, as image 1 has its PEARL WHITE and BUY row. "
    "In the middle the KRUZER 80 big on the turntable, in a bright clean showroom: white walls with warm sunset light raking across them through tall windows on the left, a polished floor. "
    "At the top, right of Roblox's controls, DEALERSHIP stands bare in cream italic capitals, then the car's name KRUZER 80 and a small gold AWD. "
    "On the left, where image 1 has its six option tiles, a dusk panel with the four stat rows stacked. BACK bottom left.")

TOP_C = "At the top, right of Roblox's controls, the screen's name MY CARS stands bare in large cream italic capitals with no box; the cash pill at top right. "
OWN = ("THE PLAYER'S CARS: KAMRI (FWD, in use, being driven now), AKORD (FWD, owned), KROWN VIK (RWD, owned), TAHU (AWD, owned, starred). "
       "The picked one is the KAMRI, a white family sedan with a blank grille. ")
ACTS = "The actions for the picked car: the big gradient button DRIVE, and a smaller light cream raised button CUSTOMIZE beside it. "

job("cars3_A_shelf", "MY CARS A, today's layout in today's look: hero card, owned cars and a DEALERSHIP card below", CARS_REFS, NOTE_C,
    "WHAT THE SCREEN IS FOR: pick one of your cars and drive it, or go customize it, or go to the dealership for more. " + OWN + ACTS + TOP_C +
    "LAYOUT A, image 3's layout in the new look. Behind, the evening highway and city softly blurred. "
    "Across the middle a wide dusk panel: the KAMRI painted large breaking out of its left end, the name KAMRI, small chips FWD and IN USE and a star, and on the right CUSTOMIZE and DRIVE. "
    "Above the panel's right end a row of small straight tabs: ALL (picked, cream), RWD, FWD, AWD, and a star. "
    "Under it a row of raised tiles: KAMRI (picked, sunset gradient, a small green tick), AKORD, KROWN VIK, TAHU, each a little car picture and its name, then a last tile with a big gold plus and DEALERSHIP. "
    "BACK bottom left.")

job("cars3_B_turntable", "MY CARS B, the car on the garage's turntable, your cars as tiles in the right panel", CARS_REFS, NOTE_C,
    "WHAT THE SCREEN IS FOR: pick one of your cars and drive it, or go customize it, or go to the dealership for more. " + OWN + ACTS + LIGHT + TOP_C +
    "LAYOUT B, LIKE THE GARAGE in image 1. The KAMRI big on a low turntable in the middle, in a warm workshop at dusk with the sunset through open doors on the left. "
    "On the right image 1's tall panel, with tabs at its top: ALL (picked, sunset gradient), RWD, FWD, AWD; under them a grid of raised tiles two across: KAMRI (picked, cream outline, a small green tick), AKORD, KROWN VIK, TAHU, and a tile with a big gold plus and DEALERSHIP. "
    "At the panel's foot CUSTOMIZE and DRIVE side by side. Under MY CARS at the top the picked car's name KAMRI with a small gold FWD. BACK bottom left.")

job("cars3_C_carousel", "MY CARS C, big cards in a carousel along the foot, the picked car raised above with its stats", CARS_REFS, NOTE_C,
    "WHAT THE SCREEN IS FOR: pick one of your cars and drive it, or go customize it, or go to the dealership for more. " + OWN + ACTS +
    "ITS STATS as four short rows of ten-segment bars in the sunset gradient with the number: TOP SPEED 6, ACCEL 6, GRIP 5, DRIFT 5. " + TOP_C +
    "LAYOUT C, THE CAROUSEL. Behind, the evening highway with the city lights softly blurred. Along the lower half a row of five tall raised cards, the middle one bigger and picked: "
    "KAMRI (the middle card, sunset gradient, a small green tick and IN USE), with AKORD and KROWN VIK to its left and right, TAHU beyond, and a last card with a big gold plus and DEALERSHIP running off the right edge. Each card is a car picture breaking out of its top and the name. "
    "Above the cards, top left of centre, the four stat rows on a slim dusk card; top right CUSTOMIZE and DRIVE. BACK bottom left.")

Path(__file__).with_name("dealer3_jobs.json").write_text(json.dumps({
    "defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9", "style": STYLE},
    "jobs": jobs}, indent=1, ensure_ascii=False) + "\n")
print(len(jobs), "jobs")
