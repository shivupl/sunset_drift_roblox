"""Draws the PC's three open speedometers (client HudLab/PcDials: SWEEP,
STRIP, CORNER).

The owner, 2026-12-17: "for the speedomoeter make way better options for me
to choose from as i am not a huge fan of the ones we have right now for the
PC layout". The fourteen before were all small round gauges on a dark disc
with fine print. These three have no disc: a big speed with the revs as one
thick line beside it, in three shapes.

    SWEEP   an open ring of seven thick pieces, one to a thousand, the last
            red; a soft shade inside it for the speed.
    STRIP   a row of 24 leaning bars, the menus' own lean; nothing behind
            but each bar's dark bed.
    CORNER  a quarter ring round the screen's own corner, shade from the
            corner out.

They hold no lettering (the speed, KM/H and gear are live text). Sizes are
dial px (a 620-high screen's), as PcDials' specs; keep the two in step.

    python3 tools/concepts/open_dials.py   -> assets/generated/ui/hud/dials/open_*.png
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
from half_dials import BLACK, GROUND, RED, REDFROM, TOP, Canvas  # noqa: E402

WHITE = (255, 255, 255)
GAP = 2.2  # degrees left open between two thousands (SWEEP)


def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def pieces(c, r0, r1, d0, d1, gap, lo=None, hi=None):
    """Seven pieces of a ring from d0 to d1, one to a thousand, a gap between
    them; only the part between lo and hi degrees if given."""
    m = np.zeros_like(c.r)
    step = (d1 - d0) / (int(TOP))
    for i in range(int(TOP)):
        a, b = d0 + step * i + gap / 2, d0 + step * (i + 1) - gap / 2
        if lo is not None:
            a, b = max(a, lo), min(b, hi)
        if b > a:
            m = np.maximum(m, c.ring(r0, r1, a, b))
    return m


def track(c, r0, r1, d0, d1, gap):
    """The dark bed the fill runs in, its last thousand red."""
    red0 = d0 + (d1 - d0) * REDFROM / TOP
    c.over(BLACK, pieces(c, r0, r1, d0, d1, gap) * 0.5)
    c.over(RED, pieces(c, r0 + 1, r1 - 1, d0, d1, gap, red0, d1) * 0.5)


def sweep():
    S, N = 196, 784
    k = N / S
    R0, R1 = 79 * k, 90 * k
    c = Canvas(N, N, N / 2, N / 2)
    c.over(GROUND, 0.5 * (1 - smooth((c.r - 0.5 * R0) / (0.48 * R0))))
    track(c, R0, R1, -135, 135, GAP)
    c.save("open_sweep_bed", np.array(GROUND))
    for name, lo, hi in (("open_sweep_a", -135, 45), ("open_sweep_b", 43, 135)):
        c = Canvas(N, N, N / 2, N / 2)
        c.over(WHITE, pieces(c, R0 + 1.3 * k, R1 - 1.3 * k, -135, 135, GAP, lo, hi))
        c.save(name, np.array(WHITE))


CORNER_FROM, CORNER_TO = -85.0, -5.0


def corner():
    S = 204
    R0, R1 = 180, 192
    N = 816
    k = N / S
    c = Canvas(N, N, N, N)  # the ring's centre is the picture's bottom right corner
    c.over(GROUND, 0.62 * (1 - smooth((c.r - 0.3 * R0 * k) / (0.62 * R0 * k))))
    track(c, R0 * k, R1 * k, CORNER_FROM, CORNER_TO, 1.1)
    c.save("open_corner_bed", np.array(GROUND))
    # The fill: a square about the ring's centre, so one turning gradient
    # through its middle cuts it at the revs. Only its upper left is drawn.
    N = 1024
    k = (N / 2) / S
    c = Canvas(N, N, N / 2, N / 2)
    c.over(WHITE, pieces(c, (R0 + 1.3) * k, (R1 - 1.3) * k, CORNER_FROM, CORNER_TO, 1.1))
    c.save("open_corner_fill", np.array(WHITE))


# STRIP: 24 bars, 8.2 apart, each 5.4 wide and 16 high, its top 3.4 right of
# its foot (the menus' lean, about 12 degrees).
BARS, PITCH, BAR_W, BAR_H, LEAN = 24, 8.2, 5.4, 16.0, 3.4


def bar(c, cx, cy, k, grow=0.0):
    """One leaning bar's coverage, centred at cx, cy (canvas px from its
    origin); k art px per dial px."""
    y = c.y - cy
    x = c.x - cx + y * (LEAN / BAR_H)
    return np.clip((BAR_W / 2 + grow) * k - np.abs(x) + 0.5, 0, 1) * np.clip((BAR_H / 2 + grow) * k - np.abs(y) + 0.5, 0, 1)


def strip():
    k = 4
    w = (BARS - 1) * PITCH + BAR_W + LEAN
    pad = 2
    W, H = int(round((w + 2 * pad) * k)), int(round((BAR_H + 2 * pad) * k))
    c = Canvas(W, H, 0, H / 2)
    dark = np.zeros_like(c.r)
    red = np.zeros_like(c.r)
    for i in range(BARS):
        cx = (pad + LEAN / 2 + BAR_W / 2 + i * PITCH) * k
        dark = np.maximum(dark, bar(c, cx, 0, k, 0.7))
        if TOP * i / BARS >= REDFROM - 0.2:
            red = np.maximum(red, bar(c, cx, 0, k))
    c.over(BLACK, dark * 0.5)
    c.over(RED, red * 0.5)
    c.save("open_strip_bed", np.array(BLACK))
    print("strip bed", W / k, H / k, "dial px; bars span", w)
    k = 8
    W, H = int(round((BAR_W + LEAN + 2) * k)), int(round((BAR_H + 2) * k))
    c = Canvas(W, H, W / 2, H / 2)
    c.over(WHITE, bar(c, 0, 0, k))
    c.save("open_seg", np.array(WHITE))
    print("seg", W / k, H / k, "dial px")


if __name__ == "__main__":
    sweep()
    corner()
    strip()
