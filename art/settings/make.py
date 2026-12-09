#!/usr/bin/env python3
"""The Settings screen's icons and flags (src/client/UI/Screens/SettingsDeck),
the two layouts built 2026-12-09 from the owner's concepts 3 and 5.

out/settings_icons.png: white strokes on transparent for the game to tint,
one sheet of 128 px cells, COLS across (Roblox shrinks an image past 1024
px, which would move the cells), in this order:
SUN, MOON, SOUND, LANGUAGE, WHEEL, ENGINE, EXHAUST, TAP, GAUGE.
The strokes are Tabler Icons' (MIT, tabler.io/icons), the exhaust the
garage's own (art/garage).

out/settings_flags.png: the UK's and Saudi Arabia's flags, 240 x 160 each,
side by side, drawn here (the Saudi flag's shahada set in Amiri).

Rendered by headless Chrome (no resvg on this Mac; Chrome fetches Amiri):

    python3 make.py
"""
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

OUT = Path(__file__).parent / "out"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
CELL = 128
COLS = 5
ICON = 76

S = 'fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"'
ICONS = {
    "sun": "M12 12m-4 0a4 4 0 1 0 8 0a4 4 0 1 0 -8 0M3 12h1m8-9v1m8 8h1m-9 8v1M5.6 5.6l.7.7m12.1-.7l-.7.7m0 11.4l.7.7m-12.1-.7l-.7.7",
    "moon": "M12 3h.4a7.5 7.5 0 0 0 7.9 12.4A9 9 0 1 1 12 3z",
    "sound": "M15 8a5 5 0 0 1 0 8M17.7 5a9 9 0 0 1 0 14M6 15H4a1 1 0 0 1-1-1v-4a1 1 0 0 1 1-1h2l3.5-4.5a.8.8 0 0 1 1.5.5v14a.8.8 0 0 1-1.5.5L6 15",
    "language": "M4 5h7M9 3v2c0 4.4-2.2 8-5 8M5 9c0 2.1 3 3.9 6.7 4M12 20l4-9 4 9M19.1 18h-6.2",
    "wheel": "M12 12m-9 0a9 9 0 1 0 18 0a9 9 0 1 0 -18 0M12 12m-2 0a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M12 14v7M10 12l-6.75-2M14 12l6.75-2",
    "engine": "M3 10v6M12 5v3M10 5h4M5 13H3M6 10h2l2-2h3.4a1 1 0 0 1 .7.3l2.6 2.6a1 1 0 0 1 .3.7V18a1 1 0 0 1-1 1h-2.6a1 1 0 0 1-.7-.3L10 16.7H6zM18 13h1.5l1.5-1.5v6L19.5 16H18",
    "exhaust": "M3 9.5h9a2 2 0 0 1 0 4H3M16.5 11.5h1.5M20 8.5l1.5-1M20 14.5l1.5 1",
    "tap": "M8 13V4.5a1.5 1.5 0 0 1 3 0V12M11 11.5v-2a1.5 1.5 0 0 1 3 0V12M14 10.5a1.5 1.5 0 0 1 3 0V12M17 11.5a1.5 1.5 0 0 1 3 0V16a6 6 0 0 1-6 6h-2-.2a6 6 0 0 1-5-2.7L6.6 19c-.3-.5-1.4-2.4-3.2-5.6a1.5 1.5 0 0 1 .5-2 1.9 1.9 0 0 1 2.3.3L8 13",
    "gauge": "M12 12m-9 0a9 9 0 1 0 18 0a9 9 0 1 0 -18 0M12 12m-1 0a1 1 0 1 0 2 0a1 1 0 1 0 -2 0M13.4 10.6L16 8M7 12a5 5 0 0 1 5-5",
}
ORDER = ["sun", "moon", "sound", "language", "wheel", "engine", "exhaust", "tap", "gauge"]

FW, FH = 240, 160
UK = (
    '<svg width="240" height="160" viewBox="0 0 60 40"><clipPath id="t"><path d="M30,20h30v20zv20H0zH0V0zV0h30z"/></clipPath>'
    '<rect width="60" height="40" fill="#012169"/><path d="M0,0L60,40M60,0L0,40" stroke="#fff" stroke-width="8"/>'
    '<path d="M0,0L60,40M60,0L0,40" clip-path="url(#t)" stroke="#C8102E" stroke-width="5"/>'
    '<path d="M30,0v40M0,20h60" stroke="#fff" stroke-width="12"/><path d="M30,0v40M0,20h60" stroke="#C8102E" stroke-width="7"/></svg>'
)
SA = (
    '<svg width="240" height="160" viewBox="0 0 60 40"><rect width="60" height="40" fill="#006C35"/>'
    '<text x="30" y="20" text-anchor="middle" fill="#fff" font-family="Amiri" font-weight="700" font-size="10.5" '
    'textLength="40" lengthAdjust="spacingAndGlyphs">لا إله إلا الله محمد رسول الله</text>'
    '<path d="M14 27.6h29.5l3.2 1.2-3.2 1.2H14z" fill="#fff"/>'
    '<path d="M43.2 26.2v5.2M12.2 27.3c-1 .4-1 2.4 0 2.8" stroke="#fff" stroke-width="1.2" fill="none"/></svg>'
)


def shoot(html: str, w: int, h: int, out: Path):
    with tempfile.TemporaryDirectory(dir=Path(__file__).parent) as d:
        page = Path(d) / "p.html"
        page.write_text(html)
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--default-background-color=00000000",
                        f"--user-data-dir={d}/profile", f"--window-size={w},{h}", "--virtual-time-budget=5000",
                        f"--screenshot={out}", page.as_uri()], check=True, capture_output=True, timeout=60)
    img = Image.open(out).convert("RGBA").crop((0, 0, w, h))
    img.save(out, optimize=True)
    print(out.name, img.size)


def main():
    OUT.mkdir(exist_ok=True)
    k = ICON / 24
    cells = "".join(
        f'<svg width="{CELL}" height="{CELL}" viewBox="0 0 {CELL} {CELL}"><g transform="translate({(CELL - ICON) / 2} {(CELL - ICON) / 2}) scale({k:.4f})">'
        f'<path d="{ICONS[n]}" {S}/></g></svg>' for n in ORDER)
    base = '<html><head><style>html,body{margin:0;background:transparent}svg{display:block;float:left}</style>'
    rows = -(-len(ORDER) // COLS)
    grid = f'<div style="width:{CELL * COLS}px">' + cells + '</div>'
    shoot(base + '</head><body>' + grid + '</body></html>', CELL * COLS, CELL * rows, OUT / "settings_icons.png")
    font = '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Amiri:wght@700&display=block">'
    shoot(base + font + '</head><body>' + UK + SA + '</body></html>', FW * 2, FH, OUT / "settings_flags.png")


if __name__ == "__main__":
    main()
