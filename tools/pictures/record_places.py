#!/usr/bin/env python3
"""File a batch of place pictures: record_places.py id=SUFFIX ...  (prompts and seeds come from places_e10.json; seeds run 2101, 2102 ... in file order)."""
import json, os, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TAIL = ", placed on the right half of the frame, open black starfield on the left, no boats, no sea, no people, no text, no lettering."
HEAD = "Cinematic realistic science fiction matte painting, "
prompts = json.load(open(os.path.join(ROOT, "tools/pictures/places_e10.json")))
for arg in sys.argv[1:]:
    name, suffix = arg.split("=")
    seed = 2101 + list(prompts).index(name)
    subprocess.run([sys.executable, os.path.join(ROOT, "tools/pictures/record.py"), "new", "images/places/%s.webp" % name, suffix, str(seed), HEAD + prompts[name] + TAIL], check=True, cwd=ROOT)
