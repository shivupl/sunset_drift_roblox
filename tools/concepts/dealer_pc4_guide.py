#!/usr/bin/env python3
"""Finished-look paste-ups for the dealership PC concepts, round 4 (2026-12-16).

The owner, after round 3: "kind of do the exact same thing for the
dealership with the new varaints using it only as a layout guide but making
the design choices yourself. persist and itterate for visual perfection".
Round 3's seven bottoms (A Floor .. G Keys) are the layouts; here each is
drawn close to finished in the game's own parts, so the image model only
has to polish, not design:

- type: Avenir Next Condensed Heavy Italic, as the MY CARS concepts;
- the room: the game's bare capture, 78 px left, as round 3;
- the list: B Grid's three tabs and cream picked tile, three across, every
  car the game's own painted cut-out (assets/generated/ui/cars2, the MY
  CARS cards' pictures), so SONATTA has its own;
- buttons: B Grid's raised, slanted blocks with a darker lip (v1) or the
  MY CARS straight rounded ones (v2); BUY the only orange thing.

    python3 tools/concepts/dealer_pc4_guide.py base
        -> assets/generated/ui/dealer_pc4/guide/guide_base.png
    python3 tools/concepts/dealer_pc4_guide.py variants [names...]
        -> assets/generated/ui/dealer_pc4/guide/guide_<name>.png, drawn over
           the generated base (dealer_pc4_base.png)
    python3 tools/concepts/dealer_pc4_guide.py align <output.png>...
        -> resamples an output so the base's header, cash and list sit
           exactly where the base has them (the model renders some screens
           about 1 % larger), so the list stays put between images

Pillow only.
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from dealer_pc3_guide import room  # noqa: E402  (the bare room, moved left)

ROOT = Path(__file__).resolve().parents[2]
UI = ROOT / "assets/generated/ui"
OUT = UI / "dealer_pc4/guide"
BASE_OUT = UI / "dealer_pc4/dealer_pc4_base.png"
CUTS = UI / "cars2"
COIN = UI / "coin/coin_gold.png"
FONT = "/System/Library/Fonts/Avenir Next Condensed.ttc"
HEAVY_ITALIC, DEMI_ITALIC = 9, 3

W, H = 1376, 768
S = 3  # supersampling for shapes

CREAM = (249, 236, 214)
INK = (35, 25, 40)
GOLD = (226, 184, 110)
GOLD_DARK = (150, 104, 40)
CARD = (40, 30, 50)
CARD_LO = (56, 44, 68)
BAND = (26, 19, 33)
PANEL = (34, 26, 43)
EDGE = (84, 68, 96)
LIP = (16, 10, 22)
TAB_PICK = (236, 204, 150)
ORANGE_A = (255, 166, 74)
ORANGE_B = (242, 70, 84)
SEG_OFF = (66, 52, 78)
RAIL = (214, 172, 92)

# Dearest first: ShopConfig.cars prices, CarCatalog drives (none given = RWD).
CARS = [
    ("BATROL", "batrol", "AWD", "250,000"),
    ("KRUZER 300", "kruzer300", "AWD", "200,000"),
    ("LEKZAS", "lekzas", "RWD", "160,000"),
    ("KRUZER 80", "kruzer80", "AWD", "120,000"),
    ("TAHU", "tahu", "AWD", "90,000"),
    ("KROWN VIK FLEET", "krownvikfleet", "RWD", "60,000"),
    ("KROWN VIK", "krownvik", "RWD", "45,000"),
    ("KAMRI SE", "kamri12", "FWD", "35,000"),
    ("SONATTA", "sonatta", "FWD", "20,000"),
]

# The list: fixed in every image. The paste-up draws it at x 858..1362; the
# generated base (dealer_pc4_base.png) settled it at 867..1367 x 85..749,
# and every later piece (C's shorter list, the fix mask) is set from that.
GUIDE_PX = (858, 86, 1362, 748)
PX0, PY0, PX1, PY1 = 867, 85, 1367, 749
ROOM_R = PX0 - 28  # nothing in the room reaches past this


def font(size: int, face: int = HEAVY_ITALIC) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONT, size, index=face)


def tw(s: str, size: int, face: int = HEAVY_ITALIC) -> int:
    return font(size, face).getbbox(s)[2]


def text(img: Image.Image, xy, s: str, size: int, fill, anchor: str = "ls", face: int = HEAVY_ITALIC) -> None:
    ImageDraw.Draw(img).text(xy, s, font=font(size, face), fill=fill, anchor=anchor)


def mix(a, b, t: float):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def hgrad(size, left, right) -> Image.Image:
    g = Image.new("RGB", (size[0], 1))
    for x in range(size[0]):
        g.putpixel((x, 0), mix(left, right, x / max(1, size[0] - 1)))
    return g.resize(size)


def vgrad(size, top, bottom) -> Image.Image:
    g = Image.new("RGB", (1, size[1]))
    for y in range(size[1]):
        g.putpixel((0, y), mix(top, bottom, y / max(1, size[1] - 1)))
    return g.resize(size)


def _mask(w: int, h: int, r: int, slant: int, inset: int = 0) -> Image.Image:
    """A rounded rectangle w x h, its top pushed right by slant (a parallelogram), antialiased."""
    m = Image.new("L", ((w + slant) * S, h * S), 0)
    i = inset * S
    ImageDraw.Draw(m).rounded_rectangle((i, i, w * S - 1 - i, h * S - 1 - i), max(0, r - inset) * S, fill=255)
    if slant:
        m = m.transform(m.size, Image.AFFINE, (1, slant / h, -slant * S, 0, 1, 0), Image.BICUBIC)
    return m.resize((w + slant, h), Image.LANCZOS)


def shape(img: Image.Image, box, r: int, fill, slant: int = 0, outline=None, ow: int = 2,
          lip: int = 0, lipc=LIP, alpha: int = 255) -> None:
    """box is the shape's bottom-left x, top y, right x at the bottom, bottom y;
    with slant > 0 the top edge sits slant px to the right."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    m = _mask(w, h, r, slant)
    if alpha < 255:
        m = m.point(lambda v: v * alpha // 255)
    if lip:
        img.paste(lipc, (x0, y0 + lip), m)
    if isinstance(fill, Image.Image):
        layer = fill.resize(m.size)
    else:
        layer = Image.new("RGB", m.size, fill)
    img.paste(layer, (x0, y0), m)
    if outline:
        ring = ImageChops.subtract(_mask(w, h, r, slant), _mask(w, h, r, slant, ow))
        img.paste(outline, (x0, y0), ring)


_coin: Image.Image | None = None


def coin(img: Image.Image, cx: int, cy: int, d: int) -> None:
    global _coin
    if _coin is None:
        _coin = Image.open(COIN).convert("RGBA")
    c = _coin.resize((d, d), Image.LANCZOS)
    img.paste(c, (cx - d // 2, cy - d // 2), c)


def car(img: Image.Image, key: str, box, mirror: bool = False) -> None:
    """A painted cut-out fitted in box, centred, standing on its bottom."""
    x0, y0, x1, y1 = box
    im = Image.open(CUTS / f"{key}_cut.png").convert("RGBA")
    im = im.crop(im.split()[3].getbbox())
    if mirror:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    k = min((x1 - x0) / im.width, (y1 - y0) / im.height)
    im = im.resize((max(1, int(im.width * k)), max(1, int(im.height * k))), Image.LANCZOS)
    img.paste(im, ((x0 + x1) // 2 - im.width // 2, y1 - im.height), im)


# --- Header and list ---------------------------------------------------------

def header(img: Image.Image) -> None:
    text(img, (30, 58), "DEALERSHIP", 46, CREAM)
    shape(img, (26, 86, 118, 128), 8, CREAM, slant=8, lip=4, lipc=(170, 156, 140))
    text(img, (76, 108), "‹ BACK", 21, INK, "mm")
    # the cash pill: coin, then the sum
    shape(img, (1176, 18, 1360, 66), 24, (24, 17, 30), outline=EDGE, ow=1)
    coin(img, 1202, 42, 44)
    text(img, (1346, 52), "2,000,000", 27, CREAM, "rs")


def tile(img: Image.Image, box, name: str, key: str, drive: str, price: str, picked: bool) -> None:
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    band = 58 if h > 150 else 50
    if picked:
        shape(img, box, 12, vgrad((w, h), (252, 244, 230), (238, 224, 202)), lip=5, lipc=(168, 148, 120))
    else:
        shape(img, box, 12, vgrad((w, h), CARD_LO, CARD), lip=5, outline=(70, 56, 84), ow=1)
        shape(img, (x0, y1 - band, x1, y1), 12, BAND)
        ImageDraw.Draw(img).rectangle((x0 + 1, y1 - band, x1 - 2, y1 - band + 10), fill=BAND)
    text(img, (x1 - 10, y0 + 20), drive, 14, (120, 98, 70) if picked else (190, 178, 186), "rs", DEMI_ITALIC)
    car(img, key, (x0 + 10, y0 + 22, x1 - 10, y1 - band - 4))
    short = h <= 150
    size = 18 if short else 20
    while tw(name, size) > w - 20:
        size -= 1
    ps = 15 if short else 17
    text(img, (x0 + 11, y1 - band + (22 if short else 25)), name, size, INK if picked else CREAM)
    text(img, (x0 + 11, y1 - (8 if short else 11)), price, ps, GOLD_DARK if picked else GOLD)
    coin(img, x0 + 11 + tw(price, ps) + 11, y1 - (13 if short else 17), 14 if short else 15)


def panel(img: Image.Image, top: int = PY0, bottom: int = PY1, tile_h: int = 188, rows: int = 3) -> None:
    shape(img, (PX0, top, PX1, bottom), 16, PANEL, outline=EDGE, ow=1, alpha=242)
    tab_w = (PX1 - PX0 - 32 - 16) // 3
    for i, word in enumerate(["ALL", "SEDAN", "SUV"]):
        x = PX0 + 16 + i * (tab_w + 8)
        on = i == 0
        shape(img, (x, top + 14, x + tab_w, top + 50), 9, TAB_PICK if on else BAND, lip=3,
              lipc=(160, 132, 90) if on else LIP)
        text(img, (x + tab_w // 2, top + 33), word, 19, INK if on else CREAM, "mm")
    gap = 9
    cw = (PX1 - PX0 - 32 - 2 * gap) // 3
    y = top + 64
    for n, (name, key, drive, price) in enumerate(CARS[: rows * 3]):
        col, row = n % 3, n // 3
        x = PX0 + 16 + col * (cw + gap)
        ty = y + row * (tile_h + 11)
        tile(img, (x, ty, x + cw, ty + tile_h), name, key, drive, price, n == 0)


def base() -> Path:
    global PX0, PY0, PX1, PY1
    PX0, PY0, PX1, PY1 = GUIDE_PX
    img = room().convert("RGB")
    header(img)
    panel(img)
    OUT.mkdir(parents=True, exist_ok=True)
    out = OUT / "guide_base.png"
    img.save(out)
    return out


# --- Bottom parts ------------------------------------------------------------

def button(img: Image.Image, box, kind: str, label: str, size: int = 24, slant: int = 12,
           r: int = 9, sub: str = "") -> None:
    """kind: buy (the sunset gradient), cream, dark (raised dusk), ghost (dusk with a cream ring)."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    if kind == "buy":
        shape(img, box, r, hgrad((w + slant, h), ORANGE_A, ORANGE_B), slant=slant, lip=6, lipc=(150, 40, 62))
        ink = CREAM
    elif kind == "cream":
        shape(img, box, r, vgrad((w + slant, h), (252, 246, 236), (236, 224, 206)), slant=slant, lip=6, lipc=(168, 150, 128))
        ink = INK
    elif kind == "ghost":
        shape(img, box, r, BAND, slant=slant, outline=CREAM, ow=2)
        ink = CREAM
    else:
        shape(img, box, r, vgrad((w + slant, h), (48, 37, 60), (36, 27, 46)), slant=slant, lip=6, outline=EDGE, ow=1)
        ink = CREAM
    cx = x0 + (w + slant) // 2
    if sub:
        text(img, (cx, y0 + h * 0.40), label, size, ink, "mm")
        sw = tw(sub, int(size * 0.7))
        text(img, (cx - 9, y0 + h * 0.74), sub, int(size * 0.7), ink, "mm")
        coin(img, cx - 9 + sw // 2 + 13, int(y0 + h * 0.74), int(size * 0.62))
    else:
        text(img, (cx, (y0 + y1) // 2), label, size, ink, "mm")


def chip(img: Image.Image, x: int, y: int, s: str, size: int = 17, h: int = 30) -> int:
    w = tw(s, size) + 22
    shape(img, (x, y, x + w, y + h), 8, BAND, outline=EDGE, ow=1)
    text(img, (x + w // 2, y + h // 2), s, size, CREAM, "mm")
    return x + w


def chips(img: Image.Image, x: int, y: int, size: int = 17, h: int = 30, gap: int = 8) -> int:
    x = chip(img, x, y, "AWD", size, h)
    return chip(img, x + gap, y, "SUV", size, h)


def segments(img: Image.Image, x: int, y: int, w: int = 13, h: int = 8, gap: int = 3) -> int:
    for i in range(10):
        c = mix(ORANGE_A, ORANGE_B, i / 9) if i < 7 else SEG_OFF
        shape(img, (x + i * (w + gap), y, x + i * (w + gap) + w, y + h), 2, c)
    return x + 10 * (w + gap) - gap


def stat(img: Image.Image, x: int, y: int, word: str, size: int = 18, seg_w: int = 13) -> int:
    """The word over the left of a segment row, its gold 7 at the row's right end, all on one top line."""
    end = x + 10 * (seg_w + 3) - 3
    text(img, (x, y + size), word, size, CREAM)
    text(img, (end, y + size + 3), "7", size + 8, GOLD, "rs")
    return segments(img, x, y + size + 9, seg_w)


def fade(img: Image.Image, y0: int, x1: int, strength: int = 215) -> None:
    """A soft dark rise from the screen's foot, gone before the list: a gradient, no edge."""
    a = Image.new("L", (1, H - y0))
    for y in range(H - y0):
        a.putpixel((0, y), int(strength * (y / (H - y0)) ** 1.5))
    a = a.resize((x1, H - y0))
    hx = Image.new("L", (x1, 1))
    for x in range(x1):
        hx.putpixel((x, 0), 255 if x < x1 - 200 else int(255 * (x1 - x) / 200))
    a = ImageChops.multiply(a, hx.resize((x1, H - y0)))
    img.paste((14, 9, 20), (0, y0, x1, H), a)


def gauge(img: Image.Image, cx: int, cy: int, r: int, word: str, face: bool = True, sweep: int = 270) -> None:
    big = Image.new("RGBA", (r * 2 * S, r * 2 * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    R = r * S
    if face:
        d.ellipse((0, 0, 2 * R - 1, 2 * R - 1), fill=(26, 19, 33, 236), outline=EDGE + (255,), width=2 * S)
    start = 90 + (360 - sweep) / 2
    span = sweep / 10
    for i in range(10):
        c = mix(ORANGE_A, ORANGE_B, i / 9) if i < 7 else SEG_OFF
        a0 = start + i * span + 2.2
        a1 = start + (i + 1) * span - 2.2
        rr = R - 9 * S
        d.arc((R - rr, R - rr, R + rr, R + rr), a0, a1, fill=c + (255,), width=10 * S)
    big = big.resize((2 * r, 2 * r), Image.LANCZOS)
    img.paste(big, (cx - r, cy - r), big)
    text(img, (cx, cy + 2), "7", int(r * 0.62), GOLD, "mm")
    if sweep >= 250:
        text(img, (cx, cy + r - 16), word, 15, CREAM, "mm")
    else:
        text(img, (cx, cy + 30), word, 15, CREAM, "mm")


# --- The seven layouts, two looks each where it helps --------------------------

def a1_floor(img):
    """A Floor v1: the name huge on the floor over a fade, bare stats, slanted buttons standing free."""
    fade(img, 520, PX0 - 6)
    text(img, (34, 672), "BATROL", 112, CREAM)
    chips(img, 40, 694)
    stat(img, 170, 692, "TOP SPEED", 16, 9)
    stat(img, 306, 692, "DRIFT", 16, 9)
    button(img, (446, 680, 558, 734), "dark", "TEST DRIVE", 18)
    button(img, (568, 680, 686, 734), "cream", "RENT 12,500", 18)
    button(img, (696, 648, ROOM_R - 14, 734), "buy", "BUY", 30, sub="250,000")


def a2_floor(img):
    """A Floor v2: the same places; big gold stat numbers, straight MY CARS buttons, BUY wide."""
    fade(img, 520, PX0 - 6)
    text(img, (34, 664), "BATROL", 104, CREAM)
    chips(img, 40, 688)
    for i, word in enumerate(["TOP SPEED", "DRIFT"]):
        x = 184 + i * 134
        text(img, (x, 728), "7", 46, GOLD)
        text(img, (x + 30, 708), word, 15, CREAM)
        segments(img, x + 30, 716, 8, 7, 2)
    button(img, (474, 616, 650, 662), "ghost", "TEST DRIVE", 20, slant=0, r=12)
    button(img, (662, 616, ROOM_R, 662), "cream", "RENT 12,500", 20, slant=0, r=12)
    button(img, (474, 676, ROOM_R, 740), "buy", "BUY 250,000", 32, slant=0, r=14)


def b1_gauges(img):
    """B Gauges v1: two round dials between the name and a stacked cluster."""
    text(img, (36, 664), "BATROL", 64, CREAM)
    chips(img, 40, 684)
    gauge(img, 322, 668, 58, "TOP SPEED")
    gauge(img, 452, 668, 58, "DRIFT")
    button(img, (536, 606, 670, 650), "dark", "TEST DRIVE", 18, slant=9)
    button(img, (680, 606, ROOM_R - 9, 650), "cream", "RENT 12,500", 18, slant=9)
    button(img, (536, 664, ROOM_R - 9, 732), "buy", "BUY 250,000", 31, slant=9)


def b2_gauges(img):
    """B Gauges v2: open half-dials standing bare on the floor, straight buttons."""
    text(img, (36, 664), "BATROL", 64, CREAM)
    chips(img, 40, 684)
    gauge(img, 322, 690, 58, "TOP SPEED", face=False, sweep=180)
    gauge(img, 452, 690, 58, "DRIFT", face=False, sweep=180)
    button(img, (540, 606, 682, 650), "ghost", "TEST DRIVE", 18, slant=0, r=11)
    button(img, (692, 606, ROOM_R, 650), "cream", "RENT 12,500", 18, slant=0, r=11)
    button(img, (540, 664, ROOM_R, 732), "buy", "BUY 250,000", 31, slant=0, r=14)


def _column_panel(img):
    """The list shortened to sit over the buttons, all nine tiles still in view (shorter tiles)."""
    under = room().convert("RGB")
    img.paste(under.crop((PX0 - 10, PY0 - 4, W, H)), (PX0 - 10, PY0 - 4))
    panel(img, PY0, 620, tile_h=146)


def c1_column(img):
    """C Column v1: TEST DRIVE and RENT over a full-width BUY under the list; name and stats bare at the left."""
    _column_panel(img)
    button(img, (PX0, 634, PX0 + 244, 680), "dark", "TEST DRIVE", 21, slant=10)
    button(img, (PX0 + 254, 634, PX1 - 10, 680), "cream", "RENT 12,500", 21, slant=10)
    button(img, (PX0, 692, PX1 - 10, 746), "buy", "BUY 250,000", 32, slant=10)
    text(img, (34, 676), "BATROL", 104, CREAM)
    chips(img, 392, 640)
    stat(img, 40, 694, "TOP SPEED", 18, 14)
    stat(img, 250, 694, "DRIFT", 18, 14)


def c2_column(img):
    """C Column v2: BUY first and biggest straight under the list, price on its own line; the other two under it."""
    _column_panel(img)
    button(img, (PX0, 630, PX1, 692), "buy", "BUY", 30, slant=0, r=14, sub="250,000")
    button(img, (PX0, 702, PX0 + 245, 748), "ghost", "TEST DRIVE", 20, slant=0, r=11)
    button(img, (PX0 + 255, 702, PX1, 748), "cream", "RENT 12,500", 20, slant=0, r=11)
    text(img, (34, 676), "BATROL", 104, CREAM)
    chips(img, 392, 640)
    stat(img, 40, 694, "TOP SPEED", 18, 14)
    stat(img, 250, 694, "DRIFT", 18, 14)


def _drum(img, face_h: int = 46):
    """The turntable as a low drum: a dark face under its gold rim."""
    cx, cy, rx, ry = 436, 460, 288, 46  # the platform's outer ring in the base
    top = img.copy()
    big = Image.new("RGBA", (W * 1, H * 1), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    d.rectangle((cx - rx, cy, cx + rx, cy + face_h), fill=(20, 15, 25, 255))
    d.ellipse((cx - rx, cy + face_h - ry, cx + rx, cy + face_h + ry), fill=(20, 15, 25, 255))
    img.paste(big.convert("RGB"), (0, 0), big)
    # the platform's top (its whole ring, front half too) stays over the face
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).ellipse((cx - rx - 2, cy - ry - 2, cx + rx + 2, cy + ry + 4), fill=255)
    img.paste(top, (0, 0), m)
    d = ImageDraw.Draw(img)
    d.arc((cx - rx, cy + face_h - ry, cx + rx, cy + face_h + ry), 0, 180, fill=(120, 92, 46), width=2)
    return cx, cy + ry, cy + ry + face_h


def d1_plinth(img):
    """D Plinth v1: a dark plaque with a gold top edge set in the drum's front; the rest centred under the car."""
    cx, top, bottom = _drum(img)
    shape(img, (cx - 150, top - 6, cx + 150, top + 42), 6, BAND, outline=(214, 168, 70), ow=1)
    ImageDraw.Draw(img).line((cx - 144, top - 5, cx + 144, top - 5), fill=(226, 184, 110), width=2)
    text(img, (cx - 132, top + 32), "BATROL", 34, CREAM)
    chip(img, cx + 18, top + 4, "AWD", 15, 26)
    chip(img, cx + 80, top + 4, "SUV", 15, 26)
    stat(img, cx - 246, 588, "TOP SPEED", 18, 14)
    stat(img, cx + 24, 588, "DRIFT", 18, 14)
    x = cx - 260
    button(img, (x, 670, x + 140, 728), "dark", "TEST DRIVE", 21)
    button(img, (x + 152, 670, x + 300, 728), "cream", "RENT 12,500", 21)
    button(img, (x + 312, 656, x + 508, 728), "buy", "BUY 250,000", 29)


def d2_plinth(img):
    """D Plinth v2: no plaque: the name in gold letters on the drum's face itself, chips beside it; straight buttons."""
    cx, top, bottom = _drum(img, 56)
    text(img, (cx - 40, top + 44), "BATROL", 44, GOLD, "ms")
    chip(img, cx + 54, top + 12, "AWD", 15, 26)
    chip(img, cx + 116, top + 12, "SUV", 15, 26)
    stat(img, cx - 246, 600, "TOP SPEED", 18, 14)
    stat(img, cx + 24, 600, "DRIFT", 18, 14)
    x = cx - 262
    button(img, (x, 676, x + 150, 724), "ghost", "TEST DRIVE", 21, slant=0, r=12)
    button(img, (x + 162, 676, x + 312, 724), "cream", "RENT 12,500", 21, slant=0, r=12)
    button(img, (x + 324, 666, x + 524, 734), "buy", "BUY 250,000", 30, slant=0, r=14)


def _stand(img, board_fill, ink, price_ink, edge):
    x0, x1, y0, y1 = 690, 836, 312, 566
    d = ImageDraw.Draw(img)
    pole = (762, y1, 768, 640)
    d.rectangle(pole, fill=(196, 156, 80))
    d.ellipse((728, 632, 802, 650), fill=(150, 116, 56))
    shape(img, (x0, y0, x1, y1), 12, board_fill, outline=edge, ow=2, lip=5,
          lipc=(150, 128, 100) if board_fill != BAND else LIP)
    text(img, (x0 + 13, y0 + 44), "BATROL", 38, ink)
    if board_fill == BAND:
        chip(img, x0 + 13, y0 + 58, "AWD", 15, 26)
        chip(img, x0 + 74, y0 + 58, "SUV", 15, 26)
    else:
        text(img, (x0 + 14, y0 + 78), "AWD  ·  SUV", 17, ink)
    for i, word in enumerate(["TOP SPEED", "DRIFT"]):
        y = y0 + 98 + i * 50
        text(img, (x0 + 13, y + 16), word, 16, ink)
        text(img, (x1 - 13, y + 18), "7", 22, price_ink, "rs")
        segments(img, x0 + 13, y + 24, 9, 7, 3)
    d.line((x0 + 13, y1 - 54, x1 - 13, y1 - 54), fill=edge, width=1)
    text(img, (x0 + 13, y1 - 18), "250,000", 28, price_ink)
    coin(img, x0 + 13 + tw("250,000", 28) + 16, y1 - 28, 22)


def e1_stand(img):
    """E Stand v1: a dusk spec board on a gold pole beside the car; the buttons bare under it."""
    _stand(img, BAND, CREAM, GOLD, (214, 168, 70))
    button(img, (150, 670, 290, 728), "dark", "TEST DRIVE", 21)
    button(img, (302, 670, 450, 728), "cream", "RENT 12,500", 21)
    button(img, (462, 656, 662, 728), "buy", "BUY 250,000", 29)


def e2_stand(img):
    """E Stand v2: a cream price card on the stand, like a showroom tag; straight buttons."""
    _stand(img, vgrad((146, 254), (252, 246, 236), (238, 226, 206)), INK, GOLD_DARK, (196, 160, 96))
    button(img, (150, 676, 300, 724), "ghost", "TEST DRIVE", 21, slant=0, r=12)
    button(img, (312, 676, 462, 724), "cream", "RENT 12,500", 21, slant=0, r=12)
    button(img, (474, 666, 674, 734), "buy", "BUY 250,000", 30, slant=0, r=14)


def f1_rail(img):
    """F Rail: one thin gold rule; the name and stats stand on it, the buttons hang from it."""
    y = 650
    d = ImageDraw.Draw(img)
    d.line((36, y, ROOM_R, y), fill=RAIL, width=3)
    text(img, (32, y - 8), "BATROL", 104, CREAM)
    text(img, (392, y - 10), "AWD", 20, CREAM)
    text(img, (442, y - 10), "SUV", 20, CREAM)
    stat(img, 506, y - 52, "TOP SPEED", 17, 11)
    stat(img, 672, y - 52, "DRIFT", 17, 11)
    for x0, x1, kind, label, h in [(436, 560, "dark", "TEST DRIVE", 54), (570, 696, "cream", "RENT 12,500", 54),
                                   (706, ROOM_R, "buy", "BUY 250,000", 74)]:
        button(img, (x0, y + 2, x1, y + 2 + h), kind, label, 18 if kind != "buy" else 21, slant=0, r=8)


def f2_rail(img):
    """F Rail v2: the rule as a ledge: the tabs hang from it with rounded feet, BUY's price on its own line."""
    y = 650
    d = ImageDraw.Draw(img)
    d.line((36, y, ROOM_R, y), fill=RAIL, width=3)
    text(img, (32, y - 8), "BATROL", 104, CREAM)
    text(img, (392, y - 10), "AWD", 20, CREAM)
    text(img, (442, y - 10), "SUV", 20, CREAM)
    stat(img, 506, y - 52, "TOP SPEED", 17, 11)
    stat(img, 672, y - 52, "DRIFT", 17, 11)
    button(img, (436, y + 2, 560, y + 54), "ghost", "TEST DRIVE", 19, slant=0, r=10)
    button(img, (570, y + 2, 696, y + 54), "cream", "RENT 12,500", 19, slant=0, r=10)
    button(img, (706, y + 2, ROOM_R, y + 92), "buy", "BUY", 28, slant=0, r=12, sub="250,000")


KEYS = [(446, 560, 672, "TEST DRIVE", ""), (576, 690, 650, "RENT", "12,500"), (706, ROOM_R - 20, 608, "BUY", "250,000")]


def _key_label(img, x0, x1, top, slant, label, sub, ink, big):
    h = H + 30 - top

    def cx(y):
        return (x0 + x1) / 2 + slant * (1 - (y - top) / h)
    if sub:
        text(img, (cx(top + 32), top + 32), label, big, ink, "mm")
        sw = tw(sub, 19)
        text(img, (cx(top + 62) - 9, top + 62), sub, 19, ink, "mm")
        coin(img, int(cx(top + 62) - 9 + sw / 2 + 12), top + 62, 16)
    else:
        text(img, (cx(top + 32), top + 32), label, 19, ink, "mm")


def g1_keys(img):
    """G Keys v1: three tall slanted slabs rising from the bottom edge, BUY tallest; name and stats clear of them."""
    for (x0, x1, top, label, sub), kind in zip(KEYS, ["dark", "cream", "buy"]):
        button(img, (x0, top, x1, H + 30), kind, "", slant=18, r=10)
        _key_label(img, x0, x1, top, 18, label, sub, INK if kind == "cream" else CREAM, 28 if kind == "buy" else 22)
    text(img, (34, 668), "BATROL", 96, CREAM)
    chips(img, 40, 690)
    stat(img, 168, 688, "TOP SPEED", 16, 9)
    stat(img, 304, 688, "DRIFT", 16, 9)


def g2_keys(img):
    """G Keys v2: upright slabs with rounded tops, the price under its word."""
    upright = [(448, 570), (582, 704), (716, ROOM_R - 3)]  # the slanted keys' footprint, with 12 px gaps
    for (x0, x1), (_, _, top, label, sub), kind in zip(upright, KEYS, ["ghost", "cream", "buy"]):
        button(img, (x0, top, x1, H + 30), kind, "", slant=0, r=14)
        _key_label(img, x0, x1, top, 0, label, sub, INK if kind == "cream" else CREAM, 28 if kind == "buy" else 22)
    text(img, (34, 668), "BATROL", 96, CREAM)
    chips(img, 40, 690)
    stat(img, 168, 688, "TOP SPEED", 16, 9)
    stat(img, 304, 688, "DRIFT", 16, 9)


VARIANTS = {
    "A1_floor": a1_floor, "A2_floor": a2_floor,
    "B1_gauges": b1_gauges, "B2_gauges": b2_gauges,
    "C1_column": c1_column, "C2_column": c2_column,
    "D1_plinth": d1_plinth, "D2_plinth": d2_plinth,
    "E1_stand": e1_stand, "E2_stand": e2_stand,
    "F1_rail": f1_rail, "F2_rail": f2_rail,
    "G1_keys": g1_keys, "G2_keys": g2_keys,
}


def variants(only: list[str]) -> list[Path]:
    outs = []
    for name, draw in VARIANTS.items():
        if only and name not in only:
            continue
        img = Image.open(BASE_OUT).convert("RGB").resize((W, H), Image.LANCZOS)
        draw(img)
        out = OUT / f"guide_{name}.png"
        img.save(out)
        outs.append(out)
    return outs


# Where the base's fixed parts are matched in an output: DEALERSHIP and BACK,
# the cash pill, the list's top rows and its last row (not for C, whose
# list is redrawn shorter).
PATCHES = {"header": (30, 20, 300, 130), "cash": (1185, 18, 1360, 68),
           "list_top": (885, 100, 1345, 240), "list_foot": (885, 600, 1345, 740)}


def _match(out_l: Image.Image, base_l: Image.Image, box, rx: int = 20, ry: int = 10):
    from PIL import ImageStat
    ref = base_l.crop(box)
    best = None
    for dx in range(-rx, rx + 1):
        for dy in range(-ry, ry + 1):
            cand = out_l.crop((box[0] + dx, box[1] + dy, box[2] + dx, box[3] + dy))
            m = ImageStat.Stat(ImageChops.difference(cand, ref)).mean[0]
            if best is None or m < best[0]:
                best = (m, dx, dy)
    return best


def _fit(pairs):
    """Least squares out = s * base + t over (base, out) pairs."""
    n = len(pairs)
    mx = sum(a for a, _ in pairs) / n
    my = sum(b for _, b in pairs) / n
    var = sum((a - mx) ** 2 for a, _ in pairs)
    sc = sum((a - mx) * (b - my) for a, b in pairs) / var if var else 1.0
    return sc, my - sc * mx


def align(path: Path, skip_list_foot: bool = False) -> str:
    """The model often renders the whole screen 1 % larger and a few px off.
    Measure where the base's fixed parts landed and resample the output so
    they sit exactly where the base has them; the thin strip this uncovers
    at an edge is filled from the base."""
    base_img = Image.open(BASE_OUT).convert("RGB").resize((W, H), Image.LANCZOS)
    img = Image.open(path).convert("RGB").resize((W, H), Image.LANCZOS)
    bl, ol = base_img.convert("L"), img.convert("L")
    xs, ys, report = [], [], []
    for name, box in PATCHES.items():
        if skip_list_foot and name == "list_foot":
            continue
        m, dx, dy = _match(ol, bl, box)
        cx, cy = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
        xs.append((cx, cx + dx))
        ys.append((cy, cy + dy))
        report.append(f"{name} {dx:+d},{dy:+d}")
    sx, tx = _fit(xs)
    sy, ty = _fit(ys)
    if abs(sx - 1) < 0.002 and abs(sy - 1) < 0.002 and abs(tx) < 1.5 and abs(ty) < 1.5:
        out, said = img, "kept"
    else:
        moved = img.transform((W, H), Image.AFFINE, (sx, 0, tx, 0, sy, ty), Image.BICUBIC)
        valid = Image.new("L", (W, H), 255).transform((W, H), Image.AFFINE, (sx, 0, tx, 0, sy, ty), Image.NEAREST)
        out = base_img.copy()
        out.paste(moved, (0, 0), valid)
        said = f"aligned x*{sx:.4f}{tx:+.1f} y*{sy:.4f}{ty:+.1f}"
    if not skip_list_foot:
        # The list is the same in every screen but C: put the base's back, so
        # no tile's words drift (A2's first take wrote FWD on the KROWN VIK).
        m = Image.new("L", (W, H), 0)
        ImageDraw.Draw(m).rounded_rectangle((PX0, PY0, PX1, PY1), 16, fill=255)
        out.paste(base_img, (0, 0), m)
        said += ", list from the base"
    out.save(path)
    return said + " (" + ", ".join(report) + ")"


def retag(path: Path, tile_h: int = 146) -> None:
    """Rewrites each tile's drive word over C's shorter list, where the model
    may change one (C1's first take wrote RWD on the TAHU, FWD on the KROWN VIK)."""
    img = Image.open(path).convert("RGB")
    gap = 9
    cw = (PX1 - PX0 - 32 - 2 * gap) // 3
    for n, (_, _, drive, _) in enumerate(CARS):
        if n == 0:
            continue  # the picked tile is cream; its word was kept
        col, row = n % 3, n // 3
        x1 = PX0 + 16 + col * (cw + gap) + cw
        y0 = PY0 + 64 + row * (tile_h + 11)
        bg = img.getpixel((x1 - 58, y0 + 14))
        ImageDraw.Draw(img).rectangle((x1 - 52, y0 + 4, x1 - 3, y0 + 26), fill=bg)
        text(img, (x1 - 10, y0 + 20), drive, 14, (190, 178, 186), "rs", DEMI_ITALIC)
    img.save(path)


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "base"
    if what == "base":
        print(base())
    elif what == "variants":
        for p in variants(sys.argv[2:]):
            print(p)
    elif what == "retag":
        for a in sys.argv[2:]:
            retag(Path(a))
    elif what == "align":
        for a in sys.argv[2:]:
            p = Path(a)
            print(p.name, align(p, skip_list_foot=p.name.startswith("dealer_pc4_C")))
    else:
        raise SystemExit(f"unknown: {what}")
