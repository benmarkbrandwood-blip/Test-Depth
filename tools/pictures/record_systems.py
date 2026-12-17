#!/usr/bin/env python3
"""File a batch of system pictures: record_systems.py id=SUFFIX ...  (prompts from systems_e10.json; seeds run 2301, 2302 ... in file order)."""
import json, os, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TAIL = ", wide full frame, no boats, no ships with funnels, no people, no text, no lettering."
HEAD = "Cinematic realistic science fiction matte painting, "
prompts = json.load(open(os.path.join(ROOT, "tools/pictures/systems_e10.json")))
for arg in sys.argv[1:]:
    name, suffix = arg.split("=")
    seed = 2301 + list(prompts).index(name)
    subprocess.run([sys.executable, os.path.join(ROOT, "tools/pictures/record.py"), "new", "images/systems/%s.webp" % name, suffix, str(seed), HEAD + prompts[name] + TAIL], check=True, cwd=ROOT)
