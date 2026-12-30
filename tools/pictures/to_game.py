#!/usr/bin/env python3
"""Copy the pictures the game shows, made smaller, into game/art/pic/.  to_game.py [--dry-run]"""
import glob, os, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CREW = ["rauth", "teller", "kovac", "okoye", "haro", "krol", "bakker", "castell", "anand", "varga", "brun", "rennick", "ferro", "oyelaran", "quist", "sato"]
WIDE = "960x540>"

wanted = {"ship": ("images/ship/right.webp", WIDE)}
for folder in ["systems", "ship-at", "voyage", "rooms", "events", "lockers", "evidence", "things", "intro"]:
    for path in sorted(glob.glob("images/%s/*.webp" % folder, root_dir=ROOT)):
        wanted["%s/%s" % (folder, os.path.basename(path)[:-5])] = (path, WIDE)
for path in sorted(glob.glob("images/night/*.webp", root_dir=ROOT)):           # the crew on a night on the town
    wanted["night/" + os.path.basename(path)[:-5]] = (path, WIDE)
for moon in ["hollow", "hearth", "ledger", "warden", "mirror"]:      # the five Moons, shown when each speaks
    wanted["mood/moon-" + moon] = ("images/mood/moon-%s.webp" % moon, WIDE)
for path in sorted(glob.glob("images/deck/*.webp", root_dir=ROOT)):            # the Ship map: the hull cut open, and the parts
    wanted["deck/" + os.path.basename(path)[:-5]] = (path, "2232x812>" if path.endswith("ship.webp") else "300x220>")
wanted["backdrops/galaxy"] = ("images/backdrops/galaxy.webp", WIDE)
FACTIONS = ["brokers", "guild", "consortium", "union", "syndicates", "choir", "haldmark"]
BARS = ["hall", "city", "den", "cellar", "farm", "transit", "garden", "watch", "cafe"]
for name in ["dock", "market", "brig", "wreck", "relay", "dock-night", "market-night", "bar-night", "market-palengke-1", "market-palengke-2"] + ["bar-" + b for b in BARS] + ["%s-%s" % (kind, f) for kind in ["dock", "market"] for f in FACTIONS]:
    wanted["places/" + name] = ("images/places/%s.webp" % name, WIDE)
for pod, file in {"cargo": "p1-cargo", "medibay": "p2-medibay", "lab": "p3-lab", "brig": "p4-brig", "antenna": "p5-antenna", "decryption": "p6-decryption",
                  "mining": "p7-mining", "void_liner": "p8-void-liner", "skimmer": "p9-skimmer", "berths": "p10-berths", "tank": "p11-tank"}.items():
    wanted["pods/" + pod] = ("images/ship/new-hull-tests/pods/%s.webp" % file, WIDE)
for person in CREW:
    wanted["face/" + person] = ("images/crew/%s/face.webp" % person, "312x468>")
    wanted["cutout/" + person] = ("images/cutouts/%s.png" % person, "400x600>")
for path in sorted(glob.glob("images/after/*.webp", root_dir=ROOT)):            # Part 2: its scenes, and the people in it
    wanted["after/" + os.path.basename(path)[:-5]] = (path, WIDE)
for path in sorted(glob.glob("images/people/after/*.webp", root_dir=ROOT)):
    wanted["face/after-" + os.path.basename(path)[:-5]] = (path, "312x468>")
for lender in ["vell", "dace"]:
    wanted["face/" + lender] = ("images/people/%s.webp" % lender, "312x468>")
for look in ["brandt", "brandt-cover"]:      # Command's liaison: in uniform, then in ordinary clothes
    wanted["face/" + look] = ("images/people/%s/face.webp" % look, "312x468>")

# The fight map: square tiles, and round face tokens cut from the portraits. (source, crop, size, round); a size is one side, or (width, height)
CUTS = {"floor": ("images/fight/floor.webp", "1008x784+8+120", (576, 448), False),
        "table": ("images/fight/table.webp", "900x900+62+62", 128, True),
        "counter": ("images/fight/counter.webp", "900x150+62+12", (768, 128), False),
        "door": ("images/fight/door.webp", "860x860+82+110", 128, False),
        "grate": ("images/fight/grate.webp", "900x700+62+310", (576, 448), False),
        "crate": ("images/fight/crate.webp", "990x990+17+17", 128, False),
        "pipes": ("images/fight/pipes.webp", "900x700+62+162", (576, 448), False),
        "planks": ("images/fight/planks.webp", "900x700+62+200", (576, 448), False),
        "felt": ("images/fight/felt.webp", "970x970+27+27", 128, True),
        "rock": ("images/fight/rock.webp", "900x700+62+200", (576, 448), False),
        "barrel": ("images/fight/barrel.webp", "956x956+34+34", 128, True),
        "rockface": ("images/fight/rockface.webp", "560x436+20+540", (576, 448), False),
        "captain": ("images/fight/captain.webp", "620x620+202+60", 96, True),
        "foe1": ("images/fight/foe1.webp", "400x400+325+40", 96, True),
        "foe2": ("images/fight/foe2.webp", "440x440+302+30", 96, True),
        "foe3": ("images/fight/foe3.webp", "400x400+315+40", 96, True),
        "foe4": ("images/fight/foe4.webp", "480x480+292+40", 96, True)}
for person in CREW:
    CUTS[person] = ("images/crew/%s/face.webp" % person, "top", 96, True)

wanted["cutout/ship-top"] = ("images/ship/cutout-top.png", "400x200>")

missing = [source for source in [w[0] for w in wanted.values()] + [c[0] for c in CUTS.values()] if not os.path.exists(os.path.join(ROOT, source))]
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
for name, (source, crop, size, round_) in CUTS.items():
    dest = os.path.join(ROOT, "game/art/pic/fight", name + ".webp")
    if "--dry-run" in sys.argv:
        print("fight/%s  <-  %s" % (name, source))
        continue
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    # a size that is a pair is for a floor or wall laid over several squares at once
    square = "%dx%d!" % size if isinstance(size, tuple) else "%dx%d" % (size, size)     # "top": the upper square of a tall portrait
    cut = ["-resize", square + "^", "-gravity", "north", "-extent", square] if crop == "top" else ["-crop", crop, "+repage", "-resize", square]
    steps = ["convert", os.path.join(ROOT, source)] + cut
    if round_:
        half = size / 2 - 0.5
        steps += ["(", "-size", "%dx%d" % (size, size), "xc:black", "-fill", "white", "-draw", "circle %g,%g %g,0.5" % (half, half, half), ")",
                  "-alpha", "off", "-compose", "CopyOpacity", "-composite"]
    subprocess.run(steps + ["-quality", "88", dest], check=True)
    total += os.path.getsize(dest)
print("%d pictures, %.1f MB" % (len(wanted) + len(CUTS), total / 1e6))
