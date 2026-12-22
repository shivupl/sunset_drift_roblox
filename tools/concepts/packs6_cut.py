#!/usr/bin/env python3
"""The packs' sixth round (2026-12-22, the owner: "the image + mainly effects
for the starter kit could still use some work and shouldnt look so tacky.
also tone down the tiresmoke/dirt on the image for the VIP"). From the
pictures of packs6_jobs.json, in packs5_cut's shapes:

  scenes   the three cuts of each pack. The Starter's come twice: as it
           stands with its lamps off, and `_lit`, only what its lamps add
           (the lit take less the plain one, without the badge and the plate
           the lit take made up), to be faded over it
  drift    fine sand the wind takes along the road: two strips, each 512 wide
           and repeating, so a window can slide over them for ever

    python3 tools/concepts/packs6_cut.py [scenes] [drift]
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

want = sys.argv[1:] or ["scenes", "drift"]
sys.argv = [sys.argv[0], "nothing"]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import packs5_cut as last  # noqa: E402  (its shapes, its VIP cuts)

S, OUT = last.P / "shots6", last.P / "final6"
OUT.mkdir(exist_ok=True)
CUTS = {"banner": (-1504, 640, 7600), "panel": (360, 690, 5575), "card": (885, -264, 4919)}
VIP = {"banner": (-618, 640, 5300), "panel": (790, 656, 4200), "card": last.CUTS["vip"]["card"]}
# How wide each is for its height where the store draws it. The banner's and
# the panel's files are the old shapes (1024 x 298, 1024 x 632) and the store
# stretches them to its own: cut at the files' shape the cars were 7% too flat
# (the owner, 2026-12-22: "looks kind of vertically compressed").
SHOWN = {"banner": 3.70, "panel": 1.674, "card": 1024 / 853}
# The Starter's car drawn this much taller than life on the low, wide banner.
# At its true shape there (measured on screen: within 1% of the picture, as
# the card's) the owner still saw it "a bit vertically compressed": a frame
# that low flattens what is in it. 1 is true to the picture.
TALLER = {"banner": 1.06, "panel": 1.0, "card": 1.0}
# The wind's strip on the Starter's picture: its middle, its size.
DRIFT = (2750, 2480, 5600, 520)
BADGE, PLATE = (1557, 1770, 74), (1415, 1915, 1640, 2135)

# The Starter's outline on its picture, roughly.
CAR = ((1300, 1750), (1420, 1560), (2120, 1400), (2620, 1030), (3150, 950), (3900, 990), (4420, 1230), (4760, 1290),
       (4830, 1420), (4790, 1880), (4550, 2060), (4300, 2100), (2950, 2230), (2850, 2430), (2520, 2400), (2400, 2300), (1450, 2220), (1300, 2060))

def region(im, x, y, w, size, shown):
    """The cut; past the picture's edges its last stretch is drawn out (a
    mirror showed: the road's edge met itself in a point)."""
    h = int(w / shown)
    k = im.crop((max(x, 0), max(y, 0), min(x + w, im.width), min(y + h, im.height)))
    band = 1300
    left, top, right, foot = max(0, -x), max(0, -y), max(0, x + w - im.width), max(0, y + h - im.height)
    if left or right:
        o = Image.new(k.mode, (w, k.height))
        o.paste(k, (left, 0))
        if left:
            o.paste(k.crop((0, 0, band, k.height)).resize((band + left, k.height), Image.BICUBIC), (0, 0))
        if right:
            o.paste(k.crop((k.width - band, 0, k.width, k.height)).resize((band + right, k.height), Image.BICUBIC), (w - band - right, 0))
        k = o
    if top or foot:
        o = Image.new(k.mode, (w, h))
        o.paste(k, (0, top))
        if top:
            o.paste(k.crop((0, 0, w, 500)).resize((w, 500 + top), Image.BICUBIC), (0, 0))
        if foot:
            o.paste(k.crop((0, k.height - 600, w, k.height)).resize((w, 600 + foot), Image.BICUBIC), (0, h - 600 - foot))
        k = o
    return k.resize(size, Image.LANCZOS)

def grade(im):
    k = np.asarray(im).astype(np.float32) / 255
    k = k + 0.10 * (k - 0.42) * (1 - np.abs(2 * k - 1)) * 2
    g = k.mean(2, keepdims=True)
    k = g + (k - g) * 1.22
    # Its paint is sold as silver: the violet the dusk lays on the car goes
    # to a cool grey, a little lighter; the sunset on its bonnet stays.
    car = Image.new("L", (im.width // 4, im.height // 4), 0)
    ImageDraw.Draw(car).polygon([(x // 4, y // 4) for x, y in CAR], fill=255)
    car = np.asarray(car.filter(ImageFilter.GaussianBlur(5)).resize(im.size, Image.BICUBIC)).astype(np.float32)[..., None] / 255
    cool = np.clip((k[..., 2:] - k[..., :1] + 0.10) / 0.14, 0, 1) * np.clip((g - 0.16) / 0.14, 0, 1) * car
    grey = np.clip(g * 1.10, 0, 1) * np.array([0.985, 0.99, 1.04], np.float32)
    k = k + (grey - k) * cool * 0.72
    return Image.fromarray((np.clip(k, 0, 1) * 255 + 0.5).astype(np.uint8))

if "scenes" in want:
    off = Image.open(S / "starter_d.png").convert("RGB")
    on = Image.open(S / "starter_d_on.png").convert("RGB")
    small = (off.width // 4, off.height // 4)
    a, b = (np.asarray(i.resize(small, Image.BOX).filter(ImageFilter.GaussianBlur(4))).astype(np.float32) / 255 for i in (off, on))
    t = np.clip(((b - a).max(2) - 0.03) / 0.09, 0, 1)
    m = Image.fromarray((t * t * (3 - 2 * t) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))
    m = m.resize(off.size, Image.BICUBIC)
    hide = Image.new("L", off.size, 255)
    d = ImageDraw.Draw(hide)
    x, y, r = BADGE
    d.ellipse((x - r, y - r, x + r, y + r), fill=0)
    d.rounded_rectangle(PLATE, 20, fill=0)
    hide = hide.filter(ImageFilter.GaussianBlur(12))
    # (The red its tail lamp throws on the road is half of what the take drew.)
    soft = np.interp(np.arange(off.width), (4700, 4900), (1, 0.5))[None]
    low = np.interp(np.arange(off.height), (1500, 1560), (0, 1))[:, None]
    red = 1 - (1 - soft) * low
    m = Image.fromarray((np.asarray(m).astype(np.float32) * np.asarray(hide) / 255 * red).astype(np.uint8))
    off, on = grade(off), grade(on)
    vip = Image.open(S / "vip_a.png").convert("RGB")
    for cut, at in CUTS.items():
        shape, seen = last.A[cut], SHOWN[cut] * TALLER[cut]
        out = region(off, *at, shape.size, seen).convert("RGBA")
        out.putalpha(shape)
        out.save(OUT / f"starter_{cut}.png")
        lit = region(on, *at, shape.size, seen).convert("RGBA")
        part = np.asarray(region(m, *at, shape.size, seen)).astype(np.float32) * np.asarray(shape) / 255
        lit.putalpha(Image.fromarray(part.astype(np.uint8)))
        lit.save(OUT / f"starter_{cut}_lit.png")
        x, y, w, h = DRIFT
        print(cut, "drift", last.share(at, (seen, 1), x - w / 2, y - h / 2, w, h))
        at = VIP[cut]
        out = last.region(vip, *at, (2048, round(2048 / SHOWN[cut]))).resize(shape.size, Image.LANCZOS).convert("RGBA")
        out.putalpha(shape)
        out.save(OUT / f"vip_{cut}.png")
        # (The flame's box, as packs5_cut lays it on the same car.)
        (ax, ay), (bx, _) = last.TIPS_ART
        (vx, vy), (wx, _) = last.TIPS_VIDEO
        x0, y0, x1, y1 = last.BOX
        k = (bx - ax) / (wx - vx)
        print(cut, "flame", last.share(at, (SHOWN[cut], 1), ax - (vx - x0) * k, ay - (vy - y0) * k, (x1 - x0) * k, (y1 - y0) * k))
        for lamp, (x, y, w) in last.LAMPS["vip"].items():
            print(cut, lamp, last.share(at, (SHOWN[cut], 1), x - w / 2, y - w / 2, w, w))

if "drift" in want:
    rng = np.random.default_rng(11)
    W, H, SS = 512, 512, 2
    def noise(fx, fy):
        """Smooth, repeating across; fx, fy: how many lumps over the strip."""
        g = rng.random((fy + 3, fx))
        g = np.concatenate([g[:, -2:], g, g[:, :3]], 1)
        im = Image.fromarray((g * 255).astype(np.uint8))
        px, py = W * SS / fx, H * SS / fy
        im = im.resize((int((fx + 5) * px), int((fy + 3) * py)), Image.BICUBIC)
        k = np.asarray(im).astype(np.float32) / 255
        return k[int(py):int(py) + H * SS, int(2 * px):int(2 * px) + W * SS]
    sheet = np.zeros((1024, 1024, 4), np.float32)
    sheet[..., :3] = (1.0, 0.86, 0.70)
    v = (np.arange(H * SS) / (H * SS))[:, None]
    for row in range(2):
        body = 0.55 * noise(4, 12) + 0.30 * noise(8, 32) + 0.15 * noise(16, 80)
        wisps = np.clip((body - 0.50) / 0.28, 0, 1) ** 1.5
        patch = np.clip((noise(4, 4) - 0.30) / 0.5, 0, 1)
        a = wisps * (0.25 + 0.75 * patch) * np.sin(np.pi * v) ** 1.6
        a = np.asarray(Image.fromarray((a * 255).astype(np.uint8)).resize((W, H), Image.BOX)).astype(np.float32) / 255
        sheet[row * H:(row + 1) * H, :, 3] = np.concatenate([a, a], 1)
    Image.fromarray((np.clip(sheet, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(OUT / "drift.png")
