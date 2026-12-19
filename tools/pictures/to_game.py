#!/usr/bin/env python3
"""Copy the pictures the game shows, made smaller, into game/art/pic/.  to_game.py [--dry-run]"""
import glob, os, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CREW = ["rauth", "teller", "kovac", "okoye", "haro", "krol", "bakker", "castell", "anand", "varga", "brun", "rennick"]
WIDE = "960x540>"

wanted = {"ship": ("images/ship/right.webp", WIDE)}
for folder in ["systems", "ship-at", "voyage", "rooms", "events", "lockers", "evidence", "things"]:
    for path in sorted(glob.glob("images/%s/*.webp" % folder, root_dir=ROOT)):
        wanted["%s/%s" % (folder, os.path.basename(path)[:-5])] = (path, WIDE)
wanted["backdrops/galaxy"] = ("images/backdrops/galaxy.webp", WIDE)
for name in ["dock", "market", "brig", "wreck", "relay"]:
    wanted["places/" + name] = ("images/places/%s.webp" % name, WIDE)
for pod, file in {"cargo": "p1-cargo", "medibay": "p2-medibay", "lab": "p3-lab", "brig": "p4-brig", "antenna": "p5-antenna", "decryption": "p6-decryption",
                  "mining": "p7-mining", "void_liner": "p8-void-liner", "skimmer": "p9-skimmer", "berths": "p10-berths"}.items():
    wanted["pods/" + pod] = ("images/ship/new-hull-tests/pods/%s.webp" % file, WIDE)
for person in CREW:
    wanted["face/" + person] = ("images/crew/%s/face.webp" % person, "312x468>")
    wanted["cutout/" + person] = ("images/cutouts/%s.png" % person, "400x600>")
for lender in ["vell", "dace"]:
    wanted["face/" + lender] = ("images/people/%s.webp" % lender, "312x468>")

wanted["cutout/ship-top"] = ("images/ship/cutout-top.png", "400x200>")

missing = [source for source, _ in wanted.values() if not os.path.exists(os.path.join(ROOT, source))]
if missing:
    sys.exit("missing: " + " ".join(missing))
total = 0
for name, (source, size) in wanted.items():
    dest = os.path.join(ROOT, "game/art/pic", name + ".webp")
    if "--dry-run" in sys.argv:
        print("%s  <-  %s" % (name, source))
        continue
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    subprocess.run(["convert", os.path.join(ROOT, source), "-resize", size, "-quality", "85", dest], check=True)
    total += os.path.getsize(dest)
print("%d pictures, %.1f MB" % (len(wanted), total / 1e6))
