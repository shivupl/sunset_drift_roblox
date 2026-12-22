#!/usr/bin/env python3
"""The packs' fourth round, step 2 (2026-12-22, the owner: "cars seem out of
place from back drop", "see if u can make the effect on the exhaust for the
ghost live on the store pages", "the camry should show the interior", "for
the lighting/backdrop i feel like it looked better before"):

  scenes   TODAY's banner, the panel it opens into and a PASSES card, all cut
           from one finished picture of the pack's real car (packs4_guide.py,
           packs4_jobs.json: vip_a, starter_a); the Starter's panel with its
           cabin let in at the right
  flame    the game's own blue flame, recorded in Studio on black (the
           emitters at a quarter speed; shots4/flame, 33 ms of flame apart),
           as a sheet of 3 x 8 frames that loops
  far      the showrooms' backdrops: the third round's sharp paintings in
           the second round's light, 4 uploads wide, and the sky over them

    python3 tools/concepts/packs4_cut.py [scenes] [flame] [far]

Prints where the exhausts' flame stands in each scene (Make.art.packFlame).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

P = Path("assets/generated/ui/packs")
S, OUT = P / "shots4", P / "final4"
BANNER = Image.open("assets/generated/ui/today2/final/banner_mask.png").convert("RGBA").split()[3]
PANEL = Image.open("assets/generated/ui/store8/final/setopen_mask.png").convert("RGBA").split()[3]
B, A = BANNER.width / BANNER.height, PANEL.width / PANEL.height
CARD = (1024, 988)
want = sys.argv[1:] or ["scenes", "flame", "far"]

# The flame: its box in the recording, the two tips' mouths there, and in vip_a.
BOX = (1295, 700, 1915, 900)
TIPS_VIDEO = ((1331, 798), (1519, 758))
TIPS_ART = ((3428, 1820), (3770, 1747))
K = (TIPS_ART[1][0] - TIPS_ART[0][0]) / (TIPS_VIDEO[1][0] - TIPS_VIDEO[0][0])

def region(im, x, y, w, aspect, size):
    """A piece of the picture; past an edge the picture runs back."""
    h = int(w / aspect)
    pad = (max(0, -x), max(0, -y), max(0, x + w - im.width), max(0, y + h - im.height))
    k = np.asarray(im.crop((max(x, 0), max(y, 0), min(x + w, im.width), min(y + h, im.height))))
    if any(pad):
        k = np.pad(k, ((pad[1], pad[3]), (pad[0], pad[2]), (0, 0)), mode="reflect")
    return Image.fromarray(k).resize(size, Image.LANCZOS)

def masked(im, mask, name):
    im = im.convert("RGBA")
    im.putalpha(mask)
    im.save(OUT / name)

def flame_at(name, x, y, w, aspect):
    h = w / aspect
    fx = TIPS_ART[0][0] - (TIPS_VIDEO[0][0] - BOX[0]) * K
    fy = TIPS_ART[0][1] - (TIPS_VIDEO[0][1] - BOX[1]) * K
    fw, fh = (BOX[2] - BOX[0]) * K, (BOX[3] - BOX[1]) * K
    print(name, "flame x %.4f y %.4f w %.4f h %.4f" % ((fx - x) / w, (fy - y) / h, fw / w, fh / h))

if "scenes" in want:
    vip = Image.open(S / "vip_a.png").convert("RGB")
    # The showroom's night: its darks are black, not navy (the paint is
    # "royal black"), and the lights stay as they are.
    k = np.asarray(vip).astype(np.float32) / 255
    lum = k @ np.array([0.3, 0.59, 0.11], np.float32)
    t = np.clip((0.3 - lum) / 0.22, 0, 1)[..., None]
    k = k * (1 - 0.7 * t) + lum[..., None] * np.array([1.0, 0.98, 1.06], np.float32) * 0.7 * t
    vip = Image.fromarray((np.clip(k * (1 - 0.28 * t), 0, 1) * 255).astype(np.uint8))
    starter = Image.open(S / "starter_a.png").convert("RGB")
    cabin = Image.open(S / "cabin.png").convert("RGB")
    cuts = {"banner": (-618, 566, 5300, B), "panel": (790, 656, 4200, A), "card": (1160, 0, 3315, CARD[0] / CARD[1])}
    for name, cut in cuts.items():
        flame_at("vip " + name, *cut)
    masked(region(vip, *cuts["banner"], BANNER.size), BANNER, "vip_banner.png")
    masked(region(vip, *cuts["panel"], PANEL.size), PANEL, "vip_panel.png")
    region(vip, *cuts["card"], CARD).save(OUT / "vip_card.png")
    masked(region(starter, -240, 620, 4700, B, BANNER.size), BANNER, "starter_banner.png")
    region(starter, 1300, 137, 2900, CARD[0] / CARD[1], CARD).save(OUT / "starter_card.png")
    # The Starter's panel: its car at the left, its cabin let in at the
    # right, leaning as the panel does.
    big = (PANEL.width * 3, PANEL.height * 3)
    panel = region(starter, 1200, 570, 4304, A, big)
    x0, x1, y0, y1, lean = 0.69, 0.985, 0.15, 0.445, 0.083
    W, H = big
    top = [((x0 - lean * y0) * W, y0 * H), ((x1 - lean * y0) * W, y0 * H)]
    low = [((x1 - lean * y1) * W, y1 * H), ((x0 - lean * y1) * W, y1 * H)]
    corners = [tuple(map(int, c)) for c in top + low]
    left, right = min(c[0] for c in corners), max(c[0] for c in corners)
    tall = corners[2][1] - corners[0][1]
    wide = right - left
    view = region(cabin, 250, 480, 5000, wide / tall, (wide, tall))
    hole = Image.new("L", big, 0)
    ImageDraw.Draw(hole).polygon(corners, fill=255)
    hole = hole.filter(ImageFilter.GaussianBlur(9)).point(lambda v: max(0, min(255, (v - 118) * 18)))
    rim = hole.filter(ImageFilter.MaxFilter(9))
    drop = hole.filter(ImageFilter.GaussianBlur(26)).point(lambda v: int(v * 0.55))
    panel.paste((26, 16, 34), (0, 0), drop)
    panel.paste((232, 184, 109), (0, 0), rim)
    layer = Image.new("RGB", big)
    layer.paste(view, (left, corners[0][1]))
    panel.paste(layer, (0, 0), hole)
    masked(panel.resize(PANEL.size, Image.LANCZOS), PANEL, "starter_panel.png")
    # The cabin alone, for its card in the showroom.
    tile = region(cabin, 1000, 620, 3600, 1.5, (512, 341)).convert("RGBA")
    round_ = Image.new("L", (1024, 682), 0)
    ImageDraw.Draw(round_).rounded_rectangle((0, 0, 1023, 681), 70, fill=255)
    tile.putalpha(round_.resize((512, 341), Image.LANCZOS))
    tile.save(OUT / "cabin_tile.png")

if "flame" in want:
    N, LAP, CW, CH = 24, 4, 341, 110
    base = Image.open(S / "raw_vip_back_0.jpg").convert("RGB").resize((1984, 1120), Image.LANCZOS).crop(BOX)
    base = np.asarray(base).astype(np.float32) / 255
    fire = []
    for i in range(N + LAP):
        f = np.asarray(Image.open(S / "flame" / f"{i:02d}.png").convert("RGB").crop(BOX)).astype(np.float32) / 255
        k = np.clip(f - base - 0.05, 0, 1) * 1.12
        # (Its light on the bumper between the tips comes out green: the
        # flame itself is never greener than it is blue.)
        k *= np.clip((k[..., 2:] - k[..., 1:2]) * 12 + 1, 0, 1)
        fire.append(np.asarray(Image.fromarray((np.clip(k, 0, 1) * 255).astype(np.uint8)).resize((CW, CH), Image.BOX)).astype(np.float32) / 255)
    # The end runs into the start.
    for i in range(LAP):
        t = (i + 1) / (LAP + 1)
        fire[i] = fire[i] * t + fire[N + i] * (1 - t)
    sheet = np.zeros((1024, 1024, 4), np.float32)
    v, u = np.mgrid[0:CH, 0:CW]
    # (No frame may touch its neighbour's: each fades out at its box's edges.)
    edge = np.clip(np.minimum.reduce([u, CW - 1 - u, v, CH - 1 - v]) / 7, 0, 1)
    for i in range(N):
        k = fire[i] * edge[..., None]
        a = np.clip(k.max(2) * 1.25, 0, 1)
        rgb = np.where(a[..., None] > 0.004, k / np.maximum(a[..., None], 0.004), (0.25, 0.2, 1.0))
        y, x = (i // 3) * CH, (i % 3) * CW
        sheet[y:y + CH, x:x + CW] = np.dstack([np.clip(rgb * 1.12, 0, 1), a])
    Image.fromarray((sheet * 255 + 0.5).astype(np.uint8), "RGBA").save(OUT / "flame.png")
    print("flame frames", N, "cell", CW, CH)

if "far" in want:
    SPAN = 26 * np.radians(100)
    def soft(im):
        """Its light alone: what is left past about a fiftieth of its width."""
        small = im.resize((im.width // 16, im.height // 16), Image.BOX).filter(ImageFilter.GaussianBlur(im.width / 16 / 55))
        return np.asarray(small.resize(im.size, Image.BICUBIC)).astype(np.float32)
    for name, horizon, level in (("vip", 0.497, 2.0), ("starter", 0.51, 5.9)):
        new = Image.open(P / "shots3" / f"{name}_place.png").convert("RGB")
        old = Image.open(P / "concept2" / f"{name}_place.png").convert("RGB").resize(new.size, Image.LANCZOS)
        k = np.asarray(new).astype(np.float32) * np.clip((soft(old) + 3) / (soft(new) + 3), 0.2, 2.2)
        im = Image.fromarray(np.clip(k, 0, 255).astype(np.uint8))
        W, H = im.size
        px = W / SPAN
        foot = int(horizon * H + level * px)
        top = foot - W // 4
        band = im.crop((0, top, W, foot)).resize((4096, 1024), Image.LANCZOS)
        for i in range(4):
            band.crop((i * 1024, 0, i * 1024 + 1024, 1024)).save(OUT / f"{name}_far_{i + 1}.png")
        sky = im.crop((0, 0, W, top)).filter(ImageFilter.GaussianBlur(3)).resize((1024, max(64, round(1024 * top / W))), Image.LANCZOS)
        sky.save(OUT / f"{name}_sky.png")
        print(name, "sky", sky.size, "sky m", round(top / px, 2), "top colour", np.asarray(sky)[:6].reshape(-1, 3).mean(0).round())
