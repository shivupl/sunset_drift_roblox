"""The left menu's raised buttons (src/client/TileRaised.luau):
raised_tiles.png, white for the game to colour, 256 px cells, 4 across and
4 down (1024 x 1024: Roblox shrinks an upload over 1024 on a side, which
threw every cell off when the sheet was 1280 wide, 2026-12-16).
raised_tiles_desk.png is the same drawing at 160 px cells (640 x 640), one
pixel a unit, for a desktop (2026-12-16, the owner: "good quality not just
blown up"): its tile is drawn 52 px, its cell 69, so the 256 px cells were
shrunk 3.7 times at 1x, past what a bilinear read of 4 texels a pixel
covers (the shine's thin ring and the icons' edges lose detail); 160 is 2.3
times at 1x and about 1:1 on a 2x (Retina) screen. No longer used since the
same day: on a 1x PC screen 2.3 times still stair-stepped, so a desktop's
tile is drawn from frames and its icons come from desk_tiles.py.

    python3 tools/concepts/raised_tiles.py

Row 0: the lip, its shadow on the ground, the face, the shine on its edge.
Row 1: the first four icons, the flat tiles' own, in TilePaint.IDS' order:
STORE, CARS, TUNE, EXIT. Row 2: their shadows. Row 3: each later icon and its
shadow side by side, two cells each: DEALER (Phosphor's `key` fill, MIT,
2026-12-16), then an empty pair (TileRaised's iconCell). The shapes are
the concept page's ("Hajwala Menu Icons", its Raised), in its units: a button
is 120, a cell 160 round it.

A shadow is never in one picture with the white it falls from: Roblox mixes
the two at the edge when it scales down, which drew a grey line round the
icons (2026-12-08)."""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

FINAL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/generated/ui/toprow/final")
LEFT, TOP, FINE = 20, 16, 4
SPAN = 160  # a cell in units
ROUND = 12 * (2.2 / 12) ** 0.57  # how square the corners are
DARK = (10, 5, 16)
LIP, FACE, EDGE = (2, 8, 116, 112), (2, 1, 116, 108), (4, 3, 112, 104)
DROP = {"down": 3.5, "blur": 3, "alpha": 0.6}
CAST = {"down": 1, "blur": 0.6, "alpha": 0.55}  # an icon's
# Each icon's sheet, its cell there and its longest side in units.
ICONS = (("place", 0, 58), ("place", 1, 58 * 1.1), ("place", 2, 58 * 0.98), ("exit", 2, 58 * 0.92), ("place", 3, 58 * 0.92))


def soft_square(x, y, w, h):
    """A soft-cornered square's coverage, 0 to 1."""
    points = []
    for i in range(360):
        a = math.radians(i)
        px, py = (math.copysign(abs(v) ** (2 / ROUND), v) for v in (math.cos(a), math.sin(a)))
        points.append(((x + w / 2 * (1 + px) + LEFT) * UNIT * FINE, (y + h / 2 * (1 + py) + TOP) * UNIT * FINE))
    im = Image.new("L", (CELL * FINE, CELL * FINE))
    ImageDraw.Draw(im).polygon(points, fill=255)
    return np.array(im.resize((CELL, CELL), Image.BOX)) / 255


def shadow(a, s):
    down = np.array(Image.fromarray((a * 255).astype("uint8")).transform((CELL, CELL), Image.AFFINE, (1, 0, 0, 0, 1, -s["down"] * UNIT), Image.BILINEAR).filter(ImageFilter.GaussianBlur(s["blur"] * UNIT)))
    return down / 255 * s["alpha"]


def icon(sheet, cell, size):
    drawn = Image.open(f"{FINAL}/{sheet}_icons.png").convert("RGBA").getchannel("A").crop((cell * 256, 0, cell * 256 + 256, 256))
    drawn = drawn.crop(drawn.getbbox())
    k = size * UNIT / max(drawn.size)
    drawn = drawn.resize((round(drawn.width * k), round(drawn.height * k)), Image.LANCZOS)
    a = Image.new("L", (CELL, CELL))
    a.paste(drawn, ((CELL - drawn.width) // 2, (CELL - drawn.height) // 2))
    return np.array(a) / 255


# Each sheet: its cell in px (UNIT px a unit) and its file.
for CELL, name in ((256, "raised_tiles.png"), (160, "raised_tiles_desk.png")):
    UNIT = CELL / SPAN
    lip, face = soft_square(*LIP), soft_square(*FACE)
    x, y, w, h = EDGE
    ring = soft_square(x - 1.5, y - 1.5, w + 3, h + 3) - soft_square(x + 1.5, y + 1.5, w - 3, h - 3)
    t = ((np.arange(CELL) + 0.5) / UNIT - TOP - y) / h
    shine = ring * np.interp(t, (0, 0.5, 1), (0.55, 0.06, 0))[:, None]
    # What the face covers is left out, so a see-through one (GLASS) shows the road.
    open_ = 1 - face
    white = [icon(*i) for i in ICONS]
    rows = (
        (lip * open_, shadow(lip, DROP) * (1 - lip) * open_, face, shine),
        white[:4],
        [shadow(a, CAST) for a in white[:4]],
        (white[4], shadow(white[4], CAST), np.zeros((CELL, CELL)), np.zeros((CELL, CELL))),
    )
    alpha = np.vstack([np.hstack(r) for r in rows])
    rgb = np.full((*alpha.shape, 3), 255.0)
    rgb[:CELL, CELL : 2 * CELL] = DARK
    rgb[2 * CELL : 3 * CELL] = DARK
    rgb[3 * CELL :, CELL : 2 * CELL] = DARK  # the later icons' shadows
    Image.fromarray(np.dstack([rgb, np.clip(alpha, 0, 1) * 255]).round().astype("uint8"), "RGBA").save(f"{FINAL}/{name}")
