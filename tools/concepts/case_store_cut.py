#!/usr/bin/env python3
"""The daily case on the store's TODAY, as layers drawn for the size they are
shown at (2026-12-25; the owner: "it looks really bad an pixelated now ...
polish and refine it comepletely"). Until then the 512 px picture was cut in
the game into 130 upright strips, turned, and shrunk with no mipmaps.

Off the painted toolbox (store5/toolbox_ajar.png, 1200 x 896) and the shut one
(today/toolbox.png): BASE (the body, and the gold inside behind it), LID (alone,
to turn on its hinge), BLOOM (the light out of the gap, over both) and SHUT.
Two sheets, 2 x 2 cells each: `small` for a box up to 300 wide, `large` above.
Run from the repo root; writes assets/generated/ui/case_store/.
"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ndi

UI = "assets/generated/ui/"
OUT = UI + "case_store/"
# The part of the picture a cell holds: the box and room round it for the
# bloom and for clean edges (source pixels).
VIEW = (84, 10, 1116, 892)
SHEETS = {"small": 320, "large": 508}  # a cell's width
GAP = 4  # clear pixels round each cell
SS = 4

# Along the seam, source pixels: the lid's lower edge and the body's upper one.
LID = [(60, 314), (153, 331.5), (437.5, 384.5), (438.5, 390), (456, 393.5), (457, 404), (485, 406.5), (497, 399), (525, 404.5), (531, 401), (560, 407.5), (883.5, 467.5), (960, 428), (1071, 379.5), (1084, 371), (1130, 350)]
BODY = [(60, 330), (138, 341.5), (437, 399.5), (533, 418), (680, 445), (877, 485), (882, 484.5), (960, 440), (1043, 394), (1075, 379), (1084, 377), (1130, 356)]
HINGE = (1078, 377)
OPEN = 3.4  # the most the lid turns, degrees (CaseLid.OPEN)


def load(path):
    a = np.asarray(Image.open(path).convert("RGBA")).astype(np.float32) / 255
    return a[..., :3].copy(), a[..., 3].copy()


def clean(rgb, al, bite, smooth=1.6):
    """The cut-out's own edge: bitten in, smoothed, its colours from inside
    (the background showed through as a pale fringe)."""
    solid = ndi.binary_fill_holes(al > 0.5) & (al > 0.5)
    lab, n = ndi.label(solid)
    if n > 1:
        solid = lab == 1 + np.argmax(ndi.sum(solid, lab, range(1, n + 1)))
    d = ndi.distance_transform_edt(solid) - ndi.distance_transform_edt(~solid)
    d = ndi.gaussian_filter(d, smooth)
    out = np.clip((d - bite) / 1.6 + 0.5, 0, 1)
    core = d > bite + 2.5
    ij = ndi.distance_transform_edt(~core, return_distances=False, return_indices=True)
    bled = rgb[ij[0], ij[1]]
    return np.where(core[..., None], rgb, bled), out


def poly(size, pts, soft=0.7):
    w, h = size
    m = Image.new("L", (w * SS, h * SS), 0)
    ImageDraw.Draw(m).polygon([(x * SS, y * SS) for x, y in pts], fill=255)
    m = m.resize((w, h), Image.BOX)
    return ndi.gaussian_filter(np.asarray(m).astype(np.float32) / 255, soft)


def over(rgb, al, rgb2, al2):
    a = al2 + al * (1 - al2)
    c = (rgb2 * al2[..., None] + rgb * (al * (1 - al2))[..., None]) / np.maximum(a, 1e-5)[..., None]
    return c, a


def turn(p, deg):
    t = np.radians(deg)
    x, y = p[0] - HINGE[0], p[1] - HINGE[1]
    return (HINGE[0] + x * np.cos(t) - y * np.sin(t), HINGE[1] + x * np.sin(t) + y * np.cos(t))


def at(edge, x):
    return np.interp(x, [p[0] for p in edge], [p[1] for p in edge])


def layers():
    rgb, al = load(UI + "store5/toolbox_ajar.png")
    h, w = al.shape
    size = (w, h)
    rgb, al = clean(rgb, al, 1.2)
    body_m = poly(size, BODY + [(1130, 890), (60, 890)])
    lid_m = poly(size, [(p[0], p[1] - 1.0) for p in LID] + [(1130, 0), (60, 0)])
    lid = (rgb, al * lid_m)

    # The gold inside: a wall lit from below, dark at both ends; from the
    # body's edge up to a little over the lid's edge at its most open.
    xs = np.arange(w)
    yy = np.arange(h)[:, None].astype(np.float32)
    foot = at(BODY, xs)
    lift = np.maximum(0, HINGE[0] - xs) * np.sin(np.radians(OPEN))
    top = at([p for p in LID if not 437 < p[0] < 532], xs) - lift
    k = np.clip((foot - yy) / np.maximum(foot - top, 1), 0, 1)
    mid = np.exp(-(((xs - 640) / 235.0) ** 2))
    ends = np.clip((xs - 150) / 110, 0, 1) * np.clip((1068 - xs) / 150, 0, 1)
    lit = (0.2 + 0.8 * mid) * (0.35 + 0.65 * ends)
    lit = lit[None] * (1 - 0.62 * k ** 0.8)
    ramp_x = [0, 0.25, 0.5, 0.75, 1]
    ramp = np.array([(38, 15, 11), (110, 56, 18), (196, 118, 34), (248, 186, 78), (255, 232, 158)]) / 255
    gold = np.stack([np.interp(lit, ramp_x, ramp[:, c]) for c in range(3)], -1).astype(np.float32)
    # (Its left end closes with the box's wall: from the body's corner to the
    # lid's as it stands open.)
    lids = [turn(p, OPEN) for p in LID if 150 <= p[0] <= 1084 and not 437 < p[0] < 532]
    inside = poly(size, [(141, 344)] + [(x, y - 9) for x, y in lids] + [(1078, 384)] + [(x, y + 5) for x, y in reversed(BODY) if 141 < x < 1078])
    base = over(gold, inside, rgb, al * body_m)

    # The light out of the gap: the gap's own shape, blurred wide and close.
    gap = poly(size, [(x, y - 14) for x, y in LID if 150 < x < 1070] + [(x, y) for x, y in reversed(BODY) if 150 < x < 1070])
    gap = gap * (mid * 0.85 + 0.15)[None]
    bloom = 0.42 * ndi.gaussian_filter(gap, 6) + 1.15 * ndi.gaussian_filter(gap, 40)
    bloom = np.clip(bloom, 0, 0.8)
    heat = np.clip(bloom / 0.7, 0, 1)[..., None]
    glow = np.array([255, 150, 52]) / 255 * (1 - heat) + np.array([255, 226, 150]) / 255 * heat

    # The shut one, its body on the other's (StoreShelf's STAGE.frames).
    srgb, sal = load(UI + "today/toolbox.png")
    srgb, sal = clean(srgb, sal, 3.0, 3.4)
    return {"base": base, "lid": lid, "bloom": (glow.astype(np.float32), bloom)}, (srgb, sal)


def shrink(rgb, al, box, to):
    """Premultiplied, Lanczos: no dark or pale edge."""
    pre = np.concatenate([rgb * al[..., None], al[..., None]], -1).astype(np.float32)
    ch = [np.asarray(Image.fromarray(pre[..., c]).resize(to, Image.LANCZOS, box=box)) for c in range(4)]
    a = np.clip(ch[3], 0, 1)
    c = np.clip(np.stack(ch[:3], -1) / np.maximum(a, 1e-3)[..., None], 0, 1)
    # Clear pixels take the nearest colour, or the edge darkens when drawn.
    ij = ndi.distance_transform_edt(a < 0.02, return_distances=False, return_indices=True)
    return c[ij[0], ij[1]], a


def crisp(c, amount=0.35):
    b = np.stack([ndi.gaussian_filter(c[..., i], 0.8) for i in range(3)], -1)
    return np.clip(c + (c - b) * amount, 0, 1)


if __name__ == "__main__":
    parts, (srgb, sal) = layers()
    ys, xs = np.where(sal > 0.5)
    sbox = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    vw, vh = VIEW[2] - VIEW[0], VIEW[3] - VIEW[1]
    for name, cw in SHEETS.items():
        ch = round(cw * vh / vw)
        sheet = np.zeros((2 * ch + 2 * GAP, 2 * cw + 2 * GAP, 4), np.float32)
        cells = {}
        for n, (c, a) in parts.items():
            c, a = shrink(c, a, VIEW, (cw, ch))
            cells[n] = (c if n == "bloom" else crisp(c), a)
        # The shut one lands on the open one's body: same left edge and foot.
        k = (sbox[2] - sbox[0]) / (1086 - 115)
        x0 = sbox[0] - (115 - VIEW[0]) * k
        y1 = sbox[3] + (VIEW[3] - 861) * k
        pad = 200
        prgb = np.pad(srgb, ((pad, pad), (pad, pad), (0, 0)), "edge")
        pal = np.pad(sal, pad)
        box = (x0 + pad, y1 - vh * k + pad, x0 + vw * k + pad, y1 + pad)
        c, a = shrink(prgb, pal, box, (cw, ch))
        cells["shut"] = (crisp(c), a)
        for i, n in enumerate(["base", "lid", "bloom", "shut"]):
            x, y = (i % 2) * (cw + 2 * GAP), (i // 2) * (ch + 2 * GAP)
            c, a = cells[n]
            sheet[y:y + ch, x:x + cw, :3] = c
            sheet[y:y + ch, x:x + cw, 3] = a
        Image.fromarray((sheet * 255 + 0.5).astype(np.uint8), "RGBA").save(f"{OUT}{name}.png")
        print(name, "sheet", sheet.shape[1::-1], "cell", (cw, ch), "step", (cw + 2 * GAP, ch + 2 * GAP))
    print("hinge share", (HINGE[0] - VIEW[0]) / vw, (HINGE[1] - VIEW[1]) / vh, "box in view", (115 - VIEW[0]) / vw, (41 - VIEW[1]) / vh, (1086 - VIEW[0]) / vw, (861 - VIEW[1]) / vh)
