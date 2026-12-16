"""A desktop's left-menu tiles (src/client/TileRaised.luau, `desk`): the art
drawn for the size it is shown at, so a 1x screen does not shrink it past
what Roblox's bilinear read can take (the owner, 2026-12-16, on a PC: "still
look low quality and pixelated"). Roblox samples a GUI image bilinearly with
no mipmaps: shrunk more than about 2 times, edges stair-step and thin lines
break up. The tile's body (lip, shadow, face, shine) is no longer a picture
at all: TileRaised draws it from frames. What is left is drawn here.

    python3 tools/concepts/desk_tiles.py

desk_tiles.png (512 x 304), white for the game to colour:
  icons   row 0, 64 px cells, TilePaint.IDS' order (STORE, CARS, TUNE, EXIT,
          DEALER): each drawing's base 44 px (the 22 px icon at 2x), its
          longest side that times raised_tiles.py's share for it, centred.
  casts   row 1: each icon's shadow alone, dark (a shadow is never in one
          picture with the white it falls from: raised_tiles.py).
  toolbox at (336, 0), 80 x 69: the daily case's toolbox (StoreBubble's turn
          with STORE's icon, shown about 38 px), from today/final/toolbox.png
          (512 x 442, shrunk 13 times in game before).
  rays    at (0, 140), 208 x 156: the case's rays (StoreBubble's turning
          light behind STORE, about 78 px long), from store7/final/
          case_rays.png (512 x 384, 5 times).
Regions keep 8 px or more clear between them, so a bilinear read at one's
edge does not reach the next.

desk_flag.png (40 x 40): the round slanted block (Make.art.round, panel.swift
`round 170 24 1000`: 1000 tall, leaning 234, corners 170) drawn 40 tall for
the FREE flag (about 20 px), sliced at its middle. The 1000 px picture was
shrunk 50 times at 1x.

Prints each icon's drawing's box in its cell (TileRaised's DESK_INK)."""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
UI = os.path.join(HERE, "../../assets/generated/ui")
FINAL = os.path.join(UI, "toprow/final")
CELL, BASE = 64, 44
DARK = (10, 5, 16)
CAST = {"down": 1, "blur": 0.6, "alpha": 0.55}  # raised_tiles.py's, in its units
UNIT = BASE / 58  # px a unit: raised_tiles.py draws an icon 58 units
# Each icon's sheet, its cell there and its longest side over BASE
# (raised_tiles.py's ICONS).
ICONS = (("place", 0, 1), ("place", 1, 1.1), ("place", 2, 0.98), ("exit", 2, 0.92), ("place", 3, 0.92))
IDS = ("store", "garage", "customize", "exit", "dealer")
SHEET = (512, 304)
TOOLBOX = (336, 0, 80, 69)
RAYS = (0, 140, 208, 156)


def icon(sheet, cell, share):
    drawn = Image.open(f"{FINAL}/{sheet}_icons.png").convert("RGBA").getchannel("A").crop((cell * 256, 0, cell * 256 + 256, 256))
    drawn = drawn.crop(drawn.getbbox())
    k = BASE * share / max(drawn.size)
    drawn = drawn.resize((round(drawn.width * k), round(drawn.height * k)), Image.LANCZOS)
    a = Image.new("L", (CELL, CELL))
    at = ((CELL - drawn.width) // 2, (CELL - drawn.height) // 2)
    a.paste(drawn, at)
    return np.array(a) / 255, (at[0], at[1], drawn.width, drawn.height)


def shadow(a):
    im = Image.fromarray((a * 255).astype("uint8"))
    im = im.transform((CELL, CELL), Image.AFFINE, (1, 0, 0, 0, 1, -CAST["down"] * UNIT), Image.BILINEAR)
    return np.array(im.filter(ImageFilter.GaussianBlur(CAST["blur"] * UNIT))) / 255 * CAST["alpha"]


rgba = np.zeros((SHEET[1], SHEET[0], 4))
rgba[..., :3] = 255
for n, (sheet, cell, share) in enumerate(ICONS):
    white, box = icon(sheet, cell, share)
    rgba[0:CELL, n * CELL : (n + 1) * CELL, 3] = white
    rgba[CELL : 2 * CELL, n * CELL : (n + 1) * CELL, 3] = shadow(white)
    rgba[CELL : 2 * CELL, n * CELL : (n + 1) * CELL, :3] = DARK
    print(f"{IDS[n]} = {{ x = {box[0]}, y = {box[1]}, w = {box[2]}, h = {box[3]} }},")


def paste(src, rect):
    x, y, w, h = rect
    im = Image.open(src).convert("RGBA")
    # Shrunk in linear light with its colour weighted by its alpha, so a cut
    # out's edge keeps its colour and does not go dark.
    a = np.array(im).astype(float) / 255
    pre = np.dstack([a[..., :3] * a[..., 3:], a[..., 3]])
    small = np.dstack([np.array(Image.fromarray(pre[..., i].astype("float32"), "F").resize((w, h), Image.LANCZOS)) for i in range(4)])
    small = np.clip(small, 0, 1)
    alpha = small[..., 3:]
    rgb = np.where(alpha > 0, small[..., :3] / np.maximum(alpha, 1e-6), 1)
    rgba[y : y + h, x : x + w, :3] = np.clip(rgb, 0, 1) * 255
    rgba[y : y + h, x : x + w, 3] = alpha[..., 0]


paste(f"{UI}/today/final/toolbox.png", TOOLBOX)
paste(f"{UI}/store7/final/case_rays.png", RAYS)
out = rgba.copy()
out[..., 3] = np.clip(rgba[..., 3], 0, 1) * 255
Image.fromarray(out.round().astype("uint8"), "RGBA").save(f"{FINAL}/desk_tiles.png")

# The flag's block: panel.swift's round shape at 40 px, drawn 8 times over and
# shrunk.
H, FINE = 40, 8
s = H / 1000
lean, r, w = 234.375 * s, 170 * s, 1000 * s
S = H * FINE
pts = [(lean, 0), (w, 0), (w - lean, H), (0, H)]  # top edge to the right, as Roblox draws it


def rounded(points, radius):
    out = []
    for i in range(4):
        p0, p1, p2 = points[i - 1], points[i], points[(i + 1) % 4]
        v1 = np.subtract(p0, p1); v1 /= np.linalg.norm(v1)
        v2 = np.subtract(p2, p1); v2 /= np.linalg.norm(v2)
        half = math.acos(np.clip(np.dot(v1, v2), -1, 1)) / 2
        d = radius / math.tan(half)
        a, b = np.add(p1, v1 * d), np.add(p1, v2 * d)
        bis = (v1 + v2) / np.linalg.norm(v1 + v2)
        c = np.add(p1, bis * radius / math.sin(half))
        t0, t1 = math.atan2(a[1] - c[1], a[0] - c[0]), math.atan2(b[1] - c[1], b[0] - c[0])
        dt = (t1 - t0 + math.pi) % (2 * math.pi) - math.pi
        for j in range(33):
            t = t0 + dt * j / 32
            out.append((c[0] + radius * math.cos(t), c[1] + radius * math.sin(t)))
    return out


flag = Image.new("L", (S, S))
ImageDraw.Draw(flag).polygon([(x * FINE, y * FINE) for x, y in rounded(pts, r)], fill=255)
flag = flag.resize((H, H), Image.BOX)
white = Image.new("RGBA", (H, H), (255, 255, 255, 0))
white.putalpha(flag)
white.save(f"{FINAL}/desk_flag.png")
print("saved", f"{FINAL}/desk_tiles.png", f"{FINAL}/desk_flag.png")
