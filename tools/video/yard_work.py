#!/usr/bin/env python3
"""Clips of the shipyard at work, made from the game's own pictures without the graphics card: the welding arcs flicker and light what is
round them, sparks fly and fall, smoke drifts up, and the camera moves in a very little. The ship and the people are never redrawn.
Usage: tools/video/yard_work.py OUTDIR PICTURE.webp ...      (one OUTDIR/<name>.mp4 for each)"""
import os, subprocess, sys
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

W, H, FPS, SECONDS = 960, 540, 24, 5
BY_HAND = {"yard-off": [(868, 444, 0.5)]}        # an arc too small or too yellow to be found


def arcs(a):
    """Where the welding is: the middles of the largest blue-white burning spots."""
    f = a.astype(float)
    hot = (f.min(axis=2) > 225) & (f[..., 2] >= f[..., 0] - 4)
    near = ndimage.gaussian_filter(((f[..., 2] - f[..., 0]) > 45).astype(float), 9) > 0.12      # with blue light round it: not a lamp or a window
    marks, n = ndimage.label(ndimage.binary_dilation(hot & near, iterations=3))
    spots = [(int((marks == i).sum()), ndimage.center_of_mass(marks == i)) for i in range(1, n + 1)]
    spots = sorted([s for s in spots if s[0] > 60], reverse=True)[:4]
    return [(x, y, min(1.0, 0.35 + size / 900)) for size, (y, x) in spots]


def clip(path, out):
    name = os.path.basename(path)[:-5]
    rng = np.random.default_rng(sum(map(ord, name)))
    still = Image.open(path).convert("RGB").resize((W, H), Image.LANCZOS)
    base = np.asarray(still).astype(np.float32)
    spots = BY_HAND.get(name) or arcs(np.asarray(still))
    print(name, "arcs:", [(round(x), round(y)) for x, y, _ in spots], flush=True)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    glow = [np.exp(-((xx - x) ** 2 + (yy - y) ** 2) / (2 * (95 * p) ** 2)) for x, y, p in spots]
    core = [np.exp(-((xx - x) ** 2 + (yy - y) ** 2) / (2 * (11 * p) ** 2)) for x, y, p in spots]
    smoke = [ndimage.gaussian_filter(rng.random((H * 2, W)).astype(np.float32), s) for s in (14, 30)]
    smoke = sum((s - s.min()) / (s.max() - s.min()) for s in smoke) / 2
    smoke = np.clip((smoke - 0.45) * 3, 0, 1)
    sparks = []
    pipe = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", str(FPS), "-i", "-",
                             "-c:v", "libx264", "-crf", "14", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
    power = [1.0] * len(spots)
    total = FPS * SECONDS
    for t in range(total):
        ends = min(1.0, t / 8, (total - 1 - t) / 10)          # begins and ends on the still itself
        frame = base.copy()
        light = np.zeros((H, W, 3), np.float32)
        for i, (x, y, p) in enumerate(spots):
            burning = np.sin(t * 0.11 + i * 2.1) > -0.75       # a welder stops now and then to look
            aim = (0.55 + 0.75 * rng.random()) if burning else 0.6
            power[i] += (aim - power[i]) * 0.7
            change = max(power[i] - 0.9, -0.22) * ends        # it only dims: the still has nothing behind the light to show
            frame *= (1 + 0.62 * change * glow[i])[..., None]
            light += (glow[i] * max(change, 0) * 26)[..., None] * np.array([0.55, 0.8, 1.0], np.float32)
            light += (core[i] * change * 150)[..., None] * np.array([0.8, 0.92, 1.0], np.float32)
            if burning and t < total - 14:
                for _ in range(rng.poisson(3.2 * p * power[i])):
                    way = rng.uniform(-np.pi, 0)
                    speed = rng.uniform(1.0, 5.2) * (0.6 + 0.5 * p)
                    sparks.append([x, y, np.cos(way) * speed, np.sin(way) * speed, int(rng.integers(12, 34)), 0])
        rise = smoke[H - 1 - t * 2 % H: 2 * H - 1 - t * 2 % H][::1]
        for i, (x, y, p) in enumerate(spots):
            plume = np.exp(-((xx - x - 14 * np.sin(yy / 60 + t / 24)) ** 2) / (2 * (24 + np.clip(y - yy, 0, 200) * 0.28) ** 2)) * np.clip((y - yy) / 26, 0, 1) * np.clip(1 - (y - yy) / 170, 0, 1)
            light += (plume * rise * 34 * p * power[i] * ends)[..., None] * np.array([0.75, 0.88, 1.0], np.float32)
        hot = np.zeros((H, W), np.float32)
        for s in sparks:
            x0, y0 = s[0], s[1]
            s[0] += s[2]; s[1] += s[3]; s[3] += 0.24; s[2] *= 0.985; s[5] += 1
            fade = max(0.0, 1 - s[5] / s[4])
            for k in np.linspace(0, 1, 7):                     # a short streak
                px, py = int(x0 + (s[0] - x0) * k), int(y0 + (s[1] - y0) * k)
                if 0 <= px < W and 0 <= py < H:
                    hot[py, px] = max(hot[py, px], fade)
        sparks = [s for s in sparks if s[5] < s[4]]
        soft = ndimage.gaussian_filter(hot, 1.6) * 5
        light += (hot * 230 + soft * 60)[..., None] * np.array([1.0, 0.74, 0.36], np.float32)
        img = Image.fromarray(np.clip(frame + light, 0, 255).astype(np.uint8))
        z = 1 + 0.028 * np.sin(np.pi * t / (total - 1))        # in a very little, and back to the still
        w, h = W / z, H / z
        img = img.transform((W, H), Image.AFFINE, (1 / z, 0, (W - w) / 2, 0, 1 / z, (H - h) / 2), Image.BICUBIC)
        pipe.stdin.write(img.tobytes())
    pipe.stdin.close()
    pipe.wait()


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for path in sys.argv[2:]:
        clip(path, os.path.join(sys.argv[1], os.path.basename(path)[:-5] + ".mp4"))
