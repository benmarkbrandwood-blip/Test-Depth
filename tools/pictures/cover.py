#!/usr/bin/env python3
"""The itch.io cover: the game ship over a nebula, with the title. Writes dist/promo/cover-1260x1000.png and cover-630x500.png.
Needs images/events/cover-nebula.webp and images/ship/cutout-right.png."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
W, H = 1260, 1000
neb = Image.open(os.path.join(ROOT, "images/events/cover-nebula.webp")).convert("RGB")
w = int(neb.height * W / H); x0 = (neb.width - w) // 2 + 40
img = neb.crop((x0, 0, x0 + w, neb.height)).resize((W, H), Image.LANCZOS)
# darken the bottom for the title
shade = Image.new("L", (W, H), 0); d = ImageDraw.Draw(shade)
for y in range(H):
    d.line([(0, y), (W, y)], fill=int(max(0, (y - 620) / 380) ** 1.4 * 190))
img = Image.composite(Image.new("RGB", (W, H), (2, 4, 10)), img, shade)
ship = Image.open(os.path.join(ROOT, "images/ship/cutout-right.png")).convert("RGBA")
ship = ship.crop(ship.getbbox())
sw = 1060; ship = ship.resize((sw, int(ship.height * sw / ship.width)), Image.LANCZOS).rotate(6, expand=True, resample=Image.BICUBIC)
sx, sy = (W - ship.width) // 2 + 20, 250
glow = Image.new("RGBA", (W, H), (0, 0, 0, 0)); glow.paste((90, 170, 255, 110), (sx - 10, sy - 10), ship.split()[3].filter(ImageFilter.GaussianBlur(28)))
img = Image.alpha_composite(img.convert("RGBA"), glow)
sh = Image.new("RGBA", (W, H), (0, 0, 0, 0)); sh.paste((0, 0, 0, 150), (sx + 14, sy + 22), ship.split()[3].filter(ImageFilter.GaussianBlur(10)))
img = Image.alpha_composite(img, sh)
img.alpha_composite(ship, (sx, sy))
font = ImageFont.truetype(os.path.join(ROOT, "game/art/fonts/VT323-Regular.ttf"), 250)
txt = "TEST DEPTH"; box = font.getbbox(txt); tx = (W - (box[2] - box[0])) // 2 - box[0]; ty = 745
for blur, col in [(24, (70, 150, 255, 200)), (8, (120, 190, 255, 220))]:
    g = Image.new("RGBA", (W, H), (0, 0, 0, 0)); ImageDraw.Draw(g).text((tx, ty), txt, font=font, fill=col)
    img = Image.alpha_composite(img, g.filter(ImageFilter.GaussianBlur(blur)))
ImageDraw.Draw(img).text((tx, ty), txt, font=font, fill=(238, 232, 214, 255))
out = os.path.join(ROOT, "dist/promo"); os.makedirs(out, exist_ok=True)
img = img.convert("RGB"); img.save(os.path.join(out, "cover-1260x1000.png"))
img.resize((630, 500), Image.LANCZOS).save(os.path.join(out, "cover-630x500.png"))
print("saved")
