"""The car card's halftone backdrop (CarCard `halftone`, the owner's pick 8 of
the card backdrop concepts, 2026-12-11): white dots on clear, tinted in game.
The grid leans as the card's sides do; the dots fade from the far top corner
(the concept's CSS: a 215 degree mask, clear by 58%) and keep 8% of the
height inside the card's slanted sides, so the picture needs no cutting.
Drawn, not generated. Usage: python3 tools/concepts/card_dots.py OUT.png
"""
import math, sys
from PIL import Image, ImageDraw

W, H, SS = 532, 288, 4          # the card's 133 x 72, four times; supersampling
LEAN = 60 / 256 * H             # Make.art.slantLean / slantHeight
PITCH = 9 / 116 * H             # the concept's 9 px on a 116 px card
R = 1.6 / 116 * H               # its dots' radius
MARGIN = 0.08 * H
ANGLE, CLEAR_BY = math.radians(215), 0.58

dx, dy = math.sin(ANGLE), -math.cos(ANGLE)
along = abs(W * dx) + abs(H * dy)
img = Image.new("L", (W * SS, H * SS), 0)
d = ImageDraw.Draw(img)
rows = int(H / PITCH) + 1
for j in range(rows):
    y = PITCH * (j + 0.5)
    if y < MARGIN or y > H - MARGIN:
        continue
    shift = LEAN * (1 - y / H)
    for i in range(-2, int(W / PITCH) + 2):
        x = i * PITCH + shift % PITCH
        if x < LEAN * (1 - y / H) + MARGIN or x > W - LEAN * y / H - MARGIN:
            continue
        t = 0.5 + ((x - W / 2) * dx + (y - H / 2) * dy) / along
        a = max(0.0, 1 - t / CLEAR_BY)
        if a < 0.03:
            continue
        d.ellipse([(x - R) * SS, (y - R) * SS, (x + R) * SS, (y + R) * SS], fill=int(255 * a))
alpha = img.resize((W, H), Image.LANCZOS)
out = Image.new("RGBA", (W, H), (255, 255, 255, 0))
out.putalpha(alpha)
out.save(sys.argv[1])
print(sys.argv[1], out.size, "dots alpha max", alpha.getextrema())
