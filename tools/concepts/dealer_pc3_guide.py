#!/usr/bin/env python3
"""Paste-up guides for the dealership PC concepts, round 3 (2026-12-16).

The owner picked dealer_pc2_B_grid and asked for "rows of 3", the room
"moved a little bit to the left", and much better bottom treatments with no
box. nano-banana keeps a reference's proportions and will not change them on
its own, so the layout is pasted up here first and sent as image 1:

    python3 tools/concepts/dealer_pc3_guide.py base
        -> assets/generated/ui/dealer_pc3/guide/guide_base.png
           the bare room moved 100 px left, B_grid's header, BACK and cash,
           and a wider right panel with a 3 x 3 grid of cards (car pictures
           cut from B_grid's tiles, real names and prices from ShopConfig),
           the floor under the car left empty.

    python3 tools/concepts/dealer_pc3_guide.py variants [base.png]
        -> assets/generated/ui/dealer_pc3/guide/guide_<letter>.png
           one rough placement per bottom treatment, drawn over the finished
           base image (default: the base job's output) with B_grid's own
           name, chips, stats and buttons cut out and moved.

Pillow only. Fonts are macOS's DIN Condensed Bold, sheared to an italic.
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
UI = ROOT / "assets/generated/ui"
BARE = UI / "dealer_pc/refs/bare_room_pc.jpg"
PICK = UI / "dealer_pc2/dealer_pc2_B_grid.png"
OUT = UI / "dealer_pc3/guide"
BASE_OUT = UI / "dealer_pc3/dealer_pc3_base.png"
FONT = "/System/Library/Fonts/Supplemental/DIN Condensed Bold.ttf"

W, H = 1376, 768
# The bare room at B_grid's framing (its turntable is 0.72 of the bare
# capture's width), moved left so the turntable's middle goes from B_grid's
# x 534 to 435, the middle of the space left of the wider panel.
SCALE = 0.72
ROOM_X = -78

CREAM = (244, 233, 214)
INK = (30, 22, 30)
GOLD = (226, 182, 104)
COIN = (196, 154, 66)
PANEL = (40, 30, 50, 236)
EDGE = (82, 66, 88)
CARD = (38, 28, 48)
LIP = (20, 13, 27)
TAB = (34, 25, 45)
TAB_PICK = (234, 198, 140)

# Price order, dearest first; prices and drives from ShopConfig.cars and
# CarCatalog's drivetrain (no layout given = RWD). Picture = B_grid tile.
CARS = [
    ("BATROL", "AWD", "250,000", (1006, 177, 1156, 247)),
    ("KRUZER 300", "AWD", "200,000", (1180, 471, 1330, 541)),
    ("LEKZAS", "RWD", "160,000", (1006, 325, 1156, 395)),
    ("KRUZER 80", "AWD", "120,000", (1180, 177, 1330, 247)),
    ("TAHU", "AWD", "90,000", (1006, 619, 1156, 689)),
    ("KROWN VIK FLEET", "RWD", "60,000", (1006, 471, 1156, 541)),
    ("KROWN VIK", "RWD", "45,000", (1180, 325, 1330, 395)),
    ("KAMRI SE", "FWD", "35,000", (1180, 619, 1330, 689)),
    ("SONATTA", "FWD", "20,000", (1180, 619, 1330, 689)),  # a sedan: the Kamri SE's picture mirrored
]

# The panel: B_grid's was x 980..1352; three columns need it about 120 px wider.
PX0, PY0, PX1, PY1 = 852, 86, 1356, 748
CARD_W, CARD_H, GAP = 151, 188, 9
CARD_X0 = PX0 + 16
CARD_Y0 = 150


def font(size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONT, size)


def italic_text(img: Image.Image, xy: tuple[int, int], text: str, size: int, fill, anchor_right: bool = False) -> int:
    """Draws sheared (italic) text with its top left at xy; returns its width."""
    f = font(size)
    l, t, r, b = f.getbbox(text)
    pad = size
    layer = Image.new("RGBA", (r + pad * 2, b + pad), (0, 0, 0, 0))
    ImageDraw.Draw(layer).text((pad, 0), text, font=f, fill=fill)
    k = 0.2
    layer = layer.transform(layer.size, Image.AFFINE, (1, k, -k * layer.size[1] * 0.8, 0, 1, 0), Image.BICUBIC)
    x, y = xy
    if anchor_right:
        x -= r
    img.alpha_composite(layer, (int(x - pad), int(y - t)))
    return r


def coin(d: ImageDraw.ImageDraw, cx: int, cy: int, r: int) -> None:
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=COIN, outline=(150, 112, 44), width=2)


def room() -> Image.Image:
    bare = Image.open(BARE).convert("RGB")
    bw, bh = round(bare.width * SCALE), round(bare.height * SCALE)
    bare = bare.resize((bw, bh), Image.LANCZOS)
    img = Image.new("RGB", (W, H))
    img.paste(bare, (ROOM_X, 0))
    right = bw + ROOM_X
    # The strip past the capture's right edge, under the panel: its last
    # 40 px of wall stretched.
    img.paste(bare.crop((bw - 40, 0, bw, H)).resize((W - right, H)), (right, 0))
    return img.convert("RGBA")


def cut(pick: Image.Image, box: tuple[int, int, int, int], radius: int) -> tuple[Image.Image, Image.Image]:
    """A piece of B_grid with rounded corners, so the old room does not show at them."""
    piece = pick.crop(box)
    mask = Image.new("L", piece.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, piece.width - 1, piece.height - 1), radius, fill=255)
    return piece, mask


def header(img: Image.Image, pick: Image.Image) -> None:
    italic_text(img, (28, 22), "DEALERSHIP", 44, CREAM)
    back = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(back).polygon([(36, 86), (124, 86), (114, 130), (26, 130)], fill=(240, 236, 228))
    img.alpha_composite(back)
    italic_text(img, (46, 97), "< BACK", 22, INK)
    piece, mask = cut(pick, (1180, 22, 1356, 66), 22)  # the cash pill
    img.paste(piece, (1180, 22), mask)


def panel(img: Image.Image, pick: Image.Image) -> None:
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.rounded_rectangle((PX0, PY0, PX1, PY1), 14, fill=PANEL, outline=EDGE, width=2)
    tw = (PX1 - PX0 - 32 - 16) / 3
    for i, word in enumerate(["ALL", "SEDAN", "SUV"]):
        x = PX0 + 16 + i * (tw + 8)
        d.rounded_rectangle((x, 100, x + tw, 136), 8, fill=TAB_PICK if i == 0 else TAB)
    img.alpha_composite(layer)
    for i, word in enumerate(["ALL", "SEDAN", "SUV"]):
        x = PX0 + 16 + i * (tw + 8)
        w = font(20).getbbox(word)[2]
        italic_text(img, (int(x + tw / 2 - w / 2), 108), word, 20, INK if i == 0 else CREAM)
    for n, (name, drive, price, box) in enumerate(CARS):
        col, row = n % 3, n // 3
        x = CARD_X0 + col * (CARD_W + GAP)
        y = CARD_Y0 + row * (CARD_H + 10)
        picked = n == 0
        face = (242, 230, 212) if picked else CARD
        d = ImageDraw.Draw(img)
        d.rounded_rectangle((x, y + 5, x + CARD_W, y + CARD_H + 5), 10, fill=LIP if not picked else (170, 150, 120))
        d.rounded_rectangle((x, y, x + CARD_W, y + CARD_H), 10, fill=face, outline=None if picked else (60, 48, 70), width=1)
        photo = pick.crop(box)
        if name == "SONATTA":
            photo = photo.transpose(Image.FLIP_LEFT_RIGHT)
        pw = CARD_W - 12
        ph = round(photo.height * pw / photo.width)
        photo = photo.resize((pw, ph), Image.LANCZOS)
        if not picked:
            # B_grid's tiles are a touch lighter than this card face: lay the
            # picture on with soft edges so it reads as the car, not a patch.
            mask = Image.new("L", photo.size, 255)
            md = ImageDraw.Draw(mask)
            for e in range(10):
                md.rectangle((e, e, photo.width - 1 - e, photo.height - 1 - e), outline=int(255 * e / 10))
            img.paste(photo, (x + 6, y + 30), mask)
        else:
            img.paste(photo, (x + 6, y + 30))
        italic_text(img, (x + CARD_W - 10, y + 8), drive, 15, INK if picked else (200, 190, 190), anchor_right=True)
        size = 19 if len(name) < 13 else 17
        italic_text(img, (x + 10, y + 128), name, size, INK if picked else CREAM)
        pw2 = italic_text(img, (x + 10, y + 156), price, 18, (150, 104, 40) if picked else GOLD)
        coin(ImageDraw.Draw(img), x + 10 + pw2 + 14, y + 164, 7)


def base() -> Path:
    pick = Image.open(PICK).convert("RGBA")
    img = room()
    header(img, pick)
    panel(img, pick)
    OUT.mkdir(parents=True, exist_ok=True)
    out = OUT / "guide_base.png"
    img.convert("RGB").save(out)
    return out


# --- The bottom treatments -------------------------------------------------
# Drawn rough over the finished base: they give the model each piece's place
# and size; the finish comes from the base and the prompt. The room left of
# the panel is x 0..850; the platform's front rim is at y ~505.

ORANGE_A = (255, 156, 64)
ORANGE_B = (238, 62, 84)
DARK_BTN = (38, 28, 48)
DARK_LIP = (16, 10, 22)
CREAM_BTN = (244, 236, 224)
CREAM_LIP = (176, 160, 144)
SEG_OFF = (64, 50, 74)


def layer_of(img: Image.Image) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    lay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    return lay, ImageDraw.Draw(lay)


def text_w(text: str, size: int) -> int:
    return font(size).getbbox(text)[2]


def slab(img: Image.Image, box: tuple[int, int, int, int], kind: str, slant: int = 10, lip: int = 5) -> None:
    """A raised button: a parallelogram (slant > 0) with a darker lip under it."""
    x0, y0, x1, y1 = box
    lay, d = layer_of(img)
    poly = [(x0 + slant, y0), (x1, y0), (x1 - slant, y1), (x0, y1)]
    lipc = {"buy": (150, 40, 60), "cream": CREAM_LIP, "dark": DARK_LIP}[kind]
    d.polygon([(px, py + lip) for px, py in poly], fill=lipc)
    if kind == "buy":
        grad = Image.new("RGBA", (x1 - x0, y1 - y0))
        gd = ImageDraw.Draw(grad)
        for i in range(x1 - x0):
            t = i / max(1, x1 - x0 - 1)
            c = tuple(int(ORANGE_A[k] + (ORANGE_B[k] - ORANGE_A[k]) * t) for k in range(3))
            gd.line([(i, 0), (i, y1 - y0)], fill=c + (255,))
        mask = Image.new("L", img.size, 0)
        ImageDraw.Draw(mask).polygon(poly, fill=255)
        full = Image.new("RGBA", img.size, (0, 0, 0, 0))
        full.paste(grad, (x0, y0))
        img.alpha_composite(lay)
        img.paste(full, (0, 0), mask)
        return
    d.polygon(poly, fill=CREAM_BTN if kind == "cream" else DARK_BTN, outline=None if kind == "cream" else (84, 70, 96))
    img.alpha_composite(lay)


def label(img: Image.Image, box: tuple[int, int, int, int], text: str, size: int, fill) -> None:
    x0, y0, x1, y1 = box
    w = text_w(text, size)
    italic_text(img, ((x0 + x1) // 2 - w // 2, (y0 + y1) // 2 - int(size * 0.42)), text, size, fill)


def button(img: Image.Image, box, kind: str, text: str, size: int = 26, slant: int = 10) -> None:
    slab(img, box, kind, slant)
    label(img, box, text, size, INK if kind == "cream" else CREAM)


def actions_row(img: Image.Image, x: int, y: int, h: int = 58, buy_h: int = 70, slant: int = 10,
                widths: tuple[int, int, int] = (136, 150, 210), gap: int = 10) -> int:
    """TEST DRIVE, RENT, BUY in a row, bottoms aligned at y + buy_h; returns the right end."""
    bottom = y + buy_h
    a, b, c = widths
    small = 24 if a >= 130 else 21
    button(img, (x, bottom - h, x + a, bottom), "dark", "TEST DRIVE", small, slant)
    button(img, (x + a + gap, bottom - h, x + a + gap + b, bottom), "cream", "RENT 12,500", small, slant)
    button(img, (x + a + b + 2 * gap, y, x + a + b + c + 2 * gap, bottom), "buy", "BUY 250,000", 30 if c >= 190 else 27, slant)
    return x + a + b + c + 2 * gap


def chip(img: Image.Image, x: int, y: int, text: str, size: int = 18) -> int:
    w = text_w(text, size) + 22
    lay, d = layer_of(img)
    d.rounded_rectangle((x, y, x + w, y + size + 14), 7, fill=(34, 25, 45, 235), outline=(84, 70, 96))
    img.alpha_composite(lay)
    italic_text(img, (x + 9, y + 8), text, size, CREAM)
    return x + w


def segments(img: Image.Image, x: int, y: int, lit: int = 7, n: int = 10, w: int = 14, h: int = 8, gap: int = 3) -> int:
    d = ImageDraw.Draw(img)
    for i in range(n):
        t = i / (n - 1)
        c = tuple(int(ORANGE_A[k] + (ORANGE_B[k] - ORANGE_A[k]) * t) for k in range(3)) if i < lit else SEG_OFF
        d.rounded_rectangle((x + i * (w + gap), y, x + i * (w + gap) + w, y + h), 2, fill=c)
    return x + n * (w + gap)


def stat_line(img: Image.Image, x: int, y: int, name: str, size: int = 20, seg_w: int = 14) -> int:
    """A bare stat: the word, the gold number, then the segment row under them."""
    italic_text(img, (x, y), name, size, CREAM)
    end = segments(img, x, y + size + 8, w=seg_w)
    italic_text(img, (end - 14, y - 4), "7", size + 6, GOLD)
    return end


def fade(img: Image.Image, y0: int, y1: int, x1: int, top: int = 0, bottom: int = 210) -> None:
    """A soft dark gradient on the floor (no edge): darker toward the screen's bottom and left."""
    lay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    px = lay.load()
    for y in range(y0, y1):
        a = top + (bottom - top) * ((y - y0) / (y1 - y0)) ** 1.4
        for x in range(0, x1):
            fx = 1.0 if x < x1 - 160 else max(0.0, (x1 - x) / 160)
            px[x, y] = (14, 9, 20, int(a * fx))
    img.alpha_composite(lay)


def gauge(img: Image.Image, cx: int, cy: int, r: int, name: str) -> None:
    lay, d = layer_of(img)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(28, 20, 38, 200), outline=(84, 70, 96), width=2)
    img.alpha_composite(lay)
    d = ImageDraw.Draw(img)
    # Ten ring segments over 270 degrees (gap at the bottom), seven lit, like
    # the pick's segment rows bent into a dial.
    span, gapd = 270 / 10, 4
    for i in range(10):
        start = 135 + i * span  # PIL angles run clockwise from 3 o'clock
        t = i / 9
        c = tuple(int(ORANGE_A[k] + (ORANGE_B[k] - ORANGE_A[k]) * t) for k in range(3)) if i < 7 else SEG_OFF
        rr = r - 8
        d.arc((cx - rr, cy - rr, cx + rr, cy + rr), start + gapd / 2, start + span - gapd / 2, fill=c, width=9)
    w = text_w("7", 40)
    italic_text(img, (cx - w // 2, cy - 22), "7", 40, GOLD)
    w = text_w(name, 16)
    italic_text(img, (cx - w // 2, cy + r - 24), name, 16, CREAM)


def name_block(img: Image.Image, x: int, y: int, size: int, chips: bool = True) -> int:
    w = italic_text(img, (x, y), "BATROL", size, CREAM)
    if chips:
        cx = chip(img, x + w + 18, y + int(size * 0.18), "AWD")
        chip(img, cx + 8, y + int(size * 0.18), "SUV")
    return x + w


def v_floor(img: Image.Image) -> None:
    """A: the name huge on the floor over a soft fade, bare stats, free-standing slanted buttons."""
    fade(img, 540, H, 852)
    italic_text(img, (34, 580), "BATROL", 118, CREAM)
    cx = chip(img, 40, 688, "AWD")
    chip(img, cx + 8, 688, "SUV")
    stat_line(img, 150, 684, "TOP SPEED", 17, 9)
    stat_line(img, 280, 684, "DRIFT", 17, 9)
    actions_row(img, 414, 662, h=58, buy_h=74, slant=12, widths=(120, 134, 168), gap=8)


def v_gauges(img: Image.Image) -> None:
    """B: the two stats as small round gauges between the name and a stacked action cluster."""
    italic_text(img, (36, 606), "BATROL", 80, CREAM)
    cx = chip(img, 40, 690, "AWD")
    chip(img, cx + 8, 690, "SUV")
    gauge(img, 372, 664, 64, "TOP SPEED")
    gauge(img, 512, 664, 64, "DRIFT")
    button(img, (612, 606, 726, 652), "dark", "TEST DRIVE", 20)
    button(img, (734, 606, 848, 652), "cream", "RENT 12,500", 20)
    button(img, (612, 664, 848, 736), "buy", "BUY 250,000", 34)


def v_column(img: Image.Image) -> None:
    """C: the actions stacked under the list, one column for choosing and buying; name and stats bare at the left."""
    # The panel now ends a little into its third row (that row scrolls under).
    under = room()
    img.paste(under.crop((852, 600, W, H)), (852, 600))
    lay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    px = lay.load()
    for y in range(556, 600):
        a = int(255 * (y - 556) / 44)
        for x in range(861, 1363):
            px[x, y] = (40, 30, 50, a)
    img.alpha_composite(lay)
    lay, d = layer_of(img)
    d.rounded_rectangle((859, 540, 1365, 600), 14, outline=(82, 66, 88), width=2)
    d.rectangle((861, 538, 1363, 580), fill=(0, 0, 0, 0))
    img.alpha_composite(lay)
    button(img, (864, 616, 1110, 664), "dark", "TEST DRIVE", 24)
    button(img, (1118, 616, 1364, 664), "cream", "RENT 12,500", 24)
    button(img, (864, 676, 1364, 748), "buy", "BUY 250,000", 38)
    italic_text(img, (34, 600), "BATROL", 96, CREAM)
    cx = chip(img, 300, 622, "AWD")
    chip(img, cx + 8, 622, "SUV")
    stat_line(img, 40, 700, "TOP SPEED", 20)
    stat_line(img, 250, 700, "DRIFT", 20)


def v_plinth(img: Image.Image) -> None:
    """D: the name on a plaque set in the platform's front face; stats and buttons centred under the car."""
    lay, d = layer_of(img)
    # The platform as a low drum: its front face under the rim.
    d.chord((150, 408, 726, 560), 0, 180, fill=(22, 16, 26, 255))
    d.arc((150, 408, 726, 560), 0, 180, fill=(214, 168, 70), width=3)
    img.alpha_composite(lay)
    lay, d = layer_of(img)
    d.rectangle((300, 506, 576, 552), fill=(30, 22, 36, 255))
    d.line([(300, 506), (576, 506)], fill=(214, 168, 70), width=3)
    img.alpha_composite(lay)
    w = text_w("BATROL", 40)
    italic_text(img, (360 - 10, 512), "BATROL", 40, CREAM)
    cx = chip(img, 470, 514, "AWD", 15)
    chip(img, cx + 6, 514, "SUV", 15)
    stat_line(img, 214, 590, "TOP SPEED", 20)
    stat_line(img, 492, 590, "DRIFT", 20)
    actions_row(img, 180, 664, h=56, buy_h=70)


def v_stand(img: Image.Image) -> None:
    """E: a price board on a slim stand beside the car; the buttons bare under the car."""
    lay, d = layer_of(img)
    d.rectangle((762, 560, 768, 640), fill=(176, 140, 70))
    d.ellipse((730, 632, 800, 648), fill=(120, 94, 50))
    d.rounded_rectangle((690, 318, 840, 566), 10, fill=(30, 22, 38, 250), outline=(214, 168, 70), width=2)
    img.alpha_composite(lay)
    italic_text(img, (702, 330), "BATROL", 40, CREAM)
    cx = chip(img, 702, 380, "AWD", 15)
    chip(img, cx + 6, 380, "SUV", 15)
    stat_line(img, 702, 424, "TOP SPEED", 16, 10)
    stat_line(img, 702, 472, "DRIFT", 16, 10)
    pw = italic_text(img, (702, 522), "250,000", 26, GOLD)
    coin(ImageDraw.Draw(img), 702 + pw + 16, 534, 10)
    actions_row(img, 120, 662, h=58, buy_h=74)


def v_rail(img: Image.Image) -> None:
    """F: one thin gold rule across the room; the name and stats stand on it, the buttons hang under it."""
    d = ImageDraw.Draw(img)
    d.line([(36, 650), (846, 650)], fill=(214, 168, 70), width=3)
    italic_text(img, (34, 560), "BATROL", 100, CREAM)
    italic_text(img, (300, 618), "AWD", 22, CREAM)
    italic_text(img, (350, 618), "SUV", 22, CREAM)
    stat_line(img, 470, 600, "TOP SPEED", 18, 11)
    stat_line(img, 668, 600, "DRIFT", 18, 11)
    # Tabs hanging from the rule: flat tops on the line, slanted bottoms.
    for (x0, x1, kind, text, h, size) in [(420, 556, "dark", "TEST DRIVE", 58, 24), (566, 700, "cream", "RENT 12,500", 58, 24), (710, 846, "buy", "BUY 250,000", 80, 26)]:
        slab(img, (x0, 653, x1, 653 + h), kind, slant=0, lip=4)
        label(img, (x0, 653, x1, 653 + h), text, size, INK if kind == "cream" else CREAM)


def v_keys(img: Image.Image) -> None:
    """G: three tall slabs rising from the screen's bottom edge, height by weight; the name and stats bare at the left."""
    for (x0, x1, top, kind, text, size) in [(384, 522, 680, "dark", "TEST DRIVE", 24), (532, 670, 662, "cream", "RENT 12,500", 24), (680, 826, 626, "buy", "BUY 250,000", 28)]:
        slab(img, (x0, top, x1, H + 20), kind, slant=14, lip=0)
        label(img, (x0, top, x1, top + 62), text, size, INK if kind == "cream" else CREAM)
    italic_text(img, (34, 596), "BATROL", 88, CREAM)
    cx = chip(img, 40, 676, "AWD")
    chip(img, cx + 8, 676, "SUV")
    stat_line(img, 160, 676, "TOP SPEED", 18, 9)
    stat_line(img, 290, 676, "DRIFT", 18, 9)


VARIANTS = {
    "A": v_floor,
    "B": v_gauges,
    "C": v_column,
    "D": v_plinth,
    "E": v_stand,
    "F": v_rail,
    "G": v_keys,
}


def variants(base_path: Path, only: list[str]) -> list[Path]:
    outs = []
    for letter, draw in VARIANTS.items():
        if only and letter not in only:
            continue
        img = Image.open(base_path).convert("RGBA").resize((W, H), Image.LANCZOS)
        draw(img)
        out = OUT / f"guide_{letter}.png"
        img.convert("RGB").save(out)
        outs.append(out)
    return outs


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "base"
    if what == "base":
        print(base())
    elif what == "variants":
        src = Path(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2].endswith(".png") else BASE_OUT
        only = [a for a in sys.argv[2:] if not a.endswith(".png")]
        for p in variants(src, only):
            print(p)
    else:
        raise SystemExit(f"unknown: {what}")
