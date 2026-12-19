#!/usr/bin/env python3
"""Make the music clips with Stable Audio Open 1.0 (offline, never during play).

  flock -x ~/.cache/llm-gpu.lock .venv-music/bin/python music/generate.py [--state NAME] [--dry-run] [--smoke]

Needs: the model licence accepted and a Hugging Face login on this machine (the repo is gated).
Writes raw/<state>/<n>.wav and provenance/<state>-<n>.json at the moment each clip is made.
"""
import argparse, datetime, json, os, sys
import yaml

ROOT = os.path.dirname(os.path.abspath(__file__))
MODEL = "stabilityai/stable-audio-open-1.0"
STEPS = 100
SEED0 = {"bridge_idle": 1000, "warp_map": 2000, "warp_travel": 3000, "dive": 4000, "tension": 5000, "docking": 6000, "crew_bed": 7000, "stalk": 8000}

ap = argparse.ArgumentParser()
ap.add_argument("--state"); ap.add_argument("--dry-run", action="store_true"); ap.add_argument("--smoke", action="store_true")
args = ap.parse_args()
cfg = yaml.safe_load(open(os.path.join(ROOT, "prompts.yaml")))
clip = cfg["usable_seconds"]; fade = cfg["crossfade_seconds"]

jobs = []
for state, t in cfg["tracks"].items():
    if args.state and state != args.state:
        continue
    stinger = t.get("kind") == "stinger"
    count = 1 if (args.smoke or stinger) else -(-(t["minutes"] * 60 - fade) // (clip - fade))   # clips needed, each overlapping by one fade
    seed0 = SEED0.get(state, 100000 + 1000 * list(cfg["tracks"]).index(state))   # new tracks: a seed range by position (only append to the list)
    for n in range(int(count)):
        jobs.append((state, n, t["prompts"][n % len(t["prompts"])], seed0 + n, float(t.get("seconds", clip)), t.get("kind") == "stinger"))
print("%d clips" % len(jobs))
if args.dry_run:
    for j in jobs: print(j[:4])
    sys.exit()

import torch, soundfile as sf
from diffusers import StableAudioPipeline
pipe = StableAudioPipeline.from_pretrained(MODEL, torch_dtype=torch.float16)
revision = getattr(pipe, "_commit_hash", None) or "see model download log"
pipe = pipe.to("cuda")
rate = pipe.vae.sampling_rate
for state, n, prompt, seed, secs, stinger in jobs:
    out = os.path.join(ROOT, "raw", state, "%02d.wav" % n)
    if os.path.exists(out):
        continue
    os.makedirs(os.path.dirname(out), exist_ok=True)
    text = "%s, %s" % (prompt, "instrumental, no vocals, no speech" if stinger else cfg["tracks"][state].get("common", cfg["common"]))
    negative = cfg["tracks"][state].get("negative", cfg["negative"])
    for attempt in (1, 2):
        try:
            audio = pipe(text, negative_prompt=negative, num_inference_steps=STEPS, audio_end_in_s=secs,
                         generator=torch.Generator("cuda").manual_seed(seed)).audios
            break
        except torch.cuda.OutOfMemoryError:
            torch.cuda.empty_cache()
            if attempt == 2: raise
    sf.write(out, audio[0].T.float().cpu().numpy(), rate)
    json.dump({"file": "raw/%s/%02d.wav" % (state, n), "model": MODEL, "revision": revision, "prompt": text,
               "negative_prompt": negative, "seed": seed, "steps": STEPS, "seconds": secs, "sample_rate": rate,
               "generated": datetime.datetime.now().isoformat(timespec="seconds"), "human_editing": "none yet"},
              open(os.path.join(ROOT, "provenance", "%s-%02d.json" % (state, n)), "w"), indent=1)
    print("made", out, flush=True)
