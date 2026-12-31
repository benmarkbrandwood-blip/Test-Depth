#!/usr/bin/env python3
"""The Ship map's pictures: the ship cut open with its rooms in it, and a cut-out of each part, standard and improved.
Usage: tools/pictures/deck_plan.py        reads images/ship/deck-hull.webp, images/rooms/ and images/parts/ (drawn on a green ground)
                                          writes images/deck/ship.webp and images/deck/<part>-old.webp, -new.webp (transparent)
The hull is one drawn side view: the bow is squeezed, the rows of the opening are stretched to two decks, and the game's own room
pictures are laid in. The rooms' places are the ones in game/ui/deck_view.gd (this picture is twice its size)."""
import os, re, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "images/deck")
SIZE = (2232, 812)
# source place -> place in the picture
AX = [(40, 8), (478, 452), (1216, 1940), (1484, 2226)]
AY = [(300, 116), (340, 168), (386, 236), (520, 612), (598, 808)]
OUTLINE = [(42, 455), (51, 439), (200, 402), (350, 370), (480, 348), (500, 332), (515, 322), (535, 311), (692, 308), (722, 344), (768, 344), (1053, 344), (1068, 319), (1078, 315), (1158, 315),
           (1170, 339), (1315, 339), (1328, 350), (1348, 374), (1383, 379), (1392, 400), (1452, 401), (1457, 412), (1456, 436), (1430, 443), (1470, 445), (1481, 460), (1480, 496), (1430, 500),
           (1455, 505), (1458, 530), (1452, 543), (1410, 545), (1365, 591), (1218, 597), (768, 584), (475, 575), (400, 556), (250, 507)]
FLIP = ["engine-old.webp"]          # drawn facing the other way: the stern is on the right
SOLID = {"jammer-old.webp": [(415, 268), (425, 258), (540, 216), (1085, 284), (1106, 300), (1104, 695), (1088, 706), (975, 760), (960, 762), (424, 652), (415, 640)],
         "transducer.webp": [(1036, 724), (1031, 746), (1016, 762), (993, 777), (960, 789), (921, 800), (877, 808), (828, 812), (778, 814), (728, 812), (679, 808), (635, 800), (596, 789), (563, 777), (540, 762), (525, 746), (520, 724), (525, 708), (540, 692), (563, 677), (596, 665), (635, 654), (679, 646), (728, 642), (778, 640), (828, 642), (877, 646), (921, 654), (960, 665), (993, 677), (1016, 692), (1031, 708)]}    # dark metal that takes the ground's colour: never cut
WALLS = (456, 243, 1936, 609)       # the opening in the picture
sys.path.insert(0, os.path.dirname(__file__))


def places():
    code = open(os.path.join(ROOT, "game/ui/deck_view.gd")).read()
    found = re.findall(r'"(\w+)": Rect2\((\d+), (\d+), (\d+), (\d+)\)', re.search(r"const PLACES := \{(.*?)\}", code, re.S).group(1))
    return {n: [2 * int(v) for v in box] for n, *box in found}


def ship():
    src = np.asarray(Image.open(os.path.join(ROOT, "images/ship/deck-hull.webp")).convert("RGB")).astype(np.float32)
    big = Image.new("L", (src.shape[1] * 4, src.shape[0] * 4), 0)
    ImageDraw.Draw(big).polygon([(x * 4, y * 4) for x, y in OUTLINE], fill=255)
    alpha = np.asarray(big.resize((src.shape[1], src.shape[0]), Image.LANCZOS)).astype(np.float32)
    sx = np.interp(np.arange(SIZE[0]), [b for _, b in AX], [a for a, _ in AX])
    sy = np.interp(np.arange(SIZE[1]), [b for _, b in AY], [a for a, _ in AY], left=0)
    yy, xx = np.meshgrid(sy, sx, indexing="ij")
    rgb = np.stack([ndimage.map_coordinates(src[..., c], [yy, xx], order=1) for c in range(3)], -1)
    a = ndimage.map_coordinates(alpha, [yy, xx], order=1)
    a[yy < 1] = 0
    rgb = 255 * (rgb / 255) ** 0.72                    # it must read on a dark page
    im = Image.fromarray(np.dstack([rgb, a]).clip(0, 255).astype(np.uint8), "RGBA")
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = WALLS
    d.rectangle(WALLS, fill=(20, 24, 30, 255))
    for y in range(y0, y1):                            # steel between the rooms, lighter to the top
        v = 1 - (y - y0) / (y1 - y0)
        d.line((x0, y, x1, y), fill=(int(40 + 22 * v), int(46 + 24 * v), int(54 + 26 * v), 255))
    boxes = places()
    low = max(b[1] + b[3] for b in boxes.values() if b[1] < 420)
    high = min(b[1] for b in boxes.values() if b[1] > 420)
    d.rectangle((x0, low + 6, x1, high - 6), fill=(30, 35, 43, 255))         # the passage, with its lamps
    lamps = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(lamps)
    for x in range(x0 + 40, x1 - 60, 148):
        ld.rectangle((x, low + 8, x + 54, low + 11), fill=(255, 214, 150, 255))
    im.alpha_composite(lamps.filter(ImageFilter.GaussianBlur(7)))
    im.alpha_composite(lamps)
    for name, (x, y, w, h) in boxes.items():
        room = Image.open(os.path.join(ROOT, "images/rooms", name + ".webp")).convert("RGB")
        want = w / h
        rw, rh = room.size
        cw = min(rw, int(rh * want)); ch = int(cw / want)
        room = room.crop(((rw - cw) // 2, (rh - ch) // 2, (rw + cw) // 2, (rh + ch) // 2)).resize((w, h), Image.LANCZOS)
        px = 255 * (np.asarray(room).astype(np.float32) / 255) ** 0.8
        edge = np.minimum.reduce(np.meshgrid(np.minimum(np.arange(w), w - 1 - np.arange(w)), np.minimum(np.arange(h), h - 1 - np.arange(h))))
        px *= (0.55 + 0.45 * np.clip(edge / 16, 0, 1))[..., None]            # set back in the hull
        im.paste(Image.fromarray(px.clip(0, 255).astype(np.uint8)), (x, y))
        d.rectangle((x - 3, y - 3, x + w + 2, y + h + 2), outline=(104, 114, 128, 255), width=3)
    d.rectangle(WALLS, outline=(128, 138, 152, 255), width=4)
    im.save(os.path.join(OUT, "ship.webp"), quality=90)


def key(path, to, wide=420):
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    ground = np.median(np.concatenate([a[:40].reshape(-1, 3), a[:, :40].reshape(-1, 3), a[:, -40:].reshape(-1, 3)]), axis=0)
    name = os.path.basename(path)
    lit = np.clip(g / ground[1], 0.35, 1.2)            # the shadow on the ground is darker green, and goes with it
    green = (g - np.maximum(r, b)) / ((ground[1] - max(ground[0], ground[2])) * lit)       # 1 is the ground, 0 has no green in it
    marks, n = ndimage.label(green > {"recycler-old.webp": 0.72, "jammer-new.webp": 0.7, "jammer-old.webp": 0.7}.get(name, 0.5))
    sizes = ndimage.sum(np.ones_like(g), marks, range(1, n + 1))
    means = ndimage.mean(green, marks, range(1, n + 1))
    edge = set(np.unique(np.concatenate([marks[0], marks[-1], marks[:, 0], marks[:, -1]])))
    # the ground is what reaches the edge of the picture, and holes that are as green as it; the rest is green light on shiny metal
    out = np.isin(marks, [k + 1 for k in range(n) if k + 1 in edge or (means[k] > 0.86 and sizes[k] > 12)])
    if name in SOLID:
        kept = Image.new("L", (a.shape[1], a.shape[0]), 0)
        ImageDraw.Draw(kept).polygon(SOLID[name], fill=255)
        out &= np.asarray(kept) == 0
    near = ndimage.binary_dilation(out, iterations=2)
    if name.startswith("array"):     # a dish of wires: the ground shows all through it
        alpha = np.clip((1.12 - green / 0.62 - 0.12) / 0.8, 0, 1)
    else:
        alpha = np.where(out, 0, np.where(near, np.clip(1.15 - green * 1.5, 0, 1), 1.0))
    g2 = np.minimum(g, np.maximum(r, b) + 4)
    marks, n = ndimage.label(alpha > 0.35)
    sizes = ndimage.sum(np.ones_like(g), marks, range(1, n + 1))
    keep = np.isin(marks, [k + 1 for k in range(n) if sizes[k] > (0.015 if name.startswith("recycler") else 0.2) * sizes.max()])       # no specks, no smears of shadow
    alpha = alpha * ndimage.binary_dilation(keep, iterations=2)
    im = Image.fromarray(np.dstack([r, g2, b, alpha * 255]).clip(0, 255).astype(np.uint8), "RGBA")
    box = Image.fromarray((alpha > 0.3).astype(np.uint8) * 255).getbbox()
    im = im.crop(box)
    if name in FLIP:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    k = min(wide / im.width, 300 / im.height)
    im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS).save(to, quality=90)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    ship()
    folder = os.path.join(ROOT, "images/parts")
    for f in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
        key(os.path.join(folder, f), os.path.join(OUT, f))
    print("saved", len(os.listdir(OUT)), "pictures in images/deck")
