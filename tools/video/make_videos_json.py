#!/usr/bin/env python3
"""Make game/data/videos.json (which picture plays which clips) from the clip files, and convert the chosen clips for the game.
Usage: make_videos_json.py                 writes the map only (the game plays a clip only if its .ogv is in game/art/video/)
       make_videos_json.py --convert NAME...   also converts those clips (names without .mp4) to game/art/video/NAME.ogv (Ogg Theora)
       make_videos_json.py --convert-all       converts every mapped clip
Clips are read from ~/spaceship_test/outputs/clips (or $VIDEO_HOME/outputs/clips)."""
import json, os, re, subprocess, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CLIPS = os.path.join(os.environ.get("VIDEO_HOME", os.path.expanduser("~/spaceship_test")), "outputs", "clips")
names = sorted(f[:-4] for f in os.listdir(CLIPS) if f.endswith(".mp4") and not f.endswith("_fwd.mp4"))
m = {}


def add(pic, clip, first=False):
    if all(part in names for part in clip.split("+")):
        m.setdefault(pic, [])
        if clip not in m[pic]:
            m[pic].insert(0, clip) if first else m[pic].append(clip)


for n in names:
    if n.startswith("arrive_"):
        add("ship-at/" + n[7:], n + ("+come_" + n[7:] if "come_" + n[7:] in names else ""))
    elif n.startswith("loop_"):
        add("places/" + n[5:], n)
    elif n.startswith("room_"):
        add("rooms/" + n[5:].replace("new-", ""), n)       # room_new-X is the same picture as rooms/X (the modern rooms)
    elif n.startswith("face_"):
        who, act = n[5:].rsplit("_", 1)
        add("face/" + who + ("@" + act if act in ("angry", "nod", "smile", "terse") else ""), n)
    elif n.startswith("ship_"):
        add("things/" + n[5:], n)
    elif re.match(r"job_j\d+$", n):
        add("things/job-" + n[4:], n)
    elif n in ("still_events_waking", "still_events_ship-mind", "still_events_wave", "still_events_awakening"):
        pass          # operator: these pictures play their story clips (lights coming on, terminal, wave), not a zoomed push-in
    elif n.startswith("still_"):
        kind, rest = n[6:].split("_", 1)
        add("%s/%s" % (kind, rest), n)
    elif n.startswith("repair_"):
        add("events/" + n[7:] + ("" if n.endswith("-working") else "-patched"), n)
    elif re.match(r"intro_(05|11)-[a-z-]+$", n):
        pass          # operator: the model clips for panels 5 and 11 are bad; only their push-ins play
    elif re.match(r"intro_\d\d-[a-z-]+(_zoom)?$", n):
        add("intro/" + n[6:].replace("_zoom", ""), n)
add("voyage/vent", "passage_heat-vent", True)
for v in ["planet", "station", "rocks", "nebula", "sun", "lane", "subspace"]:
    add("voyage/" + v, "come_voyage-" + v, True)
add("intro/01-moon", "intro_01a_moon-far", True)
add("intro/01-world", "intro_01b_moon-leaves", True)
for n in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "win"]:      # the reel after an ending: the model's blur and flicker, no push-in
    add("events/reel-" + n, "story_reel-" + n, True)
for port in ["kilnholm", "slipway", "tarn", "tally", "farside", "verge", "tether"]:      # the seven worlds at their release: the rings spread
    add("events/release-" + port, "story_release-" + port, True)
for n in ["debris", "hauler", "crates", "fast", "coolant", "lost", "supper"]:      # what a trip throws up: the kinds of clip take turns
    add("events/lane-" + n, "come_events-lane-" + n, True)       # the ship comes in
    add("events/lane-" + n, "scene_events-lane-" + n, True)      # the scene moves (video model), with the real ship laid over it
add("events/lane-adrift", "passage_dropout", True)
add("voyage/depot", "loop_depot", True)
add("voyage/depot-docked", "depot_docked", True)
add("voyage/fold-in", "passage_fold-in", True)
add("voyage/fold-out", "passage_fold-out", True)
add("events/warp-bomb", "passage_warp-bomb", True)        # tools/video/warp_bombs.py
add("events/warp-bombs", "passage_warp-bombs", True)
add("events/scanner-room", "passage_scan", True)
add("events/lanes-open", "passage_lanes", True)
add("events/duel-destroyed", "passage_collapse_hunter", True)       # the foe in a duel is the hunter
add("events/duel-disabled", "passage_vanish_hunter", True)
for end in ["vanished", "trapped", "swallowed", "ambushed", "boarded", "wounds"]:      # the ways the story ends in loss
    add("events/ending-" + end, "story_ending-" + end, True)
for key, clip in {"ship": "title_loop", "events/waking": "story_waking", "events/awakening": "story_waking+story_terminal", "events/wave": "story_wave", "events/brandt-table": "story_brandt-table", "events/file-wall": "story_file-wall"}.items():
    add(key, clip, True)
add("places/dock", "passage_berth", True)
after = sorted(n[12:] for n in names if n.startswith("scene_after_"))      # Part 2: the model's clip and the push-in take turns, half of the pictures starting with each
for i, n in enumerate(after):
    add("after/" + n, "scene_after_" + n, i % 2 == 0)
night = sorted(n[12:] for n in names if n.startswith("scene_night_"))      # the crew's evenings: the same
for i, n in enumerate(night):
    add("night/" + n, "scene_night_" + n, i % 2 == 0)
for moon in ["hollow", "hearth", "ledger", "warden", "mirror"]:
    add("mood/moon-" + moon, "story_moon-" + moon, True)
m = {k: v for k, v in m.items() if os.path.exists(os.path.join(ROOT, "game/art/pic", k.split("@")[0] + ".webp"))}   # only pictures the game has
out = os.path.join(ROOT, "game/data/videos.json")
json.dump({"clips": dict(sorted(m.items()))}, open(out, "w"), indent=1)
print("%d pictures, %d clips mapped" % (len(m), sum(len(v) for v in m.values())))
if "--convert" in sys.argv or "--convert-all" in sys.argv:
    dest = os.path.join(ROOT, "game/art/video"); os.makedirs(dest, exist_ok=True)
    want = sorted({p for v in m.values() for c in v for p in c.split("+")}) if "--convert-all" in sys.argv else [p for c in sys.argv[sys.argv.index("--convert") + 1:] for p in c.split("+")]
    for c in want:
        if os.path.exists(os.path.join(dest, c + ".ogv")) and "--force" not in sys.argv:
            continue          # already converted
        src = os.path.join(CLIPS, c + ".mp4")
        size = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", src], capture_output=True, text=True).stdout.strip().split(",")
        tall = int(size[1]) > int(size[0])          # faces and other tall clips keep their shape: 432 high, however wide that makes them (a tall clip stretched to 16:9 shows squashed)
        scale = "scale=-2:432" if tall else "scale=768:432"
        final = os.path.join(dest, c + ".ogv")
        part = os.path.join(dest, c + ".part.ogv")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", src, "-vf", scale, "-c:v", "libtheora", "-q:v", "4", "-an", part], check=True)
        os.replace(part, final)      # swapped in whole: a game that has the old file open keeps reading the old one (overwriting in place crashed a running game, 2026-12-26)
    print("converted", len(want))
