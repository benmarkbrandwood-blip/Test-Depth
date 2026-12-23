#!/usr/bin/env python3
"""File the intro story pictures: record_intro.py NAME=SUFFIX ...  (prompts and seeds are in intro_prompts.json)."""
import json, os, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
book = json.load(open(os.path.join(ROOT, "tools/pictures/intro_prompts.json")))
for arg in sys.argv[1:]:
    name, suffix = arg.split("=")
    entry = book[name]
    subprocess.run([sys.executable, os.path.join(ROOT, "tools/pictures/record.py"), "new", "images/intro/%s.webp" % name, suffix, str(entry["seed"]), entry["prompt"]], check=True, cwd=ROOT)
