"""The left menu's raised buttons: raised_faces.png (the faces, the white
icons) and raised_bodies.png (the lips with their shadow, the icons' shadows).

    python3 tools/concepts/raised_tiles.py <folder>

<folder> holds raw_faces.png and raw_bodies.png, 1024 px captures with a clear
ground of src/raised_sheet.html#faces and #bodies (the concept page's own
drawing code); the finished sheets do as well when only the icons change. The
icons are the flat tiles' own, from place_icons.png and exit_icons.png.

A shadow is never in one picture with the white it falls from: Roblox mixes
the two at the edge when it scales down, which drew a grey line round the
icons (2026-12-08)."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter

FINAL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/generated/ui/toprow/final")
FOLDER = sys.argv[1]
UNIT = 1.6  # px to the drawing's unit
# Each icon's sheet, its cell there and its longest side in the drawing's units.
ICONS = (("place", 0, 58), ("place", 1, 58 * 1.1), ("place", 2, 58 * 0.98), ("exit", 2, 58 * 0.92))
SHADOW = {"down": 1, "blur": 0.6, "alpha": 0.55, "color": (10, 5, 16)}


def icon_row(kind):
    row = Image.new("L", (1024, 256))
    for i, (sheet, cell, size) in enumerate(ICONS):
        drawn = Image.open(f"{FINAL}/{sheet}_icons.png").convert("RGBA").getchannel("A").crop((cell * 256, 0, cell * 256 + 256, 256))
        drawn = drawn.crop(drawn.getbbox())
        k = size * UNIT / max(drawn.size)
        drawn = drawn.resize((round(drawn.width * k), round(drawn.height * k)), Image.LANCZOS)
        a = Image.new("L", (256, 256))
        a.paste(drawn, ((256 - drawn.width) // 2, (256 - drawn.height) // 2))
        if kind == "bodies":
            down = Image.new("L", a.size)
            down.paste(a, (0, round(SHADOW["down"] * UNIT)))
            a = down.filter(ImageFilter.GaussianBlur(SHADOW["blur"] * UNIT)).point(lambda v: v * SHADOW["alpha"])
        row.paste(a, (i * 256, 0))
    return np.array(row)


for kind in ("faces", "bodies"):
    a = np.array(Image.open(f"{FOLDER}/raw_{kind}.png").convert("RGBA")).astype(float)
    rgb, alpha = a[..., :3].copy(), a[..., 3].copy()
    alpha[768:] = icon_row(kind)
    rgb[768:] = 255 if kind == "faces" else SHADOW["color"]
    known = alpha > 0
    known[768:] = True
    for _ in range(12):  # colour carried out past the edge, so scaling leaves no fringe
        total, n = np.zeros_like(rgb), np.zeros(alpha.shape)
        for shift in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            m = np.roll(known, shift, (0, 1))
            total += np.roll(rgb, shift, (0, 1)) * m[..., None]
            n += m
        fill = ~known & (n > 0)
        rgb[fill] = total[fill] / n[fill][:, None]
        known |= fill
    Image.fromarray(np.dstack([rgb, alpha]).round().astype("uint8"), "RGBA").save(f"{FINAL}/raised_{kind}.png")
