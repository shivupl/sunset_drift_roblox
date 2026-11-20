#!/usr/bin/env python3
"""Writes tools/concepts/mycars_jobs.json: MY CARS on a phone, the owner's two layouts made more alive.

The owner, 2026-11-20, of the car menu's four layouts (CarsLook), with captures of
"open" (the leaning pane over the game) and "low" (one glass bar on the cards):
"i like these 2 the most ... try to generate more variations but make them a bit
more alive if that makes sense".

So eight takes, four on each layout, the arrangement kept and the life added by
what a still screen can carry: a painted scene, light on the car, depth, colour,
the car's size. No effects (the owner's 2026-11-11 no to sparkles and flashes).

Image 1 is the owner's capture of the layout the take keeps; image 2 is the store's
PASSES posters as built, for the painted finish only.

    python3 tools/concepts/make_mycars_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/mycars_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/mycars/"
OPEN = "assets/generated/ui/refs/current/emu/owner_mycars_open_1120.png"
LOW = "assets/generated/ui/refs/current/emu/owner_mycars_low_1120.png"
FINISH = "assets/generated/ui/refs/current/emu/built_store_passes_posters.jpg"
WHY = ("MY CARS on a phone, more alive (the owner, 2026-11-20, of the car menu's 'open' and 'low' layouts: 'i like these 2 "
       "the most ... try to generate more variations but make them a bit more alive')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the MY CARS menu of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). MY CARS is where a player picks which of their cars to drive. The menu lies over the game: behind it, softly blurred and dimmed, is the desert highway at dusk.

TWO REFERENCE IMAGES:
- IMAGE 1 is this menu today. KEEP ITS ARRANGEMENT: the same pieces in the same places and about the same sizes, as THE TAKE below says. Keep its top row exactly: Roblox's own round controls at the far left, then a dark leaning block with a small back chevron and the words MY CARS, and at the far right the dark leaning cash chip with a gold coin and 2,000,000. Leave out the small LAYOUT box under the cash chip.
- IMAGE 2 is another page of the same game, for FINISH ONLY, not layout: deep aubergine smoked glass, thin gold hairlines, one heavy italic condensed face in capitals, cream for what is picked, leaning blocks and buttons, and richly painted sunset scenes inside leaning frames. Paint to that quality.

THE PROBLEM TO SOLVE: image 1 is tidy but flat and plain: a cut-out car on a dull dark slab. Make the same screen feel ALIVE. Alive here means what a still picture can carry: warm low sunset light and long shadows, a painted scene with depth, the car large and lit with its lamps on and light catching its paint, reflections, colour beside the aubergine, pieces that overlap in depth. It does NOT mean effects: no sparkles, no particles, no lens flares, no neon, no glow outlines, no speed lines.

WHAT THE SCREEN HOLDS, each thing EXACTLY ONCE:
- The picked car, large: KAMRI, a plain white mid-size sedan seen three-quarter from the front. Its name KAMRI in big capitals with three small chips beside or under it: FWD, a small outlined star, and IN USE (cream).
- Two buttons: CUSTOMIZE (a cream leaning button with dark lettering) and RESPAWN (the one sunset-orange leaning button on the screen).
- Five small filter tabs in a line: ALL (cream, picked), RWD, FWD, AWD and a small star.
- A row of car cards along the bottom, each a leaning card with a small picture of a car and its name: KAMRI (the picked one: a small green IN USE with a tick), KROWN VIK (a long boxy white sedan), TAHU (a big white SUV), KRUZER 80 (a boxy white off-road SUV), and last a card with a large gold plus sign reading DEALERSHIP.

RULES: it is played with thumbs, so buttons, tabs and cards stay large with clear gaps. No Arabic lettering anywhere (Latin letters and Western numerals only); every number plate is a plain blank cream rectangle with nothing on it. Every car's grille is plain dark horizontal slats with NO emblem, badge or logo anywhere on any car. Only the words named here; no other sentences, taglines, hints, stats or descriptions. Exactly one orange button. Everything buildable from leaning shapes, outlines, gradients, painted pictures and straight text."""

PANE = ("THE ARRANGEMENT TO KEEP (image 1): a wide leaning PANE in the upper middle of the screen holding the car, with KAMRI and "
        "its chips at the pane's upper left, CUSTOMIZE at its lower left and RESPAWN at its lower right; the five filter tabs "
        "in a line hanging off the pane's right side just above RESPAWN; the row of leaning car cards along the bottom left. ")
BAR = ("THE ARRANGEMENT TO KEEP (image 1): the upper half of the screen is EMPTY, showing the game. Low on the screen, one "
       "long leaning BAR from the left margin to the right: the car stands on its left end, then KAMRI and its chips, then "
       "CUSTOMIZE and RESPAWN side by side at its right end; the five filter tabs in a line just above the bar's right end; "
       "the row of leaning car cards under the bar at the left. ")

JOBS = [
    ("mycars_a_pane_window", OPEN, PANE +
     "THE TAKE, THE PANE IS A WINDOW ONTO THE ROAD: inside the pane, edge to edge behind the car, a painted dusk scene as "
     "rich as image 2's: the highway running away to a low orange sun, dunes, two palm silhouettes, a violet sky. The car "
     "stands ON THAT ROAD (no turntable), large, its headlamps lit, a long soft shadow toward the viewer, sunset light along "
     "its roof and flank. The pane's left end and its foot darken to aubergine so KAMRI, the chips and the two buttons read "
     "clearly. A thin gold hairline round the pane. Each small card along the bottom carries the same dusk sky behind its "
     "car instead of a flat dark ground."),
    ("mycars_b_pane_breakout", OPEN, PANE +
     "THE TAKE, THE CAR BREAKS OUT OF THE PANE: the pane stays smoked aubergine glass, but the car is drawn about a third "
     "larger than in image 1 and stands IN FRONT of the pane, its roof passing above the pane's top edge and its nose past "
     "the pane's right side, so the screen has depth. Behind the car, inside the pane, the word KAMRI again as huge faint "
     "outlined capitals filling the pane's height, half hidden by the car. The turntable under the car is lit by a warm pool "
     "of light and the car is mirrored faintly in it. Headlamps lit. The picked card in the bottom row stands a little "
     "higher than the others with a gold edge."),
    ("mycars_c_pane_streetlamp", OPEN, PANE +
     "THE TAKE, UNDER A SODIUM STREET LAMP: the pane is a dark night bay lit from above by ONE warm sodium-orange street "
     "lamp: a soft cone of light falls on the car and the round turntable, bright on the roof and bonnet, fading to deep "
     "aubergine at the pane's corners. The car is large with its headlamps lit, and the turntable's glossy top reflects "
     "the car and the lamp's light. Round the turntable's rim a ring of small evenly spaced gold tick marks, like a dial, "
     "showing it turns. The small cards along the bottom show their cars under the same warm top light."),
    ("mycars_d_pane_colour_slab", OPEN, PANE +
     "THE TAKE, A SLAB OF SUNSET COLOUR: the pane is split by one leaning line. Its left third stays dark aubergine glass "
     "and holds KAMRI, the chips and CUSTOMIZE. Its right two thirds are a bold flat slab of sunset colour, deep magenta at "
     "the top falling through orange to sand gold at the foot, crossed by a few thin leaning hairlines; the car stands on "
     "this slab, large, overlapping the dividing line, with a hard dark shadow under it, its paint catching the warm colour. "
     "RESPAWN sits at the slab's lower right on a dark footing so it stays the only orange button. Each small card along the "
     "bottom has a narrow band of the same sunset colour behind its car."),
    ("mycars_e_bar_road", LOW, BAR +
     "THE TAKE, THE BAR IS A STRIP OF THE ROAD: the bar is painted as a length of the highway seen from the side at dusk: "
     "dark asphalt with a worn yellow line along it and a thin strip of orange sky and dunes along its top edge, darkening "
     "to aubergine toward the right end where the buttons are. The car stands ON this road at the bar's left end, much "
     "larger than in image 1 so its roof rises well above the bar, headlamps lit and throwing a soft pool of light along the "
     "asphalt, a long shadow behind it. KAMRI and the chips beside it over the dark part."),
    ("mycars_f_bar_big_car", LOW, BAR +
     "THE TAKE, A BIG CAR ON A GLASS BAR: the bar stays smoked aubergine glass with a gold hairline along its top, but the "
     "car is drawn about twice as large as in image 1: it stands on the bar's left end and rises far above it, a third of "
     "the screen tall, lit warmly from the low sun at the left, headlamps on. The glossy bar mirrors the car's wheels and "
     "sill, and a warm sand-gold light spreads on the bar under it. KAMRI is larger too, beside the car. In the row of cards "
     "underneath, the picked card is wider than the others, with a gold edge."),
    ("mycars_g_bar_lineup", LOW, BAR +
     "THE TAKE, YOUR CARS STAND IN A LINE: instead of small flat cards, the bottom of the screen is a LINE-UP: the player's "
     "four cars parked side by side along one low glass shelf across the bottom, each seen three-quarter from the front, "
     "each with its name on a small leaning label under it: KAMRI, KROWN VIK, TAHU, KRUZER 80, and at the line's right end a "
     "leaning card with the gold plus sign reading DEALERSHIP. The picked car, KAMRI, stands a step forward, larger and "
     "fully lit by the low sun with its headlamps on; the other three are a little smaller and in soft shade. The bar "
     "above the line-up holds KAMRI with its chips at the left and CUSTOMIZE and RESPAWN at the right (no car on the bar "
     "itself), with the filter tabs above its right end."),
    ("mycars_h_bar_panorama", LOW, BAR +
     "THE TAKE, THE BAR IS A RIBBON OF SUNSET: the bar is one wide painted panorama as rich as image 2's: a low orange sun "
     "at its left end behind the car, dunes and palm silhouettes along it, the sky going from orange through magenta to "
     "deep violet at the right end, where the bar is dark enough for the two buttons. The car stands at the left end in "
     "front of the sun, larger than in image 1, rim-lit along its roof with its headlamps on, its nose and roof passing a "
     "little above the bar's top edge. KAMRI and the chips in cream over the scene. Each small card under the bar is a "
     "small leaning window onto the same sunset with its car in front."),
]

jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": [ref, FINISH], "out": f"{OUT}{n}.png", "prompt": prompt}
        for n, ref, prompt in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/mycars_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
