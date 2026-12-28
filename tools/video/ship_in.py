#!/usr/bin/env python3
"""The ship comes in to a place, so it does not simply appear in the picture (no video model). Starts on the bare place picture (where the
arrival clip ends) and ends on the ship-at picture, laid out as tools/pictures/ship_at.py does. 960x540, 24 fps, 3 s then a short hold.
Usage: ship_in.py PLACE [PLACE...] | --all      (PLACE as in ship_at.py, e.g. haven)  ->  ~/spaceship_test/outputs/clips/come_PLACE.mp4
Ways of coming in, chosen per place: slide (from the near edge, slowing), rise (up from below the frame), far (small and distant, growing)."""
import os, re, subprocess, sys, zlib
import numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(os.environ.get("VIDEO_HOME", os.path.expanduser("~/spaceship_test")), "outputs", "clips")
src = open(os.path.join(ROOT, "tools/pictures/ship_at.py")).read()
SHOTS = {}
for m in re.finditer(r'"(ship-at|voyage|events)/([a-z-]+)": \((P|D) % "([a-z-]+)", "(\w+)", (\d+), (\d+), (\d+), (\d+)\)', src):
    key = m.group(2) if m.group(1) == "ship-at" else m.group(1) + "-" + m.group(2)        # voyage pictures: come_voyage-sun and so on
    SHOTS[key] = (("places/" if m.group(3) == "P" else "backdrops/") + m.group(4), m.group(5), int(m.group(6)), int(m.group(7)), int(m.group(8)), int(m.group(9)))
W, H, K = 960, 540, 960 / 1536
HOLD = 12


def ease(x):
    return 1 - (1 - x) ** 2.4


FORCE = {"voyage-sun": "slide", "voyage-lane": "slide", "voyage-rocks": "slide", "events-lane-fast": "slide", "events-lane-debris": "slide", "events-lane-hauler": "slide", "events-lane-crates": "slide"}   # the ship moves across the screen


def make(place, way=None):
    back, view, width, left, top, light = SHOTS[place]
    bg = np.asarray(Image.open(os.path.join(ROOT, "images/%s.webp" % back)).convert("RGB").resize((W, H), Image.LANCZOS)).astype(float)
    ship = Image.open(os.path.join(ROOT, "images/ship/cutout-%s.png" % view)).convert("RGBA")
    ship = ship.crop(ship.getbbox())
    w = int(width * K); h = int(w * ship.height / ship.width)
    sp = ship.resize((w, h), Image.LANCZOS)
    fx, fy = left * K, top * K                      # final top left
    way = way or FORCE.get(place) or ["slide", "rise", "far"][zlib.crc32(place.encode()) % 3]
    if way == "slide" and fx + w / 2 > W / 2 and not place.startswith(("voyage", "events")):
        side = 1                                    # the ship ends on the right, so it comes from the right
    else:
        side = -1
    out = os.path.join(OUT, "come_%s.mp4" % place)
    proc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "24", "-i", "-",
                             "-c:v", "libx264", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
    n = 72
    for i in range(n + HOLD):
        t = min(1.0, i / (n - 1)); e = ease(t)
        scale, alpha_k = 1.0, 1.0
        if way == "slide":
            x = fx + side * (W * 0.75) * (1 - e) + side * w * 0.0; y = fy
        elif way == "rise":
            x = fx; y = fy + (H - fy + 20) * (1 - e) * (1 if fy < H * 0.6 else 1)
        else:   # far: small, nearer the middle of the picture, growing into place
            scale = 0.35 + 0.65 * e
            cx = fx + w / 2 + (W * 0.5 - (fx + w / 2)) * 0.3 * (1 - e); cy = fy + h / 2 - H * 0.08 * (1 - e)
            x, y = cx - w * scale / 2, cy - h * scale / 2
            alpha_k = min(1.0, t / 0.25)
        s = sp if scale == 1.0 else sp.resize((max(2, int(w * scale)), max(2, int(h * scale))), Image.LANCZOS)
        a = np.asarray(s).astype(float)
        f = bg.copy()
        x0, y0 = int(round(x)), int(round(y))
        x1, y1, x2, y2 = max(0, x0), max(0, y0), min(W, x0 + a.shape[1]), min(H, y0 + a.shape[0])
        if x2 > x1 and y2 > y1:
            al = a[y1 - y0:y2 - y0, x1 - x0:x2 - x0, 3:4] / 255 * alpha_k
            col = a[y1 - y0:y2 - y0, x1 - x0:x2 - x0, :3] * (light / 100)
            f[y1:y2, x1:x2] = f[y1:y2, x1:x2] * (1 - al) + col * al
        proc.stdin.write(np.clip(f, 0, 255).astype(np.uint8).tobytes())
    proc.stdin.close(); proc.wait()
    return out, way


if __name__ == "__main__":
    names = sorted(SHOTS) if "--all" in sys.argv else [a for a in sys.argv[1:] if not a.startswith("--")]
    for p in names:
        if p in SHOTS:
            print(p, make(p)[1])
