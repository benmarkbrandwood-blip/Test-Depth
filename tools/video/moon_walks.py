#!/usr/bin/env python3
"""The clips for the way out to the four Moons (docs/plan-g86-five-meetings.md), for the Moons' own work and for the insides of the
pods (docs/plan-g89-the-moons-own-work.md; a name with rooms/ before it is in images/rooms/): a slow camera move over each still, with the kilns'
light breathing and Warden's gate flown into. Nothing is redrawn, so nothing can melt. Usage: moon_walks.py OUTDIR [name ...]"""
import math, os, subprocess, sys
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
# name: frames, zoom at the start and the end, where the camera leans at the start and the end (0 to 1 across and down), warm light breathes
SHOTS = {
    "mirror-walk": (145, 1.22, 1.02, (0.5, 0.1), (0.5, 0.6), False),
    "mirror-face": (145, 1.0, 1.22, (0.5, 0.5), (0.5, 0.42), False),
    "hearth-walk": (145, 1.14, 1.14, (0.95, 0.6), (0.25, 0.6), True),
    "hearth-door": (145, 1.0, 1.2, (0.5, 0.5), (0.5, 0.62), True),
    "ledger-walk": (145, 1.04, 1.2, (0.5, 0.5), (0.35, 0.55), False),
    "ledger-gap": (145, 1.16, 1.02, (0.15, 0.6), (0.6, 0.5), False),
    "warden-gate": (193, 1.0, 3.2, (0.5, 0.5), (0.5, 0.5), False),
    "warden-hall": (145, 1.0, 1.25, (0.5, 0.5), (0.5, 0.45), False),
    "trial-warden": (121, 1.0, 1.22, (0.5, 0.5), (0.5, 0.6), False),
    "case-orders": (121, 1.2, 1.2, (0.0, 0.5), (1.0, 0.6), False),
    "case-nanobots": (145, 1.25, 1.25, (0.0, 0.5), (1.0, 0.5), False),
    "case-calendar": (145, 1.0, 1.3, (0.5, 0.5), (0.5, 0.5), True),
    "case-archive": (145, 1.0, 1.5, (0.5, 0.5), (0.4, 0.5), True),
    "case-sample": (121, 1.15, 1.15, (0.1, 0.5), (0.9, 0.5), False),
    "case-laboratory": (145, 1.25, 1.25, (0.05, 0.5), (0.95, 0.5), False),
    "rig-ore": (121, 1.0, 1.25, (0.5, 0.5), (0.7, 0.55), True),
    "rig-hand": (121, 1.15, 1.02, (0.5, 0.75), (0.5, 0.5), False),
    "rig-gas": (121, 1.2, 1.02, (0.5, 0.1), (0.5, 0.6), False),
    "rig-gas-hand": (121, 1.02, 1.2, (0.5, 0.5), (0.35, 0.5), True),
    "case-fox": (121, 1.0, 1.25, (0.5, 0.5), (0.55, 0.3), False),
    "case-sheep": (121, 1.0, 1.2, (0.5, 0.5), (0.5, 0.75), False),
    "case-bones": (121, 1.15, 1.02, (0.2, 0.6), (0.5, 0.5), True),
    "case-inspector": (145, 1.0, 1.3, (0.5, 0.5), (0.55, 0.5), False),
    "case-glimmer": (145, 1.0, 1.4, (0.5, 0.5), (0.5, 0.5), False),
    "hack-in": (121, 1.0, 1.5, (0.5, 0.5), (0.5, 0.5), True),
    "hack-watchman": (145, 1.15, 1.15, (0.0, 0.5), (1.0, 0.5), False),
    "hack-caught": (97, 1.5, 1.0, (0.5, 0.5), (0.5, 0.5), True),
    "hack-out": (121, 1.35, 1.0, (0.5, 0.5), (0.5, 0.5), True),
    "rooms/keel-mirror": (145, 1.0, 1.2, (0.5, 0.5), (0.5, 0.45), False),
    "rooms/pod-cargo": (121, 1.0, 1.25, (0.5, 0.5), (0.5, 0.5), True),
    "rooms/pod-brig": (121, 1.15, 1.15, (0.1, 0.5), (0.9, 0.5), False),
    "rooms/pod-medibay": (121, 1.15, 1.15, (0.9, 0.5), (0.1, 0.5), False),
    "rooms/pod-lab": (121, 1.15, 1.15, (0.1, 0.5), (0.9, 0.5), False),
    "rooms/pod-antenna": (121, 1.0, 1.2, (0.5, 0.5), (0.5, 0.45), False),
    "rooms/pod-decryption": (121, 1.0, 1.25, (0.5, 0.5), (0.5, 0.5), False),
    "rooms/pod-mining": (121, 1.15, 1.15, (0.9, 0.5), (0.1, 0.5), True),
    "rooms/pod-void_liner": (121, 1.0, 1.3, (0.5, 0.5), (0.5, 0.5), False),
    "rooms/pod-skimmer": (121, 1.15, 1.15, (0.1, 0.5), (0.9, 0.5), True),
    "rooms/pod-berths": (121, 1.0, 1.2, (0.5, 0.5), (0.5, 0.5), True),
    "rooms/pod-tank": (121, 1.15, 1.15, (0.1, 0.5), (0.9, 0.5), False),
}
CENTRE = {"warden-gate": (0.487, 0.443)}      # the gate itself: the camera ends on it
PLAIN = ROOT + "/images/video/warden-gate-plain.webp"      # the gate without the ship: our own ship is laid over it, very small
W, H, FPS = 960, 540, 24


def with_ship(still, t):
    """The ship on its way in: t is 0 at the start of the clip (and in the still picture) and 1 when it is through the gate."""
    ship = Image.open(ROOT + "/images/ship/cutout-rear.png").convert("RGBA")
    ship = ship.crop(ship.getbbox())
    w = 112 * (1 - 0.75 * t)
    big = still.point(lambda v: int(v * 0.8)).resize((still.width * 2, still.height * 2), Image.LANCZOS)      # drawn at twice the size, so that it glides
    ship = ship.resize((round(2 * w), round(2 * w * ship.height / ship.width)), Image.LANCZOS).rotate(17, expand=True, resample=Image.BICUBIC)
    x, y = 500 + (748 - 500) * t, 505 + (392 - 505) * t
    dim = 1 - max(0, (t - 0.8) / 0.2)      # it goes into the dark
    alpha = ship.getchannel("A").point(lambda v: int(v * dim))
    colour = ship.convert("RGB").point(lambda v: int(v * 0.95))
    r = w * 0.9      # the light of its engines, at the stern, so that something so small can be found
    gx, gy = 2 * x - w * 0.82, 2 * y + w * 0.3
    box = [round(v) for v in (gx - r, gy - r, gx + r, gy + r)]
    part = np.asarray(big.crop(box), dtype=np.float32)
    yy, xx = np.mgrid[0:part.shape[0], 0:part.shape[1]]
    d = np.hypot(xx - part.shape[1] / 2, yy - part.shape[0] / 2) / r
    light = (np.clip(1 - d, 0, 1) ** 2.5)[..., None] * np.array([190, 230, 255]) * dim
    big.paste(Image.fromarray(np.clip(part + light, 0, 255).astype(np.uint8)), box[:2])
    big.paste(colour, (round(2 * x - ship.width / 2), round(2 * y - ship.height / 2)), alpha)
    return big


def frames(name, still):
    n, z0, z1, a, b, warm = SHOTS[name]
    base = np.asarray(still, dtype=np.float32)
    glow = np.clip((base[..., 0] - base[..., 2] - 40) / 120, 0, 1)[..., None] if warm else None
    for i in range(n):
        t = i / (n - 1)
        ease = t * t * (3 - 2 * t)
        img = still
        if warm:      # two slow waves that never line up, so that it doesn't look like a pulse
            up = 0.06 * math.sin(i * 0.31) + 0.05 * math.sin(i * 0.13 + 1) + 0.03 * math.sin(i * 0.73)
            img = Image.fromarray(np.clip(base * (1 + glow * up), 0, 255).astype(np.uint8))
        if name == "warden-gate":
            img = with_ship(still, min(1, ease * 1.15))
        k = img.width / still.width
        z = z0 * (z1 / z0) ** ease
        w, h = still.width / z, still.height / z
        if name in CENTRE:
            cx, cy = CENTRE[name]
            x = min(max(cx * still.width - w / 2, 0), still.width - w)
            y = min(max(cy * still.height - h / 2, 0), still.height - h)
        else:
            x = (still.width - w) * (a[0] + (b[0] - a[0]) * ease)
            y = (still.height - h) * (a[1] + (b[1] - a[1]) * ease)
        yield img.resize((W, H), Image.LANCZOS, box=(x * k, y * k, (x + w) * k, (y + h) * k))


out = sys.argv[1]
os.makedirs(out, exist_ok=True)
for name in sys.argv[2:] or SHOTS:
    file = name if "/" in name else "events/" + name
    still = Image.open(PLAIN if name == "warden-gate" else f"{ROOT}/images/{file}.webp").convert("RGB")
    if name == "warden-gate":      # the still picture is the clip's first frame
        with_ship(still, 0).resize(still.size, Image.LANCZOS).save(f"{ROOT}/images/events/{name}.webp", quality=93)
    path = f"{out}/still_{file.replace('/', '_', 1)}.mp4"
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                          "-c:v", "libx264", "-crf", "14", "-pix_fmt", "yuv420p", path], stdin=subprocess.PIPE)
    for f in frames(name, still):
        p.stdin.write(f.tobytes())
    p.stdin.close()
    p.wait()
    print(path)
