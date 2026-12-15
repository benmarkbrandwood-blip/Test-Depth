#!/usr/bin/env python3
"""Lay the cut-out ship over each place, so it is the same ship in every picture. Needs ImageMagick."""
import json, os, subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BOOK = os.path.join(ROOT, "game/art/pictures.json")
# picture to make: (background, which cut-out, ship width, left, top, brightness percent), on 1536x864
P, D = "images/places/%s.webp", "images/backdrops/%s.webp"
SHOTS = {
    "ship-at/haven": (P % "haven", "right", 640, 60, 400, 95),
    "ship-at/greenreach": (P % "greenreach-station", "right", 540, 30, 40, 100),
    "ship-at/kilnholm": (P % "kilnholm-station", "right", 520, 10, 80, 90),
    "ship-at/rafe": (P % "rafe", "front", 290, 70, 330, 90),
    "ship-at/saltmere": (P % "saltmere-station", "right", 400, 40, 10, 100),
    "ship-at/sanctum": (P % "sanctum", "rear", 420, 950, 60, 105),
    "ship-at/wreck": (P % "wreck", "front", 230, 50, 440, 85),
    "voyage/planet": (P % "greenreach", "rear", 700, 40, 130, 95),
    "voyage/station": (P % "haven", "rear", 700, 80, 260, 90),
    "voyage/rocks": (D % "rocks", "right", 760, 260, 250, 90),
    "voyage/nebula": (D % "nebula", "right", 800, 80, 260, 100),
    "voyage/sun": (D % "sun", "right", 760, 60, 280, 75),
    "voyage/subspace": (D % "subspace", "right", 620, 450, 300, 60),
}

book = json.load(open(BOOK))
for name, (back, view, width, left, top, light) in SHOTS.items():
    dest = "images/%s.webp" % name
    os.makedirs(os.path.join(ROOT, os.path.dirname(dest)), exist_ok=True)
    subprocess.run(["convert", back,
        "(", "images/ship/cutout-%s.png" % view, "-trim", "+repage", "-resize", "%dx" % width,
        "-modulate", str(light), ")", "-geometry", "%+d%+d" % (left, top), "-composite",
        "-quality", "90", dest], check=True, cwd=ROOT)
    book = [e for e in book if e["file"] != dest] + [{"file": dest, "tool": "tools/pictures/ship_at.py (ImageMagick)",
        "background": back, "ship": "images/ship/cutout-%s.png" % view,
        "width": width, "left": left, "top": top, "brightness": light}]
json.dump(book, open(BOOK, "w"), indent=1)
