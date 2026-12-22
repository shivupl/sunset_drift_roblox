#!/usr/bin/env python3
"""The packs' small pictures: the buttons at the right of their showroom
(Components/PackTabs; 2026-12-23, the owner: "for the back/starter/vip
buttons. style them way better"). TODAY's banner drawn that small had its
name on the car, so these are cut closer, the car running off the right, from
the same pictures as packs6_cut.py. To the banner's lean, rounder at the
corners; `mask` is that shape alone. The VIP's stands further along the car
since the same day ("put some kind of cool effect on the vip button"): room
for its live flame (Components/PackLife, cut "tab") behind the tips, its end
past the button's edge; the numbers printed go in Make.art.packScene.

    python3 tools/concepts/packs7_cut.py
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.argv = [sys.argv[0], "nothing"]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import packs6_cut as six  # noqa: E402  (its pictures, its grade)

OUT = six.last.P / "final7"
OUT.mkdir(exist_ok=True)
W, H, LEAN, R, SS = 640, 200, 200 * 40 / 298, 34, 4
# x, y and width on the pack's picture.
CUTS = {"starter": (-760, 985, 4300), "vip": (1180, 960, 3300)}
# The dark the name stands on: how much of the picture shows, across.
SHADE = {
    "starter": ((0, 0.16, 0.36, 0.56, 1), (0.2, 0.3, 0.62, 1, 1)),
    "vip": ((0, 0.24, 0.5, 1), (0.14, 0.24, 1, 1)),
}


def shape():
    """The leaning block, its corners true circles."""
    k = Image.new("L", (W * SS, H * SS), 0)
    d = ImageDraw.Draw(k)
    r, l = R * SS, LEAN * SS
    w, h = W * SS, H * SS
    def at(y):  # the left side's x at that height
        return l * (1 - y / h)
    # A circle in each corner, touching both its sides; their hull.
    n = np.array([h, l]) / np.hypot(h, l)
    k0 = lambda y: at(y) + r / n[0]
    c = [(k0(r), r), (k0(h - r), h - r)]
    slope = (w - l)
    c2 = [(at(r) + slope - r / n[0], r), (at(h - r) + slope - r / n[0], h - r)]
    pts = []
    for (cx, cy) in (c[0], c2[0], c2[1], c[1]):
        a = np.linspace(0, 2 * np.pi, 90)
        pts += [(cx + r * np.cos(t), cy + r * np.sin(t)) for t in a]
    pts = sorted(set(pts))
    def half(ps):
        o = []
        for p in ps:
            while len(o) > 1 and (o[-1][0] - o[-2][0]) * (p[1] - o[-2][1]) - (o[-1][1] - o[-2][1]) * (p[0] - o[-2][0]) <= 0:
                o.pop()
            o.append(p)
        return o[:-1]
    d.polygon(half(pts) + half(pts[::-1]), fill=255)
    return k.resize((W, H), Image.LANCZOS)


def starter():
    off = Image.open(six.S / "starter_d.png").convert("RGB")
    on = Image.open(six.S / "starter_d_on.png").convert("RGB")
    # (The badge and the plate the lit take made up: the plain one's.)
    hide = Image.new("L", off.size, 0)
    d = ImageDraw.Draw(hide)
    x, y, r = six.BADGE
    d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    d.rounded_rectangle(six.PLATE, 20, fill=255)
    on.paste(off, (0, 0), hide.filter(ImageFilter.GaussianBlur(12)))
    return six.grade(on)


mask = shape()
solid = Image.new("RGBA", (W, H), (255, 255, 255, 255))
solid.putalpha(mask)
solid.save(OUT / "tab_mask.png")
for name, picture in (("starter", starter()), ("vip", Image.open(six.S / "vip_a.png").convert("RGB"))):
    print(name, picture.size)
    k = np.asarray(six.region(picture, *CUTS[name], (W, H), W / H)).astype(np.float32)
    show = np.interp(np.arange(W) / W, *SHADE[name])[None, :, None]
    k = k * show + np.array([26, 20, 35], np.float32) * (1 - show)
    out = Image.fromarray(k.clip(0, 255).astype(np.uint8)).convert("RGBA")
    out.putalpha(mask)
    out.save(OUT / f"tab_{name}.png")

last, at = six.last, CUTS["vip"]
(ax, ay), (bx, _) = last.TIPS_ART
(vx, vy), (wx, _) = last.TIPS_VIDEO
x0, y0, x1, y1 = last.BOX
k = (bx - ax) / (wx - vx)
print("flame", last.share(at, (W, H), ax - (vx - x0) * k, ay - (vy - y0) * k, (x1 - x0) * k, (y1 - y0) * k))
for lamp, (x, y, w) in last.LAMPS["vip"].items():
    print(lamp, last.share(at, (W, H), x - w / 2, y - w / 2, w, w))
