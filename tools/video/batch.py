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
    "quad": "The camera very slowly and steadily zooms out from the station, no pan, no rotation, one uniform zoom, every part of the station moves together, nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving",
    "envoy": "The camera very slowly and steadily zooms out from the white domed city, no pan, no rotation, one uniform zoom, nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving",
    "dune": "The camera very slowly and steadily zooms out from the desert camp and the planet in the sky, no pan, no rotation, the dunes stay fixed on the ground, nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving",
    "rime": "The camera very slowly and steadily zooms out from the white dome on the ice with the planet behind it, no pan, no rotation, the dome stays in the frame and in the same place the whole time, nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving",
    "fathom": "The camera very slowly and steadily zooms out from the round glass station, no pan, no rotation, the station and its ring stay level, nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving",
    "seedvault": "The camera very slowly and steadily zooms out from the round greenhouse station, no pan, no rotation, the platform stays level, nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving",
    "buoy": "The camera very slowly and steadily zooms out from the beacon station, no pan, no rotation, the tower stays upright, nothing changes shape, every detail stays fixed and sharp, rigid, steady smooth motion, no people moving",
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
for pid in (want if sys.argv[1] == "arrivals" else []):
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


# ---- ambient loops (people move, camera locked): 193 frames (about 8 s), played one way only: people never walk backward
LOOPS = {
    "dock": "dock workers in yellow vests walk and carry crates, steam drifts from a pipe, lamps flicker slightly",
    "dock-guild": "a worker pushes a cart of green produce, a few people walk, lamps glow steadily",
    "dock-union": "two workers walk beside the loaders, dust drifts, lamps flicker slightly",
    "dock-syndicates": "welding sparks flicker, workers move slowly around the hull, smoke drifts",
    "market": "traders at their stalls talk and hand over goods, shoppers walk by, lamps sway slightly",
    "market-guild": "vendors arrange vegetables, shoppers walk slowly along the aisle, steam drifts",
    "market-union": "workers browse the stalls, a stallholder weighs goods, steam drifts from a pipe",
    "market-palengke-1": "hawkers call and wave, shoppers browse the stalls, paper lanterns sway slightly",
    "bar-transit": "people at the bar drink and talk quietly, a bartender wipes the counter, a ship drifts slowly outside the window",
    "bar-city": "the bartender polishes a glass and pours a drink, guests chat quietly, a flying car glides past the window, city lights twinkle",
    "bar-garden": "plants sway very slightly, a gardener sweeps the path, steam drifts",
    "dock-brokers": "clerks walk along the quay with cases, a crane arm swings slowly, lamps glow steadily",
    "dock-choir": "a few robed figures walk slowly along the quay, lantern light flickers gently, mist drifts",
    "dock-consortium": "workers in grey walk beside the loaders, a crane swings slowly, lamps glow steadily",
    "dock-haldmark": "soldiers walk a slow patrol along the quay, a crane swings slowly, flags stir slightly",
    "dock-night": "workers carry crates under red low work lamps, steam drifts from a pipe, lamps flicker slightly",
    "market-brokers": "clerks and shoppers walk the aisle, a stallholder weighs goods, lamps sway slightly",
    "market-choir": "shoppers walk slowly between candle-lit stalls, candles flicker, incense smoke drifts",
    "market-consortium": "shoppers walk the aisle, vendors arrange goods, steam drifts from a pipe",
    "market-haldmark": "shoppers walk past the stalls, a guard stands and watches, banners stir slightly",
    "market-night": "shoppers walk between stalls under low red lamps, steam drifts, a lamp flickers slightly",
    "market-palengke-2": "hawkers call and wave, shoppers browse the stalls, paper lanterns sway slightly",
    "market-syndicates": "traders talk and hand over goods, shoppers walk by, smoke drifts, lamps sway slightly",
    "bar-cafe": "a barista pours a drink, guests talk quietly, steam rises from the cups",
    "bar-cellar": "a bartender pours a drink, guests talk quietly, a lamp sways slightly, smoke drifts",
    "bar-den": "guests talk quietly in the dim light, smoke drifts, a lamp flickers slightly",
    "bar-farm": "a server carries a tray, guests talk quietly, a ceiling fan turns slowly",
    "bar-hall": "guests talk and drink at long tables, a server walks by, lamps glow steadily",
    "bar-night": "the bartender wipes the counter, guests talk quietly under low red lamps, smoke drifts",
    "bar-watch": "the officers sit and talk, the planet outside the window turns slowly, its clouds drifting",
}
SHIPS = {
    "prey-freighter": "a huge cargo freighter", "prey-liner": "a long white passenger liner", "prey-raider": "a spiked scavenger raider ship",
    "prey-patrol": "a grey patrol cutter", "prey-tanker": "a fuel tanker", "prey-ferry": "a compact passenger shuttle", "prey-tug": "a yellow salvage tug",
    "ore-carrier": "an ore carrier", "courier": "a small fast courier ship", "drone": "a small drone", "hunter": "a sleek hunter ship", "prey-distress": "a damaged ship with flickering lights", "relief-ship": "a white relief ship",
}


def render(pic, key, out, frames, prompt):
    subprocess.run(["convert", pic, "-resize", "576x320!", key], check=True)
    subprocess.run([ROOT + "/tools/video/run.sh", "gen_clip.py", "--image", key, "--width", "576", "--height", "320", "--frames", str(frames),
                    "--steps", "40", "--seed", "3", "--out", out, "--prompt", prompt], check=True)


if sys.argv[1] == "loops":
    for name, what in LOOPS.items():
        out = "%s/loop_%s.mp4" % (OUT, name)
        pic = "%s/images/places/%s.webp" % (ROOT, name)
        if os.path.exists(out) or not os.path.exists(pic):
            continue
        render(pic, "%s/loop_%s.png" % (KEYS, name), out, 193,
               "Static tripod shot, the camera does not move at all. People walk forward and always face the way they walk. Only the people and small things move: %s. Everything else stays fixed and sharp." % what)
        print("made", out, flush=True)

# ---- ship rooms (no people): locked camera, lights and screens and small things move, one direction, 145 frames
ROOMS = {
    "control": "the instrument screens flicker and scroll, small indicator lights blink, a soft glow pulses on the main console",
    "chart": "the holographic lane map above the table pulses gently, thin light lines shimmer, small lights blink",
    "signals": "the scope screens sweep with a pulsing ring, small lights blink, readouts scroll",
    "keel": "steam drifts slowly from a pipe, indicator lights blink, a soft glow pulses in the machinery",
    "cargo": "dust drifts in the work lamps, a single lamp flickers slightly, a strap sways gently",
    "mess": "steam rises from a pot, a light flickers slightly, the status light on the dispenser blinks",
    "bunks": "a night light glows softly, a curtain sways very slightly, a status light blinks",
    "captain": "the lamp glows steadily, small lights blink on the console, dust drifts through the lamplight",
    "new-chart": "the holographic lane map pulses gently, thin light lines shimmer, small lights blink",
    "new-control": "the instrument screens flicker and scroll, small indicator lights blink",
    "new-mess": "steam rises from a pot, a light flickers slightly, the status light blinks",
    "new-signals": "the scope screens sweep with a pulsing ring, small lights blink, readouts scroll",
    "rec": "a screen flickers softly, a lamp sways slightly, small lights blink",
}
if sys.argv[1] == "rooms":
    for name, what in ROOMS.items():
        out = "%s/room_%s.mp4" % (OUT, name)
        pic = "%s/images/rooms/%s.webp" % (ROOT, name.replace("new-", "new/"))
        if os.path.exists(out) or not os.path.exists(pic):
            continue
        render(pic, "%s/room_%s.png" % (KEYS, name), out, 145,
               "Static tripod shot, the camera does not move at all. There are no people. Only lights, screens and small things move: %s. Everything else stays fixed and sharp." % what)
        print("made", out, flush=True)

# ---- the opening, told in pictures (B): arrival method (first key = the panel, glide away, reverse) plus a programmatic push-in variant for alternating
if sys.argv[1] == "intro":
    import glob
    for pic in sorted(glob.glob("%s/images/intro/*.webp" % ROOT)):
        name = os.path.basename(pic)[:-5]
        out = "%s/intro_%s.mp4" % (OUT, name)
        if not os.path.exists("%s/intro_%s_zoom.mp4" % (OUT, name)):
            subprocess.run([ROOT + "/tools/video/zoom_still.sh", pic, "%s/intro_%s_zoom.mp4" % (OUT, name), "1.15", "97"], check=True)
        if os.path.exists(out) or name in ("01-moon", "01-world"):     # the moon pictures are spheres: push-in and intro_01a/01b only
            continue
        key = "%s/intro_%s.png" % (KEYS, name)
        raw = out.replace(".mp4", "_fwd.mp4")
        render(pic, key, raw, 73, "The camera glides slowly back from the scene, it does not rotate and does not change shape, every detail stays fixed and sharp, rigid, steady smooth motion, nothing new enters the frame")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-vf", "reverse", out], check=True)
        print("made", out, flush=True)

# ---- the faction speakers (reference sheets in images/people/speakers/): the person stands and breathes, camera locked, portrait clip
SPEAKERS = ["haldmark", "concord", "brokers", "guild", "consortium", "union", "syndicates", "choir"]
if sys.argv[1] == "speakers":
    for name in SPEAKERS:
        out = "%s/speaker_%s.mp4" % (OUT, name)
        pic = "%s/images/people/speakers/%s-body.webp" % (ROOT, name)
        if os.path.exists(out):
            continue
        key = "%s/speaker_%s.png" % (KEYS, name)
        subprocess.run(["convert", pic, "-resize", "320x480!", key], check=True)
        subprocess.run([ROOT + "/tools/video/run.sh", "gen_clip.py", "--image", key, "--width", "320", "--height", "480", "--frames", "97",
                        "--steps", "40", "--seed", "3", "--out", out, "--prompt",
                        "Static tripod shot, the camera does not move. The person stands still and breathes slowly, blinks, and makes a very small movement of the head and hands. The background and clothes stay fixed and sharp."], check=True)
        print("made", out, flush=True)

# ---- the 17 job pictures (J): arrival method (glide away, reversed); the push-in variants are made by zoom_all.sh things
PROGRAMMATIC_JOBS = {"job-j02": "right", "job-j114": "in", "job-j123": "left"}   # model morphs these; tools/video/pan_still.sh instead
JOBOVR = {  # operator review: the forward clip pans (it is reversed, so the finished clip pans the other way)
    "job-j02": "The camera pans a little, slowly and steadily to the left, no zoom, no rotation, nothing changes shape, every object stays fixed and sharp, rigid, steady smooth motion",
    "job-j03": "The camera pans a little, slowly and steadily to the right, no zoom, no rotation, nothing changes shape, every object stays fixed and sharp, rigid, steady smooth motion",
}
if sys.argv[1] == "jobs":
    import glob
    for pic in sorted(glob.glob("%s/images/things/job-j*.webp" % ROOT)):
        name = os.path.basename(pic)[:-5]
        out = "%s/%s.mp4" % (OUT, name.replace("job-", "job_"))
        if os.path.exists(out) or name in PROGRAMMATIC_JOBS:
            continue
        raw = out.replace(".mp4", "_fwd.mp4")
        render(pic, "%s/%s.png" % (KEYS, name), raw, 73, JOBOVR.get(name, "The camera glides slowly back from the scene, it does not rotate and does not change shape, every detail stays fixed and sharp, rigid, steady smooth motion, nothing new enters the frame"))
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-vf", "reverse", out], check=True)
        print("made", out, flush=True)
if sys.argv[1] == "ships":
    for name, what in SHIPS.items():
        out = "%s/ship_%s.mp4" % (OUT, name)
        pic = "%s/images/things/%s.webp" % (ROOT, name)
        if os.path.exists(out) or not os.path.exists(pic):
            continue
        render(pic, "%s/ship_%s.png" % (KEYS, name), out, 73,
               "The camera holds steady while %s glides slowly forward in space, the hull is rigid and does not change shape or colour, every panel stays fixed and sharp, stars, steady smooth motion" % what)
        print("made", out, flush=True)

# ---- the crew and other faces (portrait 320x480): five little performances each, camera locked.
FACE_ACTS = {
    "turn": "Static tripod shot, the camera does not move. The person starts with the head turned slightly away, then turns their head slowly toward the camera, settles into a calm direct look, and holds still. The face, hair and clothes stay the same and sharp.",
    "chin": "Static tripod shot, the camera does not move. The person looks thoughtful: their eyes drift up and to one side as if thinking, the head tilts very slightly, a small considering expression, then the eyes return to the camera. No hands are visible. The face, hair and clothes stay the same and sharp.",
    "brow": "Static tripod shot, the camera does not move. The person looks tired, slowly raises both eyebrows, lets out a slow breath, blinks slowly and looks at the camera. No hands are visible, the shoulders and arms stay still. The face, hair and clothes stay the same and sharp.",
    "wry": "Static tripod shot, the camera does not move. The person looks at the camera, a small wry smile slowly appears, they glance aside and back, and the smile fades. The face, hair and clothes stay the same and sharp.",
    "angry": "Static tripod shot, the camera does not move. The person glares angrily at the camera with a tight jaw and a deep frown, the nostrils flare, then they look away with contempt and stay silent, refusing to speak. No hands are visible, the shoulders and arms stay still. The face, hair and clothes stay the same and sharp.",
    # mood and answers (operator, 2026-12-25): shown when addressed about cleaning, when morale is high, when morale is low
    "nod": "Static tripod shot, the camera does not move. The person listens, then nods slowly and clearly twice in agreement, looking at the camera, with a small apologetic look. No hands are visible, the shoulders and arms stay still. The face, hair and clothes stay the same and sharp.",
    "smile": "Static tripod shot, the camera does not move. The person looks at the camera and slowly breaks into a faint, gentle, closed-lip smile, the eyes softening, and holds it. No hands are visible, the shoulders and arms stay still. The face, hair and clothes stay the same and sharp.",
    "terse": "Static tripod shot, the camera does not move. The person looks at the camera with a flat, tight-lipped, weary expression, the mouth a thin line, gives a short curt look and holds it. No hands are visible, the shoulders and arms stay still. The face, hair and clothes stay the same and sharp.",
}
if sys.argv[1] == "faces":
    import glob
    ids = sorted(os.path.basename(f)[:-5] for f in glob.glob("%s/game/art/pic/face/*.webp" % ROOT))
    for act in FACE_ACTS:                       # one act at a time across everyone, so a stopped run still has whole sets
        for pid in ids:
            out = "%s/face_%s_%s.mp4" % (OUT, pid, act)
            if os.path.exists(out):
                continue
            src = None
            for cand in ["images/crew/%s/face.webp", "images/people/%s/face.webp", "images/people/%s.webp"]:
                if os.path.exists(ROOT + "/" + cand % pid):
                    src = ROOT + "/" + cand % pid; break
            if src is None:
                src = "%s/game/art/pic/face/%s.webp" % (ROOT, pid)
            key = "%s/face_%s.png" % (KEYS, pid)
            subprocess.run(["convert", src, "-resize", "320x480!", key], check=True)
            subprocess.run([ROOT + "/tools/video/run.sh", "gen_clip.py", "--image", key, "--width", "320", "--height", "480", "--frames", "73",
                            "--steps", "40", "--seed", os.environ.get("FACE_SEED", "3"), "--out", out, "--prompt", FACE_ACTS[act]], check=True)
            print("made", out, flush=True)
