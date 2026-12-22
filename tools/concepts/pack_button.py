"""The packs' button (UI/Components/Button `soft`): the store's leaning chip
with rounder corners (and the thin light round its rim, not used since
2026-12-23). White, for nine-slicing
and tinting: 512x256, the lean of Make.bannerLean (40 over 298).

    python3 tools/concepts/pack_button.py
"""
import math
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

OUT = Path(__file__).resolve().parents[2] / "assets/generated/ui/packs/button"
W, H, SS = 512, 256, 4
LEAN = H * 40 / 298
RADIUS = 60  # of 256: the store's tabs are about 40, the old chip 12
RIM = 7


def mask(inset: float) -> Image.Image:
    """The shape shrunk by `inset`: a polygon of its core, grown by a disc."""
    r = RADIUS - inset
    # The core's corners: where a disc of RADIUS touches both sides.
    slope = LEAN / H
    side = RADIUS * math.hypot(1, slope)
    def x(y: float, left: bool) -> float:
        edge = LEAN * (1 - y / H)
        return edge + side if left else W - LEAN + edge - side
    top, foot = RADIUS, H - RADIUS
    core = [(x(top, True), top), (x(top, False), top), (x(foot, False), foot), (x(foot, True), foot)]
    im = Image.new("L", (W * SS, H * SS), 0)
    d = ImageDraw.Draw(im)
    pts = [(a * SS, b * SS) for a, b in core]
    d.polygon(pts, fill=255)
    for a, b in zip(pts, pts[1:] + pts[:1]):
        d.line([a, b], fill=255, width=int(2 * r * SS))
    for a, b in pts:
        d.ellipse([a - r * SS, b - r * SS, a + r * SS, b + r * SS], fill=255)
    return im


def save(name: str, m: Image.Image) -> None:
    out = Image.new("RGBA", (W, H), (255, 255, 255, 0))
    out.putalpha(m.resize((W, H), Image.LANCZOS))
    out.save(OUT / name)
    print(name, out.getchannel("A").getbbox())


OUT.mkdir(parents=True, exist_ok=True)
full = mask(0)
save("chip.png", full)
save("chip_rim.png", ImageChops.subtract(full, mask(RIM)))
