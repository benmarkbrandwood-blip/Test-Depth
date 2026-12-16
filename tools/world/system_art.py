#!/usr/bin/env python3
"""Draw each real system from real_systems.json as a simple vector diagram (SVG), one file each plus a sheet.

system_art.py   writes tools/world/art/S*.svg and tools/world/art/sheet.svg
Distances are on a log scale (each tick is a power of ten in AU). Sizes are symbols, not to scale.
Green band = habitable band (from the star's brightness); dotted line = the orbit axis.
"""
import json, math, os

HERE = os.path.dirname(os.path.abspath(__file__))
systems = json.load(open(os.path.join(HERE, "real_systems.json")))
W, H = 640, 230
X0, SPAN = 120, 490          # axis starts here; 0.008 AU to 100 AU over SPAN pixels
LO, HI = math.log10(0.008), math.log10(100)
STAR = {"M": "#e8553b", "K": "#ff9e3d", "G": "#ffd94a", "A": "#cfe2ff"}
KIND = {"rocky": ("#b9a58a", 5), "lava": ("#ff6a2b", 6), "earth": ("#3fa7d6", 7), "ocean": ("#2f6fd0", 8),
        "giant": ("#e0a060", 14), "ice": ("#8fd3e8", 10), "belt": ("#9a9a9a", 2), "debris": ("#8a8a8a", 2)}


def x_of(au):
    return X0 + SPAN * (math.log10(au) - LO) / (HI - LO)


def tile(s, ox, oy):
    o = ['<g transform="translate(%d,%d)">' % (ox, oy), '<rect width="%d" height="%d" rx="10" fill="#0b1020"/>' % (W, H)]
    o.append('<text x="16" y="28" fill="#ffffff" font-size="20" font-family="DejaVu Sans" font-weight="bold">%s  %s</text>' % (s["id"], s["game"]))
    o.append('<text x="16" y="48" fill="#9fb0d0" font-size="13" font-family="DejaVu Sans">%s  (%s, %s)</text>' % (s["real"], s["star"], s["shape"]))
    y = 130
    r = math.sqrt(s["lum"])
    lo, hi = 0.95 * r, 1.67 * r
    o.append('<rect x="%.1f" y="%d" width="%.1f" height="70" fill="#2ecc71" opacity="0.22"/>' % (x_of(lo), y - 35, max(3, x_of(hi) - x_of(lo))))
    o.append('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="#3a4668" stroke-dasharray="3 5"/>' % (X0, y, X0 + SPAN, y))
    for k, au in enumerate([0.01, 0.1, 1, 10]):
        o.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="#56628a"/>' % (x_of(au), y + 40, x_of(au), y + 46))
        o.append('<text x="%.1f" y="%d" fill="#56628a" font-size="10" text-anchor="middle" font-family="DejaVu Sans">%s AU</text>' % (x_of(au), y + 60, au))
    col = STAR[s["star"][0]]
    big = {"M": 18, "K": 24, "G": 28, "A": 34}[s["star"][0]]
    if s["stars"] == 2:
        o.append('<circle cx="62" cy="%d" r="%d" fill="%s" opacity="0.25"/><circle cx="62" cy="%d" r="%d" fill="%s"/>' % (y - 16, big + 8, col, y - 16, big, col))
        c2 = STAR[s["star"][-1]]
        o.append('<circle cx="62" cy="%d" r="%d" fill="%s" opacity="0.25"/><circle cx="62" cy="%d" r="%d" fill="%s"/>' % (y + 28, big - 4, c2, y + 28, big - 10, c2))
    else:
        o.append('<circle cx="62" cy="%d" r="%d" fill="%s" opacity="0.18"/><circle cx="62" cy="%d" r="%d" fill="%s" opacity="0.35"/><circle cx="62" cy="%d" r="%d" fill="%s"/>' % (y, big + 14, col, y, big + 6, col, y, big, col))
    for b in s["bodies"]:
        kind, au = b[0], b[1]
        colr, rad = KIND[kind]
        x = x_of(au)
        if kind in ("belt", "debris"):
            n = 26 if kind == "belt" else 40
            span = 0.22 if kind == "belt" else 0.5
            for i in range(n):
                dx = (math.sin(i * 12.9898) * 43758.5453) % 1
                dy = (math.sin(i * 78.233) * 12345.678) % 1
                o.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" opacity="0.8"/>' % (x + (dx - 0.5) * SPAN * span * 0.3, y + (dy - 0.5) * 60, 1 + dy * 1.8, colr))
            continue
        o.append('<circle cx="%.1f" cy="%d" r="%d" fill="%s" opacity="0.25"/><circle cx="%.1f" cy="%d" r="%d" fill="%s"/>' % (x, y, rad + 4, colr, x, y, rad, colr))
        if kind == "giant":
            o.append('<rect x="%.1f" y="%d" width="%d" height="3" fill="#00000030"/>' % (x - rad + 2, y - 3, 2 * rad - 4))
        for m in range(b[2] if len(b) > 2 else 0):
            o.append('<circle cx="%.1f" cy="%.1f" r="1.8" fill="#d8d8d8"/>' % (x + (m - 1.5) * 6, y - rad - 8 - (m % 2) * 5))
    o.append('<text x="16" y="%d" fill="#9fb0d0" font-size="11" font-family="DejaVu Sans">%s</text>' % (H - 12, ""))
    o.append("</g>")
    return "\n".join(o)


os.makedirs(os.path.join(HERE, "art"), exist_ok=True)
for s in systems:
    svg = '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">%s</svg>' % (W, H, W, H, tile(s, 0, 0))
    open(os.path.join(HERE, "art", s["id"] + ".svg"), "w").write(svg)
cols = 2
rows = (len(systems) + 1) // 2
body = "\n".join(tile(s, 10 + (i % cols) * (W + 10), 10 + (i // cols) * (H + 10)) for i, s in enumerate(systems))
open(os.path.join(HERE, "art", "sheet.svg"), "w").write('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d"><rect width="100%%" height="100%%" fill="#05070f"/>%s</svg>' % (cols * (W + 10) + 10, rows * (H + 10) + 10, body))
print("wrote %d systems" % len(systems))
