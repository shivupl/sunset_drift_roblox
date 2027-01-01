#!/usr/bin/env python3
"""The Starter's pictures with the Kabris (2027-01-01, the owner: "the main image
for it should be an image, not a 3d render. and it should like just like the
corola lux looked in the image with the same light effects. remove a panel or 2
also or ... some cool effect to briefly show the panels gone"). From
packs8_jobs.json, in packs6_cut's shapes and by its grade, a layer each:

  full      the car whole, its lamps off
  lamps     only what its lamps add, over any of the others
  nose, open, wing, tail, bare   only what changes with those panels off (the
            front bumper; that and the bonnet; the front wing; the rear bumper;
            all), over `full`
  dust      the car under dust, over `full`
  behind, body       the picture without the body's top edge, and the body
            alone, which sinks over its wheels when it is moved down
  *_off     each panel alone, to be moved off the car; bumper_dark, the
            bumper's shadow where it stands on the road

    python3 tools/concepts/packs8_cut.py [banner] [panel] [card]   (none: all)

What the game has is the page's option 6a (the owner picked it: the panels float
off, hang and go back on), its lamps always on, so drawn in: `game` writes only
that, to final8/game, and prints what Make.art.packScene.starter needs:

  full_*, bare_*    the car whole, and what changes with its panels off
  parts             the four panels, one sheet for every cut
  tab               the small button of the showroom (as packs7_cut's)

    python3 tools/concepts/packs8_cut.py game
"""
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

game = "game" in sys.argv
want = [a for a in sys.argv[1:] if a != "game"]
sys.argv = [sys.argv[0], "nothing"]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import packs6_cut as last  # noqa: E402

S, OUT = last.last.P / "shots8", last.last.P / "final8"
OUT.mkdir(exist_ok=True)
K = 2  # worked at half the takes' size
# Where each shape sits on the take. The card asks for more sky and road than the
# take has, the banner for more sand: see `region`.
CUTS = {"banner": (-1700, 630, 7600), "panel": (360, 690, 5575), "card": (560, -420, 4800)}
CUTS = {n: at for n, at in CUTS.items() if n in (want or CUTS)}
# What of the take is the car, with some air: nothing in here is ever stretched.
# (2027-01-01, the owner: "what is going on with the proportions": the strips
# packs6_cut's region stretches reached into the car; its wheels were 1.7 times
# too tall on the card, its nose 1.75 times too long on the banner.)
SAFE = (960, 760, 4900, 2660)
# How far the body sinks when it is lowered, in the take's pixels.
DROP = 92
# The panels alone, in the take's pixels.
PANELS = {
    "bumper": [((1085, 1840), (1112, 1900), (1180, 1948), (1300, 1976), (1560, 1966), (1640, 1948), (2150, 1926), (2440, 1896), (2362, 2030), (2322, 2170), (2300, 2402), (2050, 2410), (1600, 2386), (1480, 2346), (1090, 2256), (1062, 2222), (1062, 2160), (1085, 2090), (1068, 1930)),
               ((1196, 1690), (1300, 1690), (1644, 1738), (1780, 1792), (1690, 1890), (1640, 1946), (1564, 1950), (1300, 1972), (1168, 1926), (1158, 1860))],
    "bonnet": [((1196, 1688), (1236, 1626), (1310, 1586), (1500, 1518), (1700, 1462), (1990, 1400), (2400, 1420), (2904, 1436), (2760, 1484), (2500, 1552), (2300, 1634), (2120, 1704), (1900, 1738), (1780, 1792), (1644, 1738), (1300, 1690))],
    "wing": [((2132, 1700), (2250, 1651), (2400, 1598), (2600, 1538), (2800, 1484), (2880, 1452), (2916, 1434), (2990, 1408), (3134, 1400), (3128, 1520), (3145, 1600), (3155, 1720), (3160, 1900), (3162, 2182), (2956, 2222), (2960, 2080), (2950, 2000), (2920, 1920), (2880, 1860), (2800, 1800), (2700, 1778), (2600, 1795), (2520, 1840), (2455, 1896), (2330, 1906), (2160, 1922), (2230, 1770), (2232, 1730), (2210, 1706))],
    "tail": [((4655, 1650), (4668, 1632), (4755, 1605), (4765, 1580), (4775, 1517), (4812, 1502), (4826, 1575), (4826, 1650), (4815, 1740), (4800, 1810), (4760, 1850), (4700, 1890), (4661, 1905), (4672, 1800), (4665, 1700))],
}
# The wheel openings: the body sinks over what is in them.
ARCHES = [((2300, 2660), (2300, 2402), (2322, 2170), (2362, 2030), (2400, 1960), (2455, 1896), (2520, 1840), (2600, 1795), (2700, 1778), (2800, 1800), (2880, 1860), (2920, 1920), (2950, 2000), (2960, 2080), (2956, 2222), (2945, 2290), (2915, 2325), (2915, 2660)),
          ((4230, 2400), (4262, 2020), (4290, 1950), (4330, 1850), (4360, 1770), (4400, 1700), (4450, 1638), (4500, 1603), (4550, 1598), (4600, 1615), (4640, 1650), (4665, 1700), (4672, 1800), (4661, 1905), (4661, 2400))]
# The sheet of panels: its size, how big the take's pixels are on it, and each
# panel's box on the take (w, h with some air) and its corner on the sheet.
SHEET, SCALE = (1024, 512), 0.28
BOXES = {"bumper": ((1040, 1670, 1420, 760), (4, 4)), "wing": ((2110, 1380, 1076, 864), (410, 4)),
         "bonnet": ((1170, 1380, 1760, 440), (4, 260)), "tail": ((4630, 1480, 220, 450), (720, 4))}
# The button: x, y and width on the take; the dark its name stands on, across.
TAB, TAB_SHADE = (-900, 900, 4700), ((0, 0.16, 0.36, 0.56, 1), (0.2, 0.3, 0.62, 1, 1))
# Outlines on the take, in shares of its width and height.
CAR = ((.19, .70), (.212, .545), (.37, .45), (.485, .33), (.61, .305), (.75, .32), (.86, .41), (.88, .5), (.875, .62), (.845, .725), (.77, .72), (.53, .85), (.43, .84), (.40, .79), (.27, .775))
last.CAR = tuple((x * 5504 / K, y * 3072 / K) for x, y in CAR)
PLATE = (.205, .655, .252, .73)

def fill(free, need):
    """Where each of `need` pixels, counted from the car outwards, is read in the
    `free` ones the take has there: one to one beside the car, drawn out more and
    more toward the edge, so no line shows where it starts."""
    u = np.arange(need, dtype=np.float32)
    if need <= free:
        return u
    r = free / need
    low = 0.7 * r
    q = (1 - low) / (r - low) - 1
    t = u / need
    return need * (low * t + (1 - low) * (1 - (1 - t) ** (q + 1)) / (q + 1))

def along(start, size, a, b, whole):
    """The take's pixel for each of the cut's, along one side."""
    at = np.arange(start, start + size, dtype=np.float32)
    lo, hi = fill(a, a - start), fill(whole - b, start + size - b)
    if start < a:
        at[:a - start] = (a - lo)[::-1]
    if start + size > b:
        at[b - start:] = b + hi
    return np.clip(at, 0, whole - 1)

def region(im, x, y, w, size, shown):
    a = np.asarray(im).astype(np.float32)
    x0, y0, x1, y1 = (v // K for v in SAFE)
    px, py = along(x, w, x0, x1, im.width), along(y, int(w / shown), y0, y1, im.height)
    def take(a, p, axis):
        i = np.minimum(p.astype(int), a.shape[axis] - 2)
        f = (p - i).reshape([-1 if k == axis else 1 for k in range(a.ndim)])
        return np.take(a, i, axis) * (1 - f) + np.take(a, i + 1, axis) * f
    a = take(take(a, py, 0), px, 1)
    return Image.fromarray(np.clip(a + 0.5, 0, 255).astype(np.uint8)).resize(size, Image.LANCZOS)

def load(n):
    im = Image.open(S / f"kabris_{n}.png").convert("RGB")
    return im.resize((im.width // K, im.height // K), Image.BOX)

def small(im):
    return np.asarray(im.resize((im.width // 4, im.height // 4), Image.BOX).filter(ImageFilter.GaussianBlur(2))).astype(np.float32) / 255

def ramp(k, a, b):
    t = np.clip((k - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

def up(a, size, blur=2):
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(blur)).resize(size, Image.BICUBIC)

def poly(shapes, size, k):
    m = Image.new("L", size, 0)
    for pts in shapes:
        ImageDraw.Draw(m).polygon([(x / k, y / k) for x, y in pts], fill=255)
    return m

if __name__ == "__main__":
    names = ("a", "on", "nose", "bare", "side", "dust", "empty")
    with ThreadPoolExecutor(6) as ex:
        takes = dict(zip(names, ex.map(load, names)))
    base = takes["a"]
    low = {n: small(i) for n, i in takes.items()}
    H, W = low["a"].shape[:2]
    yy, xx = np.mgrid[0:H, 0:W] / np.array([H, W])[:, None, None]
    near = (xx > .17) & (xx < .9) & (yy > .3) & (yy < .9)
    # The car, cut out by cutout.m from the take; its aerial drawn by hand.
    car = Image.open(S / "kabris_a_cut.png").split()[3].resize(base.size, Image.BOX)
    ImageDraw.Draw(car).line([(3752 / K, 968 / K), (3862 / K, 796 / K)], fill=255, width=9)
    far = small(car) < .02
    # Two takes came back a little purple: put to the whole one's colours by what
    # did not change.
    for n, still in (("bare", (xx > .45) & (yy > .05) & (yy < .9)), ("dust", far & (yy > .05) & (yy < .9)), ("empty", far & (yy > .05) & (yy < .6))):
        k = np.asarray(takes[n]).astype(np.float32) / 255
        fit = [np.polyfit(low[n][..., c][still], low["a"][..., c][still], 1) for c in range(3)]
        k = np.stack([k[..., c] * fit[c][0] + fit[c][1] for c in range(3)], 2)
        takes[n] = Image.fromarray((np.clip(k, 0, 1) * 255).astype(np.uint8))
    # (Of the bonnet's only the engine bay is used, over the nose's.)
    bay = poly(PANELS["bonnet"], (W, H), K * 4).filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.GaussianBlur(2))
    takes["open"] = Image.composite(takes["bare"], takes["nose"], bay.resize(base.size, Image.BICUBIC))
    low["open"] = small(takes["open"])
    masks = {}
    for n in ("nose", "open", "side"):
        m = (np.abs(low[n] - low["a"]).max(2) > .05) & near & ((xx < .56) | (n == "side"))
        m = Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(21)).filter(ImageFilter.MinFilter(7))
        masks[n] = np.asarray(m.filter(ImageFilter.GaussianBlur(3))).astype(np.float32) / 255
    side = masks.pop("side")
    for n in ("wing", "tail"):
        at = poly(PANELS[n] + (ARCHES[:1] if n == "wing" else []), (W, H), K * 4).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(2))
        masks[n] = side * np.asarray(at) / 255
    takes["wing"] = takes["tail"] = takes["side"]
    off = np.maximum(masks["nose"], masks["open"])
    lamp = ramp((low["on"] - low["a"]).max(2), .03, .12)
    x0, y0, x1, y1 = PLATE
    plate = (xx > x0) & (xx < x1) & (yy > y0) & (yy < y1)
    lamp[plate] = 0
    lamp *= np.where(xx > .87, .5, 1) * np.where((yy < .36), 0, 1)
    # (Where a panel comes off its light is not laid: it is the panel's. The
    # headlights are left out of that.)
    head = ((xx > .29) & (xx < .41) & (yy > .54) & (yy < .645)) | (xx < .225) & (yy > .5) & (yy < .6)
    on_car = poly([[(x * W, y * H) for x, y in CAR]], (W, H), 1)
    lamp *= 1 - off * (np.asarray(on_car.filter(ImageFilter.GaussianBlur(3))) / 255) * ~head
    # The dust keeps the plate and the open window as they are.
    film = np.asarray(car.filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32) / 255
    keep = poly([((1150, 2000), (1385, 2040), (1385, 2250), (1150, 2200)), ((3140, 1420), (3230, 1180), (3420, 1040), (3700, 1010), (3790, 1420), (3500, 1450), (3200, 1490))], base.size, K)
    film = Image.fromarray((film * (1 - np.asarray(keep.filter(ImageFilter.GaussianBlur(3))) / 255.0) * 255).astype(np.uint8))
    # The body without what stands in its wheel openings, and the picture behind
    # it, for what is uncovered over it as it sinks.
    solid = np.asarray(car.filter(ImageFilter.MaxFilter(5))) > 40
    d = DROP // K + 8
    top = np.zeros_like(solid)
    top[1:] = solid[1:] & ~solid[:-1]
    changed = np.zeros_like(solid)
    for i in range(d):
        changed[i:] |= top[:solid.shape[0] - i]
    changed = Image.fromarray((changed * 255).astype(np.uint8))
    ImageDraw.Draw(changed).line([(3752 / K, 975 / K), (3875 / K, 775 / K)], fill=255, width=14)
    changed = changed.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(2))
    takes["behind"] = Image.composite(takes["empty"], base, changed)
    arches = poly(ARCHES, base.size, K).filter(ImageFilter.GaussianBlur(1))
    body = Image.fromarray((np.asarray(car).astype(np.float32) * (1 - np.asarray(arches) / 255.0)).astype(np.uint8))

    layers = {"full": (base, None), "behind": (takes["behind"], None), "body": (base, body), "dust": (takes["dust"], film),
              "lamps": (takes["on"], up(lamp, base.size, 3))}
    for n, m in masks.items():
        layers[n] = (takes[n], up(m, base.size, 1))
    for n, shapes in PANELS.items():
        layers[n + "_off"] = (base, poly(shapes, base.size, K).filter(ImageFilter.GaussianBlur(1.2)))
    # What the bumper lays under itself when it stands on the road.
    dark = poly([((1085, 2215), (1500, 2325), (2060, 2385), (2310, 2375), (2330, 2425), (2050, 2455), (1480, 2410), (1070, 2300))], base.size, K).filter(ImageFilter.GaussianBlur(14))
    layers["bumper_dark"] = (Image.new("RGB", base.size, (10, 5, 16)), dark)
    # All of them off at once.
    k = base
    for n in ("open", "wing", "tail"):
        k = Image.composite(takes[n], k, layers[n][1])
    layers["bare"] = (k, up(np.maximum.reduce(list(masks.values())), base.size, 1))
    # Loose layers move, so they are not cut to the store's slanted shape.
    loose = {"body", "bumper_dark"} | {n + "_off" for n in PANELS}
    ids = {id(i): i for i, _ in layers.values()}
    with ThreadPoolExecutor(4) as ex:
        graded = dict(zip(ids, ex.map(last.grade, ids.values())))
    if game:
        (OUT / "game").mkdir(exist_ok=True)
        on, glow = graded[id(takes["on"])], layers["lamps"][1]
        lit = {n: Image.composite(on, graded[id(layers[n][0])], glow) for n in ("full", "bare")}
        def whole(job):
            cut, n = job
            (x, y, w), shape = CUTS[cut], last.last.A[cut]
            o = region(lit[n], x // K, y // K, w // K, shape.size, last.SHOWN[cut]).convert("RGBA")
            a = np.asarray(shape).astype(np.float32)
            if n == "bare":
                a = a * np.asarray(region(layers[n][1], x // K, y // K, w // K, shape.size, last.SHOWN[cut])) / 255
            o.putalpha(Image.fromarray(a.astype(np.uint8)))
            o.save(OUT / "game" / f"{n}_{cut}.png")
        with ThreadPoolExecutor(6) as ex:
            list(ex.map(whole, [(c, n) for c in CUTS for n in lit]))
        sheet = Image.new("RGBA", SHEET)
        for n, ((x, y, w, h), at) in BOXES.items():
            o = lit["full"].convert("RGBA")
            o.putalpha(layers[n + "_off"][1])
            size = (round(w * SCALE), round(h * SCALE))
            sheet.paste(o.crop((x // K, y // K, (x + w) // K, (y + h) // K)).resize(size, Image.LANCZOS), at)
            print(f"{n} = {{ box = {{ {x}, {y}, {w}, {h} }}, at = Vector2.new{at}, size = Vector2.new{size} }},")
        sheet.save(OUT / "game" / "parts.png")
        mask = Image.open(last.last.P / "final7" / "tab_mask.png").split()[3]
        x, y, w = TAB
        k = np.asarray(region(lit["full"], x // K, y // K, w // K, mask.size, mask.width / mask.height)).astype(np.float32)
        show = np.interp(np.arange(mask.width) / mask.width, *TAB_SHADE)[None, :, None]
        o = Image.fromarray((k * show + np.array([26, 20, 35], np.float32) * (1 - show)).astype(np.uint8)).convert("RGBA")
        o.putalpha(mask)
        o.save(OUT / "game" / "tab.png")
        for cut, (x, y, w) in CUTS.items():
            print(f"{cut} = {{ {x}, {y}, {w}, {round(w / last.SHOWN[cut])} }},")
        sys.exit()
    def cutout(job):
        cut, n = job
        (x, y, w), shape = CUTS[cut], last.last.A[cut]
        seen = last.SHOWN[cut]
        im, m = layers[n]
        o = region(graded[id(im)], x // K, y // K, w // K, shape.size, seen).convert("RGBA")
        a = np.asarray(shape).astype(np.float32) * (n not in loose) + 255.0 * (n in loose)
        if m:
            a = a * np.asarray(region(m, x // K, y // K, w // K, shape.size, seen)) / 255
        o.putalpha(Image.fromarray(a.astype(np.uint8)))
        o.save(OUT / f"{n}_{cut}.png")
        return o
    with ThreadPoolExecutor(6) as ex:
        list(ex.map(cutout, [(c, n) for c in CUTS for n in layers]))
    for cut, (x, y, w) in CUTS.items():
        h = w / last.SHOWN[cut]
        print(cut, "drop", round(DROP / h, 4), "car", [round(v, 3) for v in ((1045 - x) / w, (937 - y) / h, (4845 - x) / w, (2611 - y) / h)])
