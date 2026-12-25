#!/usr/bin/env python3
"""The game ship in the vortex: voyage/fold-in, voyage/fold-out and intro/12-under, composed from the ship's own cut-out
(tools/video/compose_fold.py and compose_exit.py frames) with stars added. Records them in game/art/pictures.json.  python3 tools/pictures/fold_stills.py"""
import json, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
tmp = tempfile.mkdtemp()
for s in ("compose_fold.py", "compose_exit.py"):
    subprocess.run([sys.executable, os.path.join(ROOT, "tools/video", s), tmp], check=True)
PICKS = {"images/voyage/fold-in.webp": "fold_2.png", "images/voyage/fold-out.webp": "exit_2.png", "images/intro/12-under.webp": "fold_1.png"}
rng = np.random.default_rng(3611)
recs = json.load(open(os.path.join(ROOT, "game/art/pictures.json")))
L = recs if isinstance(recs, list) else recs["pictures"]
for dest, src in PICKS.items():
    im = Image.open(os.path.join(tmp, src)).convert("RGB").resize((1536, 864), Image.LANCZOS)
    a = np.asarray(im).astype(float)
    dark = a.sum(axis=2) < 40
    stars = (rng.random(dark.shape) > 0.9985) & dark
    a[stars] = rng.integers(120, 255, (stars.sum(), 1))
    Image.fromarray(a.astype(np.uint8)).save(os.path.join(ROOT, dest), quality=90)
    L[:] = [r for r in L if r["file"] != dest] + [{"file": dest, "tool": "tools/pictures/fold_stills.py (the ship's cut-out over a drawn vortex)", "source": src}]
json.dump(recs, open(os.path.join(ROOT, "game/art/pictures.json"), "w"), indent=1, ensure_ascii=False)
print("done")
