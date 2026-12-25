#!/usr/bin/env python3
"""Intro panel 1, part two: the cybernetic moon speeds away into space (shrinking, with a pale cyan trail) and leaves the earthlike planet behind.
No video model: the moon is cut from its black sky and drawn over the planet picture frame by frame.
Usage: moon_leaves.py OUT.mp4 [frames=145]. Pictures: images/mood/cyber-moon.webp, images/mood/earthlike.webp."""
import subprocess, sys
import numpy as np
from PIL import Image
R = __file__.rsplit("/tools/", 1)[0] + "/images/mood/"
out, N = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 145
W, H = 960, 540
bg = np.asarray(Image.open(R + "earthlike.webp").convert("RGB").resize((W, H), Image.LANCZOS)).astype(float)
moon = Image.open(R + "cyber-moon.webp").convert("RGB")
moon = moon.crop((380, 20, 1200, 840))                     # the sphere and a little sky
m = np.asarray(moon).astype(float)
lum = m.mean(axis=2) / 255
alpha = np.clip((lum - 0.03) / 0.10, 0, 1)
yy, xx = np.mgrid[0:m.shape[0], 0:m.shape[1]]
rr = np.hypot(xx - m.shape[1] / 2, yy - m.shape[0] / 2) / (m.shape[1] / 2)
alpha *= np.clip((0.96 - rr) / 0.03, 0, 1)                 # a clean round edge
moon_rgba = np.dstack([m, alpha * 255]).astype(np.uint8)
proc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "24", "-i", "-",
                         "-c:v", "libx264", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
start, end = np.array([0.22, 0.50]), np.array([0.02, 0.06])    # picture fractions: it leaves toward the upper left
hist = []
for i in range(N):
    t = i / (N - 1)
    e = t ** 2.6                                               # it begins slowly, then goes
    cx, cy = start + (end - start) * e
    size = max(2, int(380 * (1 - e) ** 1.6 + 6))
    mm = Image.fromarray(moon_rgba).resize((size, size), Image.LANCZOS)
    hist.append((cx * W, cy * H, size))
    frame = bg.copy()
    for k, (hx, hy, hs) in enumerate(hist[-14::2]):             # trail: older positions, faint and cyan
        fade = (k + 1) / 8 * 0.18 * min(1, e * 6)
        x0, y0 = int(hx - hs * 0.5), int(hy - hs * 0.5)
        x1, y1 = max(0, x0), max(0, y0)
        x2, y2 = min(W, x0 + hs), min(H, y0 + hs)
        if x2 > x1 and y2 > y1:
            gy, gx = np.mgrid[y1:y2, x1:x2]
            disc = np.clip((0.5 - np.hypot(gx - hx, gy - hy) / hs) / 0.15, 0, 1)     # a soft round glow, not a box
            frame[y1:y2, x1:x2] += np.array([30, 170, 200]) * (fade * 0.8) * disc[..., None]
    arr = np.asarray(mm).astype(float)
    x0, y0 = int(cx * W - size / 2), int(cy * H - size / 2)
    x1, y1, x2, y2 = max(0, x0), max(0, y0), min(W, x0 + size), min(H, y0 + size)
    if x2 > x1 and y2 > y1:
        a = arr[y1 - y0:y2 - y0, x1 - x0:x2 - x0]
        al = a[..., 3:4] / 255
        frame[y1:y2, x1:x2] = frame[y1:y2, x1:x2] * (1 - al) + a[..., :3] * al
    proc.stdin.write(np.clip(frame, 0, 255).astype(np.uint8).tobytes())
proc.stdin.close(); proc.wait()
