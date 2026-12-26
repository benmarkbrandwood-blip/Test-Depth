#!/usr/bin/env python3
"""Cut the figure out of its plain white background: images/events/reel-figure.webp -> reel-figure-cutout.png (alpha).
Usage: reel_cutout.py [figure2]    (figure2: the more reptilian one, for parts 7 on)"""
import os, sys
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
NAME = "reel-figure2" if sys.argv[1:2] == ["figure2"] else "reel-figure"
im = Image.open(os.path.join(ROOT, "images/events/%s.webp" % NAME)).convert("RGB")
near = np.asarray(im).astype(int).min(axis=2) > 175          # light enough to be the backdrop or its floor shadow
mask = Image.fromarray((near * 255).astype("uint8")).convert("RGB")
for pt in [(0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)]:
    ImageDraw.floodfill(mask, pt, (255, 0, 0), thresh=0)       # only light areas joined to a corner: the collar stripes stay
m = np.asarray(mask)
red = (m[:, :, 0] == 255) & (m[:, :, 1] == 0)
if NAME == "reel-figure2":      # no white on this figure: clear the enclosed gaps (between arms and body, between the legs) too
    red = red | (np.asarray(im).astype(int).min(axis=2) > 215)
alpha = Image.fromarray(np.where(red, 0, 255).astype("uint8"), "L").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.0))
out = im.convert("RGBA")
out.putalpha(alpha)
out.crop(out.getbbox()).save(os.path.join(ROOT, "images/events/%s-cutout.png" % NAME))
