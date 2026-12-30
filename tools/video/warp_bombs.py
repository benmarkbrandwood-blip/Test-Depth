#!/usr/bin/env python3
"""Warp bombs: a hunter letting one go, and a warship letting go of several. Pure Pillow and numpy; no picture or video model.
Usage: warp_bombs.py              writes images/events/warp-bomb.webp and warp-bombs.webp, and the clips
                                  passage_warp-bomb.mp4 and passage_warp-bombs.mp4 in ~/spaceship_test/outputs/clips (or $VIDEO_HOME)
The ships are the game's own pictures. A bomb is a flat white disc: thin as it leaves the ship, turning its face to the viewer
as it comes, then opening into a ring. Each clip ends on the still picture."""
import os, subprocess, sys
import numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CLIPS = os.path.join(os.environ.get("VIDEO_HOME", os.path.expanduser("~/spaceship_test")), "outputs", "clips")
W, H, FPS, SECONDS = 1536, 864, 24, 5
# start and target of each bomb (shares of the picture), when it leaves (seconds), how long it falls, its size at the end (share of the height)
HUNTER = [((.52, .67), (.40, .80), .3, 1.9, .15), ((.52, .67), (.34, .82), 3.2, 2.1, .16)]
WARSHIP = [((.30, .50), (.20, .74), .2, 1.7, .10), ((.46, .53), (.44, .82), .6, 1.8, .13), ((.62, .55), (.70, .78), 1.0, 1.8, .11),
    ((.30, .50), (.13, .80), 2.5, 2.9, .11), ((.38, .52), (.33, .72), 2.9, 2.6, .08), ((.46, .53), (.50, .86), 3.1, 2.3, .14),
    ((.54, .54), (.66, .70), 3.4, 2.2, .07), ((.62, .55), (.84, .80), 3.6, 1.9, .11)]


def ship(name):
    im = np.asarray(Image.open(os.path.join(ROOT, "images/things", name + ".webp")).convert("RGB").resize((W, H), Image.LANCZOS)).astype(np.float32) / 255
    if name == "warship":           # higher in the picture, over the violet of subspace, like the hunter
        up = int(H * .14)
        im = np.concatenate([im[up:], np.repeat(im[-1:], up, 0)])
        y = np.linspace(0, 1, H)[:, None, None]
        glow = np.array([.36, .27, .60]) * (.18 + .62 * y ** 1.6)
        im = 1 - (1 - im) * (1 - glow)
    return im.astype(np.float32)


def disc(img, cx, cy, r, squash, tilt, solid, ring=0.0):
    """Lay a white disc (solid) or an opening ring over the picture."""
    reach = int(r * (3.2 if ring == 0 else 1.5)) + 6
    x0, x1, y0, y1 = max(0, int(cx) - reach), min(W, int(cx) + reach), max(0, int(cy) - reach), min(H, int(cy) + reach)
    if x0 >= x1 or y0 >= y1:
        return
    yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
    dx, dy = xx - cx, yy - cy
    c, s = np.cos(tilt), np.sin(tilt)
    d = np.hypot((dx * c + dy * s), (-dx * s + dy * c) / squash) / r
    box = img[y0:y1, x0:x1]
    if ring > 0:
        a = ring * np.exp(-((d - 1) / .07) ** 2) + ring * .22 * np.clip(1 - d, 0, 1)
        box[:] = 1 - (1 - box) * (1 - np.clip(a, 0, 1)[..., None])
        return
    edge = 1.5 / (r * squash) + .012
    core = np.clip((1 + edge - d) / (2 * edge), 0, 1) * solid
    face = 1 - .07 * np.clip((d - .55) / .45, 0, 1) ** 2       # plain white, a breath cooler towards the edge
    tint = np.stack([face, face, np.ones_like(face)], -1)
    halo = np.clip(.80 * np.exp(-np.clip(d - 1, 0, None) * 3.6) - .012, 0, 1) * solid * (d > 1 - edge)
    box[:] = 1 - (1 - box) * (1 - halo[..., None] * np.array([.93, .92, 1.0]))
    box[:] = box * (1 - core[..., None]) + tint * core[..., None]


def scene(base, bombs, t):
    img = base.copy()
    flash = 0.0
    for start, goal, leaves, falls, big in sorted(bombs, key=lambda b: -b[2]):        # the latest is the farthest off
        u = (t - leaves) / falls
        if u <= 0 or u > 1.5:
            continue
        v = min(u, 1.0)
        go = v ** 1.35
        cx = (start[0] + (goal[0] - start[0]) * go) * W
        cy = (start[1] + (goal[1] - start[1]) * go) * H
        r = max(5.0, big * H * (.05 + .95 * v ** 1.7))
        squash = .16 + .80 * v ** .9
        if u <= 1:
            disc(img, cx, cy, r, squash, -.25 * (1 - v), min(1.0, u * 9))
        else:
            w = (u - 1) / .5
            disc(img, cx, cy, r * (1 + .25 * w), squash, 0, (1 - w) ** 2)
            disc(img, cx, cy, r * (1 + 3.2 * w), squash, 0, 1, ring=.75 * (1 - w))
            flash = max(flash, .10 * (1 - w))        # a soft glow, never a hard flash
    return np.clip(1 - (1 - img) * (1 - flash), 0, 1)


def zoomed(base, k):
    im = Image.fromarray((base * 255).astype(np.uint8))
    w, h = W / k, H / k
    return np.asarray(im.resize((W, H), Image.BICUBIC, box=((W - w) / 2, (H - h) / 2, (W + w) / 2, (H + h) / 2))).astype(np.float32) / 255


def make(name, picture, bombs):
    base = ship(picture)
    still = Image.fromarray((scene(base, bombs, SECONDS) * 255).astype(np.uint8))
    still.save(os.path.join(ROOT, "images/events", name + ".webp"), quality=92)
    out = os.path.join(CLIPS, "passage_%s.mp4" % name)
    ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", str(FPS), "-i", "-",
        "-vf", "scale=1344:756", "-c:v", "libx264", "-crf", "14", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
    frames = FPS * SECONDS
    for i in range(frames):
        t = (i + 1) / FPS
        k = 1.06 - .06 * (i + 1) / frames
        ff.stdin.write((scene(zoomed(base, k), bombs, t) * 255).astype(np.uint8).tobytes())
    ff.stdin.close()
    print(name, "clip", ff.wait() == 0)


todo = {"warp-bomb": ("hunter", HUNTER), "warp-bombs": ("warship", WARSHIP)}
for name in sys.argv[1:] or todo:
    make(name, *todo[name])
