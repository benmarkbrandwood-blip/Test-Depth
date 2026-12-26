#!/usr/bin/env python3
"""Keystones for the win scene (docs/plan-g46-demon-reel.md): the reel-10 figure cut into head, body, arms and legs, which are moved
apart (key A, still solid) and then pulled further apart with the body blurred and faint (key B). Writes
~/spaceship_test/keyframes/reel/reel-winA.png and reel-winB.png (576x320). The clips are the video model's."""
import os, sys
import numpy as np
from PIL import ImageDraw
from PIL import Image, ImageDraw, ImageFilter
sys.path.insert(0, os.path.dirname(__file__))
import reel_compose as rc
import reel_keys2 as k2
K = k2.K
ROOT = rc.ROOT


def pieces(cut):
    W, H = cut.size
    def part(x0, y0, x1, y1):
        m = Image.new("L", cut.size, 0); m.paste(255, (int(x0 * W), int(y0 * H), int(x1 * W), int(y1 * H)))
        p = cut.copy(); a = np.minimum(np.asarray(p.split()[3]), np.asarray(m)); p.putalpha(Image.fromarray(a))
        return p
    return {"head": part(0, 0, 1, .16), "body": part(.17, .16, .83, .56), "armL": part(0, .16, .17, .58), "armR": part(.83, .16, 1, .58),
            "legL": part(0, .56, .5, 1), "legR": part(.5, .56, 1, 1)}


OFFS_A = {"head": (0, -.025), "body": (0, 0), "armL": (-.07, .02), "armR": (.07, .01), "legL": (-.05, .03), "legR": (.05, .015)}
OFFS_B = {"head": (-.02, -.09), "body": (0, -.02), "armL": (-.17, .06), "armR": (.16, -.02), "legL": (-.11, .09), "legR": (.11, .05)}


CENTRES = [(.78, .45), (.30, .35), (.55, .70), (.90, .20)]      # where the rings spread from


def waves(img, t):
    """The harmonic waves (the pictures' blue overlapping rings) crossing the room, stronger as the figure goes."""
    w, h = img.size
    layer = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(layer)
    for n, (cx, cy) in enumerate(CENTRES):
        for k in range(3):
            r = (0.10 + 0.22 * k + 0.55 * t + 0.07 * n) * w
            d.ellipse((cx * w - r, cy * h - r * 0.8, cx * w + r, cy * h + r * 0.8), outline=255, width=max(2, w // 200))
    glow = layer.filter(ImageFilter.GaussianBlur(w / 220))
    a = np.clip(np.asarray(layer).astype(float) * 0.7 + np.asarray(glow).astype(float) * 1.2, 0, 255) / 255.0
    strength = min(1.0, 0.25 + 1.4 * t)
    base = np.asarray(img).astype(float)
    ring = np.array([130, 190, 235], dtype=float)
    out = base * (1 - a[:, :, None] * 0.75 * strength) + ring * a[:, :, None] * 0.75 * strength
    return Image.fromarray(np.clip(out, 0, 255).astype("uint8"))


ANGLE = {"armL": 8, "armR": -8, "legL": -4, "legR": 4, "head": 4}      # barely: it is dissolving, not being taken apart
ANCHOR = {"armL": (.13, .18), "armR": (.87, .18), "legL": (.3, .56), "legR": (.7, .56), "head": (.5, .15), "body": (.5, .3)}
FAR = {"head": (-.02, -.08), "body": (0, -.03), "armL": (-.08, .02), "armR": (.08, -.02), "legL": (-.05, .03), "legR": (.05, .02)}      # the parts spread a little into a cloud


def build_t(t, w, h, empty=False):
    """t = 0 the solid figure, t = 1 its parts far apart, the body blurred and faint."""
    back = rc.room("control", w, h)
    if empty:
        return waves(back, 0.45)
    cut = k2.CUTS["2"]
    fh = int(h * 0.80); fw = int(cut.width * fh / cut.height)
    big = cut.resize((fw, fh), Image.LANCZOS)
    pad = fw                                     # room to swing the limbs
    cx, feet = 0.78, 0.99
    out = back.copy()
    fade = 1.0 - 0.65 * t ** 3
    for name, p in pieces(big).items():
        canvas = Image.new("RGBA", (fw + 2 * pad, fh), (0, 0, 0, 0)); canvas.paste(p, (pad, 0))
        ax, ay = ANCHOR[name]
        ang = ANGLE.get(name, 0) * t
        if ang:
            canvas = canvas.rotate(ang, Image.BICUBIC, center=(pad + ax * fw, ay * fh))
        blur = 34 * (t ** 0.9) * w / 960          # all of it blurs, from the first steps
        if blur > 0.3:
            canvas = canvas.filter(ImageFilter.GaussianBlur(blur))
        a = np.asarray(canvas).copy()
        a[:, :, :3] = (a[:, :, :3] * (1 - 0.55 * t) + np.array([150, 158, 170]) * 0.55 * t).astype("uint8")      # it goes pale, like mist
        a[:, :, 3] = np.clip(a[:, :, 3].astype(float) * (1 + 3.0 * t) * fade, 0, 255).astype("uint8")      # blurring thins it out, so thicken it again: a cloud, not a ghost
        canvas = Image.fromarray(a, "RGBA")
        dx, dy = FAR[name]
        out.paste(canvas, (int(cx * w - fw / 2 - pad + dx * t * w), int(feet * h - fh + dy * t * h)), canvas)
    return waves(out, t)


if __name__ == "__main__":
    os.makedirs(os.path.join(K, "win"), exist_ok=True)
    for i in range(18):
        build_t(i / 17.0, 576, 320).save(os.path.join(K, "win", "k%02d.png" % i))
    build_t(1, 576, 320, empty=True).save(os.path.join(K, "win", "k18.png"))
    build_t(0.35, 1536, 864).save(os.path.join(ROOT, "images/events/reel-win.webp"), quality=88)
    print("19 win keystones made")
