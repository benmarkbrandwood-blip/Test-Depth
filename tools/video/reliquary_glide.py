#!/usr/bin/env python3
"""Part 2's Reliquary clip: the pale ship glides in and comes to rest where the still has it. Ground, rocks and spire never move.
No video model: it made the ground swim (docs/skill-video-clips.md 8f). The ship stands against a black sky, so it is lifted straight off the still.
reliquary_glide.py -> ~/spaceship_test/outputs/clips/scene_after_reliquary.mp4 (960x540, 24 fps, 5 s)"""
import os, subprocess
import numpy as np
from PIL import Image, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(os.environ.get("VIDEO_HOME", os.path.expanduser("~/spaceship_test")), "outputs", "clips", "scene_after_reliquary.mp4")
W, H, N, DRIFT = 1536, 864, 120, 170
still = Image.open(os.path.join(ROOT, "images/after/reliquary.webp")).convert("RGB")
box = (250, 325, 810, 555)                                       # the ship, and nothing but sky round it
ship = still.crop(box)
grey = np.asarray(ship).astype(float).max(2)
solid = Image.fromarray(((grey > 16) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9))     # its dark parts too
alpha = np.asarray(solid.filter(ImageFilter.GaussianBlur(1))).astype(float) / 255
back = np.asarray(still).astype(float).copy()
sky = np.median(back[box[1] - 60:box[1] - 10, box[0]:box[2]].reshape(-1, 3), 0)
back[box[1]:box[3], box[0]:box[2]] = sky                    # the whole of its place is plain sky, so no outline is left behind
layer = np.dstack([np.asarray(ship).astype(float) * alpha[..., None], alpha * 255]).astype(np.uint8)
ship4 = Image.fromarray(layer, "RGBA")
enc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "24", "-i", "-",
                        "-vf", "scale=960:540:flags=lanczos", "-c:v", "libx264", "-crf", "16", "-pix_fmt", "yuv420p", OUT], stdin=subprocess.PIPE)
for i in range(N):
    off = DRIFT * (1 - i / (N - 1)) ** 1.6                       # it comes from the right-hand side of its place, slowing to rest
    whole, part = int(off), off - int(off)
    a = np.zeros((ship4.height, ship4.width + 1, 4))
    a[:, :-1] += np.asarray(ship4) * (1 - part)                  # between two pixels, so that a slow glide does not step
    a[:, 1:] += np.asarray(ship4) * part
    f = back.copy()
    x, y = box[0] + whole, box[1]
    f[y:y + a.shape[0], x:x + a.shape[1]] = f[y:y + a.shape[0], x:x + a.shape[1]] * (1 - a[..., 3:4] / 255) + a[..., :3]
    enc.stdin.write(f.clip(0, 255).astype(np.uint8).tobytes())
enc.stdin.close(); enc.wait()
print("made", OUT)
