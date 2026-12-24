#!/usr/bin/env python3
"""Render a list of arrival clips one after another (wait for the card, take the lock).
python tools/video/batch.py arrivals [id ...]   -> ~/spaceship_test/outputs/clips/arrive_<place>.mp4 (reversed so it ends on the still)
Method (docs/skill-video-clips.md): key = the place's own picture as FIRST frame, camera drifts away, then ffmpeg reverses it."""
import json, os, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
HOME = os.path.expanduser(os.environ.get("VIDEO_HOME", "~/spaceship_test"))
OUT = HOME + "/outputs/clips"; KEYS = HOME + "/keyframes/arrive"
os.makedirs(OUT, exist_ok=True); os.makedirs(KEYS, exist_ok=True)
systems = json.load(open(ROOT + "/game/data/systems.json"))
ports = json.load(open(ROOT + "/game/data/ports.json"))
ports = {p["id"]: p for p in (ports if isinstance(ports, list) else ports.get("ports", []))} if not isinstance(ports, dict) or "haven" not in ports else ports
SPACE = ("station", "hub", "yard", "dock", "platform", "relay", "outpost", "habitat", "ring", "belt", "hulk", "asteroid", "wreck", "colony ship")


def picture(pid):
    for name in (pid + "-station", pid):
        f = "%s/images/places/%s.webp" % (ROOT, name)
        if os.path.exists(f):
            return f


OVERRIDE = {  # per place: bodies without planes get a slow zoom and a small shift, never a rotation or a pan
    "gutter": "The camera very slowly zooms in on the lumpy asteroid with a small slow shift, no pan, no rotation, the rock does not change shape, every ledge and cliff stays fixed and sharp, rigid, steady smooth motion",
}


def prompt(pid):
    if pid in OVERRIDE:
        return OVERRIDE[pid]
    k = ports.get(pid, {}).get("kind", "").lower()
    sub = "a place in space" if any(w in k for w in SPACE) else "a world and its settlement"
    return ("The camera glides slowly away from %s, it does not rotate and does not change shape, every detail stays fixed and sharp, "
            "rigid, steady smooth motion, no people moving" % sub)


want = sys.argv[2:] or [s["ports"][0] for s in systems]
for pid in want:
    pic = picture(pid)
    if not pic:
        print("no picture for", pid); continue
    out = "%s/arrive_%s.mp4" % (OUT, pid)
    if os.path.exists(out):
        continue
    key = "%s/%s.png" % (KEYS, pid)
    subprocess.run(["convert", pic, "-resize", "576x320!", key], check=True)
    raw = out.replace(".mp4", "_fwd.mp4")
    subprocess.run([ROOT + "/tools/video/run.sh", "gen_clip.py", "--image", key, "--width", "576", "--height", "320", "--frames", "73",
                    "--steps", "40", "--seed", "3", "--out", raw, "--prompt", prompt(pid)], check=True)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-vf", "reverse", out], check=True)
    print("made", out, flush=True)
