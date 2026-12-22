#!/usr/bin/env python3
"""Cuts the packs' key art (concept2/*_full.png, 2754 x 1536) and backdrops
into the game's pictures (2026-12-22). Every car layer is the painting's own
car, cut out where it stands (cutout.m, side 0), so laid over its picture it
lies exactly on itself and only what leaves the frame is new.

    python3 tools/concepts/packs2_cut.py
"""
from pathlib import Path
import numpy as np
from PIL import Image

D = Path("assets/generated/ui/packs/concept2")
OUT = Path("assets/generated/ui/packs/final2")
OUT.mkdir(exist_ok=True)
CARD = Image.open("assets/generated/ui/passes/final/passcard_fill.png").convert("RGBA").split()[3]
BANNER = Image.open("assets/generated/ui/today2/final/banner_mask.png").convert("RGBA").split()[3]
# left, top, width in the painting: the poster's crop and the banner's.
CROP = {
    "vip": {"card": (1235, 105, 1300), "banner": (354, 441, 2400)},
    "starter": {"card": (1130, 40, 1440), "banner": (154, 417, 2600)},
}
# A car layer reaches past its frame by these shares of its width and height.
CARD_OVER = (0.08, 0.0)
BANNER_OVER = (0.0, 0.32)

def bleed(im):
    """Colour under the clear pixels, so an edge does not fringe dark."""
    a = np.asarray(im).astype(np.float32)
    al = a[..., 3:4] / 255
    small = Image.fromarray(np.concatenate([a[..., :3] * al, al * 255], 2).astype(np.uint8), "RGBA")
    k = small.resize((max(1, im.width // 24), max(1, im.height // 24)), Image.BOX).resize(im.size, Image.BILINEAR)
    b = np.asarray(k).astype(np.float32)
    fill = b[..., :3] / np.maximum(b[..., 3:4] / 255, 0.02)
    rgb = a[..., :3] * al + np.clip(fill, 0, 255) * (1 - al)
    return Image.fromarray(np.concatenate([rgb, a[..., 3:4]], 2).astype(np.uint8), "RGBA")

def window(im, x, y, w, h):
    out = Image.new("RGBA", (int(w), int(h)))
    out.paste(im, (-int(x), -int(y)))
    return out

for p in ("vip", "starter"):
    full = Image.open(D / f"{p}_full.png").convert("RGB")
    car = Image.open(D / f"{p}_car.png").convert("RGBA")
    # (The mask's soft skirt, a haze of the road round the tail, goes.)
    car.putalpha(car.split()[3].point(lambda v: max(0, min(255, int((v - 150) * 255 / 85)))))
    W, H = full.size
    for i, side in enumerate("ab"):
        full.crop((i * W // 2, 0, i * W // 2 + W // 2, H)).resize((1024, 1024), Image.LANCZOS).save(OUT / f"{p}_front_{side}.png")
    for kind, mask, over in (("card", CARD, CARD_OVER), ("banner", BANNER, BANNER_OVER)):
        x, y, w = CROP[p][kind]
        h = w * mask.height / mask.width
        art = full.crop((x, y, x + w, int(y + h))).resize(mask.size, Image.LANCZOS).convert("RGBA")
        art.putalpha(mask)
        art.save(OUT / f"{p}_{kind}.png")
        ox, oy = over[0] * w, over[1] * h
        layer = window(car, x - ox, y - oy, w + 2 * ox, h + oy)
        k = 1024 / layer.width
        bleed(layer.resize((1024, int(layer.height * k)), Image.LANCZOS)).save(OUT / f"{p}_{kind}_car.png")
    # The showroom's backdrop, in two halves.
    place = Image.open(D / f"{p}_place.png").convert("RGB")
    for i, side in enumerate("ab"):
        place.crop((i * W // 2, 0, i * W // 2 + W // 2, H)).resize((1024, 1024), Image.LANCZOS).save(OUT / f"{p}_place_{side}.png")
for f in sorted(OUT.iterdir()):
    print(f.name, Image.open(f).size, f.stat().st_size // 1024, "KB")
