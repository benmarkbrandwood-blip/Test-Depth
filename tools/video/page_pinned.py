#!/usr/bin/env python3
"""page_pinned.py out.mp4 : a new blank page is pinned onto the file wall (Cold Conduct), while the picture pushes in slowly. No model.
Uses images/events/file-wall.webp; the page has faint lines and no lettering."""
import os, subprocess, sys, tempfile
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
out = sys.argv[1]
base = Image.open(os.path.join(ROOT, "images/events/file-wall.webp")).convert("RGB").resize((1536, 864))
W, H = 190, 250
page = Image.new("RGBA", (W, H), (244, 238, 222, 255))
d = ImageDraw.Draw(page)
for y in range(30, H - 20, 14):
    d.line([(16, y), (W - 16 - (y * 7) % 40, y)], fill=(150, 146, 136, 255), width=2)
page = page.rotate(1.5, expand=True, resample=Image.BICUBIC)
shadow = Image.new("RGBA", page.size, (0, 0, 0, 0)); shadow.paste((0, 0, 0, 140), mask=page.split()[3]); shadow = shadow.filter(ImageFilter.GaussianBlur(7))
N, FPS = 120, 24
tmp = tempfile.mkdtemp()
for i in range(N):
    t = i / (N - 1)
    f = base.copy()
    drop = max(0.0, min(1.0, (t - 0.25) / 0.2))          # the page comes down and settles between 25% and 45%
    ease = 1 - (1 - drop) ** 3
    y = int(330 - 60 * (1 - ease)); x = 705
    if drop > 0:
        f.paste(shadow, (x + 6, y + 8), shadow)
        pg = page.copy(); pg.putalpha(page.split()[3].point(lambda v: int(v * min(1.0, drop * 2))))
        f.paste(pg, (x, y), pg)
        if drop >= 1:
            ImageDraw.Draw(f).ellipse([x + 88, y + 4, x + 102, y + 18], fill=(190, 40, 36))
    z = 1 + 0.06 * t                                        # slow push-in towards the new page
    cw, ch = 1536 / z, 864 / z
    cx, cy = 768 + (800 - 768) * t, 432 + (460 - 432) * t
    cx = min(max(cx, cw / 2), 1536 - cw / 2); cy = min(max(cy, ch / 2), 864 - ch / 2)
    box = (cx - cw / 2, cy - ch / 2, cx + cw / 2, cy + ch / 2)
    f = f.resize((768, 432), Image.LANCZOS, box=box)
    f.save(os.path.join(tmp, "f%04d.png" % i))
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(FPS), "-i", os.path.join(tmp, "f%04d.png"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", out], check=True)
