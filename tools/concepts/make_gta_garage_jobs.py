#!/usr/bin/env python3
"""The dealership room as a GTA style garage (2026-12-10).

The owner, of the sunlit showroom with painted walls (a1088ec): "again fix
the lightung backdrop etc needs to just visually look a lot better and
detailed like a gta garage". The camera sees three walls and the floor and
no ceiling (the top of the view meets the back wall about 5.2 m up), so
everything behind the car is these pictures, laid unlit on the walls and
floor (GarageInterior `painting`): what the owner sees is what was
generated. Round 1 is the back wall (two looks) and the floor; round 2 the
left wall, made from the picked back wall (image 1) so they match.

  python3 tools/concepts/make_gta_garage_jobs.py [back-pick-path]
Writes gta_garage_jobs.json beside this file.
"""
import json
import sys
from pathlib import Path

OUT = "assets/generated/ui/dealer_room/gta/"

STYLE = (
    "Output: one photographic texture for a 3D game: a single interior wall of a high-end modern private car garage, "
    "the kind of luxury garage in GTA Online, seen perfectly STRAIGHT ON, flat and square to the camera like an architectural elevation: "
    "no perspective, no vanishing lines, no floor, no ceiling, no side walls, no corners, no cars, no people, "
    "no text, no letters, no numbers, no logos, no brand names, no signs. "
    "The wall fills the whole frame edge to edge, top to bottom. Photoreal, crisp, high detail, sharp focus everywhere, "
    "no blur, no vignette, no lens flare, no haze. "
    "Lit by bright clean neutral white LED light from the ceiling just above the frame: even and bright, "
    "a soft wash from the top fading very slightly toward the bottom, crisp small contact shadows under every object."
)

jobs = []
def job(name, what, prompt, refs=None, aspect="21:9", style=True):
    j = {"name": name, "what": what, "prompt": prompt, "out": OUT + name + ".png", "aspect_ratio": aspect}
    if refs:
        j["refs"] = refs
    if not style:
        j["style"] = ""
    jobs.append(j)

BACK = (
    "THE BACK WALL behind the display car. Top sixth of the frame: plain dark graphite wall. "
    "Bottom edge: a slim brushed steel kick rail. "
    "The middle third of the width is calm and clean (a car stands in front of it): only the wall's own materials and the light lines. "
    "Left quarter: a long run of glossy black tool cabinets with brushed steel drawer handles and a dark wooden worktop, "
    "a wall of neatly hung tools on a dark grey slotted panel above it, a slim LED bar under the shelf. "
    "Right quarter: a wall rack holding a column of new black tyres and three polished alloy wheels on chrome pegs. "
)
job("back_A", "Back wall A: charcoal panels below, light polished concrete above, two LED lines",
    BACK + "Materials: the lower third clad in dark charcoal metal panels with fine vertical seams; above it smooth light grey "
    "polished architectural concrete with faint form-tie dots in a neat grid. Two thin bright white LED light lines run the full width, "
    "one along the top of the dark panels and one high on the wall.")
job("back_B", "Back wall B: dark luxury, graphite walls and walnut slats with backlit LED lines",
    BACK + "Materials: dark graphite matte walls; across the middle third a wide feature panel of vertical warm walnut wood slats, "
    "edged top and bottom by bright warm white backlit LED lines; the rest of the wall dark graphite with thin recessed white LED lines "
    "running the full width at mid height and high up. Rich, moody but bright enough to read every object.")
job("floor_A", "Floor: polished mid grey concrete, seen straight down",
    "Output: one photographic floor texture for a 3D game, seen from DIRECTLY ABOVE, perfectly flat, filling the frame: "
    "polished mid grey concrete garage floor, sealed and glossy, very subtle soft mottling and faint fine aggregate, "
    "no cracks, no stains, no lines, no markings, no joints, no objects, no shadows, no reflections of anything, even light, "
    "no vignette, no text. Calm and uniform.", aspect="1:1", style=False)

pick = sys.argv[1] if len(sys.argv) > 1 else None
if pick:
    LEFT = (
        "THE LEFT WALL of the same garage, at right angles to the wall in image 1: use EXACTLY image 1's materials, colours, "
        "light lines, kick rail and light, as if it continues round the corner. Top sixth plain, as in image 1. "
        "From left to right along it: a tall closed roller shutter door in ribbed light grey steel (about a fifth of the width); "
        "a long workbench with glossy black tool cabinets and tools hung above; a big wall-mounted flat screen, dark and switched off; "
        "an air hose reel; then shelving with neat rows of matching dark parts boxes; at the right end a tall rack of new tyres. "
    )
    job("left_A", "Left wall A: matches the picked back wall", LEFT + "Keep the objects spaced, calm and tidy.", refs=[pick])
    job("left_B", "Left wall B: matches the picked back wall, a little more kit", LEFT + "A touch more equipment, still tidy, a tool chest on wheels by the bench.", refs=[pick])
    jobs[:] = [j for j in jobs if j["name"].startswith("left")]

if len(sys.argv) > 2 and sys.argv[2] == "windows":
    # Round 3 (2026-12-10): the owner, "make a couple variations of the
    # backdrop and try to have a window etc as i said earlier high quality"
    # (concept D's sunlit windows). The same garage with daylight windows.
    WIN = ("Use EXACTLY image 1's materials, colours, light lines, kick rail and light, as if it is the same garage. "
           "Top sixth plain dark graphite, as in image 1. Through the glass: a bright sunny late morning outside, softly overexposed, "
           "tall date palms and pale desert sand and low pale sandstone buildings far off, slightly out of focus, warm and clean; "
           "the glass is spotless with a faint reflection. ")
    job("left_win_A", "Left wall: four tall daylight windows in black steel frames between the cabinets",
        "THE LEFT WALL of the same garage, at right angles to the wall in image 1. " + WIN +
        "Four tall floor to ceiling windows in slim black steel frames, evenly spaced, each about as wide as a door and a half, "
        "with narrow graphite wall between them; low black tool cabinets with a walnut top stand under nothing but between the windows, short and tidy.",
        refs=[pick])
    job("left_win_B", "Left wall: one long ribbon window over a run of black cabinets",
        "THE LEFT WALL of the same garage, at right angles to the wall in image 1. " + WIN +
        "One long horizontal ribbon window across nearly the full width, from about waist height to near the top, "
        "in slim black steel frames divided into tall panes; under it a continuous run of glossy black tool cabinets with a walnut worktop.",
        refs=[pick])
    job("back_win_A", "Back wall: a wide floor to ceiling window behind the car, tools left, tyres right",
        "THE BACK WALL of the same garage as image 1, seen straight on: keep image 1's left quarter (tool wall and black cabinets) "
        "and right quarter (tyres and wheels) as they are, but replace the whole middle half with one wide floor to ceiling window "
        "in slim black steel frames divided into four tall panes. " + WIN, refs=[pick])
    jobs[:] = [j for j in jobs if "_win_" in j["name"]]

spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9", "style": STYLE}, "jobs": jobs}
Path(__file__).with_name("gta_garage_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
