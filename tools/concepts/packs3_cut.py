#!/usr/bin/env python3
"""The packs' third round of pictures (2026-12-22, the owner: "the image of
the car itself in the preview should be like how it actually is"): the REAL
cars, shot in Studio dressed as their packs on black and on white
(shots3/raw_<pack>_<view>_<0|1>.jpg, tele lens, the game's interface off), cut
out by the difference of the two, with their own shadow (and, on the VIP's
wet roof, their mirror); the places without a car for them to stand in; the
showrooms' backdrops, four uploads wide; and the packs' names as pictures.

    python3 tools/concepts/packs3_cut.py
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

S = Path("assets/generated/ui/packs/shots3")
OUT = Path("assets/generated/ui/packs/final3")
OUT.mkdir(exist_ok=True)
BANNER = Image.open("assets/generated/ui/today2/final/banner_mask.png").convert("RGBA").split()[3]
PANEL = Image.open("assets/generated/ui/store8/final/setopen_mask.png").convert("RGBA").split()[3]
FONT = ("/System/Library/Fonts/HelveticaNeue.ttc", "Condensed Black")

def load(p):
    return np.asarray(Image.open(p).convert("RGB")).astype(np.float32) / 255

def cut(pack, view, flame=None):
    """Straight-alpha RGBA of a car, 0..1."""
    b, w = load(S / f"raw_{pack}_{view}_0.jpg"), load(S / f"raw_{pack}_{view}_1.jpg")
    ground = float(np.median(w[:40, :40]))
    a = 1 - np.clip((w - b).mean(2) / ground, 0, 1)
    # (The shots are JPEGs: their noise round the car, a haze, goes.)
    a = np.clip((a - 0.13) / 0.8, 0, 1)
    # Only what is at the car's own edge: a lamp's glow is a square of JPEG.
    near = Image.fromarray(((a > 0.6) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1.2))
    a = a * np.clip(np.asarray(near).astype(np.float32) / 128, 0, 1)
    pre = b * (a > 0)[..., None]
    if flame:
        f = load(S / flame)
        fire = np.clip(f - b - 0.06, 0, 1)
        pre = np.clip(pre + fire * 1.25, 0, 1)
        a = np.maximum(a, np.clip(fire.max(2) * 1.35, 0, 1))
    rgb = np.where(a[..., None] > 0.004, pre / np.maximum(a[..., None], 0.004), 0)
    return np.clip(rgb, 0, 1), a

def bleed(rgb, a):
    im = Image.fromarray((np.concatenate([rgb * a[..., None], a[..., None]], 2) * 255).astype(np.uint8), "RGBA")
    k = np.asarray(im.resize((im.width // 24, im.height // 24), Image.BOX).resize(im.size, Image.BILINEAR)).astype(np.float32) / 255
    fill = np.clip(k[..., :3] / np.maximum(k[..., 3:4], 0.02), 0, 1)
    # (Only where nothing is: a soft shadow keeps its own black.)
    own = np.clip(a * 60, 0, 1)[..., None]
    return rgb * own + fill * (1 - own)

def out(rgb, a, box, name, width=1024):
    x0, y0, x1, y1 = box
    rgb = bleed(rgb, a)
    pre = np.concatenate([rgb, a[..., None]], 2)
    im = Image.fromarray((np.clip(pre, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").crop(box)
    h = round((y1 - y0) * width / (x1 - x0))
    im.resize((width, h), Image.LANCZOS).save(OUT / name)
    print(name, im.size, "->", (width, h), "aspect", round(width / h, 4))

def hull_shadow(a):
    """A soft pool under the car: the car's lower outline, column by column,
    filled down a little and blurred."""
    H, W = a.shape
    solid = a > 0.6
    cols = np.where(solid.any(0))[0]
    low = np.array([np.where(solid[:, x])[0].max() for x in cols])
    im = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(im)
    # The ground line: the straight hull under the wheels.
    lower = []
    for p in zip(cols.tolist(), low.tolist()):
        while len(lower) >= 2 and (lower[-1][0] - lower[-2][0]) * (p[1] - lower[-2][1]) - (lower[-1][1] - lower[-2][1]) * (p[0] - lower[-2][0]) >= 0:
            lower.pop()
        lower.append(p)
    d.polygon([(lower[0][0], lower[0][1] - 12)] + lower + [(lower[-1][0], lower[-1][1] - 12)], fill=255)
    near = np.asarray(im.filter(ImageFilter.GaussianBlur(9))).astype(np.float32) / 255
    wide = np.asarray(ImageChops.offset(im, 0, 10).filter(ImageFilter.GaussianBlur(34))).astype(np.float32) / 255
    return np.clip(near * 0.55 + wide * 0.55, 0, 0.92)

def under(rgb, a, back_rgb, back_a):
    """`rgb` over a back layer, straight alpha."""
    oa = a + back_a * (1 - a)
    o = (rgb * a[..., None] + back_rgb * (back_a * (1 - a))[..., None]) / np.maximum(oa, 0.004)[..., None]
    return o, oa

boxes = {}
for pack, view, flame in (("vip", "front", None), ("vip", "back", "raw_vip_back_flame.jpg"), ("starter", "front", None), ("starter", "back", None)):
    rgb, a = cut(pack, view, flame)
    car = cut(pack, view)[1] if flame else a
    ys, xs = np.where(a > 0.05)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    # (Without its shadow, for a card's little picture.)
    out(rgb, a, (int(x0) - 6, int(y0) - 6, int(x1) + 6, int(y1) + 6), f"{pack}_{view}_car.png", 512)
    sh = hull_shadow(car)
    R, A = under(rgb, a, np.zeros_like(rgb), sh)
    ys, xs = np.where(car > 0.5)
    foot = ys.max()
    pad = 70
    box = (max(0, int(xs.min()) - pad), int(ys.min()) - 10, min(1894, max(int(xs.max()) + pad, int(x1) + 6)), min(1080, int(foot) + 80))
    out(R, A, box, f"{pack}_{view}.png")
    print("  car's foot at", round((foot - box[1]) / (box[3] - box[1]), 3))

# The places without a car.
vip = Image.open(S / "vip_place.png").convert("RGB")
starter = Image.open(S / "starter_place.png").convert("RGB")
W, H = vip.size

def wet(im, x, y, w, ground, aspect):
    """The city from (x, y), `w` wide, with a wet roof from `ground` (a share
    of the picture's height) down: the view upside down in it, darker,
    smeared, behind a low wall."""
    h = int(w / aspect)
    top = im.crop((x, y, x + w, y + int(h * ground)))
    low = h - top.height
    m = top.transpose(Image.FLIP_TOP_BOTTOM)
    if m.height < low:
        m = m.resize((w, low))
    m = m.crop((0, 0, w, low))
    m = m.resize((w, max(1, low // 14)), Image.BOX).resize((w, low), Image.BICUBIC).filter(ImageFilter.GaussianBlur(w / 420))
    k = np.asarray(m).astype(np.float32)
    v = np.linspace(0.62, 0.34, low)[:, None, None]
    k = k * v + np.array([14, 17, 30]) * (1 - v) * 0.9
    o = Image.new("RGB", (w, h))
    o.paste(top, (0, 0))
    o.paste(Image.fromarray(np.clip(k, 0, 255).astype(np.uint8)), (0, top.height))
    # The wall: a dark band with a lit upper edge.
    wall = max(4, int(h * 0.045))
    d = ImageDraw.Draw(o)
    d.rectangle((0, top.height - wall, w, top.height + 2), fill=(24, 23, 32))
    d.rectangle((0, top.height - wall, w, top.height - wall + max(1, wall // 9)), fill=(150, 112, 66))
    return o

def masked(im, mask, name):
    im = im.resize(mask.size, Image.LANCZOS).convert("RGBA")
    im.putalpha(mask)
    im.save(OUT / name)

b_as, p_as = BANNER.width / BANNER.height, PANEL.width / PANEL.height
masked(wet(vip, 1150, 830, 3500, 0.7, b_as), BANNER, "vip_banner.png")
masked(wet(vip, 1300, 400, 3300, 0.56, p_as), PANEL, "vip_panel.png")
wet(vip, 1500, 480, 2300, 0.66, 1.45).resize((1024, 706), Image.LANCZOS).save(OUT / "vip_scene.png")
def sand(x, y, w, aspect):
    return starter.crop((x, y, x + w, y + int(w / aspect)))
masked(sand(900, 1480, 3700, b_as), BANNER, "starter_banner.png")
masked(sand(900, 760, 3300, p_as), PANEL, "starter_panel.png")
sand(1200, 1010, 2500, 1.45).resize((1024, 706), Image.LANCZOS).save(OUT / "starter_scene.png")

# The showrooms' backdrops: a band 4 : 1 standing on the ground, in four
# uploads, and the plain sky over it in one small one.
#   level   the painting's horizon and how far under it the ground is, metres
SPAN = 26 * np.radians(100)
for name, im, horizon, level in (("vip", vip, 0.497, 2.0), ("starter", starter, 0.51, 5.9)):
    px = W / SPAN
    foot = int(horizon * H + level * px)
    top = foot - W // 4
    band = im.crop((0, top, W, foot)).resize((4096, 1024), Image.LANCZOS)
    if name == "vip":
        # Night, but not black: two grades darken it again in the game.
        k = np.asarray(band).astype(np.float32) / 255
        k = np.clip(k ** 0.86, 0, 1)
        band = Image.fromarray((k * 255).astype(np.uint8))
    for i in range(4):
        band.crop((i * 1024, 0, i * 1024 + 1024, 1024)).save(OUT / f"{name}_far_{i + 1}.png")
    sky = im.crop((0, 0, W, top)).filter(ImageFilter.GaussianBlur(3)).resize((1024, max(64, round(1024 * top / W))), Image.LANCZOS)
    if name == "vip":
        k = np.clip((np.asarray(sky).astype(np.float32) / 255) ** 0.86, 0, 1)
        sky = Image.fromarray((k * 255).astype(np.uint8))
    sky.save(OUT / f"{name}_sky.png")
    c = np.asarray(sky)[:6].reshape(-1, 3).mean(0).round()
    print(name, "band", top, foot, "sky", sky.size, "sky m", round(top / px, 2), "top colour", c)

# The names, drawn: a face with a lit bevel, and its plain shape for the
# sheets behind it.
FACE = {"vip": ("VIP", (255, 232, 176), (214, 158, 78), (255, 214, 130)), "starter": ("STARTER", (255, 246, 232), (255, 214, 176), (255, 236, 208))}
for name, (text, hi, mid, foot) in FACE.items():
    f = next(g for g in (ImageFont.truetype(FONT[0], 900, index=i) for i in range(14)) if g.getname()[1] == FONT[1])
    x0, y0, x1, y1 = f.getbbox(text)
    m = Image.new("L", (x1 - x0 + 40, y1 - y0 + 40), 0)
    ImageDraw.Draw(m).text((20 - x0, 20 - y0), text, font=f, fill=255)
    k = 1024 / m.width
    n = np.asarray(m).astype(np.float32) / 255
    v = np.linspace(0, 1, m.height)[:, None, None]
    hi, mid, foot = (np.array(c, np.float32) for c in (hi, mid, foot))
    col = np.where(v < 0.5, hi + (mid - hi) * (v / 0.5), mid + (foot - mid) * ((v - 0.5) / 0.5))
    col = np.repeat(col, m.width, 1)
    # The bevel: lit where its edge faces up and left.
    soft = np.asarray(m.filter(ImageFilter.GaussianBlur(9))).astype(np.float32) / 255
    gy, gx = np.gradient(soft)
    lit = np.clip((gy + gx * 0.6) * 26, -1, 1)[..., None]
    col = np.where(lit > 0, col + (255 - col) * lit * 0.75, col * (1 + lit * 0.45))
    im = Image.fromarray(np.concatenate([np.clip(col, 0, 255), n[..., None] * 255], 2).astype(np.uint8), "RGBA")
    white = Image.new("RGBA", m.size, (255, 255, 255, 0)); white.putalpha(m)
    size = (1024, round(m.height * k))
    im.resize(size, Image.LANCZOS).save(OUT / f"{name}_word.png")
    white.resize(size, Image.LANCZOS).save(OUT / f"{name}_shape.png")
    print(name, "word", size, "capital's share", round((y1 - y0) / m.height, 3))
