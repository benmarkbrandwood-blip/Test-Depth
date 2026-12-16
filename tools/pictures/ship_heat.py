#!/usr/bin/env python3
"""Make heat versions of a ship picture: the radiator block (and the side vents) glow red, orange or white-hot.

ship_heat.py SOURCE OUTDIR [cutout]
The regions are polygons for the master view (images/ship/new-hull-tests/c-lung-rear-2602.webp, 2048x1152):
they are placed by eye. Another view needs its own polygons (add a table entry).
With 'cutout', SOURCE is a transparent PNG and the glow spreads into the transparent part.
"""
import os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import numpy as np

# region polygons in the picture's own pixels; the crop that placed them was at 2x from (60, 330)
def master(c):
    return [(60 + x / 2, 330 + y / 2) for x, y in c]

REGIONS = {
    2048: {
        "fins": master([(350, 72), (470, 45), (730, 102), (740, 245), (615, 268), (350, 170)]),
        "vents": master([(232, 407), (330, 435), (470, 470), (468, 535), (330, 490), (240, 455)]),
    }
}
LEVELS = {"warm": (170, 25, 10), "hot": (255, 110, 20), "white": (255, 238, 200)}


def glow(src, name, colour, cutout):
    base = src.convert("RGBA")
    w, h = base.size
    regions = REGIONS[w]
    mask = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(mask)
    for poly in regions.values():
        d.polygon(poly, fill=255)
    soft = mask.filter(ImageFilter.GaussianBlur(2))
    arr = np.asarray(base).astype(float)
    lum = (arr[..., :3] @ np.array([0.3, 0.59, 0.11])) / 255.0
    col = np.array(colour, float)
    heat = col[None, None, :] * (0.45 + 0.9 * lum[..., None])
    a = (np.asarray(soft).astype(float) / 255.0)[..., None]
    rgb = arr[..., :3] * (1 - a) + np.clip(heat, 0, 255) * a
    # bloom: a blurred glow that spreads past the edges
    bloom = np.asarray(mask.filter(ImageFilter.GaussianBlur(22))).astype(float) / 255.0
    strength = {"warm": 0.35, "hot": 0.6, "white": 0.85}[name]
    rgb = np.clip(rgb + col[None, None, :] * bloom[..., None] * strength, 0, 255)
    out = np.dstack([rgb, arr[..., 3]])
    if cutout:
        out[..., 3] = np.maximum(out[..., 3], bloom * 255 * strength * 0.7)
    return Image.fromarray(out.astype("uint8"), "RGBA")


if __name__ == "__main__":
    src_path, outdir = sys.argv[1], sys.argv[2]
    cutout = "cutout" in sys.argv[3:]
    src = Image.open(src_path)
    os.makedirs(outdir, exist_ok=True)
    stem = os.path.splitext(os.path.basename(src_path))[0]
    for name, colour in LEVELS.items():
        img = glow(src, name, colour, cutout)
        if cutout:
            img.save(os.path.join(outdir, "%s-%s.png" % (stem, name)))
        else:
            img.convert("RGB").save(os.path.join(outdir, "%s-%s.webp" % (stem, name)), quality=92)
        print("made", name)
