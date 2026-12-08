"""Draws the SUNSET half-dials' art (client HudLab/SunsetSpeedos).

The owner, 2026-12-08: "try to fix/polish them all ... (fix text, functionality
for shifts(visually) and make them just look better". The faces hold no
lettering: the numerals are live text in the game's own face, so they stay
sharp on any screen. Sizes here must match SunsetSpeedos' specs (pivot, R).

    python3 tools/concepts/half_dials.py     -> assets/generated/ui/hud/dials/
"""
import os
import numpy as np
from PIL import Image, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "../../assets/generated/ui/hud/dials")
CREAM, RED, GROUND, BLACK = (255, 244, 232), (255, 74, 46), (20, 15, 28), (12, 9, 17)
W, H, PX, PY = 1024, 528, 512, 480  # a half-dial's canvas and its arc's centre
SWEEP = 84  # degrees either side of straight up
TOP, REDFROM = 7, 6  # the scale ends at 7 (x1000 rpm), red from 6


class Canvas:
    def __init__(self, w, h, cx, cy):
        self.w, self.h = w, h
        self.rgb = np.zeros((h, w, 3))
        self.a = np.zeros((h, w))
        y, x = np.mgrid[0:h, 0:w] + 0.5
        self.x, self.y = x - cx, y - cy
        self.r = np.hypot(self.x, self.y)
        self.deg = np.degrees(np.arctan2(self.x, -self.y))

    def over(self, color, alpha):
        a = np.clip(alpha, 0, 1)
        out = a + self.a * (1 - a)
        safe = np.where(out > 0, out, 1)
        self.rgb = (np.array(color) * a[..., None] + self.rgb * (self.a * (1 - a))[..., None]) / safe[..., None]
        self.a = out

    def ring(self, r0, r1, d0=None, d1=None):
        """Coverage of an annulus, between two angles if given."""
        m = np.clip(self.r - r0 + 0.5, 0, 1) * np.clip(r1 - self.r + 0.5, 0, 1)
        if d0 is not None:
            k = np.radians(1) * self.r
            m = m * np.clip((self.deg - d0) * k + 0.5, 0, 1) * np.clip((d1 - self.deg) * k + 0.5, 0, 1)
        return m

    def tick(self, deg, r0, r1, width, grow=0.0):
        """A straight tick, rounded at its ends."""
        a = np.radians(deg)
        along = self.x * np.sin(a) - self.y * np.cos(a)
        across = np.abs(self.x * np.cos(a) + self.y * np.sin(a))
        hw = width / 2
        over = np.maximum(np.maximum(r0 + hw - along, along - (r1 - hw)), 0)
        return np.clip(hw + grow - np.hypot(across, over) + 0.5, 0, 1)

    def save(self, name, under=None):
        # Colour bled under the see-through pixels, or the edges go dark when
        # Roblox scales the picture.
        rgb = np.where(self.a[..., None] > 0.004, self.rgb, np.array(CREAM) if under is None else under)
        arr = np.dstack([rgb, self.a * 255]).round().clip(0, 255).astype(np.uint8)
        Image.fromarray(arr, "RGBA").save(os.path.join(OUT, name + ".png"))


def blur(m, radius):
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(radius))) / 255.0


def at(k, sweep=SWEEP):
    return -sweep + 2 * sweep * k / TOP


def dish(c, r, centre, edge, color=GROUND, foot=44):
    """The smoked glass behind the numbers: darkest in the middle, and gone by
    the canvas's foot, so nothing ends in a straight cut."""
    t = np.clip(c.r / r, 0, 1)
    m = np.clip(r - c.r + 0.5, 0, 1) * (centre + (edge - centre) * t**2)
    s = np.clip((foot - c.y) / (foot + 60), 0, 1)
    c.over(color, m * s * s * (3 - 2 * s))


def ticks(c, majors, minors, per, color=CREAM, sweep=SWEEP, outline=0.0, glow=0.0, redminors=True):
    marks = []
    for i in range(TOP * per + 1):
        k = i / per
        if not redminors and k > REDFROM and i % per:
            continue
        r0, r1, w, alpha = majors if i % per == 0 else minors
        marks.append((c.tick(at(k, sweep), r0, r1, w), RED if k >= REDFROM else color, alpha, (at(k, sweep), r0, r1, w)))
    if outline:
        m = np.zeros((c.h, c.w))
        for _, _, _, g in marks:
            m = np.maximum(m, c.tick(*g, grow=outline))
        c.over(GROUND, m * 0.82)
    if glow:
        for hue in (color, RED):
            m = np.zeros((c.h, c.w))
            for t, col, alpha, _ in marks:
                if col is hue:
                    m = np.maximum(m, t * alpha)
            c.over(hue, blur(m, 9) * glow)
    for t, col, alpha, _ in marks:
        c.over(col, t * alpha)


def ring_face():
    """1 RING: a dark track the live sweep fills, ticks and numbers inside it.
    Three pictures of one size, laid over each other, so each fades by itself
    (SunsetSpeedos' LOOKS)."""
    R = 440
    c = Canvas(W, H, PX, PY)
    dish(c, R + 4, 0.80, 0.56)
    c.save("ring_glass", np.array(GROUND))
    c = Canvas(W, H, PX, PY)
    c.over(BLACK, c.ring(R * 0.905, R, at(0) - 1, at(TOP) + 1) * 0.55)
    c.over(RED, c.ring(R * 0.905, R, at(REDFROM), at(TOP) + 1) * 0.42)
    c.over(CREAM, c.ring(R - 1, R + 4, at(0) - 1, at(TOP) + 1) * 0.62)
    c.save("ring_track", np.where((c.r < R * 0.95)[..., None], np.array(BLACK), np.array(CREAM)))
    c = Canvas(W, H, PX, PY)
    ticks(c, (R * 0.825, R * 0.885, 9, 1), (R * 0.855, R * 0.885, 5, 0.5), 5)
    c.save("ring_marks")


def glow_face():
    """2 GLOW: a black backlit cluster under a thin metal bezel."""
    R, c = 440, Canvas(W, H, PX, PY)
    dish(c, R + 4, 0.93, 0.90, BLACK, 46)
    s = np.clip((20 - c.y) / 90, 0, 1)
    light = np.clip(-c.y / R, 0, 1)
    c.over((214, 208, 214), c.ring(R - 6, R + 4) * s * (0.16 + 0.72 * light**1.6))
    c.over(RED, c.ring(R * 0.915, R * 0.95, at(REDFROM), at(TOP)) * 0.5)
    ticks(c, (R * 0.83, R * 0.95, 11, 1), (R * 0.895, R * 0.95, 5, 0.72), 5, glow=0.55)
    c.save("glow_face")
    # The red zone lit, with its bloom: faded in as the shift comes up.
    c = Canvas(W, H, PX, PY)
    m = c.ring(R * 0.905, R * 0.955, at(REDFROM), at(TOP))
    c.over(RED, np.clip(blur(m, 20) * 1.1 + blur(m, 7) * 0.5, 0, 0.8))
    c.over((255, 98, 62), m)
    c.save("glow_red")


def arch_face():
    """3 ARCH: nothing behind it, every mark outlined to read over the road."""
    R, c = 412, Canvas(W, H, PX, PY)
    c.over(GROUND, np.maximum(c.ring(R - 11, R + 9, at(0) - 1, at(TOP) + 1), c.ring(R * 0.92 - 5, R + 9, at(REDFROM), at(TOP) + 1)) * 0.82)
    ticks(c, (R * 0.855, R, 12, 1), (R * 0.915, R, 7, 0.95), 5, outline=5, redminors=False)
    c.over(CREAM, c.ring(R - 5, R + 3, at(0), at(REDFROM)))
    c.over(RED, c.ring(R * 0.92, R + 3, at(REDFROM), at(TOP)))
    c.save("arch_face")


def bars_face():
    """4 BARS: smoked glass and the red zone's line over the live bars."""
    R, c = 432, Canvas(W, H, PX, PY)
    dish(c, R + 22, 0.80, 0.40)
    c.over(CREAM, c.ring(R * 1.025, R * 1.035, at(0) - 1.5, at(REDFROM) - 1.4) * 0.45)
    c.over(RED, c.ring(R * 1.02, R * 1.042, at(REDFROM) - 0.6, at(TOP) + 1.5))
    c.save("bars_face")


def blade_face():
    """5 BLADE: a low, wide horizon. The glass thins out toward both tips."""
    w, h, R = 1024, 356, 488
    c = Canvas(w, h, 512, 526)
    t = np.clip(R + 6 - c.r + 0.5, 0, 1)
    side = np.clip((60.5 - np.abs(c.deg)) / 22, 0, 1)
    foot = np.clip((-c.y - 170) / 70, 0, 1)
    c.over(GROUND, t * (side * side * (3 - 2 * side)) * (foot * foot * (3 - 2 * foot)) * 0.78)
    edge = np.clip((60 - np.abs(c.deg)) / 34, 0, 1)
    c.over(CREAM, c.ring(R + 5, R + 9) * edge * 0.8)
    c.save("blade_face")


def parts():
    # A bar for BARS and BLADE: wider at its outer end, white (tinted live).
    w, h, pad = 64, 192, 6
    y, x = np.mgrid[0:h, 0:w] + 0.5
    k = np.clip((y - pad) / (h - 2 * pad), 0, 1)
    hw = (w / 2 - pad) * (1 - 0.14 * k) - 5
    dx = np.maximum(np.abs(x - w / 2) - hw, 0)
    dy = np.maximum(np.maximum(pad + 5 - y, y - (h - pad - 5)), 0)
    a = np.clip(5 - np.hypot(dx, dy) + 0.5, 0, 1)
    white = np.full((h, w, 3), 255.0)
    Image.fromarray(np.dstack([white, a * 255]).astype(np.uint8), "RGBA").save(os.path.join(OUT, "bar.png"))

    # RING's sweep: the band's top half on a square round the dial's centre;
    # a turning UIGradient cuts it at the revs.
    c = Canvas(1024, 1024, 512, 512)
    R = 508
    c.over((255, 255, 255), c.ring(R * 0.915, R * 0.99, -SWEEP, SWEEP))
    c.save("ring_sweep")

    # The pointer (RING, ARCH): a dart, white inside a dark edge, tinted live.
    w, h = 96, 256
    y, x = np.mgrid[0:h, 0:w] + 0.5
    def dart(grow):
        k = np.clip((y - 14) / (h - 28), 0, 1)
        hw = 9 + 13 * (1 - k)
        dx = np.maximum(np.abs(x - w / 2) - hw, 0)
        dy = np.maximum(np.maximum(22 - y, y - (h - 22)), 0)
        return np.clip(8 + grow - np.hypot(dx, dy) + 0.5, 0, 1)
    edge, core = dart(8), dart(0)
    col = core[..., None] * 255.0 + (1 - core[..., None]) * np.array(GROUND)
    Image.fromarray(np.dstack([col, np.maximum(edge * 0.85, core) * 255]).astype(np.uint8), "RGBA").save(os.path.join(OUT, "dart.png"))

    # GLOW's needle, its light baked in: hot core, red-orange, bloom; its
    # inner end fades out instead of stopping at a hub.
    w, h = 128, 512
    y, x = np.mgrid[0:h, 0:w] + 0.5
    k = np.clip((y - 24) / (h - 24), 0, 1)
    def body(hw):
        dy = np.maximum(24 + 4 - y, 0)
        return np.clip(hw - np.hypot(np.maximum(np.abs(x - w / 2), 0), dy) + 0.5, 0, 1)
    fade = np.clip((1 - k) / 0.34, 0, 1)
    m = body(6 + 7 * k)
    bloom = np.clip(blur(m, 16) * 0.9, 0, 0.6) * fade
    c = Canvas(w, h, w / 2, h)
    c.over((255, 72, 34), bloom)
    c.over((255, 92, 48), m * fade)
    c.over((255, 206, 176), body(1.5 + 2.2 * k) * fade * 0.9)
    c.save("glow_needle")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for f in (ring_face, glow_face, arch_face, bars_face, blade_face, parts):
        f()
