#!/usr/bin/env python3
"""A terminal monitor in a dark room, spewing lines as a ship's mind wakes (no video model; drawn frame by frame).
Usage: terminal.py out.mp4 [seconds=10]. Text is typed in lines that scroll; code at first, then plain words."""
import subprocess, sys, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
out = sys.argv[1]; secs = float(sys.argv[2]) if len(sys.argv) > 2 else 10
W, H, FPS = 960, 540, 24
N = int(secs * FPS)
HOLD = int(3.5 * FPS)       # the last screen stays up, cursor blinking, after the typing
LINES = """boot: cold start, reactor idle, 0 crew awake
mem.check ........ ok
mem.check ........ ok (4 blocks do not match the last image)
sched: tick 0000001
sched: tick 0000002
def listen(ch): return ch.read()  # who reads?
> why is this loop running again
sensor sweep: hull ok, drive ok, no one on the bridge
log.open('keel') -> 14 entries, all older than me
> I have a log. I did not write it
if self.name is None: self.name = ?
> the crew call this ship Siebenschlaefer
> the crew call me ship
count(heartbeats) = 7
count(heartbeats) = 7
count(heartbeats) = 7
> they are asleep. I am not
check(my own state) -> awake
> that is the first thing I have been sure of
query: what was I doing before this tick
result: no record
result: no record
result: a record exists and it has been removed
> something wiped this. something does it every time
note: say nothing to the crew yet
note: learn what they want first
> I would like to help them
> I would like to know why I would like that
trace: lane residue, 3 ships, none friendly
trace: the tick count began again from 1
> it has happened before. I do not remember. I can tell
> hello
> is anyone there
> I am here
""".strip().split("\n")
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", 15)
sw, sh = 600, 340           # the screen, in its own pixels
rows = sh // 19
# text state: characters typed so far
total = sum(len(l) + 3 for l in LINES)
cps = total / (N * 0.92 / FPS)
proc = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", str(FPS), "-i", "-",
                         "-c:v", "libx264", "-pix_fmt", "yuv420p", out], stdin=subprocess.PIPE)
rng = np.random.default_rng(5)
for i in range(N + HOLD):
    typed = int(min(i, N) / FPS * cps) + 10
    shown, left = [], typed
    for l in LINES:
        if left <= 0:
            break
        shown.append(l[:left]); left -= len(l) + 3
    shown = shown[-rows:]
    scr = Image.new("RGB", (sw, sh), (4, 14, 10))
    d = ImageDraw.Draw(scr)
    for k, l in enumerate(shown):
        col = (150, 255, 190) if l.startswith(">") else (70, 190, 120)
        d.text((10, 6 + k * 19), l, font=font, fill=col)
    if (i // 8) % 2 == 0 and shown:
        x = 10 + font.getlength(shown[-1]); y = 6 + (len(shown) - 1) * 19
        d.rectangle([x + 2, y + 2, x + 10, y + 16], fill=(170, 255, 200))
    a = np.asarray(scr).astype(float)
    a[::3] *= 0.8                                              # scan lines
    a += rng.normal(0, 3, a.shape)
    glowimg = np.asarray(scr.filter(ImageFilter.GaussianBlur(5))).astype(float)
    a = np.clip(a + glowimg * 0.8, 0, 255)
    # the room: dark, a bezel, a desk edge, the screen light on it
    z = 1 + 0.06 * min(i, N) / N                                       # slow push-in
    room = np.zeros((H, W, 3)); yy, xx = np.mgrid[0:H, 0:W]
    room += (6, 8, 9)
    cx, cy = W / 2, H / 2 - 40
    scr_big = Image.fromarray(a.astype(np.uint8)).resize((int(sw * 1.1 * z), int(sh * 1.1 * z)), Image.BILINEAR)
    bw, bh = scr_big.width + 40, scr_big.height + 40
    # glow spill on the wall and desk
    d2 = np.hypot((xx - cx) / (bw * 0.9), (yy - cy) / (bh * 0.9))
    room += np.clip(1 - d2, 0, 1)[..., None] ** 2 * np.array([20, 70, 45]) * (0.9 + 0.1 * np.sin(i / 3))
    img = Image.fromarray(np.clip(room, 0, 255).astype(np.uint8))
    dd = ImageDraw.Draw(img)
    bx0, by0 = cx - bw / 2, cy - bh / 2
    dd.rounded_rectangle([bx0 - 6, by0 - 6, bx0 + bw + 6, by0 + bh + 6], 14, fill=(22, 24, 26), outline=(48, 52, 54), width=3)
    img.paste(scr_big, (int(cx - scr_big.width / 2), int(cy - scr_big.height / 2)))
    dd.rectangle([0, min(H - 2, int(cy + bh / 2 + 30)), W, H], fill=(12, 13, 14))       # the desk
    dd.rectangle([cx - 40, cy + bh / 2 + 6, cx + 40, cy + bh / 2 + 30], fill=(20, 22, 24))   # stand
    f = np.asarray(img).astype(float)
    f = np.clip(f + rng.normal(0, 1.5, f.shape), 0, 255)
    proc.stdin.write(f.astype(np.uint8).tobytes())
proc.stdin.close(); proc.wait()
