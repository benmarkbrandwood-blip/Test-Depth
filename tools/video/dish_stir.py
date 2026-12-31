#!/usr/bin/env python3
"""The parasite in its dish (images/events/parasite-close.webp) stirs: the body breathes and the threads wave. Drawn from the still, with no
video model, so nothing melts, and the end meets the beginning. Run: python tools/video/dish_stir.py out.mp4"""
import os, subprocess, sys
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates, spline_filter
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W, H, FPS, N = 960, 540, 24, 192
still = np.asarray(Image.open(ROOT + "/images/events/parasite-close.webp").convert("RGB").resize((W, H), Image.LANCZOS), dtype=np.float32)
ready = [spline_filter(still[..., c], order=3, output=np.float32) for c in range(3)]
y, x = np.mgrid[0:H, 0:W].astype(np.float32)
CX, CY, RX, RY = 480, 275, 275, 150            # the floor of the dish
u, v = (x - CX) / RX, (y - CY) / RY
r, a = np.hypot(u, v), np.arctan2(v, u)
inside = np.clip((1 - r) / 0.25, 0, 1)
inside = inside * inside * (3 - 2 * inside)      # nothing moves at the glass
along = np.array([0.90, 0.44])                   # the way the body lies
p, q = (x - CX) * along[0] + (y - CY) * along[1], -(x - CX) * along[1] + (y - CY) * along[0]
body = np.exp(-((p / 125) ** 4 + (q / 42) ** 4))
out = sys.argv[1]
pipe = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", str(FPS), "-i", "-",
                         "-c:v", "libx264", "-crf", "14", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
for i in range(N):
    t = 2 * np.pi * i / N
    wave = 0.075 * np.sin(3 * t - 4 * r + 2 * a) + 0.035 * np.sin(5 * t + 5 * a - 3 * r)
    turn = wave * np.clip((r - 0.12) / 0.4, 0, 1) * inside
    mx = CX + (u * np.cos(turn) - v * np.sin(turn)) * RX
    my = CY + (u * np.sin(turn) + v * np.cos(turn)) * RY
    ripple = body * (0.07 * np.sin(4 * t - p / 38) + 0.03 * np.sin(2 * t))      # a swelling that runs along the body
    bend = body * 3.0 * np.sin(2 * t + p / 70)
    push = -q * ripple + bend
    mx += -along[1] * push
    my += along[0] * push
    frame = np.stack([map_coordinates(c, [my, mx], order=3, mode="nearest", prefilter=False) for c in ready], axis=-1)
    pipe.stdin.write(np.clip(frame + 0.5, 0, 255).astype(np.uint8).tobytes())
pipe.stdin.close(); pipe.wait()
