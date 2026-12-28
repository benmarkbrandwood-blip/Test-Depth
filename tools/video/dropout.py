#!/usr/bin/env python3
"""The ship falls out of warp (no video model, so nothing can warp): it rides the fast lane, shudders, there is a white flash, and it drifts
to a stop among the stars with its lights going down. The last frame is exactly the picture events/lane-adrift, laid out as
tools/pictures/ship_at.py does. 960x540, 24 fps, 4 s.   dropout.py  ->  ~/spaceship_test/outputs/clips/passage_dropout.mp4"""
import os, subprocess
import numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(os.environ.get("VIDEO_HOME", os.path.expanduser("~/spaceship_test")), "outputs", "clips", "passage_dropout.mp4")
W, H, K = 960, 540, 960 / 1536
WIDTH, LEFT, TOP, LIGHT = 820, 340, 270, 0.50          # as "events/lane-adrift" in ship_at.py
LANE, SLOW, HOLD = 38, 48, 10                          # frames in the lane, slowing down, and at rest


def picture(path):
    return Image.open(os.path.join(ROOT, path)).convert("RGB").resize((W, H), Image.LANCZOS)


lane = np.asarray(picture("images/backdrops/fast-lane.webp")).astype(float)
stars = np.asarray(picture("images/backdrops/stars.webp")).astype(float)
ship = Image.open(os.path.join(ROOT, "images/ship/cutout-right.png")).convert("RGBA")
ship = ship.crop(ship.getbbox())
w = int(WIDTH * K)
ship = np.asarray(ship.resize((w, int(w * ship.height / ship.width)), Image.LANCZOS)).astype(float)


def lay(back, x, y, light):          # the ship is nearer than the backdrop and hides it
    f = back.copy()
    x, y = int(round(x)), int(round(y))
    x1, y1, x2, y2 = max(0, x), max(0, y), min(W, x + ship.shape[1]), min(H, y + ship.shape[0])
    if x2 > x1 and y2 > y1:
        part = ship[y1 - y:y2 - y, x1 - x:x2 - x]
        a = part[..., 3:4] / 255
        f[y1:y2, x1:x2] = f[y1:y2, x1:x2] * (1 - a) + part[..., :3] * light * a
    return f


proc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "24", "-i", "-",
                         "-c:v", "libx264", "-crf", "16", "-pix_fmt", "yuv420p", OUT], stdin=subprocess.PIPE)
fx, fy = LEFT * K, TOP * K
back_x = 150                                           # how far short of its resting place the ship leaves the lane
for i in range(LANE + SLOW + HOLD):
    if i < LANE:
        t = i / LANE
        shake = 7 * max(0, (t - 0.45) / 0.55) ** 2     # it runs smoothly, then begins to shudder
        glow = 1 + 0.12 * np.sin(i * 0.9) - 0.5 * max(0, t - 0.6)
        f = lay(lane * glow, fx - back_x - 40 * (1 - t) + shake * np.sin(i * 2.7), fy + shake * np.cos(i * 3.9), 1.0)
        f = f + (255 - f) * max(0, (t - 0.9) / 0.1) ** 2
    else:
        t = min(1.0, (i - LANE) / (SLOW - 1))
        e = 1 - (1 - t) ** 3
        flicker = 0.0 if t > 0.6 else 0.16 * (np.sin(i * 2.3) > 0.35)          # the lights go down in fits, and stay down
        f = lay(stars, fx - back_x * (1 - e), fy, LIGHT + (1.0 - LIGHT) * (1 - e) ** 2 - flicker * (1 - t))
        f = f + (255 - f) * max(0, 1 - t / 0.16) ** 1.5                         # the flash dies away
    proc.stdin.write(np.clip(f, 0, 255).astype(np.uint8).tobytes())
proc.stdin.close()
proc.wait()
print(OUT)
