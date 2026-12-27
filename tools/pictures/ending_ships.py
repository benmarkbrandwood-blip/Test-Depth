#!/usr/bin/env python3
"""The game ship in two of the loss endings, composed from its own cut-out (images/ship/cutout-right.png) over the
vortex drawing (images/video/vortex.webp): events/ending-vanished (the bow already gone into a closing rift) and
events/ending-boarded (knocked out of the vortex, a door open in the side, light pouring out).
Records them in game/art/pictures.json.   python3 tools/pictures/ending_ships.py"""
import json, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
W, H = 1536, 864
rng = np.random.default_rng(4711)
ship0 = Image.open(os.path.join(ROOT, "images/ship/cutout-right.png")).convert("RGBA")
ship0 = ship0.crop(ship0.getbbox())          # the hull only, 1872 x 897
vort = Image.open(os.path.join(ROOT, "images/video/vortex.webp")).convert("RGB")


def stars(a):
    dark = a.sum(axis=2) < 0.16
    s = (rng.random(dark.shape) > 0.9985) & dark
    a[s] = rng.uniform(0.45, 1.0, (s.sum(), 1))
    return a


def vortex_layer(scale, opacity, cx, cy):
    vw, vh = int(W * scale), int(H * scale)
    v = np.asarray(vort.resize((vw, vh), Image.LANCZOS)).astype(float) / 255
    yy, xx = np.mgrid[0:vh, 0:vw]
    r = np.hypot((xx - vw / 2) / (vw / 2), (yy - vh / 2) / (vh / 2))
    v = np.clip(v - 0.07, 0, 1) * np.clip((1.0 - r) / 0.35, 0, 1)[..., None] * opacity
    out = np.zeros((H, W, 3))
    x0, y0 = int(cx - vw / 2), int(cy - vh / 2)
    xa, ya, xb, yb = max(x0, 0), max(y0, 0), min(x0 + vw, W), min(y0 + vh, H)
    out[ya:yb, xa:xb] = v[ya - y0:yb - y0, xa - x0:xb - x0]
    return out


def place(ship, x0, y0, cut_x=None, feather=70):
    """The ship as (premultiplied colour, alpha) on the canvas; the hull stops at cut_x with a soft edge."""
    sa = np.asarray(ship).astype(float) / 255
    h, w = sa.shape[:2]
    a = sa[..., 3].copy()
    if cut_x is not None:
        xs = np.arange(w) + x0
        a *= np.clip((cut_x - xs) / feather, 0, 1)[None, :]
    base = np.zeros((H, W, 3)); alpha = np.zeros((H, W))
    lo, hi = max(x0, 0), min(x0 + w, W)
    ya, yb = max(y0, 0), min(y0 + h, H)
    for c in range(3):
        base[ya:yb, lo:hi, c] = (sa[..., c] * a)[ya - y0:yb - y0, lo - x0:hi - x0]
    alpha[ya:yb, lo:hi] = a[ya - y0:yb - y0, lo - x0:hi - x0]
    return base, alpha


def save(arr, dest, note):
    img = Image.fromarray((np.clip(arr, 0, 1) * 255).astype(np.uint8))
    img.save(os.path.join(ROOT, dest), quality=90)
    recs = json.load(open(os.path.join(ROOT, "game/art/pictures.json")))
    L = recs if isinstance(recs, list) else recs["pictures"]
    L[:] = [r for r in L if r["file"] != dest] + [{"file": dest, "tool": "tools/pictures/ending_ships.py (the ship's cut-out)", "source": note}]
    json.dump(recs, open(os.path.join(ROOT, "game/art/pictures.json"), "w"), indent=1, ensure_ascii=False)


def vanished():
    ship = ship0.resize((int(ship0.width * 0.62), int(ship0.height * 0.62)), Image.LANCZOS)      # 1160 wide
    x0, y0 = 40, 300
    rift_x = 860                                      # the bow is already through
    base, alpha = place(ship, x0, y0, cut_x=rift_x, feather=110)
    bg = vortex_layer(0.46, 0.9, rift_x + 20, y0 + 225)
    # a thin seam of light closing where the bow went
    seam = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(seam)
    d.ellipse([rift_x - 10, y0 + 160, rift_x + 55, y0 + 290], fill=255)
    seam = np.asarray(seam.filter(ImageFilter.GaussianBlur(14))).astype(float) / 255
    glow = np.stack([seam * 0.75, seam * 0.9, seam], axis=2)
    out = np.clip(bg + glow, 0, 1)
    out = out * (1 - alpha[..., None]) + base
    save(stars(out), "images/events/ending-vanished.webp", "images/ship/cutout-right.png")


def boarded():
    ship = ship0.resize((int(ship0.width * 0.64), int(ship0.height * 0.64)), Image.LANCZOS)      # 1200 wide
    x0, y0 = 280, 230
    base, alpha = place(ship, x0, y0)
    bg = vortex_layer(0.8, 0.6, 330, 300)
    out = bg * (1 - alpha[..., None]) + base
    # a door open in the side: a lit opening along the hull, its panel swung down, light spilling out and down
    s = 0.64
    def P(px, py):                                    # a point on the full-size cut-out, onto the canvas
        return (x0 + (px - 89) * s, y0 + (py - 86) * s)
    door = [P(1090, 772), P(1300, 810), P(1300, 868), P(1090, 830)]
    light = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(light)
    spill = [door[3], door[2], (door[2][0] + 120, door[2][1] + 200), (door[3][0] - 110, door[3][1] + 230)]
    d.polygon(spill, fill=150)
    d.polygon(door, fill=255)
    halo = np.asarray(light.filter(ImageFilter.GaussianBlur(26))).astype(float) / 255
    sharp = np.asarray(light.filter(ImageFilter.GaussianBlur(1.2))).astype(float) / 255
    warm = np.array([1.0, 0.86, 0.58])
    tight = np.asarray(Image.fromarray((np.asarray(light) * (np.asarray(light) == 255)).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9))).astype(float) / 255
    out = np.clip(out + halo[..., None] * warm * 0.7 + tight[..., None] * warm * 0.9, 0, 1)
    inside = np.zeros((H, W, 3))
    gy = np.clip((np.mgrid[0:H, 0:W][0] - door[0][1]) / 90.0, 0, 1)
    for c in range(3):
        inside[..., c] = np.minimum(1.0, warm[c] * (1.15 - 0.5 * gy) + 0.12)
    door_mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(door_mask).polygon(door, fill=255)
    dm = np.asarray(door_mask.filter(ImageFilter.GaussianBlur(1.0))).astype(float) / 255
    out = out * (1 - dm[..., None]) + inside * dm[..., None]
    # a dark frame round the opening
    fr = Image.new("L", (W, H), 0)
    ImageDraw.Draw(fr).line(door + [door[0]], fill=255, width=4)
    fr = np.asarray(fr.filter(ImageFilter.GaussianBlur(1.0))).astype(float) / 255
    out = out * (1 - 0.8 * fr[..., None])
    save(stars(out), "images/events/ending-boarded.webp", "images/ship/cutout-right.png")


if __name__ == "__main__":
    vanished()
    boarded()
    print("done")
