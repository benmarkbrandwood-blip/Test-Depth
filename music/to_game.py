#!/usr/bin/env python3
"""Copy the finished tracks into the game and write game/audio/music.json (mood -> track names).

  .venv-music/bin/python music/to_game.py
Loops go to game/audio/music/, 20-second sounds to game/audio/sting/. Run `godot --headless --path game --import` after.
"""
import json, os, shutil, yaml
ROOT = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.join(ROOT, "..", "game", "audio")
cfg = yaml.safe_load(open(os.path.join(ROOT, "prompts.yaml")))
plan = {}
for name, t in cfg["tracks"].items():
    src = os.path.join(ROOT, "out", name + ".ogg")
    if not os.path.exists(src):
        print("not made yet:", name); continue
    kind = "sting" if t.get("kind") == "stinger" else "music"
    os.makedirs(os.path.join(GAME, kind), exist_ok=True)
    shutil.copy(src, os.path.join(GAME, kind, name + ".ogg"))
    plan.setdefault(t.get("state", name), []).append(name)
json.dump(plan, open(os.path.join(GAME, "music.json"), "w"), indent=1)
print({k: len(v) for k, v in plan.items()})
