#!/usr/bin/env python3
"""The Demon reel (docs/plan-g46-demon-reel.md), composed in code, no video model: the figure (images/events/reel-figure-cutout.png) moves
through a clear picture of one of the ship's rooms. Part 1 is a faint, blurred, flickering figure that crosses the room a long way, with
trails; each part is sharper, more solid, and moves less; part 10 stands still and solid, facing the viewer. The win scene comes apart into
golden sparks. Writes the stills (images/events/reel-N.webp, 1536x864) and the clips (story_reel-N.mp4, 960x540, 24 fps, 6 s).
Usage: reel_compose.py [N ...|win]   (default: all)
       reel_compose.py --stills       write only the stills images/events/reel-N.webp (the clips are the video model's, made from the keyframes)
       reel_compose.py --keys DIR   write the keyframes (576x320: the room with the figure at this part's strength) that the video model animates"""
import math, os, random, subprocess, sys
import numpy as np
from PIL import Image, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(os.environ.get("VIDEO_HOME", os.path.expanduser("~/spaceship_test")), "outputs", "clips")
ROOMS = ["bunks", "mess", "cargo", "keel", "rec", "chart", "signals", "captain", "control", "control"]
BLUR = [40, 33, 27, 20, 14, 9, 6, 3.5, 1.5, 0]            # at 960 wide
OPACITY = [.65, .68, .72, .78, .84, .88, .92, .96, 1.0, 1.0]
TRAVEL = [.55, .50, .45, .40, .33, .26, .18, .10, .04, 0.0]      # how far across the room, as a share of its width
N, FPS = 145, 24
cut = Image.open(os.path.join(ROOT, "images/events/reel-figure-cutout.png")).convert("RGBA")
rgb = np.asarray(cut).copy()
rgb[rgb[:, :, 3] < 8, :3] = (22, 24, 32)               # no white halo when blurred
cut = Image.fromarray(rgb, "RGBA")


def room(name, w, h):
    return Image.open(os.path.join(ROOT, "images/rooms/%s.webp" % name)).convert("RGB").resize((w, h), Image.LANCZOS)


def figure(w, h, scale=1.0, blur=0.0, opacity=1.0, pale=0.0):
    height = int(h * 0.86 * scale)
    pic = cut.resize((max(1, int(cut.width * height / cut.height)), height), Image.LANCZOS)
    if blur > 0:
        pic = pic.filter(ImageFilter.GaussianBlur(blur))
    a = np.asarray(pic).copy()
    if pale > 0:      # a ghost is paler than a person, so it shows in a dark room
        a[:, :, :3] = (a[:, :, :3] * (1 - pale) + np.array([175, 185, 195]) * pale).astype("uint8")
    a[:, :, 3] = (a[:, :, 3] * opacity).astype("uint8")
    return Image.fromarray(a, "RGBA")


def part_frame(part, t, w, h, back):
    i = part - 1
    rng = random.Random(part * 1000 + int(t * N))
    pic = back.copy()
    k = w / 960.0
    cx = 0.5 + (TRAVEL[i] * math.sin(2 * math.pi * t) / 2 if TRAVEL[i] > 0 else 0)
    bob = 0.006 * h * math.sin(2 * math.pi * 6 * t) if TRAVEL[i] > 0.05 else 0
    flick = 1.0
    if part < 10:
        flick = 0.85 + 0.15 * math.sin(2 * math.pi * 7 * t + part)
        if int(t * N) % 31 < 3 and part <= 6:
            flick *= 0.35
    scale = 1.0 + (0.004 * math.sin(2 * math.pi * 2 * t) if part == 10 else 0)
    echoes = 3 if part <= 4 else (2 if part <= 6 else (1 if part <= 8 else 0))
    for e in range(echoes, -1, -1):      # trails behind the figure, fainter and blurrier
        lag = e * 0.012
        ex = cx - (TRAVEL[i] * (math.sin(2 * math.pi * t) - math.sin(2 * math.pi * (t - lag))) / 2 if TRAVEL[i] > 0 else 0)
        fig = figure(w, h, scale, BLUR[i] * k + e * 3 * k, OPACITY[i] * flick * (1.0 if e == 0 else 0.35 / e), 0.5 * (1 - part / 10.0))
        x = int(ex * w - fig.width / 2)
        y = int(h * 1.0 - fig.height + bob)
        pic.paste(fig, (x, y), fig)
    return pic


def win_frame(t, w, h, back, parts):
    """The solid figure comes apart: its pixels become sparks that rise and fade."""
    base, ys, xs, cols, delay, drift = parts
    pic = back.copy()
    fig = figure(w, h)
    x0 = int(w / 2 - fig.width / 2); y0 = int(h * 1.0 - fig.height)
    s = (t - 0.12) / 0.8
    arr = np.asarray(pic).astype(float)
    if s <= 0:
        pic.paste(fig, (x0, y0), fig)
        return pic
    keep = np.asarray(fig).copy()
    gone = delay < s                       # pixels that have left the body
    live = keep.copy()
    live[ys[gone], xs[gone], 3] = 0
    fig2 = Image.fromarray(live, "RGBA").filter(ImageFilter.GaussianBlur(0.8 * w / 960))
    pic.paste(fig2, (x0, y0), fig2)
    arr = np.asarray(pic).astype(float)
    age = np.clip(s - delay[gone], 0, 1)
    px = xs[gone] + x0 + drift[gone, 0] * age * 120 * w / 960
    py = ys[gone] + y0 - age * (180 + 220 * delay[gone]) * h / 540 + drift[gone, 1] * age * 40
    glow = np.clip(1.0 - age, 0, 1)
    for dx in (0, 1):
        for dy in (0, 1):
            ix = np.clip(px.astype(int) + dx, 0, w - 1); iy = np.clip(py.astype(int) + dy, 0, h - 1)
            gold = np.stack([255 * glow, 190 * glow, 70 * glow], axis=1)
            arr[iy, ix] = np.clip(arr[iy, ix] + gold * 0.8, 0, 255)
    return Image.fromarray(arr.astype("uint8"))


def win_parts(w, h):
    fig = figure(w, h)
    a = np.asarray(fig)[:, :, 3]
    ys, xs = np.nonzero(a > 40)
    rng = np.random.RandomState(7)
    edge = np.abs(xs - fig.width / 2) / (fig.width / 2)
    delay = np.clip(0.55 * edge + 0.45 * rng.rand(len(xs)) + 0.0 * ys, 0, 1) * 0.8
    pick = rng.rand(len(xs)) < 0.5                # half the pixels are enough
    return None, ys[pick], xs[pick], None, delay[pick], rng.randn(pick.sum(), 2) * 0.5


def encode(frames, path):
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "960x540", "-r", str(FPS), "-i", "-",
                          "-c:v", "libx264", "-pix_fmt", "yuv420p", path], stdin=subprocess.PIPE)
    for f in frames:
        p.stdin.write(np.asarray(f.resize((960, 540), Image.LANCZOS) if f.size != (960, 540) else f).tobytes())
    p.stdin.close(); p.wait()


def make(which, clips=True):
    os.makedirs(OUT, exist_ok=True)
    if which == "win":
        w, h = 960, 540
        back = room("control", w, h); parts = win_parts(w, h)
        if clips:
            encode((win_frame(i / (N - 1), w, h, back, parts) for i in range(N)), os.path.join(OUT, "story_reel-win.mp4"))
        W, H = 1536, 864; back = room("control", W, H)
        still = win_frame(0.5, W, H, back, win_parts(W, H))
    else:
        part = int(which)
        w, h = 960, 540
        back = room(ROOMS[part - 1], w, h)
        if clips:
            encode((part_frame(part, i / (N - 1), w, h, back) for i in range(N)), os.path.join(OUT, "story_reel-%d.mp4" % part))
        W, H = 1536, 864
        still = part_frame(part, 0.5, W, H, room(ROOMS[part - 1], W, H))
    still.save(os.path.join(ROOT, "images/events/reel-%s.webp" % which), quality=88)
    print("made", which, flush=True)


def keys(folder):
    os.makedirs(folder, exist_ok=True)
    for part in range(1, 11):
        part_frame(part, 0.5, 576, 320, room(ROOMS[part - 1], 576, 320)).save(os.path.join(folder, "reel-%d.png" % part))
    part_frame(10, 0.5, 576, 320, room("control", 576, 320)).save(os.path.join(folder, "reel-win.png"))


if __name__ == "__main__":
    if sys.argv[1:2] == ["--keys"]:
        keys(sys.argv[2])
        sys.exit()
    only = sys.argv[1:2] == ["--stills"]
    for which in ([a for a in sys.argv[1:] if a != "--stills"] or [str(n) for n in range(1, 11)] + ["win"]):
        make(which, not only)
