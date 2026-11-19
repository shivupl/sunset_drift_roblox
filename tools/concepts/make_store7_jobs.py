#!/usr/bin/env python3
"""Writes tools/concepts/store7_jobs.json: the build of TODAY's case opening into the CASE page.

The owner, 2026-11-19, of store6/today_a (the case element with no button) and the
"open" flow (store6/open_mid, open_end): "do this kind of : [today_a's element], but
make the next page animation/flow cooler... like this kind of [open_mid]. actually
exactly like this: [the open flow] but remove uncommon, just common, rare, epic,
legendary. make it 1:1 what you just showed me".

Two frames to build to (the half-way frame and the page, as edits of the picked
ones with four tiers, so the fan of four is drawn before it is built), then the
pictures the build needs: the toolbox as the page shows it (lid tipped back, seen
from the front), the light out of it, and the three tier emblems.

    python3 tools/concepts/make_store7_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/store7_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
S6 = "assets/generated/ui/screens/store6/"
REFS = "assets/generated/ui/store7/refs/"
SCREENS = "assets/generated/ui/screens/store7/"
ART = "assets/generated/ui/store7/"
WHY = ("TODAY's case opening into CASE, the build (the owner, 2026-11-19: 'exactly like this [the open flow] but remove "
       "uncommon, just common, rare, epic, legendary. make it 1:1')")

EDIT = """Output: one in-game screenshot of the STORE of 'Hajwala', a Roblox mobile game, on a landscape phone (a wide 21:9 frame).

THIS IS AN EDIT OF IMAGE 1. Keep image 1 exactly wherever the task does not name a change: the top row and its words, DAILY CASE and the FREE - EVERY DAY chip, the red toolbox and the golden light out of it, the seven-day row at the bottom left, the blurred highway behind, every other word, place and size.

RULES: only the words named here and already in image 1, nothing else written; no Arabic lettering; no real brands; no sparkles, no particles, no lens flares."""

FOUR = ("THE TASK: the game now has four tiers, not five. Remove the teal UNCOMMON card completely. Four cards remain, in "
        "this order from left to right, rising in rarity: COMMON 85% (grey, a plain grey disc), RARE 11% (blue, a blue cut "
        "gem), EPIC 3.5% (purple, a purple cut gem), LEGENDARY 0.50% (gold, a golden sun; the only card with a gold glow "
        "round it). ")

OBJECT = "Output: one object alone on a plain flat pure white background. No text, no watermark, no border, no shadow on the ground."

JOBS = [
    dict(name="case4_end", refs=[S6 + "open_end.png"], style=EDIT, out=SCREENS + "case4_end.png",
         prompt=FOUR + "They are fanned in one shallow even arc over the open toolbox like a hand of four cards, the same "
         "size as each other, evenly spaced, the two outer cards tilted outward the most, the two inner ones a little; the "
         "fan is centred over the toolbox. Remove the words DAY STREAK over the seven-day row; the row itself stays."),
    dict(name="case4_mid", refs=[S6 + "open_mid.png"], style=EDIT, out=SCREENS + "case4_mid.png",
         prompt=FOUR + "They are small and tilted, still close to the box, flying up and outward out of its light, each "
         "trailing a soft beam of its own colour back to the box's mouth, evenly spread like a hand of four cards opening. "
         "Remove the gold sparks and dots round the box completely. Remove the words DAY STREAK over the seven-day row; "
         "the row itself stays."),
    dict(name="box_wide", refs=[REFS + "end_box.png"], style=OBJECT, aspect_ratio="4:3", cutout=True, out=ART + "box_wide.png",
         prompt="Image 1 is a red steel toolbox standing open, seen from the front and a little from the left, its lid "
         "tipped back on its hinges. Repaint that toolbox alone, exactly as image 1 shows it: the same camera angle, the "
         "same worn red paint with scuffed edges, the same silver latch on the front wall and the small latch plate on the "
         "lid's rim, the lid tipped back so its inside face shows. The inside of the box and the inside face of the lid are "
         "lit warm gold from within, brightest deep in the box. REMOVE every ray, beam and haze of light outside the box: "
         "nothing comes out of it and nothing glows round it. The whole toolbox, lid and all, is inside the frame with a "
         "little room round it. Stylised like a polished mobile game item, clean edges."),
    # (The first came back as a flat cartoon with drawn outlines: not the page's toolbox.)
    dict(name="box_wide2", refs=[REFS + "end4_box.png", "assets/generated/ui/store5/final/toolbox_open.png"],
         style="Output: one object alone on a plain flat pure white background, as a photorealistic 3D render. No text, no watermark, no border, no shadow on the ground.",
         aspect_ratio="4:3", cutout=True, out=ART + "box_wide2.png",
         prompt="Image 1 is a crop of a game screen: a red steel toolbox standing open with golden light pouring out of it, "
         "seen from the front and a little from the left, its lid tipped back on its hinges. Image 2 is the same toolbox "
         "from another angle, and shows exactly how it must be rendered: a photorealistic 3D render of worn red painted "
         "steel with soft studio light, scuffed edges and fine scratches, a brushed silver latch, the inside lit warm gold. "
         "Render the toolbox of image 1 alone, in the camera angle and proportions of image 1 (front wall facing us, a "
         "little of its left end showing, the lid open and tipped back so its inside face shows above the mouth, the small "
         "latch plate on the lid's front rim), in the material and rendering of image 2. NO drawn outlines, no ink lines, "
         "no cartoon or cel shading, no flat colour. The inside of the box and the inside face of the lid are lit warm "
         "gold from within, brightest deep in the box. NO rays, beams or haze of light outside the box: nothing comes "
         "out of it and nothing glows round it. No handle. The whole toolbox, lid and all, is inside the frame with a "
         "little room round it."),
    dict(name="rays", refs=[], style="Output: a picture of light alone on a pure black background. No object, no text, no watermark, no border.",
         aspect_ratio="4:3", out=ART + "rays.png",
         prompt="A fan of soft warm light rays rising from one point at the bottom centre of the frame, spreading upward and "
         "outward like light pouring from an opened chest: a dozen soft-edged beams of different widths between about "
         "sixty degrees left and sixty degrees right of straight up, brightest and nearly white at the bottom centre, "
         "fading smoothly to pure black well before the top and side edges of the frame. Pale gold. Smooth and volumetric, "
         "no hard lines, no sparkles, no particles, no dust, no lens flare. The background is pure flat black everywhere "
         "the light does not reach."),
    dict(name="tier_sun", refs=[REFS + "end_fan.png"], style=OBJECT, aspect_ratio="1:1", cutout=True, out=ART + "tier_sun.png",
         prompt="Image 1 shows game cards; the gold LEGENDARY card carries a golden sun emblem. Paint that emblem alone, "
         "large, seen straight on: a polished golden disc with a ring of short pointed rays round it, warm gold with a "
         "bright highlight at its upper left, stylised like a mobile game icon. It fills most of the frame."),
    dict(name="tier_epic", refs=[REFS + "end_fan.png"], style=OBJECT, aspect_ratio="1:1", cutout=True, out=ART + "tier_epic.png",
         prompt="Image 1 shows game cards; the purple EPIC card carries a purple cut gem. Paint that gem alone, large, seen "
         "straight on: a faceted purple crystal, a tall kite-shaped cut pointed at top and bottom, bright violet with pale "
         "lilac highlights on its upper facets and deep purple on its lower ones, stylised like a mobile game icon. It "
         "fills most of the frame."),
    dict(name="tier_rare", refs=[REFS + "end_fan.png"], style=OBJECT, aspect_ratio="1:1", cutout=True, out=ART + "tier_rare.png",
         prompt="Image 1 shows game cards; the blue RARE card carries a blue cut gem. Paint that gem alone, large, seen "
         "straight on: a faceted blue diamond in the classic brilliant cut, wide flat crown on top and a point at the "
         "bottom, bright sky blue with pale highlights on its crown and deep blue toward its point, stylised like a mobile "
         "game icon. It fills most of the frame."),
]

jobs = []
for j in JOBS:
    j = dict(j)
    j["what"] = f"{WHY}: {j['name']}"
    jobs.append(j)
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": ""},
        "jobs": jobs}
(ROOT / "tools/concepts/store7_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
