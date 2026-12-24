"""Keys for the fold-out: the ship comes out of a white-cyan vortex on the LEFT, nose (right end) first, fading into full form,
then flies right. Usage: python compose_exit.py OUT_DIR -> exit_0..4.png (1344x768). Needs images/ship/cutout-rear.png and images/video/vortex.webp."""
import sys
from PIL import Image
import numpy as np
R = __file__.rsplit("/tools/", 1)[0] + "/images/"
OUT = sys.argv[1]
W, H = 1344, 768
ship = Image.open(R + "ship/cutout-rear.png").convert("RGBA"); ship = ship.crop(ship.getbbox())
ship = ship.resize((int(ship.width * 0.52), int(ship.height * 0.52)), Image.LANCZOS)
vort = Image.open(R + "video/vortex.webp").convert("RGB")
VCX = 330
sa = np.asarray(ship).astype(float) / 255
h, w = sa.shape[:2]


def frame(prow_x, vscale, vopa, fade, name):
    """prow_x: x of the ship's nose; the hull exists only right of the vortex plane (VCX+40); fade = overall opacity of the part out."""
    x0 = int(prow_x - w); y0 = int(H * 0.5 - h * 0.55)
    base = np.zeros((H, W, 3)); alpha = np.zeros((H, W))
    xs = np.arange(w) + x0
    a = sa[..., 3] * np.clip((xs - (VCX + 40)) / 90.0, 0, 1)[None, :] * max(fade, 0.9)   # hull appears out of the plane, soft edge
    lo, hi = max(x0, 0), min(x0 + w, W)
    if hi > lo:
        for c in range(3):
            canvas = np.zeros((H, W)); canvas[y0:y0 + h, lo:hi] = (sa[..., c] * a)[:, lo - x0:hi - x0]; base[..., c] = canvas
    if hi > lo: alpha[y0:y0 + h, lo:hi] = a[:, lo - x0:hi - x0]
    vw, vh = int(W * vscale), int(H * vscale)
    v = np.asarray(vort.resize((vw, vh), Image.LANCZOS)).astype(float) / 255
    yy, xx = np.mgrid[0:vh, 0:vw]
    r = np.hypot((xx - vw / 2) / (vw / 2), (yy - vh / 2) / (vh / 2))
    v = np.clip(v - 0.07, 0, 1) * np.clip((1.0 - r) / 0.35, 0, 1)[..., None] * vopa
    vc = np.zeros((H, W, 3)); cx, cy = int(VCX - vw / 2), int(H * 0.5 - vh / 2)
    xa, ya, xb, yb = max(cx, 0), max(cy, 0), min(cx + vw, W), min(cy + vh, H)
    vc[ya:yb, xa:xb] = v[ya - cy:yb - cy, xa - cx:xb - cx]
    out = vc * (1 - alpha[..., None]) + base      # the ship is nearer than the vortex and hides it
    Image.fromarray((out * 255).astype(np.uint8)).save(OUT + "/" + name)


frame(VCX + 40, 0.40, 0.5, 1.0, "exit_0.png")      # vortex just opened, nothing out yet
frame(VCX + 260, 0.70, 1.0, 0.55, "exit_1.png")     # nose out, half faded in
frame(VCX + 560, 0.70, 1.0, 0.9, "exit_2.png")      # half the hull out
frame(VCX + 900, 0.62, 0.7, 1.0, "exit_3.png")      # most of it out, vortex closing
frame(1180, 0.0001 + 0.25, 0.0, 1.0, "exit_4.png")  # clear, full ship, no vortex
