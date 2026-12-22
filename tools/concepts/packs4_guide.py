#!/usr/bin/env python3
"""The packs' fourth round, step 1 (2026-12-22, the owner: "cars seem out of
place from back drop"): each real car, photographed in Studio on black and on
white (shots4/raw_*), stood in its place as a GUIDE. The image model then
finishes that guide as one picture (packs4_jobs.json): the place's light on
the car, its reflection and shadow on the ground. packs4_cut.py cuts the
result into the store's pictures.

    python3 tools/concepts/packs4_guide.py
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

P = Path("assets/generated/ui/packs")
S = P / "shots4"
W, H = 2752, 1536
CAR_W, FOOT = 0.47, 0.62  # of the picture's width; the near tyre, of its height

def load(p):
    return np.asarray(Image.open(p).convert("RGB")).astype(np.float32) / 255

def cut(name):
    b, w = load(S / f"raw_{name}_0.jpg"), load(S / f"raw_{name}_1.jpg")
    ground = float(np.median(w[:40, :40]))
    a = np.clip((1 - np.clip((w - b).mean(2) / ground, 0, 1) - 0.13) / 0.8, 0, 1)
    near = Image.fromarray(((a > 0.6) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1.2))
    a *= np.clip(np.asarray(near).astype(np.float32) / 128, 0, 1)
    rgb = np.clip(np.where(a[..., None] > 0.004, b / np.maximum(a[..., None], 0.004), 0), 0, 1)
    im = Image.fromarray((np.dstack([rgb, a]) * 255).astype(np.uint8), "RGBA")
    ys, xs = np.where(a > 0.5)
    return im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))

for name, place, middle, horizon, ground, dark in (
    ("vip_back", "vip_place", 0.47, 0.475, (20, 22, 32), 0.75),
    ("starter_hero", "starter_place", 0.5, 0.5, None, 1),
):
    bg = Image.open(P / "concept2" / f"{place}.png").convert("RGB").resize((W, H), Image.LANCZOS)
    if ground:
        # A roof in front of the city: its horizon a little under the picture's middle.
        k = np.asarray(bg).astype(np.float32) * dark
        top = int(H * (horizon + 0.02))
        flat = np.empty((H - top, W, 3), np.float32)
        flat[:] = ground
        mirror = k[top - (H - top) if top >= H - top else 0:top][::-1][: H - top]
        flat[: len(mirror)] += mirror * 0.28
        k[top:] = flat
        bg = Image.fromarray(np.clip(k, 0, 255).astype(np.uint8))
    car = cut(name)
    w = int(W * CAR_W)
    h = int(w * car.height / car.width)
    car = car.resize((w, h), Image.LANCZOS)
    x, y = int(W * middle - w / 2), int(H * FOOT - h)
    bg.paste(car, (x, y), car)
    bg.save(S / f"guide_{name}.png")
    print(name, "car box", x, y, x + w, y + h)
