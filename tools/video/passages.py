#!/usr/bin/env python3
"""Passage clips drawn frame by frame from the game's own pictures (no video model, so nothing warps). 960x540, 24 fps, 5 s.
Usage: passages.py MODE OUT.mp4 [picture]
  scan     C3 scanner wake: slow push-in on the scanner room, pale rings pulse out of the scope.        (default picture images/events/scanner-room.webp)
  snare    C5 snare: a ring of light closes in on the ship.                                              (default images/things/prey-raider.webp)
  grapple  C7 raider grapple: two cables reach from the raider out to the player's ship and go taut.    (default images/things/prey-raider.webp)
  blockade C9 blockade: warships arrive in flashes in a ring round a world and settle.                  (ten copies of images/things/warship.webp over images/mood/haldmark-world.webp)
  berth    A6 the ship settles into its berth: it comes in through the hangar opening and stops, work lamps warm.   (images/places/dock.webp, images/ship/cutout-front.png)
  wave     K the wave: pale rings spread from five points across the stars, one for each Moon, and meet.     (no picture: a field of stars)
  lanes    C10 lanes open: a wave of light runs across the lane map, lighting it up.                     (default images/events/lanes-open.webp)"""
import subprocess, sys
import numpy as np
from PIL import Image
W, H, N = 960, 540, 120
ROOT = __file__.rsplit("/tools/", 1)[0] + "/"
mode, out = sys.argv[1], sys.argv[2]
DEF = {"scan": "images/events/scanner-room.webp", "snare": "images/things/prey-raider.webp", "grapple": "images/things/prey-raider.webp",
       "blockade": "images/mood/haldmark-world.webp", "lanes": "images/events/lanes-open.webp", "berth": "images/places/dock.webp", "wave": "tools/video/plate.png"}
pic = sys.argv[3] if len(sys.argv) > 3 else ROOT + DEF[mode]
bg = np.asarray(Image.open(pic).convert("RGB").resize((int(W * 1.12), int(H * 1.12)), Image.LANCZOS)).astype(float)
yy, xx = np.mgrid[0:H, 0:W]


def crop(t, cx=0.5, cy=0.5, z0=1.0, z1=1.12):
    z = z0 + (z1 - z0) * t
    w, h = int(W * 1.12 / z * 0.893 * 1.12), int(H * 1.12 / z * 0.893 * 1.12)
    w, h = min(w, bg.shape[1]), min(h, bg.shape[0])
    x0, y0 = int((bg.shape[1] - w) * cx), int((bg.shape[0] - h) * cy)
    return np.asarray(Image.fromarray(bg[y0:y0 + h, x0:x0 + w].astype(np.uint8)).resize((W, H), Image.BILINEAR)).astype(float)


def ring(f, cx, cy, r, width, colour, k):
    d = np.abs(np.hypot((xx - cx * W) * 1.0, (yy - cy * H) * 1.0) - r)
    return f + np.array(colour) * (np.clip(1 - d / width, 0, 1) * k)[..., None]


def glow(f, cx, cy, r, colour, k):
    d = np.hypot(xx - cx * W, yy - cy * H) / r
    return f + np.array(colour) * (np.clip(1 - d, 0, 1) ** 2 * k)[..., None]


if mode == "blockade":
    from scipy import ndimage as ndi        # the warship is drawn on pure black: keep the one big lit shape, fill its holes
    sa = np.asarray(Image.open(ROOT + "images/things/warship.webp").convert("RGB")).astype(float)
    m0 = ndi.binary_closing(sa.mean(axis=2) / 255 > 0.05, iterations=5)
    lab, n = ndi.label(m0)
    big = ndi.binary_fill_holes(lab == (1 + int(np.argmax(ndi.sum(m0, lab, range(1, n + 1))))))
    sal = ndi.gaussian_filter(big.astype(float), 1.2)
    sprite = Image.fromarray(np.dstack([sa, sal * 255]).astype(np.uint8))
    sprite = sprite.crop(sprite.getbbox())
    rng = np.random.default_rng(9)
    spots = [(0.60 + 0.34 * np.cos(a), 0.50 + 0.38 * np.sin(a), 0.05 + 0.5 * i / 14, 0.09 + 0.03 * (np.sin(a) > 0)) for i, a in enumerate(np.linspace(-0.4, 5.9, 14))]
if mode == "berth":
    fs = Image.open(ROOT + "images/ship/cutout-front.png").convert("RGBA")
    fs = fs.crop(fs.getbbox())
proc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "24", "-i", "-",
                         "-c:v", "libx264", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
for i in range(N):
    t = i / (N - 1)
    if mode == "scan":
        f = crop(t, 0.5, 0.5, 1.0, 1.1)
        for k in range(3):
            ph = (t * 1.6 - k * 0.5) % 1.0
            f = ring(f, 0.5, 0.45, 30 + ph * 330, 5 + ph * 6, (80, 230, 200), (1 - ph) * 0.9 * min(1, t * 6))
    elif mode == "snare":
        f = crop(t, 0.5, 0.5, 1.0, 1.06)
        for k in range(3):
            r = 420 * (1 - min(1, t * 1.15 + k * 0.0)) * (1 + 0.35 * k) + 40
            f = ring(f, 0.5, 0.5, r, 7, (90, 200, 255), 0.85 * min(1, t * 5))
        f = glow(f, 0.5, 0.5, 260, (40, 110, 160), 0.35 * t)
    elif mode == "grapple":
        f = crop(t, 0.6, 0.5, 1.0, 1.05)
        for y1 in (0.40, 0.62):
            L = min(1.0, t * 1.6)
            sx, sy = 0.5 * W, 0.5 * H
            ex, ey = (0.5 - 0.5 * L) * W, y1 * H + (0.5 - L) * 0 * H
            for s in np.linspace(0, 1, 160):
                px, py = int(sx + (ex - sx) * s), int(sy + (ey - sy) * s + 14 * np.sin(s * 3.14) * (1 - min(1, max(0, (t - 0.65) / 0.3))))
                if 1 < px < W - 2 and 1 < py < H - 2:
                    f[py - 1:py + 2, px - 1:px + 2] = (210, 215, 225)
        f = glow(f, 0.04, 0.5, 90, (255, 255, 255), 0.35 * min(1, max(0, (t - 0.6) * 5)))
    elif mode == "lanes":
        f = crop(t, 0.5, 0.5, 1.0, 1.08)
        pos = -0.2 + 1.4 * t
        band = np.exp(-((xx / W - pos) / 0.12) ** 2)
        f = f * (0.55 + 0.45 * np.clip((pos - xx / W) * 6 + 0.5, 0, 1)[..., None]) + (np.array([255, 190, 90]) * (band * 0.45)[..., None])
    elif mode == "wave":
        f = crop(t, 0.5, 0.5, 1.0, 1.0) * 0.9
        for k, (px, py) in enumerate([(0.18, 0.30), (0.34, 0.72), (0.52, 0.28), (0.70, 0.70), (0.86, 0.34)]):
            ph = max(0.0, t * 1.5 - 0.10 * k)
            if ph > 0:
                f = glow(f, px, py, 26, (200, 235, 255), 1.0 * min(1, ph * 4))
                for r in range(3):
                    q = ph - r * 0.18
                    if q > 0:
                        f = ring(f, px, py, q * 900, 6, (120, 200, 255), max(0.0, 0.9 - q * 0.9))
    elif mode == "berth":
        f = crop(t, 0.5, 0.5, 1.0, 1.04)
        e = 1 - (1 - min(1, t / 0.85)) ** 2.2                    # slows to a stop
        cx, cy = 0.60 - 0.12 * e, 0.47 + 0.15 * e
        size = int(W * (0.07 + 0.25 * e))
        sp = fs.resize((size, int(size * fs.height / fs.width)), Image.LANCZOS)
        arr = np.asarray(sp).astype(float)
        sh = np.clip(1 - np.hypot((xx - cx * W) / (size * 0.7), (yy - (cy * H + size * 0.55)) / (size * 0.12)), 0, 1)
        f = f * (1 - 0.55 * (sh * e)[..., None])                 # its shadow on the floor
        x0, y0 = int(cx * W - arr.shape[1] / 2), int(cy * H - arr.shape[0] / 2)
        x1, y1, x2, y2 = max(0, x0), max(0, y0), min(W, x0 + arr.shape[1]), min(H, y0 + arr.shape[0])
        if x2 > x1 and y2 > y1:
            al = arr[y1 - y0:y2 - y0, x1 - x0:x2 - x0, 3:4] / 255
            f[y1:y2, x1:x2] = f[y1:y2, x1:x2] * (1 - al) + arr[y1 - y0:y2 - y0, x1 - x0:x2 - x0, :3] * al
        f = glow(f, cx, cy + 0.12, 300, (255, 170, 80), 0.16 * e)
    else:   # blockade
        f = crop(t, 0.5, 0.5, 1.0, 1.04)
        for (px, py, t0, sz) in spots:
            if t > t0:
                a = min(1, (t - t0) / 0.05)
                size = int(W * (sz + 0.01))
                sp = sprite.resize((size, int(size * sprite.height / sprite.width)), Image.LANCZOS)
                arr = np.asarray(sp).astype(float)
                x0, y0 = int(px * W - arr.shape[1] / 2), int(py * H - arr.shape[0] / 2)
                x1, y1, x2, y2 = max(0, x0), max(0, y0), min(W, x0 + arr.shape[1]), min(H, y0 + arr.shape[0])
                if x2 > x1 and y2 > y1:
                    al = arr[y1 - y0:y2 - y0, x1 - x0:x2 - x0, 3:4] / 255 * a
                    f[y1:y2, x1:x2] = f[y1:y2, x1:x2] * (1 - al) + arr[y1 - y0:y2 - y0, x1 - x0:x2 - x0, :3] * al
                flash = max(0, 1 - (t - t0) / 0.06)
                if flash > 0:
                    f = glow(f, px, py, 70, (255, 255, 255), flash * 1.2)
    proc.stdin.write(np.clip(f, 0, 255).astype(np.uint8).tobytes())
proc.stdin.close(); proc.wait()
