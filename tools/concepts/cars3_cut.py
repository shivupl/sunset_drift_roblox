#!/usr/bin/env python3
"""Tidies the four cars of cars3_art_jobs.json (2026-12-23) between cutout.m
and ground_shadow.swift: the mask's soft skirt goes (a haze of the pale floor
round the car, seen on the menus' dusk), and the floor seen under the
Karolla's wing.

    cutout X_floor.png X_cut.png 0        (each car)
    python3 tools/concepts/cars3_cut.py
    ground_shadow X_floor.png X_cut.png final/X.png final/X_shadow.png
    python3 tools/concepts/cars3_cut.py shadows

`shadows`: the Karolla's long shadow ran out of its picture, so it fades to
nothing before its box ends; the Hailuks's is cut at y 0.5934 of the car (over
that were specks of its tail lamp).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

D = Path("assets/generated/ui/cars3")
# The gap under the Karolla's wing, in its 1376 x 768 picture.
GAP = (1050, 208, 1150, 262)

def shadows():
    p = D / "final/karolla_shadow.png"
    a = np.asarray(Image.open(p).convert("RGBA")).astype(np.float32).copy()
    k = np.clip((1 - np.arange(a.shape[1]) / a.shape[1]) / 0.35, 0, 1)
    a[..., 3] *= k * k * (3 - 2 * k)
    Image.fromarray(a.astype(np.uint8), "RGBA").save(p)
    p = D / "final/hailuks_shadow.png"
    im = Image.open(p)
    im.crop((0, 238, im.width, im.height)).save(p)

if "shadows" in sys.argv:
    shadows()
    sys.exit()

for car in ("hailuks", "kabris", "karolla", "altema"):
    floor = np.asarray(Image.open(D / f"{car}_floor.png").convert("RGB")).astype(np.float32)
    cut = Image.open(D / f"{car}_cut.png").convert("RGBA")
    a = cut.split()[3].filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.7))
    al = np.asarray(a).astype(np.float32)
    al = np.clip((al - 110) * 255 / 120, 0, 255)
    if car == "karolla":
        x0, y0, x1, y1 = GAP
        p = floor[y0:y1, x0:x1]
        flat = (p.max(2) - p.min(2) < 16) & (p.mean(2) > 165)
        keep = Image.fromarray((~flat * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.7))
        al[y0:y1, x0:x1] = np.minimum(al[y0:y1, x0:x1], np.asarray(keep))
    Image.fromarray(np.dstack([floor, al]).astype(np.uint8), "RGBA").save(D / f"{car}_cut.png")
