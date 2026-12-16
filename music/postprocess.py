#!/usr/bin/env python3
"""Join each state's clips with equal-power crossfades, make the end flow into the start, set the loudness, write OGG.

  .venv-music/bin/python music/postprocess.py [--state NAME]
Writes out/<state>.ogg and manifest.json.
"""
import argparse, glob, json, os, subprocess
import numpy as np, soundfile as sf, pyloudnorm as pyln, yaml

ROOT = os.path.dirname(os.path.abspath(__file__))
cfg = yaml.safe_load(open(os.path.join(ROOT, "prompts.yaml")))
FADE = cfg["crossfade_seconds"]
HUSHED = ("dive", "crew_bed")                  # the hushed ones sit lower (-22); sounds are -16; the rest -18


def target(name, t):
    return -16 if t.get("kind") == "stinger" else (-22 if name.startswith(HUSHED) else -18)


def join(a, b, n):
    t = np.linspace(0, np.pi / 2, n)[:, None]
    mixed = a[-n:] * np.cos(t) + b[:n] * np.sin(t)      # equal power
    return np.concatenate([a[:-n], mixed, b[n:]])


def trim(x, rate, below=8):
    """The model fades each clip in and out; cut the quiet ends (more than `below` dB under the clip's median)."""
    w = rate // 2
    r = np.array([20 * np.log10(np.sqrt((x[i:i + w] ** 2).mean()) + 1e-9) for i in range(0, len(x) - w + 1, w)])
    ok = np.where(r >= np.median(r) - below)[0]
    return x[ok[0] * w:(ok[-1] + 1) * w]


ap = argparse.ArgumentParser(); ap.add_argument("--state"); args = ap.parse_args()
manifest = json.load(open(os.path.join(ROOT, "manifest.json"))) if os.path.exists(os.path.join(ROOT, "manifest.json")) else {}
for state in cfg["tracks"]:
    if args.state and state != args.state:
        continue
    files = sorted(glob.glob(os.path.join(ROOT, "raw", state, "*.wav")))
    if not files:
        continue
    rate = sf.read(files[0])[1]
    stinger = cfg["tracks"][state].get("kind") == "stinger"
    if stinger:                                      # one clip: a quick fade in, and the last second fades out; it does not loop
        track = sf.read(files[0])[0].copy()
        k = int(0.03 * rate); track[:k] *= np.linspace(0, 1, k)[:, None]
        k = int(1.0 * rate); track[-k:] *= np.linspace(1, 0, k)[:, None]
    else:
        parts = [trim(sf.read(f)[0], rate) for f in files]
        n = int(FADE * rate)
        track = parts[0]
        for p in parts[1:]:
            track = join(track, p, n)
        body, tail = track[:-n], track[-n:]            # the last seconds fade into the first, so the loop has no seam
        t = np.linspace(0, np.pi / 2, n)[:, None]
        body[:n] = body[:n] * np.sin(t) + tail * np.cos(t)
        track = body
    meter = pyln.Meter(rate)
    lufs = target(state, cfg["tracks"][state])
    track = pyln.normalize.loudness(track, meter.integrated_loudness(track), lufs)
    peak = np.max(np.abs(track))
    if peak > 0.89:                                  # about -1 dBTP
        track = track * (0.89 / peak)
    wav = os.path.join(ROOT, "raw", state + "-master.wav")
    sf.write(wav, track, rate)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "5", os.path.join(ROOT, "out", state + ".ogg")], check=True)
    manifest[state] = {"file": "out/%s.ogg" % state, "seconds": round(len(track) / rate, 1), "loops": not stinger,
                       "bpm": 70, "key": "D minor", "clips": [os.path.basename(f) for f in files], "lufs": lufs}
    print(state, manifest[state]["seconds"], "s")
json.dump(manifest, open(os.path.join(ROOT, "manifest.json"), "w"), indent=1)
