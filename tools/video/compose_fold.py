"""Compose the five keyframes of the fold-in: the ship's cut-out entering a white-cyan vortex prow first.
Usage: python compose_fold.py OUT_DIR   (writes fold_0..4.png, 1344x768)
Needs images/ship/cutout-rear.png and images/video/vortex.webp. Pure Pillow and numpy."""
import sys
from PIL import Image
import numpy as np
R = __file__.rsplit("/tools/", 1)[0] + "/images/"
OUT = sys.argv[1]
W, H = 1344, 768
ship = Image.open(R + "ship/cutout-rear.png").convert("RGBA")
ship = ship.crop(ship.getbbox())
ship = ship.resize((int(ship.width * 0.52), int(ship.height * 0.52)), Image.LANCZOS)
vort = Image.open(R + "video/vortex.webp").convert("RGB")
VCX = 1000          # the vortex sits ahead of the prow (the prow is on the right)


def screen(a, b):
    return 1 - (1 - a) * (1 - b)


def frame(shift, vscale, vopa, cutx, name):
    base = np.zeros((H, W, 3)); alpha = np.zeros((H, W))
    sa = np.asarray(ship).astype(float) / 255
    h, w = sa.shape[:2]
    x0, y0 = int(40 + shift), int(H * 0.5 - h * 0.55)
    xs = np.arange(w) + x0
    a = sa[..., 3] * np.clip((cutx - xs) / 60.0, 0, 1)[None, :]     # the hull stops at the vortex plane
    lo, hi = max(x0, 0), min(x0 + w, W)
    for c in range(3):
        canvas = np.zeros((H, W))
        canvas[y0:y0 + h, lo:hi] = (sa[..., c] * a)[:, lo - x0:hi - x0]
        base[..., c] = canvas
    alpha[y0:y0 + h, lo:hi] = a[:, lo - x0:hi - x0]
    vw, vh = int(W * vscale), int(H * vscale)
    v = np.asarray(vort.resize((vw, vh), Image.LANCZOS)).astype(float) / 255
    yy, xx = np.mgrid[0:vh, 0:vw]
    r = np.hypot((xx - vw / 2) / (vw / 2), (yy - vh / 2) / (vh / 2))
    v = np.clip(v - 0.07, 0, 1) * np.clip((1.0 - r) / 0.35, 0, 1)[..., None] * vopa   # no box round the ring
    vc = np.zeros((H, W, 3))
    cx, cy = int(VCX - vw / 2), int(H * 0.5 - vh / 2)
    xa, ya, xb, yb = max(cx, 0), max(cy, 0), min(cx + vw, W), min(cy + vh, H)
    vc[ya:yb, xa:xb] = v[ya - cy:yb - cy, xa - cx:xb - cx]
    # the ship is nearer than the vortex: it hides the vortex wherever it is drawn (base is already premultiplied by alpha)
    out = vc * (1 - alpha[..., None]) + base
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(OUT + "/" + name)


frame(0, 0.34, 0.4, 10000, "fold_0.png")
frame(120, 0.70, 1.0, 10000, "fold_1.png")
frame(330, 0.70, 1.0, 1010, "fold_2.png")
frame(560, 0.66, 1.0, 760, "fold_3.png")
frame(700, 0.50, 0.5, 0, "fold_4.png")
