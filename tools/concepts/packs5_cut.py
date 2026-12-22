#!/usr/bin/env python3
"""The packs' fifth round (2026-12-22, the owner: "the starter kit store
graphic needs to be a lot better", "the boxes themselves need some size/shape
reworking to be more harmoneous", "they both just need to look better and
more alive"). From the two finished pictures of packs5_jobs.json:

  scenes   TODAY's banner, the panel it opens into and a PASSES card, all
           three cut to the store's slant
  card     that card's shape (white) and its outline (white)
  sand     the sand off the Starter's rear tyre, as grains that fly: a sheet
           of 5 x 5 frames that loops

    python3 tools/concepts/packs5_cut.py [scenes] [card] [sand]

Prints where the flame, the sand and the lamps stand on each cut
(Make.art.packScene).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

P = Path("assets/generated/ui/packs")
S, OUT = P / "shots5", P / "final5"
OUT.mkdir(exist_ok=True)
BANNER = Image.open("assets/generated/ui/today2/final/banner_mask.png").convert("RGBA").split()[3]
PANEL = Image.open("assets/generated/ui/store8/final/setopen_mask.png").convert("RGBA").split()[3]
CARD = (1024, 853)
LEAN = 40 / 298  # the store's banner's, of a height
RADIUS = 30      # the card's corners, in its pixels
want = sys.argv[1:] or ["scenes", "card", "sand"]

def shape(size, inset=0, k=4):
    """A leaning card with round corners, drawn k times as large."""
    w, h = size[0] * k, size[1] * k
    lean, r, i = LEAN * h, RADIUS * k, inset * k
    pts = [(lean + i, i), (w - i, i), (w - lean - i, h - i), (i, h - i)]
    # (Shrunk by the radius and grown back by a disc: round corners.)
    im = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(im)
    q = max(r - i, 1)
    slope = LEAN
    inner = [(pts[0][0] + q * (1 - slope * 0.55), pts[0][1] + q), (pts[1][0] - q * (1 + slope), pts[1][1] + q),
             (pts[2][0] - q * (1 - slope * 0.55), pts[2][1] - q), (pts[3][0] + q * (1 + slope), pts[3][1] - q)]
    d.polygon(inner, fill=255)
    for a, b in zip(inner, inner[1:] + inner[:1]):
        d.line([a, b], fill=255, width=int(2 * q))
    for x, y in inner:
        d.ellipse((x - q, y - q, x + q, y + q), fill=255)
    return im.resize(size, Image.LANCZOS)

CARD_MASK = shape(CARD)
A = {"banner": BANNER, "panel": PANEL, "card": CARD_MASK}
CUTS = {
    "starter": {"banner": (-496, 560, 6000), "panel": (900, 626, 4600), "card": (1350, -150, 4046)},
    "vip": {"banner": (-618, 566, 5300), "panel": (790, 656, 4200), "card": (1000, -40, 3790)},
}
# On the pictures: the two tips' mouths (the car stands where packs4's did)
# and their flame's box in packs4_cut's recording; the sand's box, its foot
# at the tyre; the lamps, with how wide each one's glow is.
TIPS_VIDEO, TIPS_ART, BOX = ((1331, 798), (1519, 758)), ((3428, 1820), (3770, 1747)), (1295, 700, 1915, 900)
LAMPS = {
    "starter": {"sun": (4430, 960, 1500), "head": (2500, 1600, 900), "headFar": (1790, 1530, 560)},
    "vip": {"tail": (3310, 1530, 640), "tailFar": (3780, 1455, 480), "tips": (3700, 1850, 1100)},
}
SAND = {"banner": 1200, "panel": 1130, "card": 860}

def region(im, x, y, w, size):
    h = int(w * size[1] / size[0])
    pad = (max(0, -x), max(0, -y), max(0, x + w - im.width), max(0, y + h - im.height))
    k = np.asarray(im.crop((max(x, 0), max(y, 0), min(x + w, im.width), min(y + h, im.height))))
    if pad[3]:
        # Under its foot the ground is drawn out, not mirrored: the Starter's
        # tyre tracks met their own image in a point.
        band = 900
        foot = Image.fromarray(k[-band:]).resize((k.shape[1], band + pad[3]), Image.BICUBIC)
        k = np.vstack([k[:-band], np.asarray(foot)])
        pad = (pad[0], pad[1], pad[2], 0)
    if any(pad):
        k = np.pad(k, ((pad[1], pad[3]), (pad[0], pad[2]), (0, 0)), mode="reflect")
    return Image.fromarray(k).resize(size, Image.LANCZOS)

def share(cut, size, x, y, w, h):
    cx, cy, cw = cut
    ch = cw * size[1] / size[0]
    return "x = %.4f, y = %.4f, w = %.4f, h = %.4f" % ((x - cx) / cw, (y - cy) / ch, w / cw, h / ch)

if "scenes" in want:
    for name, cuts in CUTS.items():
        im = Image.open(S / f"{name}_a.png").convert("RGB")
        if name == "starter":
            # Its near flank a little deeper, its colours a little fuller.
            k = np.asarray(im).astype(np.float32) / 255
            k = np.clip(k + 0.10 * (k - 0.5) * (1 - np.abs(2 * k - 1)) * 2, 0, 1)
            g = k.mean(2, keepdims=True)
            im = Image.fromarray((np.clip(g + (k - g) * 1.10, 0, 1) * 255).astype(np.uint8))
        for cut, at in cuts.items():
            mask = A[cut]
            out = region(im, *at, mask.size).convert("RGBA")
            out.putalpha(mask)
            out.save(OUT / f"{name}_{cut}.png")
            if name == "vip":
                k = (TIPS_ART[1][0] - TIPS_ART[0][0]) / (TIPS_VIDEO[1][0] - TIPS_VIDEO[0][0])
                fx, fy = TIPS_ART[0][0] - (TIPS_VIDEO[0][0] - BOX[0]) * k, TIPS_ART[0][1] - (TIPS_VIDEO[0][1] - BOX[1]) * k
                print(name, cut, "flame", share(at, mask.size, fx, fy, (BOX[2] - BOX[0]) * k, (BOX[3] - BOX[1]) * k))
            else:
                w = SAND[cut]
                print(name, cut, "sand", share(at, mask.size, 4385 - 0.12 * w, 1830 - 0.92 * w, w, w))
            for lamp, (x, y, w) in LAMPS[name].items():
                print("   ", lamp, share(at, mask.size, x - w / 2, y - w / 2, w, w))

if "card" in want:
    white = Image.new("RGBA", CARD, (255, 255, 255, 0))
    m = white.copy(); m.putalpha(CARD_MASK); m.save(OUT / "card_mask.png")
    line = np.asarray(CARD_MASK).astype(int) - np.asarray(shape(CARD, 4)).astype(int)
    e = white.copy(); e.putalpha(Image.fromarray(np.clip(line, 0, 255).astype(np.uint8))); e.save(OUT / "card_edge.png")

if "sand" in want:
    CELL, COLS, N, K = 204, 5, 25, 2
    rng = np.random.default_rng(7)
    C = CELL * K
    y, x = np.mgrid[0:C, 0:C].astype(np.float32)
    n = 1500
    born = rng.random(n)
    angle = np.radians(rng.uniform(28, 82, n))
    speed = rng.uniform(0.45, 1.25, n) * C
    bright = rng.uniform(0.35, 1, n)
    size = rng.choice([1, 2, 2, 3], n)
    dark = rng.random(n) < 0.4  # against the sun a grain is a dark speck
    pull = 0.55 * C
    x0 = 0.12 * C + rng.normal(0, 0.025, n) * C
    puffs = [(rng.random(), np.radians(rng.uniform(32, 62)), rng.uniform(0.45, 0.8)) for _ in range(9)]
    sheet = np.zeros((1024, 1024, 4), np.float32)
    edge = np.clip(np.minimum.reduce([x, C - 1 - x, y, C - 1 - y]) / (18 * K), 0, 1)
    def at(t):
        # (Fast off the tyre, held up by the air after.)
        s = 1 - np.exp(-2.2 * t)
        return x0 + np.cos(angle) * speed * s * 0.75, 0.92 * C - np.sin(angle) * speed * s * 0.95 + pull * t * t
    for f in range(N):
        a = np.zeros((C, C), np.float32)
        shade = np.zeros((C, C), np.float32)
        t = (f / N + born) % 1.0
        for blur in np.linspace(0, 0.022, 7):
            px, py = at(np.maximum(t - blur, 0))
            life = np.clip(t / 0.05, 0, 1) * np.clip((1 - t) / 0.45, 0, 1) * bright
            ix, iy = px.astype(int), py.astype(int)
            for dx in range(3):
                for dy in range(3):
                    ok = (ix + dx >= 0) & (ix + dx < C) & (iy + dy >= 0) & (iy + dy < C) & (np.maximum(dx, dy) < size)
                    np.add.at(a, (iy[ok] + dy, ix[ok] + dx), life[ok] * 0.3)
                    np.add.at(shade, (iy[ok] + dy, ix[ok] + dx), (life * dark)[ok] * 0.3)
        grain = np.clip(a, 0, 1)
        dust = np.zeros_like(a)
        for b, ang, v in puffs:
            u = (f / N + b) % 1.0
            s = 1 - np.exp(-2 * u)
            cx, cy = 0.13 * C + np.cos(ang) * v * s * C * 0.8, 0.9 * C - np.sin(ang) * v * s * C * 0.8
            r = (0.05 + 0.16 * u) * C
            dust += 0.055 * np.sin(np.pi * u) * np.exp(-((x - cx) ** 2 + (y - cy) ** 2) / (2 * r * r))
        alpha = np.clip(grain + dust * (1 - grain), 0, 1) * edge
        hot = np.clip(grain, 0, 1)[..., None]
        rgb = np.array([1.0, 0.70, 0.34]) * (1 - hot) + np.array([1.0, 0.90, 0.62]) * hot
        part = np.clip(shade / np.maximum(a, 0.01), 0, 1)[..., None] * hot
        rgb = rgb * (1 - part) + np.array([0.36, 0.17, 0.07]) * part
        cell = np.dstack([rgb * alpha[..., None], alpha])
        cell = cell.reshape(CELL, K, CELL, K, 4).mean((1, 3))
        cell[..., :3] = np.where(cell[..., 3:] > 0.002, cell[..., :3] / np.maximum(cell[..., 3:], 0.002), (1, 0.75, 0.4))
        i, j = f // COLS, f % COLS
        sheet[i * CELL:(i + 1) * CELL, j * CELL:(j + 1) * CELL] = cell
    Image.fromarray((np.clip(sheet, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(OUT / "sand.png")
