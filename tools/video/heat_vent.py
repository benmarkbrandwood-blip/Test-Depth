#!/usr/bin/env python3
"""C12 heat vent, no video model: the ship sits in a grey pocket of subspace, with a round window of open space (top right) where the
vortex is still open. Only the radiator vents on the back of the ship glow hot, in pulses. 6 s, 960x540.
Usage: heat_vent.py out.mp4"""
import subprocess, sys, numpy as np
from PIL import Image, ImageFilter
ROOT = __file__.rsplit("/tools/", 1)[0] + "/"
out = sys.argv[1]
STILL = len(sys.argv) > 2 and sys.argv[2] == "--still"      # write the first frame only, as a picture (images/voyage/vent.webp)
W, H, N = 960, 540, 144
ship = Image.open(ROOT + "images/ship/cutout-right.png").convert("RGBA")
ship_full = ship.resize((int(W * 1.0), int(H * 1.0)), Image.LANCZOS)
VENT = (0.160, 0.350, 0.050, 0.045)         # centre x, y and half-width, half-height, as fractions of the picture
yy, xx = np.mgrid[0:H, 0:W]
rng = np.random.default_rng(11)
stars = np.zeros((H, W, 3)); m = rng.random((H, W)) > 0.9975; stars[m] = rng.integers(120, 255, (m.sum(), 1))
big = rng.random((H // 12 + 2, W // 12 + 2)); mid = rng.random((H // 40 + 2, W // 40 + 2))
base = np.asarray(Image.fromarray((big * 255).astype(np.uint8)).resize((W + 120, H + 120), Image.BICUBIC)).astype(float) / 255 * 0.5 \
    + np.asarray(Image.fromarray((mid * 255).astype(np.uint8)).resize((W + 120, H + 120), Image.BICUBIC)).astype(float) / 255 * 0.5
proc = None if STILL else subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "24", "-i", "-",
                         "-c:v", "libx264", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
cx, cy, R = 0.80 * W, 0.22 * H, 0.17 * W
for i in range(N):
    t = i / (N - 1)
    # grey subspace, slowly drifting
    ox, oy = int(60 + 40 * np.sin(t * 3)), int(60 + 30 * np.cos(t * 2.4))
    g = base[oy:oy + H, ox:ox + W]
    f = np.stack([0.40 + 0.18 * g, 0.42 + 0.18 * g, 0.46 + 0.19 * g], -1) * 255 * 0.62
    # the window of open space where the vortex is still open: a swirling rim, stars inside
    d = np.hypot(xx - cx, (yy - cy) * 1.0)
    ang = np.arctan2(yy - cy, xx - cx)
    wob = 1 + 0.03 * np.sin(ang * 5 + t * 6) + 0.02 * np.sin(ang * 9 - t * 8)
    inside = np.clip((R * wob - d) / 5, 0, 1)
    rim = np.clip(1 - np.abs(d - R * wob) / 22, 0, 1) ** 2 * (0.55 + 0.25 * np.sin(ang * 3 + t * 7))
    f = f * (1 - inside[..., None]) + (stars * 1.0 + np.array([2, 3, 6])) * inside[..., None]
    f += rim[..., None] * np.array([150, 170, 200])
    # the ship, with a very slow push-in
    z = 1 + 0.05 * t
    sh = ship_full.resize((int(W * z), int(H * z)), Image.LANCZOS)
    left, top = (sh.width - W) // 2, (sh.height - H) // 2
    sh = sh.crop((left, top, left + W, top + H))
    a = np.asarray(sh).astype(float)
    alpha = a[..., 3:4] / 255
    hull = a[..., :3]
    # the vents: a hot wash on the radiator box only: one pulse, red rising to white hot and cooling again, with a soft halo
    vx, vy = (VENT[0] - 0.5) * z + 0.5, (VENT[1] - 0.5) * z + 0.5
    mask = np.clip(1.4 - np.hypot((xx / W - vx) / (VENT[2] * z), (yy / H - vy) / (VENT[3] * z)), 0, 1).clip(0, 1) ** 0.5
    pulse = np.sin(np.pi * min(1.0, t * 1.05)) ** 1.5          # one pulse: rises, peaks near the middle, cools
    heat = (mask * alpha[..., 0])[..., None]
    lum = hull.mean(-1, keepdims=True) / 255
    white = pulse ** 1.4
    colour = np.array([210, 25, 8]) * (1 - white) + np.array([255, 245, 225]) * white     # red to white hot
    hot = colour * (0.55 + 0.7 * lum)
    hull = hull * (1 - heat * pulse * 0.85) + hot * heat * pulse * 0.85
    halo = np.asarray(Image.fromarray(np.clip(mask * 255 * pulse, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(18))).astype(float) / 255
    f = f * (1 - alpha) + hull * alpha
    f += halo[..., None] * (np.array([230, 40, 12]) * (1 - pulse) + np.array([255, 190, 120]) * pulse) * 0.5
    f = np.clip(f + rng.normal(0, 1.5, f.shape), 0, 255)
    if STILL:
        Image.fromarray(f.astype(np.uint8)).resize((1536, 864), Image.LANCZOS).save(out, quality=90); sys.exit()
    proc.stdin.write(f.astype(np.uint8).tobytes())
if proc:
    proc.stdin.close(); proc.wait()
