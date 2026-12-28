#!/usr/bin/env python3
"""Render the video-model clips for Part 2's pictures (images/after), one after another: python tools/video/part_two.py [name ...]
-> ~/spaceship_test/outputs/clips/scene_after_<name>.mp4. Method: docs/skill-video-clips.md.
"glide": the camera moves away from the still and the clip is reversed, so it ends on the still. "locked": nothing moves but what is named.
SEED=n tries another seed; clips that exist are skipped, so delete or rename a bad one before trying it again."""
import os, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.expanduser(os.environ.get("VIDEO_HOME", "~/spaceship_test")) + "/outputs/clips"
KEYS = os.path.dirname(OUT) + "/keys_after"
os.makedirs(KEYS, exist_ok=True)
AWAY = "The camera glides slowly and steadily backwards away from %s. It does not rotate and nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving"
LOCKED = "Static tripod shot, the camera is completely locked and does not move. %s. Everything else stays perfectly still, sharp and unchanged"
SHOTS = {
    "antiphon": ("locked", "The small steady glow inside the glass of the closed lantern dims and brightens gently, its warm light shifts softly on the shelves, fine dust floats in the air, the harp stands still. No smoke and no open flame"),
    "bench": ("locked", "The ceiling lamp flickers and dims and brightens again, the stars outside the window twinkle, fine dust drifts under the lamp"),
    "breaker": ("locked", "Dust drifts slowly through the beams of the two work lamps, the lamp light dims and flickers and comes back, the black stone stays still"),
    "cantor": ("locked", "Candle flames flicker and the hooded scribes at their desks write slowly with small movements of their hands"),
    "citadel": ("locked", "The amber lamps on top of the row of space beacons blink on and off one after another, the beacons hang perfectly still"),
    "farside": ("locked", "Thick orange smoke and steam drift slowly from left to right around the scorched doorway and the lamps flicker"),
    "gaslight": ("locked", "The old man in the velvet jacket slowly smiles and gently slides one playing card across the green table with his fingertips"),
    "glimmer": ("locked", "The glowing blue jars pulse slowly brighter and dimmer and bubbles rise inside them"),
    "good-year": ("locked", "The cloth awnings and hanging lanterns sway gently in a light breeze, dust drifts in the sunbeams, the people stand still at the stalls"),
    "hidden-ship": ("locked", "The violet mist swirls slowly in a great spiral behind the dark ship, glowing filaments drift and curl"),
    "liner": ("locked", "The paper lanterns sway gently, the musicians play their instruments with small movements and the seated children swing their feet a little. The white liner outside the window hangs perfectly still"),
    "nowhere": ("glide", "a dark unfinished ship inside a ring-shaped shipyard in black space"),
    "peace": ("locked", "The leaves of the potted plants and the tree stir in a light breeze and their shadows sway on the white wall. The couple in the doorway stand still in each other's arms and the painters stand still on their ladders"),
    "reliquary": ("locked", "The pale ship drifts very slowly and smoothly to the left above the ground, its small lights blinking, the stone spire and the rocks stay still"),
    "rime": ("locked", "Snow blows steadily past outside the three round windows and the loose papers on the desk lift a little at the corners"),
    "supper": ("locked", "Steam rises and curls from the pot in the middle of the table, the paper lanterns sway gently, the people at the table laugh and nod"),
    "tinker": ("locked", "The two work lamps flicker, a few sparks fall behind the old ship and thin steam rises from beneath it, the ship stays still"),
    "watch": ("locked", "The small fire under the black stone flickers and glows and thin smoke rises, the four people in warm coats sit and shift a little in their chairs"),
    "wick": ("locked", "The tired clerk breathes slowly and nods, the head sinking a little lower on the hand, the green desk lamp flickers"),
}
BARE = {"citadel": ROOT + "/images/backdrops/buoys.webp"}      # drawn without the ship; lay it over afterwards with ship_over.py after/citadel
for name in sys.argv[1:] or SHOTS:
    kind, words = SHOTS[name]
    out = "%s/scene_after_%s.mp4" % (OUT, name)
    if os.path.exists(out):
        continue
    key = "%s/%s.png" % (KEYS, name)
    subprocess.run(["convert", BARE.get(name, "%s/images/after/%s.webp" % (ROOT, name)), "-resize", "576x320!", key], check=True)
    raw = out.replace(".mp4", "_fwd.mp4")
    done = subprocess.run([ROOT + "/tools/video/run.sh", "gen_clip.py", "--image", key, "--width", "576", "--height", "320", "--frames", "73" if kind == "glide" else "97",
                           "--steps", "40", "--seed", os.environ.get("SEED", "3"), "--out", raw, "--prompt", (AWAY if kind == "glide" else LOCKED) % words])
    if done.returncode:
        print("FAILED", name, flush=True); continue
    if kind == "glide":
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-vf", "reverse", out], check=True)
    else:
        os.replace(raw, out)
    print("made", out, flush=True)
