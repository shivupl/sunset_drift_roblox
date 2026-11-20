#!/usr/bin/env python3
"""Writes tools/concepts/passes_art_jobs.json: the art of the store's PASSES page as
built to the owner's pick, Passes H (store9/passes_h_breakout).

The owner, 2026-11-19, of that frame: "liks this but animate the purple smoke/car
when u click a little". So the 2x CASH card's picture is layers that can move: its
scene with no car and no smoke, the car alone (the game's Kamri, painted on a floor so
its shadow can be lifted: tools/concepts/ground_shadow.swift), and the smoke as two
clouds on black (keyed by tools/concepts/smoke.swift). VIP's is one painting (the
game's Lekzas).

    python3 tools/concepts/make_passes_art_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/passes_art_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/passes/"
REFS = OUT + "refs/"
H_DOUBLE, H_VIP = REFS + "h_double.png", REFS + "h_vip.png"
KAMRI, LEKZAS = "art/carmenu/out/car_kamri12.png", "art/carmenu/out/car_lekzas.png"
WHY = ("PASSES built to the owner's pick Passes H (2026-11-19: 'liks this but animate the purple smoke/car when u click "
       "a little')")

PAINT = ("Output: one painted illustration, a realistic digital painting with rich saturated colour and warm low sunlight, "
         "filling the whole frame edge to edge. No text, no letters, no numbers, no interface, no panels, no buttons, no "
         "icons, no watermark, no border, no frame.")
NO_BRAND = ("The car is a plain car of the game's own: no maker's badge, emblem, logo or lettering anywhere on it, a plain "
            "dark grille of horizontal bars, a blank number plate with nothing written on it.")

JOBS = [
    dict(name="double_scene", refs=[H_DOUBLE], out=OUT + "double_scene.png", aspect_ratio="16:9",
         prompt="Image 1 is a card from a game's store: a painting of a tan sedan sliding in pink and orange tyre smoke on a "
         "desert highway at sunset, with words and a button laid under it. Paint that painting's SCENE ALONE, as it would be "
         "a moment before the car arrives: NO car, NO smoke, NO dust, no words, no card, no outline. A wide desert highway "
         "at sunset seen from a little above: dark asphalt filling the lower two thirds of the picture, with long curved "
         "black tyre marks sweeping across it and a faint white edge line; low sand dunes and a few distant power poles on "
         "the horizon, which is one third of the way down the picture; above it a blazing sunset sky, hot orange and gold "
         "at the horizon at the left, rising through pink and magenta to deep violet at the top right. The road in the "
         "middle of the picture is empty and evenly lit, a place for a car to stand."),
    dict(name="double_car", refs=[KAMRI, H_DOUBLE], out=OUT + "double_car.png", keep=OUT + "double_car_floor.png",
         cutout=True, aspect_ratio="3:2",
         style="Output: one painted car alone, standing on a plain, flat, even, light grey studio floor that fills the whole "
         "frame, with only the car's own soft shadow on the floor. A realistic digital painting. No text, no letters, no "
         "numbers, no interface, no watermark, no border, no road, no scenery, no smoke, no dust.",
         prompt="Image 1 is the game's own car, a mid-size sedan: paint THIS car, its exact body shape, headlights, grille "
         "and wheels. Image 2 shows the pose and light wanted: the car in the middle of that card. Paint the car alone in "
         "that pose: a front three-quarter view from a little above, its nose pointing toward the lower right of the "
         "picture, its front wheels steered hard as in a slide, the body leaning a little on its springs. Paint it in "
         "champagne tan metallic, lit by a low warm sunset from behind and to the left: a hot orange and pink rim of light "
         "along its roof, its rear and its left side, the side facing us in warm shade. Headlights on, glowing warm white. "
         + NO_BRAND + " The whole car is in the frame with a clear margin all round, and it is about two thirds of the "
         "frame wide. Its shadow lies on the grey floor under it and toward the lower right."),
    dict(name="double_smoke_back", refs=[H_DOUBLE], out=OUT + "double_smoke_back.png", aspect_ratio="3:2",
         style="Output: one painting of a cloud of smoke alone on a PURE BLACK background. Nothing else in the picture: no "
         "car, no road, no ground, no sky, no text, no border. The black background is flat and completely black right to "
         "every edge of the frame.",
         prompt="Image 1 is a card from a game's store with a big cloud of tyre smoke behind a sliding car, in hot pink, "
         "magenta and orange. Paint that SMOKE CLOUD ALONE: one big billowing cloud of thick tyre smoke, tall and wide, made "
         "of many rounded puffs, rising from the lower left and rolling up and to the right. Lit from behind by a low sunset: "
         "its left and lower parts glowing hot orange and gold, its middle hot pink, its upper right magenta turning to "
         "violet in its shaded folds. Soft, torn, wispy edges that thin out into the black. The cloud is in the middle of "
         "the frame, about three quarters of the frame wide, and does not touch any edge of the frame."),
    dict(name="double_smoke_front", refs=[H_DOUBLE], out=OUT + "double_smoke_front.png", aspect_ratio="3:2",
         style="Output: one painting of low drifting smoke alone on a PURE BLACK background. Nothing else in the picture: no "
         "car, no road, no ground, no sky, no text, no border. The black background is flat and completely black right to "
         "every edge of the frame.",
         prompt="Image 1 is a card from a game's store with tyre smoke round a sliding car, in hot pink, magenta and orange. "
         "Paint ONLY the low smoke that hugs the ground: a long, low, thin bank of tyre smoke and dust, much wider than it "
         "is tall, rolling along the ground from left to right, thick at its left end and thinning to torn wisps at its "
         "right end. Colours: warm orange and gold at the left, pink in the middle, pale magenta at the right. Soft wispy "
         "edges that thin out into the black. The bank is in the middle of the frame, about four fifths of the frame wide "
         "and one third of it tall, and does not touch any edge of the frame."),
    dict(name="vip_scene", refs=[LEKZAS, H_VIP], out=OUT + "vip_scene.png", aspect_ratio="16:9",
         prompt="Image 1 is the game's own car, a long luxury sedan: paint THIS car, its exact body shape, headlights, "
         "grille and wheels. Image 2 is a card from a game's store showing the painting wanted: a champagne-gold luxury "
         "sedan standing under warm light against deep maroon. Paint that painting ALONE, without the card, the words or "
         "the outline: the sedan in champagne gold metallic, a front three-quarter view from a little above with its nose "
         "pointing toward the lower left, standing still on a dark, smooth road that reflects it faintly; a pool of warm "
         "golden light on the road under and around it; behind it a dusk of deep royal maroon and wine red, a band of dim "
         "gold along the horizon, darkening to near black at the top. Headlights on, glowing warm white. " + NO_BRAND +
         " The car is in the upper middle of the picture, a little right of centre, about half the picture wide, with "
         "clear dark road below it and room on every side."),
]

jobs = [dict(j, what=f"{WHY}: {j['name']}") for j in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "16:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": PAINT},
        "jobs": jobs}
(ROOT / "tools/concepts/passes_art_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
