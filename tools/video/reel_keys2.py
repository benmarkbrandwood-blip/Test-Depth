#!/usr/bin/env python3
"""Keystones for the Demon reel parts that were redone after the operator's review (2026-12-26): 2, 6, 7, 6, 7, 10 and win.
Parts 8 and 9 are model pictures (close-up faces) and need no composing; 1, 3, 4 and 5 are as first made.
Writes 576x320 keyframes for the video model to ~/spaceship_test/keyframes/reel/ and the stills images/events/reel-N.webp.
The figure's cut-out is used only to draw the keystone; the clips are the video model's."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(__file__))
import reel_compose as rc
ROOT = rc.ROOT
K = os.path.join(os.path.expanduser("~/spaceship_test"), "keyframes", "reel")


def load(name):
    c = Image.open(os.path.join(ROOT, "images/events/%s-cutout.png" % name)).convert("RGBA")
    a = np.asarray(c).copy()
    a[a[:, :, 3] < 8, :3] = (22, 24, 32)
    return Image.fromarray(a, "RGBA")


CUTS = {"1": load("reel-figure"), "2": load("reel-figure2")}


def draw(back, cut, x, feet, height, blur, opacity=1.0, pale=0.0, tint=None, smear=0):
    w, h = back.size
    hh = int(h * height)
    fig = cut.resize((max(1, int(cut.width * hh / cut.height)), hh), Image.LANCZOS)
    if blur > 0:
        fig = fig.filter(ImageFilter.GaussianBlur(blur * w / 960))
    if smear:      # a figure in motion: half sharp, half dragged sideways, so the head stays readable
        px = int(smear * w / 960)
        arr = np.asarray(fig).astype(float)
        pad = np.pad(arr, ((0, 0), (px, px), (0, 0)))
        mot = sum(pad[:, i:i + arr.shape[1]] for i in range(0, 2 * px + 1, max(1, px // 3))) / len(range(0, 2 * px + 1, max(1, px // 3)))
        mix = arr * 0.5 + mot * 0.5
        mix[:, :, 3] = np.clip(mix[:, :, 3] * 1.8, 0, 255)      # keep the body solid; only the edges drag
        fig = Image.fromarray(mix.astype("uint8"), "RGBA")
    a = np.asarray(fig).copy().astype(float)
    if pale > 0:
        a[:, :, :3] = a[:, :, :3] * (1 - pale) + np.array([225, 232, 235]) * pale
    if tint is not None:      # white, with green over the top
        a[:, :, :3] = a[:, :, :3] * (1 - tint[3]) + np.array(tint[:3]) * tint[3]
    a[:, :, 3] *= opacity
    fig = Image.fromarray(a.astype("uint8"), "RGBA")
    out = back.copy()
    out.paste(fig, (int(x * w - fig.width / 2), int(feet * h - fig.height)), fig)
    return out


def both(name, fn):
    for (w, h, path) in [(576, 320, os.path.join(K, "reel-%s.png" % name)), (1536, 864, os.path.join(ROOT, "images/events/reel-%s.webp" % name))]:
        pic = fn(w, h)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        pic.save(path, quality=88) if path.endswith(".webp") else pic.save(path)


# 2: a whitish, slightly blurred figure with green over it, caught mid-walk in the mess, for the model to carry about the room
both("2", lambda w, h: draw(rc.room("mess", w, h), CUTS["1"], 0.34, 1.0, 0.74, 5, 0.9, 0.55, (120, 255, 170, 0.15)))
# 6: a blurred figure caught mid-stride, hips level with the table, head and face kept readable, crossing the room
both("6", lambda w, h: draw(rc.room("chart", w, h), CUTS["1"], 0.40, 0.98, 0.64, 2.0, 1.0, 0.1, None, 22))
# 7: the more reptilian figure, in whiter colours like the parts before it, about to turn and walk off through the wall
both("7", lambda w, h: draw(rc.room("signals", w, h), CUTS["2"], 0.55, 1.0, 0.86, 0.8, 1.0, 0.28))


# 10: the figure at its most real, sharp and solid in the control room (the clip blurs it and lets it fade out)
both("10", lambda w, h: draw(rc.room("control", w, h), CUTS["2"], 0.80, 0.99, 0.80, 0.0, 1.0, 0.0))
# win: what is left of it, a faint blurred shape (the clip fades it to nothing)
both("win", lambda w, h: draw(rc.room("control", w, h), CUTS["2"], 0.80, 0.99, 0.80, 11, 0.45, 0.3))
print("keystones made")
