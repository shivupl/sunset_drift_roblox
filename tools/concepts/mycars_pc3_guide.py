#!/usr/bin/env python3
"""Paste-up layout guides for the MY CARS PC concepts, round 3 (2026-12-16).

The image model copies its reference's layout and will not change proportions
when asked in words (round 2: asked for a wider panel or a bigger name card,
it returned A1 twice). So each layout direction gets a rough paste-up at
1376x768, built from A1's own pieces (title, BACK, cash chip, button row) and
the game's painted car cut-outs (assets/generated/ui/cars2), on a clean scene
plate made from A1 (mycars_pc3_jobs.json, job mycars_pc3_plate). The guide is
sent as image 1 (it sets the layout and the output's size) and A1 as image 2
(it sets the look).

    python3 tools/concepts/mycars_pc3_guide.py

Writes assets/generated/ui/mycars_pc3/guide_<name>.png.
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
UI = ROOT / "assets/generated/ui"
OUT = UI / "mycars_pc3"
A1 = UI / "mycars_pc2/mycars_pc2_A1_upright.png"
PLATE = OUT / "plate.png"
CUTS = UI / "cars2"
W, H = 1376, 768

FONT = "/System/Library/Fonts/Avenir Next Condensed.ttc"
HEAVY_ITALIC = 9

CREAM = (249, 230, 198)
INK = (35, 25, 40)
CARD = (40, 30, 50)
CARD_LO = (56, 44, 68)
BAND = (24, 17, 30)
PANEL = (36, 27, 44)
EDGE = (78, 64, 90)
GOLD = (214, 176, 112)
GREEN = (72, 190, 112)
ORANGE_A = (255, 166, 74)
ORANGE_B = (242, 70, 84)

# The owned cars, in the order the grid shows them, and their cut-outs.
CARS = [
    ("KAMRI", "kamri07"),
    ("BATROL", "batrol"),
    ("KRUZER 80", "kruzer80"),
    ("LEKZAS", "lekzas"),
    ("KROWN VIK", "krownvik"),
    ("SONATTA", "sonatta"),
    ("KAMRI SE", "kamri12"),
    ("TAHU", "tahu"),
    ("AKORD", "akord"),
]
PICKED = "BATROL"
IN_USE = "KAMRI"


def font(size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONT, size, index=HEAVY_ITALIC)


def cut(key: str) -> Image.Image:
    im = Image.open(CUTS / f"{key}_cut.png").convert("RGBA")
    return im.crop(im.split()[3].getbbox())


def a1() -> Image.Image:
    return Image.open(A1).convert("RGB")


def a1_clean() -> Image.Image:
    """A1 without the white car parked behind its name card (painted over from
    the scene plate) and with KROWN VIK spelled right. Round 9 (2026-12-16)
    sends this as the style reference and builds guides 3 and 4 on it: with
    plain A1 the model kept the parked car and copied KROWNVIK."""
    img = a1()
    plate = Image.open(PLATE).convert("RGB").resize((W, H))
    for box in [(668, 240, 826, 358), (802, 358, 826, 750), (640, 614, 826, 628)]:
        img.paste(plate.crop(box), box[:2])
    fix_krown_vik(img)
    return img


def base() -> Image.Image:
    """The scene plate with A1's title, BACK block and cash chip pasted in place."""
    img = Image.open(PLATE).convert("RGB").resize((W, H))
    src = a1()
    for box in [(232, 18, 425, 62), (28, 80, 138, 138), (1182, 10, 1372, 68)]:
        img.paste(src.crop(box), box[:2])
    return img


def vgrad(size: tuple[int, int], top, bottom) -> Image.Image:
    w, h = size
    g = Image.new("RGBA", (1, h))
    for y in range(h):
        t = y / max(1, h - 1)
        g.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(len(top))))
    return g.resize((w, h))


def hgrad(size: tuple[int, int], left, right) -> Image.Image:
    w, h = size
    g = Image.new("RGBA", (w, 1))
    for x in range(w):
        t = x / max(1, w - 1)
        g.putpixel((x, 0), tuple(int(left[i] + (right[i] - left[i]) * t) for i in range(len(left))) + (255,))
    return g.resize((w, h))


def rmask(size: tuple[int, int], r: int, corners=(True, True, True, True)) -> Image.Image:
    m = Image.new("L", size, 0)
    d = ImageDraw.Draw(m)
    w, h = size
    d.rounded_rectangle((0, 0, w - 1, h - 1), r, fill=255)
    # square off the corners not asked for (this Pillow has no corners= argument);
    # order: top left, top right, bottom right, bottom left
    for on, (x, y) in zip(corners, [(0, 0), (w - r, 0), (w - r, h - r), (0, h - r)]):
        if not on:
            d.rectangle((x, y, x + r, y + r), fill=255)
    return m


def rect(img: Image.Image, box, r: int, fill, outline=None, width: int = 2, corners=(True, True, True, True)):
    x0, y0, x1, y1 = box
    size = (x1 - x0, y1 - y0)
    if isinstance(fill, Image.Image):
        layer = fill.convert("RGBA")
    else:
        layer = Image.new("RGBA", size, fill if len(fill) == 4 else fill + (255,))
    mask = rmask(size, r, corners)
    if layer.mode == "RGBA":
        alpha = layer.split()[3]
        mask = Image.composite(alpha, Image.new("L", size, 0), mask)
    img.paste(layer.convert("RGB"), (x0, y0), mask)
    if outline:
        ImageDraw.Draw(img).rounded_rectangle((x0, y0, x1 - 1, y1 - 1), r, outline=outline, width=width)


def text(img: Image.Image, xy, s: str, size: int, fill, anchor: str = "ls"):
    ImageDraw.Draw(img).text(xy, s, font=font(size), fill=fill, anchor=anchor)


def fit_text(s: str, size: int, max_w: int) -> int:
    while size > 8 and font(size).getbbox(s)[2] > max_w:
        size -= 1
    return size


def place_car(img: Image.Image, key: str, box, shadow: bool = False):
    """Fit a car cut-out in box, centred, standing on the box's bottom."""
    x0, y0, x1, y1 = box
    car = cut(key)
    k = min((x1 - x0) / car.width, (y1 - y0) / car.height)
    car = car.resize((int(car.width * k), int(car.height * k)), Image.LANCZOS)
    cx = (x0 + x1) // 2 - car.width // 2
    cy = y1 - car.height
    if shadow:
        sh = Image.new("L", (int(car.width * 1.2), int(car.height * 0.32)), 0)
        ImageDraw.Draw(sh).ellipse((0, 0, sh.width - 1, sh.height - 1), fill=215)
        sh = sh.filter(ImageFilter.GaussianBlur(sh.height * 0.18))
        img.paste((8, 6, 10), ((x0 + x1) // 2 - sh.width // 2, y1 - int(sh.height * 0.62)), sh)
    img.paste(car, (cx, cy), car)


def card(img: Image.Image, box, name: str, key: str, picked: str = "", in_use: bool = False, ticks: bool = False):
    """A car card. picked: "" (plain), "ring" (A1's gold outline) or "invert"
    (the name band turns cream with dark letters and the card grows a little)."""
    x0, y0, x1, y1 = box
    if picked == "invert":
        gx, gy = int((x1 - x0) * 0.05), int((y1 - y0) * 0.05)
        x0, y0, x1, y1 = x0 - gx, y0 - gy, x1 + gx, y1 + gy
    w, h = x1 - x0, y1 - y0
    band = max(30, int(h * 0.26))
    rect(img, (x0, y0, x1, y1), 14, vgrad((w, h), CARD + (255,), CARD_LO + (255,)),
         outline=GOLD if picked == "ring" else EDGE, width=3 if picked == "ring" else 1)
    if picked == "invert":
        rect(img, (x0, y1 - band, x1, y1), 14, CREAM, corners=(False, False, True, True))
    elif picked == "":
        rect(img, (x0, y1 - band, x1, y1), 14, BAND, corners=(False, False, True, True))
    place_car(img, key, (x0 + 10, y0 + 12, x1 - 10, y1 - band - 4))
    size = fit_text(name, int(band * 0.78), w - 24)
    text(img, (x0 + 12, y1 - band * 0.22), name, size, INK if picked == "invert" else CREAM)
    if in_use:
        t = "IN USE"
        tw = font(17).getbbox(t)[2]
        rect(img, (x1 - tw - 26, y0 + 8, x1 - 8, y0 + 34), 8, GREEN)
        text(img, (x1 - tw - 17, y0 + 28), t, 17, INK)
    if ticks and not in_use:  # the IN USE tag takes the tick's corner
        d = ImageDraw.Draw(img)
        d.ellipse((x1 - 30, y0 + 8, x1 - 10, y0 + 28), fill=GREEN)


def grid(img: Image.Image, box, cols: int, rows: int, gap: int, picked_style: str, ticks: bool = False):
    x0, y0, x1, y1 = box
    cw = (x1 - x0 - gap * (cols - 1)) // cols
    ch = (y1 - y0 - gap * (rows - 1)) // rows
    later = None
    for i, (name, key) in enumerate(CARS[: cols * rows]):
        cx = x0 + (i % cols) * (cw + gap)
        cy = y0 + (i // cols) * (ch + gap)
        b = (cx, cy, cx + cw, cy + ch)
        if name == PICKED:
            later = (b, name, key)  # drawn last so its growth sits over its neighbours
            continue
        card(img, b, name, key, in_use=(name == IN_USE), ticks=ticks)
    if later:
        card(img, later[0], later[1], later[2], picked=picked_style, ticks=ticks)


def filters(img: Image.Image, x: int, y: int, h: int, tab_w: int, gap: int, star_x: int | None = None):
    for i, t in enumerate(["ALL", "RWD", "FWD", "AWD"]):
        bx = x + i * (tab_w + gap)
        on = i == 0
        rect(img, (bx, y, bx + tab_w, y + h), 10, CREAM if on else BAND)
        text(img, (bx + tab_w // 2, y + h // 2), t, int(h * 0.5), INK if on else CREAM, "mm")
    sx = star_x if star_x is not None else x + 4 * (tab_w + gap)
    rect(img, (sx, y, sx + h + 8, y + h), 10, BAND)
    star(img, (sx + (h + 8) // 2, y + h // 2), h * 0.28, CREAM, filled=True)


def star(img: Image.Image, c, r: float, colour, filled: bool = False):
    import math
    pts = []
    for k in range(10):
        a = -math.pi / 2 + k * math.pi / 5
        rr = r if k % 2 == 0 else r * 0.45
        pts.append((c[0] + rr * math.cos(a), c[1] + rr * math.sin(a)))
    d = ImageDraw.Draw(img)
    if filled:
        d.polygon(pts, fill=colour)
    else:
        d.polygon(pts, outline=colour, width=3)


def chip(img: Image.Image, x: int, y: int, h: int, s: str):
    tw = font(int(h * 0.55)).getbbox(s)[2]
    rect(img, (x, y, x + tw + 22, y + h), 8, BAND)
    text(img, (x + 11 + tw // 2, y + h // 2), s, int(h * 0.55), CREAM, "mm")
    return x + tw + 22


def star_chip(img: Image.Image, x: int, y: int, h: int):
    rect(img, (x, y, x + h, y + h), 10, BAND, outline=EDGE, width=1)
    star(img, (x + h // 2, y + h // 2 + 1), h * 0.3, CREAM)
    return x + h


def drive(img: Image.Image, box):
    x0, y0, x1, y1 = box
    rect(img, box, 14, hgrad((x1 - x0, y1 - y0), ORANGE_A, ORANGE_B))
    text(img, ((x0 + x1) // 2, (y0 + y1) // 2), "DRIVE", int((y1 - y0) * 0.5), CREAM, "mm")


def customize_quiet(img: Image.Image, box):
    x0, y0, x1, y1 = box
    rect(img, box, 14, BAND, outline=CREAM, width=2)
    text(img, ((x0 + x1) // 2, (y0 + y1) // 2), "CUSTOMIZE", fit_text("CUSTOMIZE", int((y1 - y0) * 0.4), x1 - x0 - 30), CREAM, "mm")


def a1_button_row(img: Image.Image, x: int, y: int, scale: float = 1.0):
    row = a1().crop((60, 624, 812, 738))
    if scale != 1.0:
        row = row.resize((int(row.width * scale), int(row.height * scale)), Image.LANCZOS)
    img.paste(row, (x, y))


def name_line(img: Image.Image, x: int, baseline: int, size: int, with_star: bool):
    text(img, (x, baseline), PICKED, size, CREAM)
    nx = x + font(size).getbbox(PICKED)[2] + 16
    ch = int(size * 0.42)
    nx = chip(img, nx, baseline - ch - 6, ch, "AWD")
    if with_star:
        star_chip(img, nx + 10, baseline - ch - 6, ch)


def fix_krown_vik(img: Image.Image):
    """A1 spelled it KROWNVIK on its bottom-left card; the car is KROWN VIK."""
    ImageDraw.Draw(img).rectangle((854, 676, 1046, 722), fill=(38, 30, 46))
    text(img, (858, 716), "KROWN VIK", 40, CREAM)


def a1_left(img: Image.Image, box, with_star_inline: bool = False):
    """A1's left side redrawn in a box: the dusk name card with the car over its top."""
    x0, y0, x1, y1 = box
    w = x1 - x0
    card_top = y0 + int((y1 - y0) * 0.36)
    rect(img, (x0, card_top, x1, y1), 18,
         vgrad((w, y1 - card_top), (50, 38, 62, 255), (128, 78, 70, 255)), outline=(150, 110, 100), width=2)
    place_car(img, "batrol", (x0 + int(w * 0.18), y0, x0 + int(w * 0.82), y0 + int((y1 - y0) * 0.72)))
    size = int((y1 - y0) * 0.2)
    name_line(img, x0 + 26, y1 - 22, size, with_star_inline)


# ---------------------------------------------------------------------------
# The guides, one per layout direction.

def guide_grounded() -> Image.Image:
    """D1: no name card; BATROL stands on the road with its shadow, its name
    under its wheels; A1's buttons; A1's right panel unchanged."""
    img = base()
    img.paste(a1().crop((822, 84, W, H)), (822, 84))
    fix_krown_vik(img)
    place_car(img, "batrol", (60, 170, 740, 528), shadow=True)
    name_line(img, 64, 628, 104, False)
    a1_button_row(img, 50, 648, 1.0)
    return img


def guide_docked() -> Image.Image:
    """D2: the right panel becomes a dock flush to the screen's right and
    bottom edges; filters tight on the cards; left card and dock share the
    same top and bottom lines; the car stands inside its card."""
    img = base()
    rect(img, (836, 84, W, H), 22, PANEL, corners=(True, False, False, False))
    filters(img, 856, 100, 46, 92, 8, star_x=1300)
    grid(img, (856, 160, 1356, 752), 2, 3, 14, "ring", ticks=True)
    # left: the card runs from the cards' top line to just above the buttons
    rect(img, (40, 160, 816, 640), 18, vgrad((776, 480), (50, 38, 62, 255), (128, 78, 70, 255)),
         outline=(150, 110, 100), width=2)
    place_car(img, "batrol", (150, 186, 700, 520), shadow=True)
    name_line(img, 66, 618, 96, False)
    a1_button_row(img, 30, 648, 0.92)
    return img


def guide_nine() -> Image.Image:
    """D3: three columns of smaller cards, nine cars; the panel wider, the
    left side a little narrower."""
    img = base()
    rect(img, (760, 84, 1362, 756), 22, PANEL)
    filters(img, 776, 100, 44, 88, 8, star_x=1290)
    grid(img, (776, 158, 1346, 740), 3, 3, 12, "ring", ticks=True)
    a1_left(img, (40, 190, 730, 616))
    a1_button_row(img, 34, 636, 0.93)
    return img


def guide_invert() -> Image.Image:
    """D4: A1 as it is, with the cards redrawn: the picked card grows a little
    and its name band turns cream with dark letters; the ticks go (every card
    here is owned); IN USE becomes a small green tag on KAMRI."""
    img = a1_clean()
    rect(img, (840, 220, 1348, 736), 0, PANEL)
    grid(img, (848, 230, 1338, 727), 2, 3, 16, "invert")
    return img


def guide_actions() -> Image.Image:
    """D5: A1 as it is, with the star moved inline after the name and AWD,
    CUSTOMIZE quiet (dark, outlined) and DRIVE wide."""
    img = a1_clean()
    img.paste(Image.open(PLATE).convert("RGB").resize((W, H)).crop((40, 618, 822, 750)), (40, 618))
    star_chip(img, 470, 540, 48)
    customize_quiet(img, (60, 640, 300, 728))
    drive(img, (316, 640, 802, 728))
    return img


def guide_family() -> Image.Image:
    """D6: like the dealership page: the car big on the road, the grid down
    the right, the name and actions along the bottom on a dark fade, no box."""
    img = base()
    fade = vgrad((960, 230), (14, 10, 18, 0), (14, 10, 18, 225))
    img.paste(fade.convert("RGB"), (0, H - 230), fade.split()[3])
    place_car(img, "batrol", (120, 176, 880, 600), shadow=True)
    name_line(img, 40, 716, 92, True)
    customize_quiet(img, (512, 652, 704, 728))
    drive(img, (716, 652, 944, 728))
    rect(img, (972, 84, 1362, 756), 22, PANEL)
    filters(img, 986, 98, 38, 62, 6, star_x=1300)
    grid(img, (986, 148, 1348, 744), 2, 4, 10, "invert")
    return img


def guide_together() -> Image.Image:
    """D7: the good parts at once: the car on the road, the name under it with
    the star inline, a quiet CUSTOMIZE and a wide DRIVE, a flush dock with
    three columns and the inverted pick."""
    img = base()
    rect(img, (760, 84, W, H), 22, PANEL, corners=(True, False, False, False))
    filters(img, 780, 100, 44, 88, 8, star_x=1300)
    grid(img, (780, 160, 1356, 752), 3, 3, 12, "invert")
    place_car(img, "batrol", (50, 180, 720, 540), shadow=True)
    name_line(img, 54, 636, 100, True)
    customize_quiet(img, (44, 664, 272, 752))
    drive(img, (288, 664, 736, 752))
    return img


GUIDES = {
    "grounded": guide_grounded,
    "docked": guide_docked,
    "nine": guide_nine,
    "invert": guide_invert,
    "actions": guide_actions,
    "family": guide_family,
    "together": guide_together,
}

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, make in GUIDES.items():
        path = OUT / f"guide_{name}.png"
        make().save(path)
        print("wrote", path.relative_to(ROOT))
    a1_clean().save(OUT / "a1_clean.png")
    print("wrote", (OUT / "a1_clean.png").relative_to(ROOT))
