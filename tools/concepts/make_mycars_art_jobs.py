#!/usr/bin/env python3
"""Writes tools/concepts/mycars_art_jobs.json: the painting on MY CARS' bar.

The owner, 2026-11-20, of mycars_h_bar_panorama: "implement this one ... but remove
the the images for the smaller boxes". The concept's bar is a painted ribbon of
sunset with the car, the name and the buttons over it. This asks for that painting
alone, as a wide band across the middle of a 21:9 frame, to be cropped to the bar
(about seven times as wide as tall) and cut to its slant by tools/concepts/ribbon.swift.

    python3 tools/concepts/make_mycars_art_jobs.py
    python3 tools/concepts/replicate_concepts.py tools/concepts/mycars_art_jobs.json --workers 1 --gap 12
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/mycars/"
REFS = ["assets/generated/ui/screens/mycars/mycars_h_bar_panorama.png"]
WHY = ("MY CARS build (the owner, 2026-11-20, of mycars_h_bar_panorama: 'implement this one'): the bar's painting alone")

STYLE = """IMAGE 1 is a screenshot of a game menu. Low on it is one long leaning bar painted as a ribbon of desert sunset, with a car, words and buttons laid over it. Paint ONLY THAT RIBBON'S PAINTING, clean, with nothing laid over it, in the same flat richly coloured illustrated style and the same colours as image 1's ribbon.

THE PICTURE: a 21:9 frame. The painting is ONE WIDE HORIZONTAL BAND across the middle of the frame, from the frame's left edge to its right edge, one quarter of the frame tall. Above the band and below it the frame is plain flat black. Everything described is inside the band.

INSIDE THE BAND, left to right: at the far left a low round pale-orange sun sitting on the horizon with one small palm silhouette beside it, the sky round it bright warm orange. Along the band's foot a flat dark desert floor. Moving right the sky goes from orange through rose and magenta; in the middle of the band a group of two dark palm silhouettes standing on a low dune, and behind them soft dune ridges in dusty purple. At the right third the sky deepens to dark aubergine violet and the dunes sink into it, so the band's right end is almost plain dark aubergine.

RULES: no car, no road signs, no people, no buildings, no lettering of any kind, no numbers, no buttons, no frames, no outlines round the band, no lens flares, no sparkles, no stars. Flat clean illustrated shapes with soft gradients, as image 1's ribbon is painted."""

# The first two put the palms in the band's middle, which on the bar is behind
# the car's name; the next two ask for them three quarters along, between the
# name and the buttons, where the concept has them.
FAR = ("PLACEMENT CHANGE, this overrides the text above: the group of two palm silhouettes on its low dune stands THREE "
       "QUARTERS of the way along the band from the left, not in the middle. Between the sun and those palms there is only "
       "open glowing sky over the flat desert floor with very low faint dunes far away. Only the last fifth of the band, "
       "right of the palms, is dark aubergine.")
JOBS = [("mycars_ribbon", ""), ("mycars_ribbon_2", "A second take: the palms a little smaller and the dunes lower, leaving more open sky."),
        ("mycars_ribbon_far", FAR), ("mycars_ribbon_far_2", FAR + " The band is a third of the frame tall.")]
jobs = [{"name": n, "what": f"{WHY}: {n}", "refs": REFS, "out": f"{OUT}{n}.png", "prompt": p} for n, p in JOBS]
spec = {"defaults": {"model": "google/nano-banana-2.1", "resolution": "1K", "aspect_ratio": "21:9",
                     "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them.",
                     "style": STYLE},
        "jobs": jobs}
(ROOT / "tools/concepts/mycars_art_jobs.json").write_text(json.dumps(spec, indent=1))
print(len(jobs), "jobs")
