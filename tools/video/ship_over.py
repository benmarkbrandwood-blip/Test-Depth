#!/usr/bin/env python3
"""The real ship laid over a moving scene. The video model animates the backdrop alone (it changes the ship if it is given one:
the dish and aerials melt), and this puts the ship's own cut-out on every frame, where tools/pictures/ship_at.py has it.
ship_over.py PLACE scene.mp4 out.mp4 [--reverse] [--drift PIXELS]      e.g. ship_over.py events/lane-debris scene.mp4 out.mp4 --reverse
--reverse plays the scene backwards so that it ends on the still; --drift is how far the ship glides in before it is at rest."""
import os, re, subprocess, sys
import numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
W, H, K = 960, 540, 960 / 1536
src = open(os.path.join(ROOT, "tools/pictures/ship_at.py")).read()
place, scene, out = sys.argv[1:4]
m = re.search(r'"%s": \((?:.*?), "(\w+)", (\d+), (\d+), (\d+), (\d+)\)' % re.escape(place), src)
view, width, left, top, light = m.group(1), *(int(v) for v in m.groups()[1:])
drift = int(sys.argv[sys.argv.index("--drift") + 1]) if "--drift" in sys.argv else 40
raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", scene, "-vf", "scale=%d:%d:flags=lanczos" % (W, H), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
frames = np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)
if "--reverse" in sys.argv:
    frames = frames[::-1]
ship = Image.open(os.path.join(ROOT, "images/ship/cutout-%s.png" % view)).convert("RGBA")
ship = ship.crop(ship.getbbox())
w = int(width * K)
big = 4                                                     # drawn on a finer grid, so that a slow glide does not step
enc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "24", "-i", "-",
                        "-c:v", "libx264", "-crf", "16", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
fine = np.asarray(ship.resize((w * big, int(w * big * ship.height / ship.width)), Image.LANCZOS)).astype(float)
fine[..., :3] = (fine[..., :3] * light / 100).clip(0, 255)
fine[..., :3] *= fine[..., 3:4] / 255
n = len(frames)
for i, back in enumerate(frames):
    t = i / (n - 1)
    x = (left * K - drift * (1 - t) ** 2) * big             # it slows down and comes to rest where the still has it
    y = top * K * big
    layer = np.zeros((H * big, W * big, 4))
    x, y = int(round(x)), int(round(y))
    x0, y0, x1, y1 = max(0, x), max(0, y), min(W * big, x + fine.shape[1]), min(H * big, y + fine.shape[0])
    layer[y0:y1, x0:x1] = fine[y0 - y:y1 - y, x0 - x:x1 - x]
    layer = layer.reshape(H, big, W, big, 4).mean((1, 3))
    f = back * (1 - layer[..., 3:4] / 255) + layer[..., :3]
    enc.stdin.write(f.clip(0, 255).astype(np.uint8).tobytes())
enc.stdin.close()
enc.wait()
print(place, n, "frames ->", out)
