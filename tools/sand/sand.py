"""Draws the sand's three pictures (colour, normal, roughness), 1024 px, tiling.

    python3 tools/sand/sand.py <look> <out folder>

The looks were tried in Studio on 2026-12-25 from the owner's words "the sand
texture itself is flat and shiny a little" and their photo of wind-rippled
orange dunes. One tile is 60 studs (17 m), so `rip` ripples a tile: 104 is one
every 16 cm. The roughness picture is plain white: matte, no sheen.
"""
import math, os, sys
import numpy as np
from PIL import Image

N = 1024
BASE = (190, 178, 166)  # under WorldConfig's SAND tint
LOOKS = {
    "ripples": dict(rip=62, wander=7, spread=5, floor=.08, shade=.10, slope=2.3, grit=.12, grain=.09, patch=.035),
    "fine": dict(rip=104, wander=9, spread=6, floor=.3, cover=1.5, shade=.12, slope=1.5, grit=.10, grain=.08, patch=.03),
    "drifts": dict(rip=34, wander=4, spread=3, floor=0, cover=.9, shade=.07, slope=2.6, swell=2, grit=.10, grain=.08, patch=.04),
    "soft": dict(swell=5, lump=.7, lump_shade=.015, grit=.16, grain=.12, patch=.05),
    "stones": dict(swell=3, lump=1.3, lump_shade=.03, grit=.22, grain=.16, patch=.06, stones=1500, stone_max=6),
}


def draw(p, seed=4711):
    s = seed

    def rnd():  # the same numbers as the Studio preview
        nonlocal s
        s = s * 16807 % 2147483647
        return s / 2147483647

    def gauss():
        return (sum(rnd() for _ in range(6)) - 3) / .7071

    def field(n, kx0, sx, ky0, sy):
        out, t = np.zeros((N, N)), 2 * math.pi * np.arange(N) / N
        for _ in range(n):
            kx = ky = 0
            while kx == 0 and ky == 0:
                kx = math.floor(kx0 + gauss() * sx + .5)
                ky = math.floor(ky0 + gauss() * sy + .5)
            a = kx * t + rnd() * 2 * math.pi
            b = ky * t
            out += np.outer(np.cos(b), np.cos(a)) - np.outer(np.sin(b), np.sin(a))
        return out * math.sqrt(2 / n)

    low = field(14, 0, 2.2, 0, 2.2)
    rip = field(36, 0, p["wander"], p["rip"], p["spread"]) if "rip" in p else None
    mid = field(40, 0, 14, 0, 14) if "lump" in p else None
    height, tone = p.get("swell", 0) * low, p["patch"] * low
    if rip is not None:
        m = np.clip((low + p.get("cover", 1.1)) / 1.8, 0, 1)
        m = p["floor"] + (1 - p["floor"]) * m * m * (3 - 2 * m)  # the wind left some of it smooth
        r = m * (np.exp(.9 * np.clip(rip / 1.6, -1, 1)) - 1) / 1.46  # crests sharper than troughs
        height, tone = height + p["slope"] * r, tone + p["shade"] * r
    if mid is not None:
        height, tone = height + p["lump"] * mid, tone + p["lump_shade"] * mid
    for _ in range(p.get("stones", 0)):
        cx, cy = math.floor(rnd() * N), math.floor(rnd() * N)
        rad = 1.6 + rnd() ** 3 * p["stone_max"]
        light, st = (rnd() - .62) * .75, .7 + rnd() * .6
        e = math.ceil(rad * 1.5) + 1
        for dy in range(-e, e + 1):
            for dx in range(-e, e + 1):
                q, at = (dx * st) ** 2 + (dy / st) ** 2, ((cy + dy) % N, (cx + dx) % N)
                if q < rad * rad:
                    height[at] += math.sqrt(rad * rad - q) * .8
                    tone[at] += light
                elif q < (rad + 1.5) ** 2:
                    tone[at] -= .1
    rng = np.random.default_rng(seed)
    g, g2 = (rng.triangular(-1, 0, 1, (N, N)) for _ in range(2))
    ddx = np.roll(height, -1, 1) - np.roll(height, 1, 1)
    ddy = np.roll(height, -1, 0) - np.roll(height, 1, 0)
    dx, dy = ddx * .5 + g * p["grit"] * .5, ddy * .5 + g2 * p["grit"] * .5
    q = 1 / np.sqrt(dx * dx + dy * dy + 1)
    normal = np.stack([127 - dx * q * 127, 127 + dy * q * 127, 127 + q * 127], -1)
    lit = 1 + tone + np.clip(ddy * .5, -1, 1) * .1 + g * p["grain"]
    colour = lit[..., None] * np.array(BASE)
    return colour, normal, np.full((N, N, 3), 255.)


if __name__ == "__main__":
    look, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    for name, px in zip(("colour", "normal", "roughness"), draw(LOOKS[look])):
        Image.fromarray(np.clip(np.floor(px + .5), 0, 255).astype(np.uint8)).save(f"{out}/{look}_{name}.png")
