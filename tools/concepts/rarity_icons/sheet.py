"""The car classes' marks as one sheet, drawn by the choosing page's own code.

    python3 tools/concepts/rarity_icons/sheet.py <page's index.html> <out.png>

`build.py` (run beside page.html) writes that index.html: the page the owner
picked "emblems and cut gems 1 to 1 in game" from on 2026-12-25. This takes the
drawing half of its script as it stands, draws every mark at 256 px in headless
Chrome and brings it down to 64. Columns: ALL, pack, legendary, epic, rare,
common. Rows: metal, mask, rim, gem, deep, gemMask (Components/ClassMark reads
them by those numbers). The masks are white, for tinting. The shapes named in
the page's `ph(...)` are Phosphor Icons' (MIT, (c) 2023 Phosphor Icons).
"""
import os, subprocess, sys, tempfile, time
import numpy as np
from PIL import Image

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
CELL, PAD, UP, COLS, ROWS = 64, 4, 4, 6, 6
STEP = CELL + 2 * PAD

SHEET = r"""
finish='metal';
const COLS=['ALL','pack','legendary','epic','rare','common'];
const rimmed=(n,size,dy=0)=>p=>`<g data-fit="${size}" data-dy="${dy}"><path fill="${p.main}" stroke="${p.rim}" stroke-width="44" stroke-linejoin="round" paint-order="stroke" d="${fill(n)}"/></g>`;
const RIM={ALL:rimmed('squaresfour',16),pack:rimmed('crownsimple',18.6),legendary:rimmed('star',18.6,-.4),epic:rimmed('lightning',18.6),rare:rimmed('diamond',17),common:rimmed('circle',12)};
function mark(draw,id,how){
 const t=T[id],g='s'+(++uid),W='#FFFFFF',mask=how=='mask';
 const deep=v=>{v=Math.max(0,Math.min(1,.5+(v-.5)*1.45));return v>.5?mix(t[0],'#FFFFFF',(v-.5)*1.8):mix(mix(t[2],'#1A1423',.5),t[0],v*2)};
 const p={main:mask?W:`url(#${g})`,flat:W,cut:'#1A1423',rim:mix(t[2],'#1A1423',.62),
  shade:v=>mask?`fill="${W}" fill-opacity="${f(.38+.62*v)}"`:how=='deep'?`fill="${deep(v)}"`:`fill="${v>.5?mix(t[0],t[1],Math.min((v-.5)*1.7,1)):mix(t[2],t[0],v*2)}"`};
 return `<svg viewBox="0 0 24 24" width="CELL" height="CELL"><defs><linearGradient id="${g}" x1="0" y1="0" x2=".25" y2="1"><stop stop-color="${t[1]}"/><stop offset=".5" stop-color="${t[0]}"/><stop offset="1" stop-color="${t[2]}"/></linearGradient></defs>${draw(p)}</svg>`}
const em=d=>d=='ALL'?ALLi:SETS[0].i[d],ge=d=>d=='ALL'?ALLi:SETS[4].i[d];
const R=[[em,''],[em,'mask'],[d=>RIM[d],''],[ge,''],[ge,'deep'],[ge,'mask']];
document.body.innerHTML=R.map(([s,h],y)=>COLS.map((d,x)=>`<div style="position:absolute;left:${x*STEP+PAD}px;top:${y*STEP+PAD}px">${mark(s(d),d,h)}</div>`).join('')).join('');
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
    js = SHEET.replace("CELL", str(CELL)).replace("STEP", str(STEP)).replace("PAD", str(PAD))
    html = "<!DOCTYPE html><style>body{margin:0}svg{display:block}</style><body><script>{" + code + js + "}</script>"
    w, h = COLS * STEP, ROWS * STEP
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
    for y in range(ROWS):
        row = []
        for x in range(COLS):
            c = al[y * STEP:(y + 1) * STEP, x * STEP:(x + 1) * STEP] > .5
            ys, xs = np.where(c)
            row.append("%+.1f,%+.1f %dx%d" % ((xs.min() + xs.max() + 1 - STEP) / 2, (ys.min() + ys.max() + 1 - STEP) / 2, np.ptp(xs) + 1, np.ptp(ys) + 1))
        print(row)


main(*sys.argv[1:3])
