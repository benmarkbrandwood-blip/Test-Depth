#!/usr/bin/env python3
"""Lay the cut-out ship over each place, so it is the same ship in every picture. Needs ImageMagick.  ship_at.py [name ...]"""
import json, os, subprocess, sys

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
    "ship-at/kettle": (P % "kettle", "right", 300, 1120, 500, 95),
    "ship-at/tollhouse": (P % "tollhouse", "right", 380, 20, 330, 95),
    "ship-at/citadel": (P % "citadel", "right", 340, 40, 50, 100),
    "ship-at/harrow": (P % "harrow", "right", 380, 20, 380, 100),
    "ship-at/pall": (P % "pall", "front", 260, 120, 420, 100),
    "ship-at/slag": (P % "slag", "right", 340, 40, 50, 100),
    "ship-at/brinehall": (P % "brinehall", "right", 400, 40, 440, 100),
    "ship-at/crossing": (P % "crossing", "right", 300, 30, 20, 100),
    "ship-at/gutter": (P % "gutter", "right", 380, 30, 700, 100),
    "ship-at/cantor": (P % "cantor", "right", 440, 60, 420, 100),
    "ship-at/beacon": (P % "beacon", "right", 360, 60, 440, 100),
    "ship-at/bulwark": (P % "bulwark", "right", 330, 30, 520, 100),
    "ship-at/tarn": (P % "tarn", "right", 340, 40, 260, 100),
    "ship-at/pennant": (P % "pennant", "right", 340, 40, 260, 100),
    "ship-at/rime": (P % "rime", "right", 340, 40, 260, 100),
    "ship-at/cinder": (P % "cinder", "right", 340, 40, 50, 100),
    "ship-at/seedvault": (P % "seedvault", "right", 300, 1150, 60, 100),
    "ship-at/umbra": (P % "umbra", "right", 340, 40, 260, 100),
    "ship-at/ember": (P % "ember", "right", 340, 40, 260, 100),
    "ship-at/hush": (P % "hush", "right", 340, 40, 260, 100),
    "ship-at/hollow": (P % "hollow", "right", 340, 40, 260, 100),
    "ship-at/quad": (P % "quad", "right", 340, 40, 260, 100),
    "ship-at/hulk": (P % "hulk", "right", 340, 40, 260, 100),
    "ship-at/skerry": (P % "skerry", "right", 340, 40, 260, 100),
    "ship-at/antiphon": (P % "antiphon", "right", 340, 40, 260, 100),
    "ship-at/reliquary": (P % "reliquary", "right", 340, 40, 260, 100),
    "ship-at/wick": (P % "wick", "right", 340, 40, 260, 100),
    "ship-at/slipway": (P % "slipway", "right", 340, 40, 640, 100),
    "ship-at/respite": (P % "respite", "right", 300, 60, 20, 100),
    "ship-at/anvil": (P % "anvil", "right", 300, 40, 20, 100),
    "ship-at/tally": (P % "tally", "right", 360, 100, 80, 100),
    "ship-at/oxide": (P % "oxide", "right", 300, 40, 30, 100),
    "ship-at/fathom": (P % "fathom", "right", 300, 40, 40, 100),
    "ship-at/buoy": (P % "buoy", "right", 380, 40, 120, 100),
    "ship-at/envoy": (P % "envoy", "right", 300, 40, 20, 100),
    "ship-at/tether": (P % "tether", "right", 340, 40, 40, 100),
    "ship-at/verger": (P % "verger", "right", 340, 40, 60, 100),
    "ship-at/gaslight": (P % "gaslight", "right", 380, 40, 120, 100),
    "ship-at/dune": (P % "dune", "right", 260, 40, 70, 100),
    "ship-at/sill": (P % "sill", "right", 340, 40, 40, 100),
    "ship-at/verge": (P % "verge", "right", 340, 40, 40, 100),
    "ship-at/canopy": (P % "canopy", "right", 340, 40, 30, 100),
    "ship-at/skimmer": (P % "skimmer", "right", 340, 20, 40, 100),
    "ship-at/tinker": (P % "tinker", "right", 330, 40, 60, 100),
    "ship-at/farside": (P % "farside", "right", 300, 20, 40, 100),
    "ship-at/glimmer": (P % "glimmer", "right", 260, 20, 720, 100),
    "ship-at/rigg": (P % "rigg", "right", 330, 20, 580, 100),
    "ship-at/spindrift": (P % "spindrift", "right", 400, 100, 260, 100),
    "voyage/planet": (P % "greenreach", "rear", 700, 40, 130, 95),
    "voyage/station": (P % "haven", "rear", 700, 80, 260, 90),
    "voyage/rocks": (D % "rocks", "right", 760, 260, 250, 90),
    "voyage/nebula": (D % "nebula", "right", 800, 80, 260, 100),
    "voyage/sun": (D % "sun", "right", 760, 60, 280, 75),
    "voyage/lane": (D % "lane", "right", 760, 60, 300, 100),
    "voyage/subspace": (D % "subspace", "right", 620, 450, 300, 60),
    "events/lane-adrift": (D % "stars", "right", 820, 340, 270, 50),
    "events/lane-debris": (D % "debris", "right", 480, 40, 560, 85),
    "events/lane-hauler": (D % "hauler", "right", 500, 60, 40, 85),
    "events/lane-crates": (D % "crates", "right", 640, 60, 330, 95),
    "events/lane-fast": (D % "fast-lane", "right", 640, 480, 290, 105),
    "after/citadel": (D % "buoys", "right", 620, 560, 568, 42),       # under the line of buoys, with its lights off
}

book = json.load(open(BOOK))
only = sys.argv[1:]          # names to make; none for all of them
for name, (back, view, width, left, top, light) in SHOTS.items():
    if only and name not in only:
        continue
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
