#!/usr/bin/env python3
"""The dealership room's wall pictures (2026-12-09).

The owner, of the sunlit showroom built from concept D (6a74d68): "again
backdrop looks strange low quality and pixilated. fix these things and the
lighting. you may generate the backdrop if that would yield a better visual
result". The room's windows and their light were real geometry under the
ShadowMap sun: hard, stair-stepped stripes of light and a Neon "daylight"
wall that bloomed into blocks. These are the two walls the camera sees,
each as one flat straight-on picture with the light painted in, laid on
the walls in tiles (GarageInterior `painting`), unlit by the room.

Image 1 is concept D. Writes dealer_room_jobs.json beside this file.
"""
import json
from pathlib import Path

OUT = "assets/generated/ui/dealer_room/"
REF = ["assets/generated/ui/screens/dealer3/dealer3_D_garage.png"]

STYLE = (
    "Output: one photographic texture for a 3D game, a single interior wall of a bright modern luxury car showroom, "
    "seen perfectly STRAIGHT ON, flat and square to the camera like an architectural elevation: no perspective, no vanishing lines, "
    "no floor, no ceiling, no corners, no furniture, no cars, no people, no text, no logos, no signs. "
    "The wall fills the whole frame edge to edge, top to bottom. Photoreal, crisp, clean, high detail, even sharp focus, no blur, no vignette, no lens flare. "
    "The light and colour are taken from image 1, a concept for this room: warm low morning sun, cream plaster, dark slim window frames, golden light."
)

jobs = []
def job(name, what, prompt):
    jobs.append({"name": name, "what": what, "refs": REF, "prompt": prompt, "out": OUT + name + ".png"})

LEFT = (
    "THE WINDOW WALL: floor to ceiling glass across the whole width, divided by slim dark charcoal steel mullions into six tall equal panes, "
    "with one slim horizontal bar about a fifth of the way down from the top, and a thin dark sill along the bottom edge and a thin dark head along the top edge. "
    "Through the glass, bright warm morning daylight, overexposed to soft cream and pale gold, the faintest out of focus hint of distant palm trees and pale desert sand low down; "
    "the sun itself is not in view. The glass is clean with a very faint warm reflection. "
)
job("left_A", "Left wall A: six tall panes on soft blown-out daylight", LEFT + "Keep the outside very soft and bright, almost white near the top, warm gold near the bottom.")
job("left_B", "Left wall B: six tall panes, a little more of the palms", LEFT + "Let the palm silhouettes read a touch more, still soft and pale, the light warm gold.")

BACK = (
    "THE BACK WALL: smooth warm cream plaster, matte, very subtle trowel texture, a slim dark skirting line along the very bottom edge. "
    "Low warm sun from tall windows off to the LEFT falls on it: from the left edge, tall bright golden patches of sunlight, the shape of tall window panes, "
    "slanting slightly, separated by soft-edged shadow bars from the window frames, the light strongest at the left and fading out by two thirds of the way across; "
    "the right third is the plaster in soft warm shade. Soft, natural light, gentle penumbra on every edge. "
)
job("back_A", "Back wall A: sun patches of the panes from the left, the right third in shade", BACK + "Four or five patches of light, tall, reaching from the bottom to near the top.")
job("back_B", "Back wall B: as A, softer and lower", BACK + "Three or four patches of light, softer, starting at the bottom edge and reaching about two thirds of the way up.")

spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9", "style": STYLE}, "jobs": jobs}
Path(__file__).with_name("dealer_room_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
