#!/usr/bin/env python3
"""The PC's detailed round dials (src/client/HudLab/PcDials.luau, 2026-12-16).

The owner: "make way more detailed better odometer ideas we had created some
better ones before". The better ones were the rendered clusters of the HUD
trial (hud-variants, 2026-10-07: STREET's white-face tacho in a knurled bezel,
STREET D's smoked one in its SODIUM and CARBON finishes), made by this kit.
These four are drawn the same way on the PC dial's own scale and layout:

  street  STREET's aftermarket tacho: a warm cream face in a knurled
          dusk-black bezel, ink print, a red needle, a shift lamp
  dusk    a factory gauge at night: a smoked plum face in a sand-gold ring,
          backlit cream print, a lit orange needle
  carbon  a race gauge: carbon weave in a sunset-orange anodised knurl,
          white print, an orange needle, a shift lamp
  sand    a turned sand-gold face in a polished bezel, ink print, an ink
          needle

Per dial: <id>_face (bezel, face, print, the speed window, the lamp's
housing), <id>_needle (pointing up from the centre), <id>_top (the cover
glass and the centre cap). Shared: needle_shadow (the HUD offsets it, so it
stays down-right) and lamp_on (the lit lens over the housing). The speed and
gear are live text in the HUD, over the window and the cap.

The scale: 0 to 7 thousand r/min over -135..135 degrees (0 straight up,
clockwise, as Roblox turns a GUI object), red from 6, as PcDials' TOP and
RED. Every radius is px of the 768 canvas; the dial's rim is R_OUT, and the
HUD maps R_OUT to its own radius. Keep LAYOUT in step with PcDials.luau.

Run: PYTHONPATH=<dir with resvg_py> python3 art/hud/pcdials/make.py [id ...]
(writes art/hud/out/pcdial_*.png).
"""
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

import numpy as np  # noqa: E402
from scipy import ndimage  # noqa: E402

import kit as K  # noqa: E402
import parts as P  # noqa: E402

T = 768
C = T / 2
R_OUT = 360  # the bezel's rim; room round it for the drop shadow and the lamp
BEZEL = 30  # bezel width: the face is R_OUT - BEZEL
FACE_R = R_OUT - BEZEL  # 330

FROM, TO, MAX, RED_FROM = -135, 135, 7000, 6000

# The layout (px of 768 from the centre). PcDials.luau reads the same numbers.
TICK_OUT = 312  # the ticks' outer ends, inside the red band
BAND = (319, 9)  # the red band's radius and width, between the ticks and the bezel
NUM_R = 240  # the numerals' centres: at +-135 deg they stand at (+-170, 170)
NUM_SIZE = 64
NEEDLE_LEN = 300  # the tip reaches the minor ticks (296..312), not past them
NEEDLE_TAIL = 62
NEEDLE_BASE = 24  # px across at the root and the tip: about 1.6 and 4 px of a 620-high screen at the tip and root
NEEDLE_TIP = 7
CAP_R = 64  # the cap the gear stands on
WIN = (0, 222, 236, 112)  # the speed window: centre x, y, width, height
WIN_LIP = 8
LABEL_TOP = -122  # "x1000 r/min" above the cap
LABEL_UNIT = 124  # "km/h" between the cap and the window
LAMP = (-45, 350, 27)  # the shift lamp: angle, radius, lens body radius (on the bezel, upper left)

FONT = "Barlow Condensed"


def save(c, name):
    p = K.save(c, f"pcdial_{name}")
    print(p.name, c.w, "x", c.h)


def full(c, hexcol):
    return np.broadcast_to(K.lin(hexcol), (c.h, c.w, 3))


def scale(ink, red, *, num_ink=None):
    num = lambda v: str(int(v // 1000))  # noqa: E731
    return P.scale_svg(C, C, d0=FROM, d1=TO, vmax=MAX, major=1000, minor=100, mid_len=27, r_out=TICK_OUT,
                       major_len=40, minor_len=15, major_w=7.5, minor_w=3.2, colour=ink, red_from=RED_FROM, red=red,
                       numerals=num, num_r=NUM_R, num_size=NUM_SIZE, family=FONT, weight="bold", style="italic",
                       num_colour=num_ink, red_band=BAND)


def labels(ink):
    return (K.text_svg(C, C + LABEL_TOP - 4, "x1000", 30, FONT, fill=ink, weight="bold", style="italic")
            + K.text_svg(C, C + LABEL_TOP + 22, "r/min", 24, FONT, fill=ink, weight="bold", style="italic")
            + K.text_svg(C, C + LABEL_UNIT + 10, "km/h", 28, FONT, fill=ink, weight="bold", style="italic", spacing=1))


def window(c, s, lip, slot, lip_rough=0.1):
    """The speed window: a recessed slot in a polished lip."""
    x, y, w, h = WIN
    lip_d = K.rrect(c, C + x, C + y, w + 2 * WIN_LIP, h + 2 * WIN_LIP, 20)
    s.paint(K.cover(lip_d), albedo=lip, metal=1, rough=lip_rough, add_h=1.5 + K.bevel(lip_d, 4, 2.5))
    slot_d = K.rrect(c, C + x, C + y, w, h, 14)
    s.paint(K.cover(slot_d), albedo=slot, metal=0, rough=0.35, clear=0.6, h=-3)


def lamp_housing(c, s):
    deg, rad, r = LAMP
    lx, ly = P.at(C, C, deg, rad)
    body = K.circle(c, lx, ly, r + 9)
    s.shape(K.cover(body))
    s.paint(K.cover(body), albedo="#141018", metal=1, rough=0.32, h=10 + K.bevel(body, 9, 8))
    ring = K.ring(c, lx, ly, r + 2, 5)
    s.paint(K.cover(ring), albedo="#eceef1", metal=1, rough=0.06, add_h=3 + K.bevel(ring, 2.5, 2))
    lens = K.circle(c, lx, ly, r - 1)
    s.paint(K.cover(lens), albedo="#3a0a08", metal=0, rough=0.08, clear=1, h=12 + K.bevel(lens, r * 0.8, 9, "dome"))
    facets = (np.abs(np.sin((c.X - lx) / 3.6)) * np.abs(np.sin((c.Y - ly) / 3.6))) * 1.2
    s.paint(K.cover(lens + 3), add_h=facets)


def lamp_on():
    c = K.Canvas(T, T)
    s = K.Surface(c)
    deg, rad, r = LAMP
    lx, ly = P.at(C, C, deg, rad)
    lens = K.circle(c, lx, ly, r - 1)
    s.shape(K.cover(lens))
    s.paint(K.cover(lens), albedo="#ff3a1a", metal=0, rough=0.08, clear=1, h=12 + K.bevel(lens, r * 0.8, 9, "dome"),
            emit=K.lin("#ff4a1e") * 1.3)
    facets = (np.abs(np.sin((c.X - lx) / 3.6)) * np.abs(np.sin((c.Y - ly) / 3.6))) * 1.2
    s.paint(K.cover(lens + 3), add_h=facets)
    K.draw(c, s, shadow=None, ao=0)
    K.bloom(c, K.cover(lens), "#ff2a0a", 14, 1.2)
    save(c, "lamp_on")


def needle(colour, name, core=None, glow=None):
    c = K.Canvas(T, T)
    P.needle(c, C, C, NEEDLE_LEN, NEEDLE_TAIL, NEEDLE_BASE, NEEDLE_TIP, colour, core=core, glow=glow, glow_r=5, glow_k=0.6,
             shadow=False, body_rough=0.3)
    save(c, f"{name}_needle")


def needle_shadow():
    c = K.Canvas(T, T)
    a = K.svg_alpha(c, f'<polygon points="{C - NEEDLE_BASE / 2},{C + NEEDLE_TAIL} {C - NEEDLE_TIP / 2},{C - NEEDLE_LEN} '
                       f'{C + NEEDLE_TIP / 2},{C - NEEDLE_LEN} {C + NEEDLE_BASE / 2},{C + NEEDLE_TAIL}" fill="#fff"/>')
    c.over(np.zeros((T, T, 3), np.float32), ndimage.gaussian_filter(a, 4.5) * 0.5)
    save(c, "needle_shadow")


def top(name, cap_body, cap_ring, glass=1.0):
    c = K.Canvas(T, T)
    P.dial_glass(c, C, C, FACE_R + 2, strength=glass)
    P.cap(c, C, C, CAP_R, ring_w=7, body=cap_body, chrome=cap_ring)
    save(c, f"{name}_top")


# --------------------------------------------------------------------------
# The four dials
# --------------------------------------------------------------------------

def street():
    c = K.Canvas(T, T)
    s = K.Surface(c)
    P.knurl_bezel(c, s, C, C, R_OUT, BEZEL, chrome_w=8, colour="#1d1626")
    P.face(c, s, C, C, FACE_R, base="#dccbb0", centre="#fbf2e3", rough=0.7, spec=0.3, seed=21, texture=0.08)
    window(c, s, "#e9ebee", "#0b0810")
    lamp_housing(c, s)
    K.draw(c, s, shadow=(0, 12, 14, 0.6), ao_radius=12)
    P.printed(c, scale("#1a1423", "#d8261c") + labels("#1a1423"))
    save(c, "street_face")
    needle("#e3221a", "street")
    top("street", "#141018", "#eceef1", 1.25)


def dusk():
    c = K.Canvas(T, T)
    s = K.Surface(c)
    P.bezel(c, s, C, C, R_OUT, 8, BEZEL - 8, hood="#1c1424", chrome="#e2c58e", seed=3)
    P.face(c, s, C, C, FACE_R, base="#0e0915", centre="#2c2141", rough=0.5, spec=0.2, seed=5, texture=0.04)
    window(c, s, "#e2c58e", "#07050b", lip_rough=0.14)
    K.draw(c, s, shadow=(0, 12, 14, 0.6), ao_radius=12)
    # Backlit: the print glows a little through the smoked face.
    P.printed(c, scale("#fff4e8", "#ff4a3d"), lit="#ffd9b0", bloom_r=3, bloom_k=0.35)
    P.printed(c, labels("#e8b86d"))
    save(c, "dusk_face")
    needle("#ff7a3d", "dusk", core="#fff1dc", glow="#ff7a3d")
    top("dusk", "#1a1222", "#e2c58e", 0.9)


def carbon():
    c = K.Canvas(T, T)
    s = K.Surface(c)
    P.knurl_bezel(c, s, C, C, R_OUT, BEZEL, chrome_w=8, colour="#c8581f", chrome="#eceef1", seed=17)
    d = K.circle(c, C, C, FACE_R)
    m = K.cover(d)
    weave_h, over = P.carbon_weave(c, 10.0)
    rad = np.clip(np.hypot(c.X - C, c.Y - C) / FACE_R, 0, 1)
    # Darker toward the rim, so the print reads and the face has depth.
    alb = P.weave_albedo(over) * (1.15 - 0.45 * rad[..., None])
    s.paint(m, albedo=alb, metal=0, rough=0.22, clear=1, spec=0.5, h=weave_h * 0.35)
    window(c, s, "#eceef1", "#050506")
    lamp_housing(c, s)
    K.draw(c, s, shadow=(0, 12, 14, 0.6), ao_radius=12)
    P.printed(c, scale("#f4f2ec", "#ff3b2a"), lit="#ffffff", bloom_r=2, bloom_k=0.2)
    P.printed(c, labels("#ff9a5e"))
    save(c, "carbon_face")
    needle("#ff7a3d", "carbon", core="#fff1dc")
    top("carbon", "#0d0e10", "#eceef1", 1.1)


def sand():
    c = K.Canvas(T, T)
    s = K.Surface(c)
    P.bezel(c, s, C, C, R_OUT, 9, BEZEL - 9, hood="#141018", chrome="#eef0f3", seed=9)
    d = K.circle(c, C, C, FACE_R)
    m = K.cover(d)
    turned = K.radial_streaks(c, C, C, 31)
    rad = np.clip(np.hypot(c.X - C, c.Y - C) / FACE_R, 0, 1)
    # Turned brass-gold, a touch deeper at the rim.
    alb = K.lin("#e8b86d")[None, None, :] * (1.1 - 0.3 * rad[..., None])
    s.paint(m, albedo=alb, metal=0.9, rough=0.34, h=turned * 0.06)
    window(c, s, "#eef0f3", "#1a1423")
    K.draw(c, s, shadow=(0, 12, 14, 0.6), ao_radius=12, env_gain=1.2)
    P.printed(c, scale("#1a1423", "#b3161b") + labels("#1a1423"))
    save(c, "sand_face")
    needle("#1a1423", "sand")
    top("sand", "#1a1423", "#eef0f3", 1.0)


DIALS = {"street": street, "dusk": dusk, "carbon": carbon, "sand": sand}

if __name__ == "__main__":
    only = sys.argv[1:] or [*DIALS, "shared"]
    for k in only:
        if k == "shared":
            needle_shadow()
            lamp_on()
        else:
            DIALS[k]()
