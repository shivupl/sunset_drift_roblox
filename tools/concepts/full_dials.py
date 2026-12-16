"""Draws the PC's full round versions of the five SUNSET half dials (client
HudLab/PcDials: RING, GLOW, ARCH, BARS, BLADE).

The owner, 2026-12-16: "basically recreate variants of the same quality of the
'afters' in this artifact but for a full dial" (the five half dials polished
2026-12-08, tools/concepts/half_dials.py). These are the same faces drawn on
the PC dial's scale: 0 to 7 thousand over -135..135 degrees (0 straight up,
clockwise), red from 6, the open foot at the bottom. They hold no lettering:
the numerals, speed and gear are live text. Every piece shares one 768 px
square whose side is the dial's (PcDials SIZE, 176 px at 620 high), so the
HUD lays each over the others at the same size. Radii below are dial px
(r = 88), times K for the art; keep them in step with PcDials' FULL specs.

    python3 tools/concepts/full_dials.py   -> assets/generated/ui/hud/dials/full_*.png
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
from half_dials import BLACK, CREAM, GROUND, OUT, RED, REDFROM, TOP, Canvas, blur, ticks  # noqa: E402

N = 768  # the art's side
C = N / 2  # its centre
K = N / 176  # art px per dial px
SWEEP = 135  # degrees either side of straight up


def at(k):
    return -SWEEP + 2 * SWEEP * k / TOP


def canvas():
    return Canvas(N, N, C, C)


def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def save(c, name, under=None):
    c.save("full_" + name, under)


def disc(c, r, centre, edge, color=GROUND):
    """Smoked glass: darkest in the middle, lighter toward its edge."""
    t = np.clip(c.r / r, 0, 1)
    c.over(color, np.clip(r - c.r + 0.5, 0, 1) * (centre + (edge - centre) * t**2))


def marks(c, R, majors, minors, **kw):
    """half_dials' ticks on this scale; widths given for the half dials'
    R 440 art are scaled to this R."""
    s = R / 440
    (a0, a1, aw, aa), (b0, b1, bw, ba) = majors, minors
    ticks(c, (a0 * R, a1 * R, aw * s, aa), (b0 * R, b1 * R, bw * s, ba), 5, sweep=SWEEP, **kw)


def ring():
    """RING: smoked glass, a dark track the live sweep fills, ticks inside
    it. The sweep comes in two pieces (each under 180 degrees, so one turning
    UIGradient can cut it at the revs): A from 0 to 45 degrees past the top,
    B from 43 to the end, overlapping so no seam shows."""
    R = 80 * K
    s = R / 440
    c = canvas()
    disc(c, R + 4 * K, 0.80, 0.58)
    c.over(CREAM, c.ring(R + 3.4 * K, R + 4 * K) * 0.16)  # the glass's edge
    c.over(BLACK, c.ring(R * 0.905, R, at(0) - 1, at(TOP) + 1) * 0.55)
    c.over(RED, c.ring(R * 0.905, R, at(REDFROM), at(TOP) + 1) * 0.42)
    c.over(CREAM, c.ring(R - 1 * s, R + 4 * s, at(0) - 1, at(TOP) + 1) * 0.62)
    marks(c, R, (0.825, 0.885, 9, 1), (0.855, 0.885, 5, 0.5))
    save(c, "ring_face", np.array(GROUND))
    for name, d0, d1 in (("ring_sweep_a", at(0), 45), ("ring_sweep_b", 43, at(TOP))):
        c = canvas()
        c.over((255, 255, 255), c.ring(R * 0.912, R * 0.99, d0, d1))
        save(c, name)


def glow():
    """GLOW: a black backlit cluster under a thin metal bezel lit from above."""
    R = 80 * K
    s = R / 440
    c = canvas()
    disc(c, R + 4 * s, 0.93, 0.90, BLACK)
    light = np.clip(-c.y / R, 0, 1)
    c.over((214, 208, 214), c.ring(R - 6 * s, R + 4 * s) * (0.16 + 0.72 * light**1.6))
    c.over(RED, c.ring(R * 0.915, R * 0.95, at(REDFROM), at(TOP)) * 0.5)
    marks(c, R, (0.83, 0.95, 11, 1), (0.895, 0.95, 5, 0.72), glow=0.55)
    save(c, "glow_face", np.array(BLACK))
    # The red zone lit, with its bloom: faded in as the shift comes up.
    c = canvas()
    m = c.ring(R * 0.905, R * 0.955, at(REDFROM), at(TOP))
    c.over(RED, np.clip(blur(m, 20 * s) * 1.1 + blur(m, 7 * s) * 0.5, 0, 0.8))
    c.over((255, 98, 62), m)
    save(c, "glow_red", np.array(RED))


def arch():
    """ARCH: nothing behind it, every mark outlined to read over the road.
    Its arc is smaller than the others' (70), so the seven shift lamps fit
    over the top inside the dial's square."""
    R = 70 * K
    s = R / 412
    c = canvas()
    c.over(GROUND, np.maximum(c.ring(R - 11 * s, R + 9 * s, at(0) - 1, at(TOP) + 1), c.ring(R * 0.92 - 5 * s, R + 9 * s, at(REDFROM), at(TOP) + 1)) * 0.82)
    # half_dials' ARCH ticks, its widths for R 412 (marks scales by R/440).
    k = 440 / 412
    marks(c, R, (0.855, 1.0, 12 * k, 1), (0.915, 1.0, 7 * k, 0.95), outline=5 * s, redminors=False)
    c.over(CREAM, c.ring(R - 5 * s, R + 3 * s, at(0), at(REDFROM)))
    c.over(RED, c.ring(R * 0.92, R + 3 * s, at(REDFROM), at(TOP)))
    save(c, "arch_face", np.array(GROUND))


def bars():
    """BARS: smoked glass and the red zone's line round the live bars."""
    R = 80 * K
    s = R / 432
    c = canvas()
    disc(c, R + 18 * s, 0.80, 0.42)
    c.over(CREAM, c.ring(R * 1.025, R * 1.035, at(0) - 1.5, at(REDFROM) - 1.0) * 0.45)
    c.over(RED, c.ring(R * 1.02, R * 1.042, at(REDFROM) - 0.4, at(TOP) + 1.0))
    save(c, "bars_face", np.array(GROUND))


def blade():
    """BLADE: thin glass that fades out toward both tips of the arc (the
    open foot), and a fine rim over the bars."""
    R = 82 * K
    s = R / 488
    c = canvas()
    foot = smooth((0.72 * R - c.y) / (0.62 * R))  # full above the middle, gone by the foot
    t = np.clip(R + 6 * s - c.r + 0.5, 0, 1)
    c.over(GROUND, t * foot * 0.78)
    edge = smooth((at(TOP) + 4 - np.abs(c.deg)) / 40)
    c.over(CREAM, c.ring(R + 5 * s, R + 9 * s) * edge * 0.8)
    save(c, "blade_face", np.array(GROUND))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for f in (ring, glow, arch, bars, blade):
        f()
