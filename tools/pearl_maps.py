"""Makes the Pearl paint's texture maps (MaterialVariant HajwalaPearl).

Roblox has no pearlescent material, and one colour per part cannot shimmer
(TUNING.md "Pearl in place of Chrome"). The paint is glossy metal under a
mother-of-pearl colour map: soft hues (cyan, violet, pink, gold) drifting
across the surface, which the part's Color multiplies.

    python3 tools/pearl_maps.py [out_dir]

Tileable. Upload the three PNGs (Studio's upload_image takes http URLs: serve
the folder on 127.0.0.1) and put their ids in default.project.json under
MaterialService.HajwalaPearl.

Tried first, 2026-12-18, and dropped: a field of fine tilted flakes (normal
map, 5 px cells, tilt up to 14 then 6 degrees, a faint hue per flake). Up
close it was sandy; from the driving camera it blurred to a flat matte at 3
studs a tile and to a rough hide at 12.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

SIZE = 512
NACRE_SAT = 0.42      # how much colour the hues carry; down = a quieter pearl
HUE_FROM = 0.5        # cyan
HUE_SPAN = 0.75       # round through blue, violet, pink and red to gold
METAL = 0.6           # 0.8 left a dark paint too dark: metal has no colour of its own
ROUGH = 20 / 255      # glossy
SEED = 11
# Low wave numbers only: whole waves across the tile, so it tiles and the
# hues change over panels, not over centimetres.
WAVES = [(1, 0), (0, 1), (1, 1), (1, -1), (2, 1), (1, 2), (2, -1), (3, 1)]


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "assets/generated/paint/pearl")
    out.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(SEED)
    y, x = np.mgrid[0:SIZE, 0:SIZE] / SIZE * 2 * np.pi
    n = np.zeros((SIZE, SIZE))
    for fx, fy in WAVES:
        n += rng.normal() / (fx * fx + fy * fy) ** 0.5 * np.sin(fx * x + fy * y + rng.random() * 6.283)
    n = (n - n.min()) / (n.max() - n.min())

    h6 = ((HUE_FROM + HUE_SPAN * n) % 1.0) * 6
    i = np.floor(h6).astype(int) % 6
    f = h6 - np.floor(h6)
    v = np.ones_like(f)
    p, q, t = 1 - NACRE_SAT, 1 - NACRE_SAT * f, 1 - NACRE_SAT * (1 - f)
    r = np.choose(i, [v, q, p, p, t, v])
    g = np.choose(i, [t, v, v, q, p, p])
    b = np.choose(i, [p, p, t, v, v, q])
    Image.fromarray((np.stack([r, g, b], -1) * 255).round().astype(np.uint8)).save(out / "pearl_color.png")

    for name, level in (("pearl_metalness.png", METAL), ("pearl_roughness.png", ROUGH)):
        Image.new("RGB", (64, 64), (round(level * 255),) * 3).save(out / name)
    print("wrote", sorted(q.name for q in out.glob("pearl_*.png")))


if __name__ == "__main__":
    main()
