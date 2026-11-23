#!/usr/bin/env python3
"""Writes tools/concepts/topbar2_jobs.json: the top bar, a fresh round of eight.

The top bar is the last piece of the emulator pass (the owner's goal: "the top
menu again could use some work ... make sure that things match from page to
page and feel a little more alive and unique. not so opaquely plain"). The
round before it (enhance_topbar: a rail, hanging tabs, a hung rail, keys) took
the two styles the owner had liked furthest as smoked glass, and got no pick;
shown them again on 2026-11-22 the owner answered "do a fresh round of 8,
always using (1k)".

So eight different ideas of what the bar is, not eight finishes of one rail,
in the finish the owner has picked since (MY CARS' ribbon of sunset, the
garage's sunset heads). Each picture shows the bar on three screens, driving,
the store and the garage, because the bar's job is to be the same everywhere.

Image 1 is the bar as built (driving), image 2 the real phone's top row with
Roblox's own buttons, images 3 and 4 the finish.

    python3 tools/concepts/make_topbar2_jobs.py
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/topbar2_jobs.json
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/topbar2/"
EMU = "assets/generated/ui/refs/current/emu/"
REFS = [EMU + "hud_drive_1122.jpg", EMU + "owner_top_row.png",
        EMU + "built_cars_ribbon.jpg", EMU + "built_garage_sheets.jpg"]
WHY = ("Top bar, a fresh round of eight on three screens (the owner, 2026-11-22, shown the four enhance takes again: "
       "'do a fresh round of 8, always using (1k)')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one sharp picture made of THREE wide strips stacked one over the other, with a thin plain near-black gap between them. Each strip is the TOP THIRD of a landscape phone screen of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, cropped tight so the top menu bar is large and easy to read. Draw the game's screen only, never a phone around it.

THE THREE STRIPS, top to bottom, all wearing ONE AND THE SAME top bar design, at the same height and in the same places, so they are plainly one game:
- STRIP 1, DRIVING. Behind the bar: the dusk desert sky, palm tops, street lamps and a highway sign gantry, as in image 1.
- STRIP 2, THE STORE. Behind the bar: the same highway, blurred and a little darker.
- STRIP 3, THE GARAGE. Behind the bar: a dim brick workshop with warm hanging lamps and an open door showing the orange sky.

WHAT IS ON THE BAR. Draw only the top bar in each strip and no other interface: no pedals, no steering arrows, no speedometer, no cards, no panels.
- At the far left of EVERY strip, unchanged, are Roblox's own controls exactly as in image 2: a round near-black button with a tilted white square, then a near-black pill holding three white line icons. They are not ours: never restyle, recolour or move them.
- STRIP 1, right of them, left to right: the word STORE, the word GARAGE, a settings gear icon, a camera icon, the word EXIT, a circular arrow icon. Then the drift score: the number 12,480 with its multiplier x3. At the far right the cash: a round gold coin with a palm tree on it and the number 2,000,000. Nothing is picked in this strip.
- STRIP 2, right of Roblox's controls: a small back chevron and the title STORE; then three tabs, TODAY, PLATES, PASSES, with TODAY the picked one; and the same cash, 2,000,000, at the far right.
- STRIP 3, right of Roblox's controls: a small back chevron and the title GARAGE; and the same cash, 2,000,000, at the far right. Nothing else: the middle of the bar is free.
ONE ROW ONLY, in every strip: everything listed sits on the SAME horizontal line as Roblox's controls, at their height, starting immediately to their right and ending at the screen's right edge with the cash. Never put our bar on a second row underneath Roblox's controls, and never put the cash on a different row from the rest. (The first take of this round did both in two strips: wrong.) The only thing that may sit lower is the drift score in strip 1, where a design says it hangs below the bar's middle. The bar is slim, no taller than Roblox's own buttons, the words are small enough for the whole row to fit in one line, and every button is a clear tap target for a thumb.

FOUR REFERENCE IMAGES, in order. IMAGE 1 is the game today while driving: its top bar is a row of flat dark leaning blocks, which the game's owner finds plain and wants redone. IMAGE 2 is a real phone's top edge showing Roblox's own buttons, a title block and the cash chip. IMAGES 3 and 4 are two menus of the same game that the owner likes, for the FINISH only: a painted ribbon of desert sunset (a low sun, dunes, palm silhouettes, orange through rose to aubergine), dusk-washed cards, deep aubergine smoked glass, thin sand-gold hairlines, one heavy italic condensed face in capitals, warm cream for what is picked.

THE FINISH, shared by every version: lettering is bold condensed italic capitals in warm cream; numerals are condensed bold italic in sand gold; what is picked is warm cream with dark lettering; there is no green and no orange button on the bar. IT MUST LOOK ALIVE AND FINISHED, like the top bar of a big console racing game, not a row of flat opaque slabs: painted sunset, real materials, warm low light from the left, depth from layering. No effects: no sparkles, no particles, no lens flares, no neon, no glowing outlines, no halo shadows, no speed lines.

RULES: draw the design described under THE DESIGN below and only it; no small descriptive text, taglines, hints, captions or filler words beyond the content listed; no Arabic text anywhere; no real car makes, badges or logos; every word and number listed must be present once in its strip, spelled as given, and readable; nothing may overlap anything else or be cut by a strip's edge. Never write colour names, colour codes, strip names, the names of these rules or any annotation as text in the image.

THE DESIGN:"""

JOBS = [
    ("a_dusk_blocks", "A, today's leaning blocks brought to life: each block a slice of one continuous sunset",
     "'Dusk blocks'. Keep the separate leaning blocks of image 1, with softly rounded corners, but none is a flat dark slab any more: "
     "every block is a slice cut from ONE continuous painted sunset that runs behind the whole bar, so that read left to right the "
     "blocks pass from warm orange through rose to deep aubergine, each a little see-through with a thin sand-gold hairline along its "
     "top edge. The picked block (TODAY in strip 2) is warm cream with dark lettering. The drift score is its own wider block in the "
     "top middle of strip 1, a touch deeper than the others, with 12,480 large and x3 on a small leaning cream chip at its corner. "
     "The cash is the last block at the right, the darkest slice, with the gold coin. In strips 2 and 3 the back chevron and the "
     "title share one block at the left."),
    ("b_sunset_ribbon", "B, one painted ribbon of sunset, the words bare on it, the score a pennant under it",
     "'Sunset ribbon'. ONE continuous slim ribbon runs from Roblox's controls to the right edge of the screen, its two ends leaning, "
     "and the ribbon is a PAINTING as in image 3: a low sun near its left end, dunes, tiny palm silhouettes, the sky going from "
     "orange through rose to aubergine at the right, with a thin sand-gold hairline along its top and foot. The words and icons sit "
     "bare on the painting, parted by fine leaning hairlines, with no boxes round them. What is picked is a warm cream leaning "
     "block set into the ribbon. The cash sits on the ribbon's dark right end. In strip 1 the drift score hangs from the ribbon's "
     "middle as a short pennant of the same painting, darker, with 12,480 large and x3 on a small cream chip. In strip 3 the "
     "ribbon carries only the back chevron, GARAGE and the cash, its middle pure painting."),
    ("c_scrim_type", "C, no boxes at all: a dusk scrim down from the screen's top edge, big type on a gold horizon line",
     "'Scrim and type'. There are NO boxes, blocks or rails. The top of each strip darkens softly into deep aubergine towards the "
     "screen's top edge, like dusk coming down, and the words and icons stand straight on the scene in large heavy italic "
     "capitals. Under them, one thin sand-gold horizon line runs the whole width from Roblox's controls to the cash. The picked "
     "word (TODAY in strip 2) is warm cream and stands on a short thick cream bar on the horizon line; the others are a dimmer "
     "cream. In strip 1 the drift score stands alone below the line in the middle, 12,480 in very large sand-gold numerals with x3 "
     "small beside it, and a small half sun rests on the line above it. The cash is bare too: the gold coin and the number at the "
     "right end of the line."),
    ("d_corner_wedges", "D, the bar pulled into the two corners as leaning glass wedges, the sky left free",
     "'Corner wedges'. The middle of the screen's top is left EMPTY so the sky shows. At the left, straight after Roblox's "
     "controls, one long leaning wedge of deep aubergine smoked glass, washed with sunset along its foot and edged with a thin "
     "sand-gold hairline, holds that strip's words and icons close together, parted by fine leaning hairlines; it tapers to a "
     "point at its right end. At the right corner a matching shorter wedge, pointing left, holds the cash. The picked tab is a "
     "warm cream leaning block inside the left wedge. In strip 1 the drift score floats alone in the empty middle, with no box: "
     "12,480 in very large sand-gold numerals with a soft dark edge so it reads on the sky, and x3 on a small leaning cream chip "
     "below it. In strip 3 the left wedge is short, just the back chevron and GARAGE."),
    ("e_car_stereo", "E, an old car stereo's faceplate, properly: preset keys, a knob, the score on its amber display",
     "'Car stereo'. The bar is the faceplate of an old car stereo set into the top of the screen: a slim body of brushed dark "
     "metal with a thin bright chrome trim line and softly rounded ends. The words are its preset keys, raised dark keys with "
     "cream lettering and a worn gold edge, set close in a row; the picked key (TODAY in strip 2) is pressed in and lit warm "
     "cream. The settings gear is drawn as a small round volume knob with a gear mark, the camera and circular arrow are small "
     "round buttons. In strip 1 the drift score is the stereo's display window in the middle: dark smoked glass with 12,480 in "
     "amber segment numerals and x3 beside it in small amber numerals. The cash sits in a second small display window at the "
     "right end with the gold coin beside it. In strips 2 and 3 the back chevron is the first key and the title is engraved on "
     "the faceplate beside it."),
    ("f_gantry_signs", "F, the highway's own sign gantry: sign panels hanging from a steel beam along the top edge",
     "'Gantry signs'. The game's highway has overhead sign gantries, seen in image 1; the bar is one of them. A slim steel truss "
     "beam, drawn small and dark against the sky, runs along the very top edge of the screen from Roblox's controls to the right. "
     "From it hang road sign panels, each with softly rounded corners, a thin reflective cream border and two small bolts: deep "
     "aubergine panels with cream lettering, one panel for each word or icon, hanging at slightly different lengths. The picked "
     "panel (TODAY in strip 2) is a warm cream panel with dark lettering that hangs a little lower. In strip 1 the drift score is "
     "a wider panel hanging lowest in the middle, with 12,480 in large sand-gold numerals and x3 on a small round sign bolted to "
     "its corner. The cash is the last panel at the right, with the gold coin. In strip 3 only two panels hang: the back chevron "
     "with GARAGE, and the cash."),
    ("g_journey_strip", "G, a slim glass bar whose foot is the game's road in silhouette, dunes to palms to the city",
     "'Journey strip'. ONE slim bar of deep aubergine smoked glass, a little see-through, runs from Roblox's controls to the "
     "right edge. Along its whole foot runs a tiny painted panorama in silhouette, the game's own road from left to right: dunes, "
     "then palms and street lamps, then a sign gantry, then a low city skyline with a few lit windows at the right end, dark "
     "against a narrow band of sunset that glows from orange at the left to rose at the right. The words and icons sit in the "
     "glass above the panorama, parted by fine hairlines. The picked tab is a warm cream leaning block. In strip 1 the drift "
     "score is set into the bar's middle as a slightly deeper window with 12,480 in sand-gold numerals and x3 on a small cream "
     "chip, and a small sun sits on the panorama's horizon under it. The cash closes the right end, above the skyline."),
    ("h_tail_lamp", "H, a car's full-width tail-lamp bar: a smoked lens with one lit segment for what is picked",
     "'Tail-lamp bar'. The bar is the full-width rear lamp of a car, laid along the top of the screen: one long slim lens of "
     "smoked dark-red glass with softly rounded ends and a thin chrome trim line round it, and fine vertical ribs moulded into "
     "the lens. It is divided into segments by slim chrome dividers, one segment for each word or icon, with cream lettering on "
     "the lens. The picked segment (TODAY in strip 2) is the lamp that is ON: that one segment is lit a warm amber-cream from "
     "behind with dark lettering, evenly lit, with no glow spilling outside the lens. In strip 1 the drift score is the lamp's "
     "wide centre segment, a darker window with 12,480 in sand-gold numerals and x3 small beside it. The cash is the right end "
     "segment with the gold coin. In strip 3 the lens carries the back chevron and GARAGE at its left end and the cash at its "
     "right, the ribbed lens plain between them."),
]


def main() -> None:
    jobs = [{
        "name": "topbar2_" + key,
        "out": OUT + "topbar2_" + key + ".png",
        "refs": REFS,
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in JOBS]
    spec = {
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "16:9", "resolution": "1K",
                     "style": STYLE, "refs_note": ""},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "topbar2_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
