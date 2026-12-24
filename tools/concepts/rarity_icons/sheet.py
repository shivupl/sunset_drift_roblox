"""The rarities' marks as one sheet, drawn by the choosing page's own code.

    cd tools/concepts/rarity_icons && python3 build.py   (writes the page, index.html)
    python3 sheet.py index.html <out.png>

The owner picked the page's first set, "emblems", on 2026-12-25 ("lets go with
1, change these icons for everywhere"). This takes the drawing half of the
page's script as it stands and draws the marks in headless Chrome at four times
their size, then brings them down. Columns: ALL, pack, legendary, epic, rare,
common. Four rows, each as tall as its marks and a margin (Components/ClassMark
reads them so): 64 px, the same in white for tinting, 112 px, 192 px (no ALL in
the last: five and it would pass 1024). Roblox shrinks a GUI picture with no
mipmaps, so each is for its own sizes. The shapes named in the page's `ph(...)`
are Phosphor Icons' (MIT, (c) 2023 Phosphor Icons).
"""
import json, os, subprocess, sys, tempfile, time
import numpy as np
from PIL import Image

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
PAD, UP = 4, 4
# A row: its marks' side, whether white, its columns.
COLS = ["ALL", "pack", "legendary", "epic", "rare", "common"]
ROWS = [(64, False, COLS), (64, True, COLS), (112, False, COLS), (192, False, COLS[1:])]

SHEET = r"""
finish='metal';
function mark(d,n,mask){
 const t=T[d],g='s'+(++uid),p={main:mask?'#FFFFFF':`url(#${g})`};
 return `<svg viewBox="0 0 24 24" width="${n}" height="${n}"><defs><linearGradient id="${g}" x1="0" y1="0" x2=".25" y2="1"><stop stop-color="${t[1]}"/><stop offset=".5" stop-color="${t[0]}"/><stop offset="1" stop-color="${t[2]}"/></linearGradient></defs>${(d=='ALL'?ALLi:SETS[0].i[d])(p)}</svg>`}
document.body.innerHTML=CELLS.map(([d,n,mask,x,y])=>`<div style="position:absolute;left:${x}px;top:${y}px">${mark(d,n,mask)}</div>`).join('');
fit();
"""


def bleed(rgb, a):
    """Colour run out under the clear pixels, so scaling brings in no dark edge."""
    known = a > 0
    for _ in range(PAD * 2):
        s, n = np.zeros_like(rgb), np.zeros(a.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            k = np.roll(known, (dy, dx), (0, 1))
            s += np.roll(rgb, (dy, dx), (0, 1)) * k[..., None]
            n += k
        new = ~known & (n > 0)
        rgb[new] = s[new] / n[new][:, None]
        known |= new
    return rgb


def main(page, out):
    src = open(page).read()
    code = src[src.index("const PH="):src.index("const LIST=")]
    cells, y, w = [], 0, 0
    for n, mask, cols in ROWS:
        step = n + 2 * PAD
        cells += [[d, n, mask, i * step + PAD, y + PAD] for i, d in enumerate(cols)]
        y, w = y + step, max(w, len(cols) * step)
    h = y
    js = SHEET.replace("CELLS", json.dumps(cells))
    html = "<!DOCTYPE html><style>body{margin:0}svg{display:block}</style><body><script>{" + code + js + "}</script>"
    with tempfile.TemporaryDirectory() as d:
        open(d + "/s.html", "w").write(html)
        # (Taller than the sheet: headless Chrome's window keeps some of it.)
        # (`arch`: from an Intel Python Chrome starts under Rosetta and never drew.
        # It draws and then does not always quit: closed once the picture is in.)
        shot = d + "/s.png"
        chrome = subprocess.Popen(["/usr/bin/arch", "-arm64", CHROME, "--headless=new", "--disable-gpu", "--virtual-time-budget=2000", f"--user-data-dir={d}/p",
            f"--window-size={max(w, 600)},{h + 200}", f"--force-device-scale-factor={UP}", "--default-background-color=00000000",
            "--hide-scrollbars", f"--screenshot={shot}", f"file://{d}/s.html"], stderr=subprocess.DEVNULL, stdout=subprocess.DEVNULL)
        size, end = -1, time.time() + 12
        while time.time() < end:
            now = os.path.getsize(shot) if os.path.exists(shot) else -1
            if now > 0 and now == size:
                break
            size = now
            time.sleep(0.4)
        chrome.terminate()
        chrome.wait(5)
        im = np.asarray(Image.open(d + "/s.png").convert("RGBA"), float)[: h * UP, : w * UP]
    a = im[..., 3:] / 255
    pre = (im[..., :3] * a).reshape(h, UP, w, UP, 3).mean((1, 3))
    al = a.reshape(h, UP, w, UP).mean((1, 3))
    rgb = pre / np.maximum(al, 1e-6)[..., None]
    rgb = bleed(rgb, al)
    Image.fromarray(np.dstack([rgb, al * 255]).round().clip(0, 255).astype("uint8"), "RGBA").save(out)
    # Each mark's middle off its cell's, and its size, in the sheet's pixels.
    for d, n, mask, x, y in cells:
        ys, xs = np.where(al[y:y + n, x:x + n] > .5)
        print("%-9s %3d  %+.1f,%+.1f  %dx%d" % (d, n, (xs.min() + xs.max() + 1 - n) / 2, (ys.min() + ys.max() + 1 - n) / 2, np.ptp(xs) + 1, np.ptp(ys) + 1))


main(*sys.argv[1:3])
