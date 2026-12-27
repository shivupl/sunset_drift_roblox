"""The pictures of the garage's Damage page: the desert dust and the nylon film.

  python3 tools/carbody/dustfilm.py OUT_DIR

Drawn here, not generated: one set serves all nine street cars, whose dust and
film pieces share a layout (measured on street-kits/import):
  Dust_Side   a whole flank, sill to waist (v 0 at the sill), nose to tail along
              u. The right flank has it mirrored, so it is drawn symmetrical;
              the wheels stand at u 0.21 and 0.785. On a bumper's own face u
              hardly changes: whatever is drawn at the ends is drawn out into
              bands there, so the ends are plain.
  Dust_Top    the bonnet, the roof and the boot, each 0..1 both ways.
  Dust_Screen the windscreen (v 0 at the wipers); Dust_Glass the rear one.
  Film        the bonnet's, the roof's and the boot's, colour and normal.
The first set (delivered with the kit) was a woven pattern at half this
strength; the owner, 2026-12-27: "the dirt/dust does not look realistic or good
at all".
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image

RNG = np.random.default_rng(0)
THIN, THICK = np.array([206, 176, 136.0]), np.array([166, 128, 86.0])  # the highway's sand, light and heavy


def noise(h, w, sx, sy):
    """Soft noise, 0..1, about sx by sy pixels a lump; runs on over its edges."""
    n = np.fft.rfft2(RNG.standard_normal((h, w)))
    fy, fx = np.fft.fftfreq(h)[:, None], np.fft.rfftfreq(w)[None, :]
    n = np.fft.irfft2(n * np.exp(-2 * (np.pi * 0.4) ** 2 * ((fx * sx) ** 2 + (fy * sy) ** 2)), (h, w))
    return np.clip(0.5 + (n - n.mean()) / (n.std() * 5), 0, 1)


def clouds(h, w, size, squash=1.0):
    out, amp = 0, 1
    total = 0
    while size > 3:
        out, total = out + amp * noise(h, w, size, size * squash), total + amp
        size, amp = size / 2.1, amp * 0.55
    out = out / total
    return np.clip((out - out.mean()) / (out.std() * 5) + 0.5, 0, 1)


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def grid(h, w):
    v, u = np.mgrid[0:h, 0:w]
    return (u + 0.5) / w, 1 - (v + 0.5) / h


def dust(alpha, shade):
    """Alpha 0..1; the colour goes from thin to thick with `shade`."""
    s = np.clip(shade, 0, 1)[..., None]
    rgb = THIN * (1 - s) + THICK * s
    return Image.fromarray(np.dstack([rgb, np.clip(alpha, 0, 0.94) * 255]).round().astype(np.uint8), "RGBA")


def side(h=512, w=2048):
    u, v = grid(h, w)
    ends = step(0.03, 0.17, u) * step(0.03, 0.17, 1 - u)  # 1 between the bumpers
    cloud = clouds(h, w, 260, 0.6) - 0.5
    fine = clouds(h, w, 26) - 0.5
    grain = noise(h, w, 2.2, 2.2) - 0.5
    runs = noise(h, w, 60, 420) * 0.6 + noise(h, w, 20, 260) * 0.4 - 0.5
    # Thrown up from the road: near solid at the sill, gone by the handles.
    edge = v + ends * (cloud * 0.3 + fine * 0.14 + runs * 0.22)
    body = 0.9 * (1 - step(-0.05, 0.8, edge)) ** 1.25
    # Off each wheel, round its arch.
    spray = 0
    for at in (0.21, 0.785):
        r = np.hypot((u - at) * 4.0, (v - 0.1) * 0.95) + ends * (cloud * 0.22 + fine * 0.16 + runs * 0.12)
        spray = np.maximum(spray, 0.62 * (1 - step(0.2, 0.82, r)))
    a = 1 - (1 - body) * (1 - spray)
    # What settled all over it.
    a = 1 - (1 - a) * (1 - 0.2 - 0.12 * ends * cloud * 2)
    # Runs, where it is neither solid nor thin.
    a *= 1 + ends * runs * 0.55 * step(0.1, 0.45, a) * (1 - 0.6 * step(0.6, 0.95, a))
    a *= 1 + ends * fine * 0.35 + grain * 0.22
    # Onto a bumper's face it comes in from the corner: its pieces stop short of
    # the middle.
    a *= step(0.012, 0.075, u) * step(0.012, 0.075, 1 - u)
    return dust(a, 0.9 * a + ends * (cloud * 0.35 + fine * 0.2) + grain * 0.2 - 0.05)


def top(h=1024, w=1024):
    cloud, fine = clouds(h, w, 420) - 0.5, clouds(h, w, 60) - 0.5
    grain = noise(h, w, 2.4, 2.4) - 0.5
    a = 0.46 + cloud * 0.38 + fine * 0.2
    # Where drops dried: small paler rings.
    u, v = np.mgrid[0:h, 0:w]
    spots = np.zeros((h, w))
    for _ in range(150):
        r = RNG.uniform(4, 13)
        d = np.hypot(u - RNG.uniform(0, h), v - RNG.uniform(0, w))
        spots = np.maximum(spots, np.exp(-((d - r) / 2.4) ** 2) * 0.5 - (d < r - 2) * 0.3 * RNG.uniform(0.4, 1))
    a = np.clip(a + spots * 0.22, 0.08, 1) * (1 + grain * 0.3)
    # Its pieces stop short of the panel's edges: thin there, unevenly.
    x, y = grid(h, w)
    rim = np.minimum(np.minimum(x, 1 - x), np.minimum(y, 1 - y)) + cloud * 0.1 + fine * 0.05
    a *= step(0.0, 0.17, rim)
    return dust(a, a * 0.9 + fine * 0.5 + grain * 0.3)


def glass(h=1024, w=1024, wipers=False):
    u, v = grid(h, w)
    cloud, fine = clouds(h, w, 380, 0.7) - 0.5, clouds(h, w, 50) - 0.5
    grain, runs = noise(h, w, 2.4, 2.4) - 0.5, noise(h, w, 24, 340) - 0.5
    a = 0.56 + cloud * 0.26 + fine * 0.16 + runs * 0.1 + 0.12 * (1 - step(0, 0.35, v))
    if wipers:
        # Each blade's sweep: clear, streaked along its arc, dust pushed up at the rim.
        clear, rim = np.zeros((h, w)), np.zeros((h, w))
        for x, y, near, far, lo, hi in ((0.30, -0.10, 0.20, 0.92, 38, 146), (0.72, -0.12, 0.20, 0.84, 42, 150)):
            dx, dy = (u - x) * 1.25, v - y
            r, t = np.hypot(dx, dy), np.degrees(np.arctan2(dy, dx))
            wob = (noise(1, w, 90, 1)[0][np.clip((r * w).astype(int), 0, w - 1)] - 0.5) * 0.4
            swept = step(near - 0.02, near + 0.03, r) * (1 - step(far - 0.012, far + 0.012, r)) * step(lo - 2, lo + 2, t) * (1 - step(hi - 2, hi + 2, t))
            clear = np.maximum(clear, swept * (0.9 + wob * 0.35))
            band = np.exp(-(((r - far - 0.012) / 0.016) ** 2)) * step(lo, lo + 8, t) * (1 - step(hi - 8, hi, t))
            rim = np.maximum(rim, band)
        a = (a + rim * 0.24 * (0.7 + fine)) * (1 - clear)
    a = np.clip(a, 0.03, 1) * (1 + grain * 0.3)
    return dust(a, a * 0.8 + fine * 0.5 + grain * 0.3)


def film(h=1024, w=1024):
    """Milky nylon: long creases where it was pulled, air under it."""
    y, x = np.mgrid[0:h, 0:w] / h
    height = clouds(h, w, 300) * 0.9
    for _ in range(26):  # creases, tapering off at both ends
        t = np.radians(RNG.normal(78, 24))
        cx, cy, long = RNG.uniform(0, 1), RNG.uniform(0, 1), RNG.uniform(0.12, 0.42)
        along = (x - cx) * np.cos(t) + (y - cy) * np.sin(t)
        across = -(x - cx) * np.sin(t) + (y - cy) * np.cos(t) + RNG.uniform(-0.5, 0.5) * along**2
        wide = RNG.uniform(0.0022, 0.006) * (1 + 1.5 * np.abs(along) / long)
        height += RNG.uniform(0.25, 0.7) * np.exp(-((across / wide) ** 2)) * np.clip(1 - (along / long) ** 2, 0, 1)
    for _ in range(38):  # bubbles
        r = RNG.uniform(0.005, 0.02)
        d = np.hypot((x - RNG.uniform(0, 1)) * RNG.uniform(0.7, 1.3), y - RNG.uniform(0, 1)) / r
        height += 0.35 * np.sqrt(np.clip(1 - d**2, 0, 1)) * min(r / 0.012, 1)
    gy, gx = np.gradient(height * 7)
    n = np.dstack([-gx, gy, np.ones_like(gx)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    normal = Image.fromarray(((n * 0.5 + 0.5) * 255).round().astype(np.uint8), "RGB")
    # The light side and the shaded side of every fold, in the picture itself:
    # on a white car nothing else tells the film from the paint.
    lit = np.clip((gx * 0.7 + gy) * 0.55, -1, 1)
    grey = 0.88 + lit * 0.3 + (clouds(h, w, 200) - 0.5) * 0.07
    rgb = np.clip(grey, 0, 1)[..., None] * np.array([240, 247, 255.0])
    # (No alpha: two see-through layers, this and the dust over it, would be
    # drawn in either order.)
    return Image.fromarray((rgb).round().astype(np.uint8), "RGB"), normal


def draw(job):
    global RNG
    name, seed, out = job
    RNG = np.random.default_rng(seed)
    if name == "Film":
        colour, normal = film()
        colour.save(out / "Film.png")
        normal.save(out / "Film_Normal.png")
    else:
        made = {"Dust_Side": side, "Dust_Top": top, "Dust_Glass": glass, "Dust_Screen": lambda: glass(wipers=True)}[name]()
        made.save(out / f"{name}.png")


if __name__ == "__main__":
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    names = ["Dust_Side", "Dust_Top", "Dust_Screen", "Dust_Glass", "Film"]
    with ProcessPoolExecutor(4) as pool:
        list(pool.map(draw, [(name, 1407 + i, out) for i, name in enumerate(names)]))
