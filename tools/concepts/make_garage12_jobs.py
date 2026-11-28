#!/usr/bin/env python3
"""Writes tools/concepts/garage12_jobs.json: the phone's garage as the owner has now settled it, brought to life.

The owner, 2026-11-27, once the tiles frame stood as two thumbs' grid beside
the pins frame's panel (both sides their own picks that day): "then after
youve done that, improve the overall asthetic of this layout we created just
like we did with the 'store' pages. make a couple sepperate and improved
variations".

What was done with the store's pages: the arrangement was left alone and its
finish was drawn again, several ways, over a capture of the page as built
(the enhance rounds, make_enhance_jobs.py; the garage's own, garage6). So
here: six finishes, one arrangement. Nothing moves and nothing changes size;
each take says what the tiles, the panel, the cards and the action are made
of.

  A  sunset glass: smoked glass with gold rims, a ribbon of sunset behind the
     panel's tabs, lacquer spheres on dusk-washed cards
  B  painted tiles: the tiles painted as the driving screen's STORE and GARAGE
     tiles are (a fall of sunset over a dark foot that carries the word)
  C  paint chips: the cards as a body shop's sample chips, the tiles quiet
  D  showcase: the picked paint as a sweep of lacquer across the panel's head
  E  dusk wash: every surface washed with the sunset's colours, top to foot
  F  workshop: brushed dark metal, stencilled words, riveted plates

Image 1 is the frame as built (refs/current/emu/garage_tiles_grid_cards_1127
.jpg, widened to 21:9 by leftcol_guides.swift); image 2 is the store's TODAY
as built, for the finish the owner calls great.

    python3 tools/concepts/make_garage12_jobs.py     (also widens the capture: needs swift)
    python3 tools/concepts/runcomfy_concepts.py tools/concepts/garage12_jobs.json
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from make_garage8_jobs import EMU, ROOT  # noqa: E402

OUT = "assets/generated/ui/screens/garage12/"
CAPTURE = EMU + "garage_tiles_grid_cards_1127.jpg"
STORE = EMU + "built_store_stage_today.jpg"
WHY = ("The phone's garage as settled, brought to life (the owner, 2026-11-27: 'improve the overall asthetic of this layout "
       "we created just like we did with the store pages. make a couple sepperate and improved variations')")

# Colours are named, never written as codes: the model prints codes it is given.
STYLE = """Output: one in-game screenshot of the GARAGE of 'Hajwala', a Roblox mobile game about Saudi highway drifting at sunset, on a landscape phone (a wide 21:9 frame; draw the game's screen only, never a phone or hands around it). The garage is where a player paints and fits out a car. The page shown is PAINT, COLOUR.

TWO REFERENCE IMAGES:
- IMAGE 1 is the garage exactly as it is built today. Its ARRANGEMENT IS FINAL. Reproduce it: the same brick workshop bay, lamps and sunset doors; the same orange sedan on its round turntable at the same size, in the same place, from the same side; the top row (the dark leaning BACK block, the dark leaning cash chip with a gold coin and 2,000,000); the car's name KAMRI with its small FWD chip; the cream leaning REV button; at the LEFT eight square tiles two across and four down; at the RIGHT one tall panel. Every one of these stays EXACTLY where it is and EXACTLY as big as it is in image 1: do not move, resize, add, remove, merge or re-order anything, and do not zoom, crop or re-frame the picture.
- IMAGE 2 is the store of the same game, a page the owner already likes. It is there for its FINISH only (how its surfaces, edges, paint and lettering look), never for its arrangement or its content.

THE JOB: image 1 works but looks plain: flat dark boxes, flat discs of colour. Redraw ONLY THE FINISH of its controls so the garage's interface feels alive and finished, like a big console racing game's garage, and like the same game as image 2. Alive means what a still picture can carry: paint that looks like real glossy car lacquer with one soft highlight, painted sunset inside frames, warm light on edges, depth, colour beside the aubergine. Calm and readable first: nothing flashy.

WHAT THE SCREEN HOLDS, each thing EXACTLY ONCE and in image 1's place:
- LEFT, eight tiles two across, row by row: MY CARS (a key) and PAINT (a paint drop); WHEELS (a wheel) and PLATES (a number plate); LIGHTS (a headlamp) and SUN STRIPS (a windscreen strip); EXHAUST (an exhaust tip) and LAYOUT (a word alone, dimmer, no icon). Each is a simple icon over its word. PAINT is the picked one.
- RIGHT, the panel. Across its head three tabs: COLOUR (picked), FINISH, TINT. Under them paint cards two across: Factory (white; a small green tick and ON CAR, no price) and Pearl White 4,000; Desert Sand 4,000 and Sodium Orange 6,000 (the picked one); then the tops of two more cards peeking, a gold one and a black one, cut by the panel's foot, with a slim gold scroll bar down the cards' right side. At the panel's foot: SODIUM ORANGE with a gold coin and 6,000 at the left, and at the right the one action button, BUY 6,000.
- The two small dim chips reading SHEET and LEFT over the car in image 1 are a developer's: leave them out.

RULES: there is exactly ONE sunset-orange button on the screen, BUY 6,000. What is PICKED stays the lightest thing in its group. Prices are gold with a small gold coin. The only words on the controls are the ones listed above, each once, spelled as given, in the game's heavy condensed italic capitals (names of paints in the same face, mixed case as image 1 has them). No small descriptive text, taglines, hints, stats or captions. No Arabic lettering other than what image 1's BACK block already shows. No effects: no sparkles, particles, lens flares, neon, glowing outlines or halo shadows. No real car makes, badges or logos. Nothing may overlap anything else, cover the car, or be cut by the screen's edge. Never write colour names, colour codes, the names of these rules or any annotation as text in the image.

THE FINISH TO DRAW:"""

JOBS = [
    ("a_sunset_glass", "A, sunset glass: smoked glass with gold rims, a ribbon of sunset behind the tabs, lacquer spheres on dusk-washed cards",
     "'Sunset glass'. THE TILES are deep aubergine smoked glass, a little see-through at their foot so the room shows "
     "faintly, each with a thin sand-gold rim that is brightest along its top edge; their icons and words are warm cream. "
     "The picked tile, PAINT, is a cream block with dark icon and lettering and a thin gold rim. THE PANEL is the same "
     "smoked glass with a gold rim; across its head, behind the three tabs, runs a slim painted ribbon of desert sunset "
     "(a low sun, dunes, a palm silhouette, orange through rose to aubergine), the tabs standing on it: COLOUR a cream "
     "block, FINISH and TINT cream lettering on the painting. Each PAINT CARD is washed with dusk (a warm rose at its top "
     "falling to aubergine) and holds a glossy lacquered sphere of its colour with one soft highlight, its name under it "
     "and its price under the name; the Sodium Orange card has a cream name strip and a gold edge. THE ACTION is a leaning "
     "block of sunset orange, lighter at its top than its foot, with dark lettering."),
    ("b_painted_tiles", "B, painted tiles: each tile a fall of sunset over a dark foot that carries its word, as the driving screen's STORE and GARAGE tiles are",
     "'Painted tiles'. THE TILES are painted, not dark: each is a small square of sunset colour falling corner to corner, "
     "with a dark aubergine FOOT across its lower third that carries its word in cream, and its icon in cream on the "
     "colour above the foot. Down the grid the colour runs through the sunset, row by row: the top row warm orange into "
     "rose, the second rose into magenta, the third magenta into violet, the bottom row violet into deep indigo; LAYOUT, "
     "the last, is the dimmest, almost all dark. Each has a thin sand-gold rim. The picked tile, PAINT, is the exception: "
     "a cream block with dark icon and lettering, no foot. THE PANEL is quiet deep aubergine smoked glass with a gold rim; "
     "its tabs are plain: COLOUR a cream block, FINISH and TINT cream lettering. Each PAINT CARD is dark glass holding a "
     "glossy lacquered sphere of its colour with one soft highlight, its name and price under it; the Sodium Orange card "
     "has a cream name strip and a gold edge. THE ACTION is a leaning block of sunset orange with dark lettering."),
    ("c_paint_chips", "C, paint chips: the cards as a body shop's sample chips, filled with lacquer; the tiles quiet glass",
     "'Paint chips'. THE PAINT CARDS are a body shop's sample chips: each card is almost wholly filled, edge to edge, "
     "with glossy car lacquer of its colour, with one curved highlight across it as light falls on a curved panel, and a "
     "narrow dark foot carrying its name and, under the name, its price. The Factory chip's foot has the green tick and ON "
     "CAR. The Sodium Orange chip is the picked one: a cream foot with dark lettering and a gold edge. THE PANEL is deep "
     "aubergine smoked glass with a thin gold rim; its tabs are plain: COLOUR a cream block, FINISH and TINT cream "
     "lettering. THE TILES are quiet: deep aubergine smoked glass with a thin sand-gold rim brightest along the top, cream "
     "icons and words; the picked tile, PAINT, a cream block with dark icon and lettering. THE ACTION is a leaning block "
     "of sunset orange with dark lettering."),
    ("d_showcase", "D, showcase: the picked paint as a sweep of real lacquer behind the panel's foot; the cards lacquer spheres",
     "'Showcase'. THE PANEL'S FOOT is a showcase of the picked paint: behind the words SODIUM ORANGE and its price, from "
     "the panel's left edge to the action button, lies one broad glossy sweep of Sodium Orange lacquer, like a brush-wide "
     "stroke of wet car paint with one soft highlight, the words standing on it in cream with a thin dark edge so they "
     "read. The rest of the panel is deep aubergine smoked glass with a gold rim; its tabs are plain: COLOUR a cream "
     "block, FINISH and TINT cream lettering. Each PAINT CARD is dark glass, a shade lighter than the panel, holding a "
     "large glossy lacquered sphere of its colour with one soft highlight, lit warmly from the upper left as by the "
     "workshop's lamps, its name and price under it; the Sodium Orange card has a cream name strip and a gold edge. THE "
     "TILES are deep aubergine smoked glass with a thin sand-gold rim, cream icons and words; the picked tile, PAINT, a "
     "cream block with dark icon and lettering. THE ACTION is a leaning block of sunset orange with dark lettering."),
    ("e_dusk_wash", "E, dusk wash: every surface washed with the sunset's colours, warm at its top and aubergine at its foot",
     "'Dusk wash'. Every dark surface is washed with the sunset: warm at its top, aubergine at its foot. THE TILES are "
     "each a soft fall from dusk rose at the top edge to deep aubergine at the foot, with a thin sand-gold rim and cream "
     "icons and words; the picked tile, PAINT, is a cream block with dark icon and lettering. THE PANEL falls the same "
     "way, a faint warm rose at its head to deep aubergine at its foot, with a gold rim; its tabs: COLOUR a cream block, "
     "FINISH and TINT cream lettering. Each PAINT CARD is washed with dusk too, orange-rose at its top falling to "
     "aubergine, and holds a glossy lacquered sphere of its colour with one soft highlight, its name and price under it; "
     "the Sodium Orange card has a cream name strip and a gold edge. The scroll bar's thumb is gold. THE ACTION is a "
     "leaning block painted as the sunset itself: bright orange at its top through to a deeper burnt orange at its foot, "
     "with dark lettering."),
    ("f_workshop", "F, workshop: brushed dark metal plates with rivets and stencilled words, as the garage's own tool chests are",
     "'Workshop'. The controls belong to the room: THE TILES are small plates of brushed dark gunmetal with softly round "
     "corners, a tiny rivet in each corner and a faint warm reflection of the sunset doors along the top edge; their "
     "icons and words are warm cream, the words in the same heavy italic capitals. The picked tile, PAINT, is a cream "
     "enamel plate with dark icon and lettering. THE PANEL is one tall sheet of the same brushed dark metal with a thin "
     "sand-gold edge and a rivet in each corner; its tabs: COLOUR a cream enamel block, FINISH and TINT cream lettering "
     "on the metal. Each PAINT CARD is a recessed tray in the metal holding a glossy lacquered sphere of its colour with "
     "one soft highlight, its name and price under it on a narrow dark strip; the Sodium Orange card has a cream name "
     "strip and a gold edge. THE ACTION is a leaning block of sunset-orange enamel with dark lettering."),
]


def main() -> None:
    # Image 1: the capture widened to the 21:9 the model draws (no layout's boxes on it).
    guides = ROOT / OUT / "guides"
    guides.mkdir(parents=True, exist_ok=True)
    layouts = guides / "layouts.json"
    layouts.write_text("{}\n")
    done = subprocess.run(
        ["swift", str(ROOT / "tools/concepts/leftcol_guides.swift"), str(ROOT / CAPTURE), "-", str(layouts), str(guides)],
        check=True, capture_output=True, text=True,
    )
    print(done.stdout.strip())
    refs = [OUT + "guides/base.jpg", STORE]
    jobs = [{
        "name": "garage12_" + key,
        "out": OUT + "garage12_" + key + ".png",
        "refs": refs,
        "what": WHY + ": " + what,
        "prompt": "VERSION " + prompt,
    } for key, what, prompt in JOBS]
    spec = {
        # 1K always (the owner, 2026-11-22: "always using (1k)").
        "defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "21:9", "resolution": "1K",
                     "style": STYLE, "refs_note": "REFERENCE IMAGES are attached in the order the text below numbers them."},
        "jobs": jobs,
    }
    path = ROOT / "tools" / "concepts" / "garage12_jobs.json"
    path.write_text(json.dumps(spec, indent=1) + "\n")
    print(f"wrote {path.relative_to(ROOT)}: {len(jobs)} jobs")


if __name__ == "__main__":
    main()
