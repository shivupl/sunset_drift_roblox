#!/usr/bin/env python3
"""The left menu as STORE over CARS, TUNE and EXIT, drawn from the game's own
look (the owner, 2026-12-08, of the raised buttons: "generate some more ai
images  mine neds to look less ai and fit the game as a whole").

    python3 tools/concepts/make_storetop_jobs.py <capture with the menu hidden>

The capture is the emulated phone's, 1254 x 576. Writes the three references
(the screen's corner, the same with a flat box for each button at its true
size, pieces of the game's finished screens) and storetop_jobs.json."""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = "assets/generated/ui/screens/storetop/"
EMU = ROOT / "assets/generated/ui/refs/current/emu"
CROP = (60, 20, 760, 414)  # 16:9
# The buttons in the capture's pixels (166 x 34 and 52 x 41 px at 1.4447).
BOXES = {"#ff7a3d": (121, 128, 361, 177), "#20c060": (121, 185, 196, 244), "#2090ff": (203, 185, 278, 244), "#e040d0": (285, 185, 360, 244)}

STYLE = """Output: one 16:9 picture, the top left part of the driving screen of 'Hajwala', a mobile game about Saudi highway drifting at sunset.

IMAGE 1 is the game's real screen. REPRODUCE IMAGE 1 EXACTLY: the same framing, the same car, road, sky, palms, lamps and blue road sign, and the same four small round near-black buttons in the top row, unchanged. Do not zoom, crop, move or restyle any of it.

THE ONLY CHANGE: add a small menu of exactly FOUR buttons at the left. IMAGE 2 is the SIZE GUIDE, image 1 with four flat boxes painted on it: the long orange box on top is STORE; under it, left to right, the green box is CARS, the blue box is TUNE, the pink box is EXIT. Each finished button fills its box and no more, with the same gaps between them. The flat guide boxes themselves must not remain, and their colours mean nothing.

IMAGE 3 is a sheet of pieces cut from the game's own finished menus. It is there ONLY for the finish: the colours, the paint and the lettering. Copy none of its pieces, words or numbers into the picture. The four buttons must look as if the same artist drew them for the same game.

THE GAME'S LOOK: deep aubergine, nearly black, as the dark; warm cream; sand gold; ONE strong sunset orange. Solid, matte, printed-looking colour with crisp edges. Lettering is heavy, condensed, italic capitals in cream or dark ink. Icons are simple solid shapes with clean, slightly sharp drawing: a shop front with an awning for STORE, a sedan seen from the front for CARS, a wrench for TUNE, an arrow leaving a doorway for EXIT.

NEVER: a different bright colour on each button, rainbow or purple-to-blue gradients, glossy plastic, glass shine, bevels, white inner edges, glowing outlines, neon, sparkles, soft round bubble lettering, app-icon looks, metal, bolts or road signs.

The only words on the buttons are STORE, CARS, TUNE and EXIT, each written once and spelled so. Nothing else is added to the screen.

THE DESIGN: """

DESIGNS = {
    "A": ("One orange", "STORE is a solid flat sunset-orange block with dark aubergine ink: the icon, then the word large. CARS, TUNE and EXIT are solid dark aubergine blocks with cream icons over small cream words. Corners only slightly rounded. No outlines."),
    "B": ("Painted ribbon", "STORE is a small painted sunset, hand-painted like the long ribbon in image 3: an orange sky going to dusky rose, a low sun, two dark palm silhouettes and a line of dunes at its far right end, the word STORE large in cream at its left with the icon before it. CARS, TUNE and EXIT are plain solid dark aubergine blocks with cream icons and words. Slightly rounded corners, one thin dark edge."),
    "C": ("One picture", "One single painted desert sunset runs behind all four buttons, as if one painting were seen through four windows: STORE holds the orange sky and the low sun, and the three under it hold the dusky rose and aubergine dunes and the dark road, the painting carrying on from one to the next. Muted, hand-painted, matte. The sun is on STORE only, at its right end. Cream icons and words over it, easy to read, the letters straight-edged, heavy and condensed exactly like DESERT GOLD in image 3, not brush or comic letters. No outline round the buttons. Slightly rounded corners."),
    "D": ("Cream and dark", "STORE is a solid warm cream block with dark aubergine icon and word, as the picked tab is in image 3. CARS, TUNE and EXIT are solid dark aubergine blocks, a little see-through, with cream icons and words. Square and crisp, corners barely rounded, no outlines."),
    "E": ("Real things", "Dark aubergine blocks with small PAINTED objects in place of icons, painted like the goods in image 3's shop. STORE: the word large in cream at the left and, at the right end, a painted red metal toolbox with its lid shut. CARS: a small painted white sedan, three-quarter view. TUNE: a small painted bronze alloy wheel. EXIT: a simple solid cream arrow leaving a doorway. A small cream word under each of the three. Slightly rounded corners, a thin sand-gold hairline round STORE only."),
    "F": ("Chunky, matte", "The buttons are chunky, thick like painted wooden blocks: each has a solid darker lip along its foot and softly rounded corners, but the colour is flat and matte with no shine and no gradient. STORE is sand gold with dark ink. CARS is burnt orange, TUNE is dark brick red, EXIT is deep aubergine, all three with cream icons and words: one warm family, like old car paint."),
    "G": ("Coin gold", "STORE is a solid matte sand-gold block with dark aubergine icon and word, with a very faint palm tree stamped in a slightly darker gold at its right end, like the game's coin. CARS, TUNE and EXIT are solid dark aubergine blocks with sand-gold icons and small cream words. Slightly rounded corners, no outlines."),
    "H": ("Leaning", "All four lean only a little to the right: crisp parallelograms with straight edges. They stay INSIDE the guide boxes of image 2, the long one as low as its box and the three small ones side by side under it, all three together no wider than STORE. In each small one the icon stands OVER its word. STORE is solid sunset orange with dark ink, the icon then the word large. CARS, TUNE and EXIT are solid dark aubergine with cream icons and words, and a thin orange line along the foot of each."),
}


def main() -> None:
    guides = ROOT / OUT / "guides"
    guides.mkdir(parents=True, exist_ok=True)
    shot = Image.open(sys.argv[1]).convert("RGB")
    big = (1400, 788)
    shot.crop(CROP).resize(big, Image.LANCZOS).save(guides / "base.png")
    marked = shot.copy()
    d = ImageDraw.Draw(marked)
    for color, box in BOXES.items():
        d.rectangle(box, fill=color)
    marked.crop(CROP).resize(big, Image.LANCZOS).save(guides / "boxes.png")
    # Pieces of the finished screens, as shares of each picture.
    pieces = [("built_store_stage_today.jpg", (0.14, 0.18, 0.67, 0.94)), ("built_cars_ribbon.jpg", (0.07, 0.42, 0.97, 0.97)), ("built_store_stage_today.jpg", (0.27, 0.02, 0.92, 0.15)), ("built_store_stage_today.jpg", (0.67, 0.2, 0.87, 0.94))]
    sheet = Image.new("RGB", (1400, 900), "#1a1423")
    spots = [(20, 20, 900, 560), (20, 600, 900, 280), (940, 600, 440, 120), (940, 20, 440, 560)]
    for (name, s), (x, y, w, h) in zip(pieces, spots):
        im = Image.open(EMU / name).convert("RGB")
        im = im.crop((int(s[0] * im.width), int(s[1] * im.height), int(s[2] * im.width), int(s[3] * im.height)))
        k = min(w / im.width, h / im.height)
        sheet.paste(im.resize((int(im.width * k), int(im.height * k)), Image.LANCZOS), (x, y))
    sheet.save(guides / "look.png")
    jobs = []
    for key, (name, words) in DESIGNS.items():
        jobs.append({
            "name": key,
            "out": f"{OUT}storetop_{key}.png",
            "refs": [f"{OUT}guides/{f}.png" for f in ("base", "boxes", "look")],
            "what": f"The left menu with STORE on top, from the game's own look: {name}",
            "prompt": words,
        })
    spec = {"defaults": {"model": "google/nano-banana-2.1", "aspect_ratio": "16:9", "resolution": "1K", "style": STYLE, "refs_note": ""}, "jobs": jobs}
    (ROOT / "tools/concepts/storetop_jobs.json").write_text(json.dumps(spec, indent=1) + "\n")


if __name__ == "__main__":
    main()
