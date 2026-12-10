#!/usr/bin/env python3
"""The dealership room, round two of the GTA garage (2026-12-10).

The owner, of the three GTA garage rooms (84baf2c): "yes detail and quality
wise these look great but i liked the high roof and windows in the back from
the last concenpts. try to use that and those colors from before with this
quality. if you want to generate some idea images first go ahead otherwise
just implement some other variations."

So: concept D's room (a tall ceiling under dark steel beams, glass in dark
charcoal frames, warm cream plaster, golden low sun, a near black polished
floor) drawn with the GTA garage's detail, and the glass BEHIND the car.

  python3 tools/concepts/make_dealer_hall_jobs.py            # round 1: three room concepts
  python3 tools/concepts/make_dealer_hall_jobs.py walls      # round 2: each concept's back and left walls
Writes dealer_hall_jobs.json beside this file.
"""
import json
import sys
from pathlib import Path

OUT = "assets/generated/ui/dealer_room/hall/"
D = "assets/generated/ui/screens/dealer3/dealer3_D_garage.png"
GTA = "assets/generated/ui/dealer_room/gta/back_B.png"

jobs = []
def job(name, what, prompt, refs, aspect="21:9", style=None):
    j = {"name": name, "what": what, "prompt": prompt, "refs": refs, "out": OUT + name + ".png", "aspect_ratio": aspect}
    if style is not None:
        j["style"] = style
    jobs.append(j)

ROOM = (
    "Output: one photoreal concept render of the inside of a luxury private car showroom for a 3D game, "
    "seen from about 1.5 m up, a few metres back from a dark round turntable in the middle of the floor with one white SUV on it, "
    "the camera turned a little to the left so the back wall fills the middle and the left wall runs off to the left edge. "
    "Image 1 is the room's earlier concept: keep its HIGH double height ceiling (about 6 m) with exposed dark charcoal steel beams, "
    "its slim dark charcoal steel window frames, its warm cream plaster, its golden low morning sun and its near black polished floor "
    "with soft warm reflections. Image 2 shows the level of detail and finish wanted: crisp, rich, photoreal, every material readable. "
    "No text, no letters, no numbers, no logos, no brand names, no signs, no people, no UI. Sharp everywhere, no blur, no vignette, no lens flare. "
)
CONCEPTS = [
    ("concept_A", "Glass back wall on a desert morning, plaster left wall with a wheel display",
     "THE BACK WALL behind the car is floor to ceiling glass across its whole width, a grid of tall panes in slim dark charcoal steel "
     "with one transom high up; outside, a bright warm late morning: tall date palms, pale sand, low pale sandstone buildings far off, softly overexposed. "
     "The LEFT WALL is warm cream plaster, the sun through the glass laying soft golden patches on it; along its foot a long low walnut sideboard "
     "with three polished alloy wheels on slim black stands, a tall potted olive tree near the back corner."),
    ("concept_B", "Clerestory: a lit walnut panel behind the car under a long band of high windows; tall windows on the left",
     "THE BACK WALL behind the car: warm cream plaster to about 3.5 m with a wide recessed panel of vertical walnut slats behind the car, "
     "edged by warm backlit LED lines; above it, up to the ceiling, one long band of tall clerestory windows in slim dark charcoal steel "
     "showing bright warm sky and the tops of palms. THE LEFT WALL: tall floor to ceiling windows in slim dark charcoal steel, "
     "golden low sun pouring through, the mullions' long soft shadows across the polished floor."),
    ("concept_C", "Glass back wall at sunset, the room warm amber",
     "THE BACK WALL behind the car is floor to ceiling glass across its whole width, a grid of tall panes in slim dark charcoal steel "
     "with one transom high up; outside, a desert SUNSET: a deep orange and rose sky, the sun low and soft near the horizon off to one side, "
     "silhouettes of date palms and a distant low city skyline. The light in the room is warm amber from the sunset, the cream plaster LEFT WALL "
     "glowing orange-gold, with a long low walnut sideboard and polished alloy wheels on slim black stands along its foot."),
]

WALL = (
    "Output: one photographic texture for a 3D game: a single interior wall of the luxury car showroom in image 1, "
    "seen perfectly STRAIGHT ON, flat and square to the camera like an architectural elevation: "
    "no perspective, no vanishing lines, no floor, no ceiling, no side walls, no corners, no cars, no people, "
    "no text, no letters, no numbers, no logos, no brand names, no signs. "
    "The wall fills the whole frame edge to edge, top to bottom; it is a TALL double height wall, about 5 m high and 13 m wide, "
    "so a door would reach only two fifths of the way up and furniture stays low along the bottom. "
    "Use EXACTLY image 1's materials, colours, frames and light. Photoreal, crisp, high detail, sharp focus everywhere, "
    "no blur, no vignette, no lens flare, no haze. A slim dark skirting along the very bottom edge."
)

mode = sys.argv[1] if len(sys.argv) > 1 else "concepts"
if mode == "concepts":
    for name, what, p in CONCEPTS:
        job(name, what, ROOM + p, [D, GTA], style="")
else:
    GLASS = ("Floor to ceiling glass across the whole width: a grid of tall equal panes in slim dark charcoal steel mullions, "
             "one horizontal transom about a fifth of the way down from the top, a thin dark sill along the bottom edge. ")
    MORNING = ("Outside, a bright warm late morning, softly overexposed: tall date palms, pale desert sand and low pale sandstone "
               "buildings far off, slightly out of focus; the sun itself not in view. The glass spotless with a faint warm reflection. ")
    SUNSET = ("Outside, a desert sunset: a deep orange to rose sky, the sun low and soft near the horizon right of centre, "
              "silhouettes of date palms and a distant low city skyline along the bottom third. The glass spotless with a faint reflection. ")
    PLASTER_LEFT = ("THE LEFT WALL, at right angles to the glass: smooth warm cream plaster, matte, a subtle trowel texture. "
                    "Along its foot a long low walnut sideboard with three polished alloy wheels on slim black stands; "
                    "a tall potted olive tree in a dark planter at the far right end. ")
    A = "assets/generated/ui/dealer_room/hall/concept_A.png"
    B = "assets/generated/ui/dealer_room/hall/concept_B.png"
    C = "assets/generated/ui/dealer_room/hall/concept_C.png"
    job("A_back", "A: the glass back wall on a desert morning", "THE BACK WALL. " + GLASS + MORNING, [A], style=WALL)
    job("A_left", "A: the cream plaster left wall, golden sun patches, the wheel sideboard",
        PLASTER_LEFT + "Warm sun from the glass to the RIGHT lays tall soft golden patches of light on the plaster, the shapes of tall panes, "
        "strongest at the right, fading out by the middle; the left part in soft warm shade.", [A], style=WALL)
    job("B_back", "B: plaster and lit walnut slats below, a band of clerestory windows above",
        "THE BACK WALL. The lower three fifths smooth warm cream plaster with, across the middle third of the width, a wide recessed panel "
        "of vertical warm walnut slats edged top and bottom by warm backlit LED lines; the two outer thirds plain plaster lit warm. "
        "The top two fifths one continuous band of tall clerestory windows in slim dark charcoal steel across the whole width, "
        "bright warm sky and the feathery tops of date palms through them.", [B], style=WALL)
    job("B_left", "B: tall floor to ceiling windows on golden low sun",
        "THE LEFT WALL. " + GLASS + "Six tall bays. Outside, golden low morning sun, softly overexposed to cream and pale gold, "
        "the soft out of focus shapes of date palms and pale desert sand low down; the sun itself not in view. ", [B], style=WALL)
    job("C_back", "C: the glass back wall at sunset", "THE BACK WALL. " + GLASS + SUNSET, [C], style=WALL)
    job("C_left", "C: the plaster left wall glowing in the sunset, the wheel sideboard",
        PLASTER_LEFT + "The sunset's warm orange light from the glass to the RIGHT washes the plaster orange-gold, "
        "brightest at the right, deepening to warm amber shade at the left.", [C], style=WALL)
    # The right hand wall, at right angles to the back wall on the other
    # side: narrow in the view, plain plaster with its light.
    SIDE = ("THE RIGHT SIDE WALL, at right angles to the back wall: plain smooth warm cream plaster, matte, a subtle trowel texture, "
            "nothing on it. ")
    job("A_side", "A: the plain plaster side wall, a soft patch of the glass's sun at its left",
        SIDE + "Soft golden sunlight from the glass to the LEFT lays two or three tall soft patches of light near the left edge, "
        "fading out by a third of the way across; the rest in soft warm shade.", [A], style=WALL)
    job("B_side", "B: the plain plaster side wall, lit by the tall windows opposite",
        SIDE + "Golden low sun from tall windows opposite lays long slanting soft patches of light across it, the shapes of tall panes "
        "with soft shadow bars between them, warm and bright.", [B], style=WALL)
    job("C_side", "C: the plain plaster side wall in the sunset's glow",
        SIDE + "The sunset's warm orange light from the glass to the LEFT washes it orange-gold at the left, deepening to warm amber shade at the right.",
        [C], style=WALL)

spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9", "style": ""}, "jobs": jobs}
Path(__file__).with_name("dealer_hall_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
