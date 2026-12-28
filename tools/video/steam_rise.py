#!/usr/bin/env python3
"""Steam that really rises over a still (no video model: with both ends pinned it keeps the steam frozen, with one it invents an arm).
The steam is lifted off the wall behind it, carried upwards with a slow curl, and laid back; everything else is the still, untouched.
steam_rise.py  ->  ~/spaceship_test/outputs/clips/scene_events-lane-supper.mp4 (960x540, 24 fps, 6 s)"""
import os, subprocess
import numpy as np
from PIL import Image
from scipy import ndimage as nd
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(os.environ.get("VIDEO_HOME", os.path.expanduser("~/spaceship_test")), "outputs", "clips", "scene_events-lane-supper.mp4")
im = np.asarray(Image.open(os.path.join(ROOT, "images/events/lane-supper.webp")).convert("RGB")).astype(float)
X0, X1, Y0, Y1 = 380, 790, 0, 555                       # where the steam is, on 1536x864
BASE, N, PERIOD, RISE = 535, 145, 72, 150               # the pot's rim; frames; frames for one wave of steam; how far it climbs
part = im[Y0:Y1, X0:X1]
wall = np.stack([nd.gaussian_filter(nd.grey_opening(part[..., c], size=(41, 41)), 9) for c in range(3)], -1)
h, w = part.shape[:2]
yy, xx = np.mgrid[0:h, 0:w].astype(float)
mask = np.clip(np.minimum(xx, w - 1 - xx) / 40, 0, 1) * np.clip((BASE - yy) / 25, 0, 1)
for cx0, cx1 in [(0, 128), (255, 410)]:                 # the two mugs behind the pot stand still
    mask[505:, cx0:cx1] = 0
mask = nd.gaussian_filter(mask, 5)[..., None]
still = np.ones((h, w))                                 # no piece of a mug may rise with the steam
for cx0, cx1 in [(0, 138), (245, 410)]:
    still[478:, cx0:cx1] = 0
steam = (part - wall) * nd.gaussian_filter(still, 6)[..., None]
free = np.clip((BASE - yy) / 170, 0, 1)                 # held at the pot, free above it


def carried(age):                                       # the steam as it looks `age` (0 to 1) of a wave after leaving the picture
    up = RISE * age * free
    sway = free * age * (26 * np.sin(yy / 47 + age * 3.1) + 12 * np.sin(yy / 21 - xx / 60 + age * 5))
    at = [yy + up, xx + sway]
    return np.stack([nd.map_coordinates(steam[..., c], at, order=1, mode="nearest") for c in range(3)], -1)


enc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1536x864", "-r", "24", "-i", "-",
                        "-vf", "scale=960:540:flags=lanczos", "-c:v", "libx264", "-crf", "16", "-pix_fmt", "yuv420p", OUT], stdin=subprocess.PIPE)
for i in range(N):
    a, b = (i / PERIOD) % 1, (i / PERIOD + 0.5) % 1
    wa, wb = 1 - abs(2 * a - 1), 1 - abs(2 * b - 1)     # two waves, half a period apart; each fades in and out
    moving = wall + (carried(a) * wa + carried(b) * wb) * 1.15
    ease = min(1, i / 14, (N - 1 - i) / 14)             # out of the still, and back into it
    m = mask * ease
    f = im.copy()
    f[Y0:Y1, X0:X1] = part * (1 - m) + moving * m
    enc.stdin.write(f.clip(0, 255).astype(np.uint8).tobytes())
enc.stdin.close()
enc.wait()
print(OUT)
