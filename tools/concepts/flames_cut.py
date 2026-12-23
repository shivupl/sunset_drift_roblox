#!/usr/bin/env python3
"""The four exhaust flames' pictures (2026-12-23, the owner, of the garage's
FLAMES cards: "please make the images better and more centered in the boxes").
Until then all four were one white flame tinted twice over a small tip in the
picture's corner. Now each is a picture of its own: the same tip and the same
flame painting (ui/store5: obj_tip, obj_flame), the flame coloured by its heat
and shaped as that style burns in the game (ExhaustStyles), the whole set in
the middle of its square by what can be seen of it.

    python3 tools/concepts/flames_cut.py

Writes assets/generated/ui/flames/<style>.png, SIZE square (the cards show
them at 90 to 160: Roblox shrinks a GUI picture with no mipmaps, so no larger).
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

SRC = Path("assets/generated/ui/store5/final")
OUT = Path("assets/generated/ui/flames")
SIZE, W = 320, 1600
rng = np.random.default_rng(7)

def hexes(*stops):
    return [(a, np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255) for a, h in stops]

# Heat (0 cold, 1 the core) to colour.
FIRE = hexes((0, "#7A1206"), (0.22, "#E23A08"), (0.45, "#FF7A12"), (0.68, "#FFB52E"), (0.86, "#FFE88A"), (1, "#FFFDF0"))
AMBER = hexes((0, "#8A1A04"), (0.2, "#F0480A"), (0.42, "#FF8E1A"), (0.62, "#FFC640"), (0.8, "#FFF0A8"), (1, "#FFFFFF"))
BLUE = hexes((0, "#4A12C8"), (0.22, "#6A2CFF"), (0.45, "#2E5BFF"), (0.66, "#3FA0FF"), (0.85, "#B8E6FF"), (1, "#FFFFFF"))

def ramp(heat, stops):
    xs = [s[0] for s in stops]
    return np.dstack([np.interp(heat, xs, [s[1][c] for s in stops]) for c in range(3)])

tip = Image.open(SRC / "obj_tip.png").convert("RGBA")
raw = np.asarray(Image.open(SRC / "obj_flame.png").convert("RGBA")).astype(np.float32) / 255
# (White on clear: its light is its alpha by its grey.)
light = raw[..., 3] * raw[..., :3].max(2)
light = light[:, np.argmax(light.max(0) > 0.1):]

def jet(length, width, skip=0.05, flip=False, gamma=1.0):
    """The painting as a flame `length` by `width`, its first `skip` cut off
    so that it leaves the pipe with some body."""
    k = light[:, int(light.shape[1] * skip):]
    k = k[::-1] if flip else k
    im = Image.fromarray((np.clip(k, 0, 1) ** gamma * 255).astype(np.uint8)).resize((int(length), int(width)), Image.LANCZOS)
    return np.asarray(im).astype(np.float32) / 255

def lay(canvas, k, root, deg):
    """Adds a flame's light to the canvas, its root's middle at `root`."""
    h, w = k.shape
    pad = Image.new("L", (2 * w, 2 * w), 0)
    pad.paste(Image.fromarray((np.clip(k, 0, 1) * 255).astype(np.uint8)), (w, w - h // 2))
    pad = pad.rotate(-deg, Image.BICUBIC)
    full = Image.new("L", (W, W), 0)
    full.paste(pad, (int(root[0]) - w, int(root[1]) - w))
    return 1 - (1 - canvas) * (1 - np.asarray(full).astype(np.float32) / 255)

def blur(k, r):
    return np.asarray(Image.fromarray((np.clip(k, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r))).astype(np.float32) / 255

def dot(canvas, x, y, r, a):
    n = int(r * 1.5) + 2
    x0, y0 = max(int(x) - n, 0), max(int(y) - n, 0)
    part = canvas[y0:y0 + 2 * n, x0:x0 + 2 * n]
    v, u = np.mgrid[y0:y0 + part.shape[0], x0:x0 + part.shape[1]]
    part[:] = np.maximum(part, a * np.clip(1.4 - np.hypot(u - x, v - y) / r, 0, 1))
    return canvas

def flecks(canvas, root, deg, n, near, far, spread, size):
    """Hot flecks thrown out ahead, each a short streak along its way."""
    for _ in range(n):
        a = np.radians(deg + rng.uniform(-spread, spread))
        d = rng.uniform(near, far)
        r = size * rng.uniform(0.6, 1.2)
        for s in np.linspace(0, r * 3.2, 8):
            canvas = dot(canvas, root[0] + (d + s) * np.cos(a), root[1] + (d + s) * np.sin(a), r * (1 - s / (r * 6)), 0.95)
    return canvas

def mouth(canvas, root, t, a):
    """The fire inside the pipe: its mouth's own oval, full to the lip, so
    the flame comes out of the whole pipe and not from a point in it."""
    v, u = np.mgrid[0:W, 0:W]
    k = np.radians(TURN - 62)
    x = ((u - root[0]) * np.cos(k) + (v - root[1]) * np.sin(k)) / (t * 0.30)
    y = (-(u - root[0]) * np.sin(k) + (v - root[1]) * np.cos(k)) / (t * 0.235)
    d = np.hypot(x, y)
    return np.maximum(canvas, blur(a * np.clip((1.0 - d) * 1.7, 0, 1), 5))

TURN = 14   # the tip, turned further so pipe and flame lie on the square's diagonal
AXIS = 38   # the flame's way, degrees under level

def make(name, stops, tip_w, build, glow=0.5, fill=0.85):
    t = tip.resize((tip_w, int(tip_w * tip.height / tip.width)), Image.LANCZOS)
    box = Image.new("RGBA", (tip_w * 2, tip_w * 2))
    at = ((box.width - t.width) // 2, (box.height - t.height) // 2)
    box.alpha_composite(t, at)
    box = box.rotate(-TURN, Image.BICUBIC)
    # The mouth's middle, from the tip's own picture (0.735, 0.61 of it).
    a = np.radians(TURN)
    dx, dy = (0.735 - 0.5) * t.width, (0.61 - 0.5) * t.height
    mx, my = dx * np.cos(a) - dy * np.sin(a), dx * np.sin(a) + dy * np.cos(a)
    c = np.array([520.0, 520.0])
    root = c + (mx, my)
    heat = mouth(build(np.zeros((W, W), np.float32), root, t.width), root, t.width, fill)
    pic = Image.new("RGBA", (W, W))
    pic.alpha_composite(box, (int(c[0] - box.width / 2), int(c[1] - box.height / 2)))
    base = np.asarray(pic).astype(np.float32) / 255
    v, u = np.mgrid[0:W, 0:W]
    far = np.hypot(u - root[0], v - root[1]) / tip_w
    # The flame lights the steel round the mouth.
    lit = ramp(np.full((1, 1), 0.5), stops)[0, 0]
    k = np.clip(1.0 - far * 1.75, 0, 1)[..., None] * 0.42
    rgb = np.clip(base[..., :3] * (1 - k * 0.35) + lit * k * (0.35 + base[..., :3]), 0, 1)
    halo = np.clip(blur(heat, 46) * glow, 0, 1)
    a_f = np.clip(heat * 1.55, 0, 1)
    col = ramp(np.clip(heat * 1.02, 0, 1), stops)
    def over(ar, aa, br, ba):
        o = aa + ba * (1 - aa)
        return (ar * aa[..., None] + br * (ba * (1 - aa))[..., None]) / np.maximum(o, 1e-4)[..., None], o
    rgb, al = over(np.broadcast_to(lit, rgb.shape), halo, rgb, base[..., 3])
    rgb, al = over(col, a_f, rgb, al)
    # In the middle by what is seen (its halo apart), the square full.
    seen = np.maximum(base[..., 3], (heat > 0.3))
    ys, xs = np.where(seen > 0.5)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    side = max(x1 - x0, y1 - y0) * 1.06
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    # (Premultiplied while it shrinks, so no dark fringe.)
    pm = np.dstack([rgb * al[..., None], al])
    crop = (cx - side / 2, cy - side / 2, cx + side / 2, cy + side / 2)
    ch = [np.asarray(Image.fromarray(pm[..., i].astype(np.float32), "F").transform((960, 960), Image.EXTENT, crop, Image.BICUBIC).resize((SIZE, SIZE), Image.LANCZOS)) for i in range(4)]
    al = np.clip(ch[3], 0, 1)
    out = np.dstack([np.clip(c_ / np.maximum(al, 1e-3), 0, 1) for c_ in ch[:3]] + [al])
    # Clear at the very edge, so no halo is cut off in a line.
    v, u = np.mgrid[0:SIZE, 0:SIZE]
    out[..., 3] *= np.clip(np.minimum.reduce([u, v, SIZE - 1 - u, SIZE - 1 - v]) / 14, 0, 1)
    Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA").save(OUT / f"{name}.png")
    print(name, "box", x1 - x0, y1 - y0)

def classic(h, r, t):
    # One full tongue.
    h = lay(h, jet(t * 1.55, t * 1.45, 0.2), r, AXIS)
    return lay(h, jet(t * 1.05, t * 0.95, 0.24, True), r, AXIS)

def crackle(h, r, t):
    # Many small pops at once: ragged licks at odd angles, and flecks.
    for deg, l, w, f in ((AXIS - 30, 1.15, 0.85, False), (AXIS + 28, 1.1, 0.85, True), (AXIS - 10, 1.5, 0.75, True), (AXIS + 10, 1.4, 0.75, False)):
        h = lay(h, jet(t * l, t * w, 0.14, f), r, deg)
    return flecks(h, r, AXIS, 16, t * 0.9, t * 1.28, 36, t * 0.021)

def twostep(h, r, t):
    # A bang: a ball of fire off the mouth, its licks out all round.
    m = r + np.array([np.cos(np.radians(AXIS)), np.sin(np.radians(AXIS))]) * t * 0.62
    for i, deg in enumerate(np.arange(0, 360, 30)):
        h = lay(h, jet(t * (0.78 + 0.12 * (i % 3)), t * 0.66, 0.1, i % 2 == 0) * 0.92, m, deg + 8)
    h = lay(h, jet(t * 0.9, t * 1.0, 0.26), r, AXIS)
    v, u = np.mgrid[0:W, 0:W]
    d = np.hypot(u - m[0], v - m[1]) / t
    return np.maximum(h, np.clip(1.15 - d * 2.3, 0, 1))

def blue(h, r, t):
    # A long clean torch.
    h = lay(h, jet(t * 1.85, t * 1.2, 0.2, False, 0.9), r, AXIS)
    h = lay(h, jet(t * 1.5, t * 0.75, 0.22, True, 0.8), r, AXIS)
    v, u = np.mgrid[0:W, 0:W]
    a = np.radians(AXIS)
    x = ((u - r[0]) * np.cos(a) + (v - r[1]) * np.sin(a)) / t
    y = (-(u - r[0]) * np.sin(a) + (v - r[1]) * np.cos(a)) / t
    wide = 0.17 * np.clip(1 - x / 1.15, 0, 1) ** 0.7
    core = np.where((x > 0) & (wide > 0), np.clip(1.25 - np.abs(y) / np.maximum(wide, 1e-3), 0, 1), 0)
    return np.maximum(h, blur(core, 8))

make("classic", FIRE, 560, classic)
make("crackle", AMBER, 560, crackle)
make("twostep", AMBER, 520, twostep, glow=0.6)
make("blue", BLUE, 500, blue, glow=0.6)
