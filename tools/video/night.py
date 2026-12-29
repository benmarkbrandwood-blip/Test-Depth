#!/usr/bin/env python3
"""The video-model clips for the crew's evenings (images/night), one after another: python tools/video/night.py [name ...]
-> ~/spaceship_test/outputs/clips/scene_night_<name>.mp4. Method and what fails: docs/skill-video-clips.md.
The camera is locked and the person holds the pose; only what is named moves. SEED=n tries another seed; clips that exist are skipped.
Two clips were cut short by hand after making: anand-scarves to 58 frames, rennick-kitten to 43."""
import os, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.expanduser(os.environ.get("VIDEO_HOME", "~/spaceship_test")) + "/outputs/clips"
KEYS = os.path.dirname(OUT) + "/keys_night"
os.makedirs(KEYS, exist_ok=True)
LOCKED = "Static tripod shot, the camera is completely locked and does not move. %s. The face keeps exactly the same features and expression. Everything else stays still, sharp and unchanged"
BREATHE = "The person breathes and sways very slightly"
KINDS = {                     # what moves, by the kind of evening
    "roulette": "The roulette wheel turns slowly and smoothly, " + BREATHE.lower(),
    "vr": "The glowing figures of light shimmer and drift around the person, " + BREATHE.lower(),
    "view": "The person breathes slowly and gazes out, the stars outside the window twinkle",
    "garden": "The leaves and the grass stir gently in a light breeze, " + BREATHE.lower(),
    "coffee": "Steam rises and curls slowly from the hot coffee, " + BREATHE.lower(),
    "drink": "The person laughs gently, shoulders shaking a little, the lamps glow",
}
STEAM = "Steam rises and curls slowly, the bulbs glow softly, " + BREATHE.lower()
KINDS.update({k: STEAM for k in ["noodles", "dumplings", "skewers", "soup", "tea"]})
STILL = "The person holds the pose like a statue, breathing gently, smiling with the mouth closed or as it is, "
OWN = {                       # clips that need their own words: here the first try changed a face, or moved a hand or a thing it should not have
    "castell-roulette": BREATHE + ", the lights in the room behind flicker softly",      # the wheel is out of sight
    "anand-dance": STILL + "the coloured lights behind change slowly from violet to amber",
    "anand-garden": STILL + "only the leaves of the plants in front stir in a light breeze",
    "anand-scarves": STILL + "both hands stay on the scarf, only the hanging bulbs sway a little",
    "haro-dice": STILL + "both hands rest on the table, only the lamps glow and the people far behind move a little",
    "krol-dumplings": STILL + "the hand holds the dumpling still, only thin steam rises",
    "okoye-dominoes": STILL + "everybody at the table sits still, only the lanterns glow and sway a little",
    "okoye-view": STILL + "both moons stay exactly where they are, solid and bright, only thin steam rises from the glass of tea",
    "rauth-hat": STILL + "the hand stays on the hat, only the bulbs glow and people far behind pass by",
    "rauth-vr": STILL + "the horses of light stand still like carousel horses and keep their shape, only their glow brightens and dims",
    "rennick-kitten": STILL + "both hands stay round the kitten, the kitten blinks and holds its head still",
}
for name in sys.argv[1:] or sorted(f[:-5] for f in os.listdir(ROOT + "/images/night") if f.endswith(".webp")):
    out = "%s/scene_night_%s.mp4" % (OUT, name)
    if os.path.exists(out):
        continue
    words = OWN.get(name) or KINDS.get(name.split("-")[1]) or BREATHE + ", the lights in the background flicker softly"
    key = "%s/%s.png" % (KEYS, name)
    subprocess.run(["convert", "%s/images/night/%s.webp" % (ROOT, name), "-resize", "576x320!", key], check=True)
    raw = out.replace(".mp4", "_fwd.mp4")
    done = subprocess.run([ROOT + "/tools/video/run.sh", "gen_clip.py", "--image", key, "--width", "576", "--height", "320", "--frames", "73",
                           "--steps", "40", "--seed", os.environ.get("SEED", "3"), "--out", raw, "--prompt", LOCKED % words])
    if done.returncode:
        print("FAILED", name, flush=True)
        continue
    os.replace(raw, out)
    print("made", out, flush=True)
