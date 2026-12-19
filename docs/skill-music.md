# Making music for the game

**Librarian type:** skill

How the background music is made, so it can be redone or extended. The rules come from `docs/Spaceship Game Music Plan (Commercial Release).md` (read its licence section first); this is the working recipe for **Stable Audio Open 1.0** (`stabilityai/stable-audio-open-1.0`), chosen by the operator.

## Before anything

1. The repo is **gated**. The operator accepts the licence on the model page and logs in on this machine: `! hf auth login` in the prompt, or put a token in the environment. Claude never reads or types stored logins.
2. Fill in `music/LICENSES.md` (commit hash, licence text copy into `music/licenses/`, date). Re-read the card that day: the licence is the Stability AI Community License, which allows commercial use up to US $1M yearly revenue and asks for registration and "Powered by Stability AI" in the credits.
3. No artist, band or song names in any prompt. No input audio. Never generate during play.

## What the tool can and can't do

- Clips up to **47 seconds**, stereo, 44.1 kHz, from words. Good for ambient and drones; weak at melody and structure. A track is several clips joined, so keep prompts steady (same key and tempo in `common`).
- Runs on the 8 GB card in half precision (about 5 GB while working). Stop other GPU jobs and take the lock: `flock -x ~/.cache/llm-gpu.lock ...`.
- Time per clip is measured in the plan note `docs/plan-g12-music.md`.

## Steps

```
python3 -m venv .venv-music
.venv-music/bin/pip install torch diffusers transformers accelerate soundfile scipy numpy pyloudnorm pyyaml "huggingface_hub[cli]" sentencepiece torchsde
.venv-music/bin/python music/generate.py --dry-run          # lists the clips it would make
flock -x ~/.cache/llm-gpu.lock .venv-music/bin/python music/generate.py --smoke    # one clip per state
flock -x ~/.cache/llm-gpu.lock .venv-music/bin/python music/generate.py            # everything (skips clips that exist)
.venv-music/bin/python music/postprocess.py                  # joins, loops, loudness, OGG, manifest.json
```

- `music/prompts.yaml`: states, minutes each, prompt variants (edit here to change the sound).
- Each clip writes `music/provenance/<state>-<n>.json` as it is made (model, prompt, seed, steps, date).
- `postprocess.py`: 4-second equal-power crossfades between clips, the end fades into the start so it loops, about -18 LUFS (-22 for the hushed states), peak under -1 dBTP, OGG Vorbis q5 in `music/out/`.
- Listen to every track in full before it ships. Reject recognisable melodies, glitches, vocal-like textures; redo a clip with a new seed (change `SEED0`). Write a note for each track in `music/provenance/`.

## The set (30 minutes)

stalk 5 min (hidden in subspace, tracking a ship before surfacing to snare and board: the operator asked for this, 2026-12-16), bridge_idle 4 (ship and crew pages), warp_map 4 (map), warp_travel 4 (voyage), dive 4 (Silent Running), tension 3 (hunters, accusation), docking 3 (port), crew_bed 3 (questioning). There are no ship battles, so the plan's "combat" state is the stalk-and-board approach instead. Stingers (victory, defeat) are not made yet.

## Lessons (kept as they happen)

- The login (`hf auth login`) must finish **before** a run. A run started before it fails with a gated-repo 401 within seconds; nothing is lost, run it again.
- The first run downloads the model (15 files, several GB). Two large files crawled for over an hour on this connection; it resumes if stopped. Leave it running, and take the GPU lock only for the generating, not the download, if the card is wanted meanwhile.
- The stored token is used automatically by the tools; Claude does not read or print it.

- Measured 2026-12-16 on the RTX 4060 laptop (8 GB): **about 78 seconds per 47-second clip** at 100 steps, plus about 20 seconds to load the model. Eight test clips took 10 minutes; the full set (47 clips) takes about an hour.
- `torchsde` must be installed (the model's scheduler needs it), or loading fails.
- Another program may be using the card. A running Ollama model holds about 5 GB and the music model needs about 5 GB, so a run fails with "CUDA out of memory". Wait until Ollama unloads (it does after a few idle minutes) or ask the operator; do not stop it. Check with `nvidia-smi`.
- Once downloaded, run with `HF_HUB_OFFLINE=1` so nothing is fetched or needs the login.
- The raw clips differ a lot in level (quietest peak 0.27, loudest 1.0), which is why `postprocess.py` sets loudness per track.

- **Waiting for Ollama to unload.** Ollama (the game's local model, started by the operator or by other work) can load onto the card at any moment and hold about 5 GB, which makes a music run fail at once with "CUDA out of memory". It happened twice on 2026-12-16. Do not stop it. Start the run behind a wait loop, which holds until the card is nearly empty (Ollama drops an idle model after a few minutes):
  `until [ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits)" -lt 1500 ]; do sleep 15; done; HF_HUB_OFFLINE=1 flock -x ~/.cache/llm-gpu.lock .venv-music/bin/python music/generate.py`
  A run that fails this way makes no clips and loses nothing; clips already made are kept and skipped.
- **The model fades every clip in and out.** The last 8 to 10 seconds of most clips fall to near silence. `postprocess.py` trims the quiet ends (more than 8 dB under the clip's median), which leaves about 36 of the 47 seconds. So `prompts.yaml` has `usable_seconds: 36`, and a track needs about `minutes*60 / 32` clips (60 clips for the 30-minute set). Without the trim the joins dip to silence every 40 seconds.

## Keeping the model

The download lives in the Hugging Face cache, `~/.cache/huggingface/hub/models--stabilityai--stable-audio-open-1.0` (about 7 GB), and is reused by every later run, so extra tracks for the full game need no new download or login (set `HF_HUB_OFFLINE=1` to be sure nothing is fetched). Do not clear that cache folder. It is outside the repo and is not committed. If it is lost, log in again and the first run fetches it. The model's commit hash and a copy of its licence go in `music/LICENSES.md` and `music/licenses/`.

## Result (2026-12-16)

60 clips made (about 78 seconds each, about 80 minutes of generating in all), joined into 8 looping tracks, **29.8 minutes**, 25 MB of OGG in `music/out/`: stalk 297 s, dive 254 s, bridge_idle 245 s, warp_travel 235 s, warp_map 218 s, tension 195 s, docking 179 s, crew_bed 169 s. Measured by code only (nobody has listened yet): no silent dips, loudness within the plan's range, one stalk and a few other peaks within 1 dB of full scale after encoding (the OGG step adds a little; lower the 0.89 limit in `postprocess.py` if a track clips). **Still to do by ear:** listen to every track, reject glitches or tune-like fragments, redo a clip with a new seed (edit `SEED0` in `generate.py`, delete that clip's `.wav` and rerun). Then fill `music/LICENSES.md` (model commit hash, date, licence copy) and write a review note per track.

## Second round (2026-12-16): 85 minutes, 42 files

Added a second track for each of the 8 states (3 to 5 minutes), two tracks each for `market`, `jobs` (job board), `damage` (ship damage), `risk` (assassin, loan due or no money) and `title` (2 to 2.5 minutes each), and two 20-second sounds each for victory, game over, objective solved, ambush emerge, defeat, discover (find or salvage), alert and objective progress. 208 clips in all (about 4 hours of generating).

- `prompts.yaml`: a track has `state:` (the mood it belongs to; by default its own name), and sounds have `kind: stinger` and `seconds: 20`. **Only append new tracks to the end of the list**: a new track's seed range comes from its position.
- Some tracks came out shorter than asked (the model fades some clips more than others), so four were raised from 4 to 5 `minutes` and got two more clips each. Check the lengths in `manifest.json` after a run.
- `music/to_game.py` copies the finished files into `game/audio/` and writes `music.json`; then `godot --headless --path game --import` makes the `.import` files. The game's part is described in `docs/plan-g12-music.md`.

## Battle tracks (2026-12-20)

Two 3-minute tracks (`battle_1`, `battle_2`) for the jump duel and boarding, the only ones with drums: a track in `prompts.yaml` may now carry its own `common` and `negative` lines. Not listened to yet.

## Not done yet

Ducking under speech (the game has no spoken lines). Adaptive layers beyond switching tracks (the plan's Phase 5 in full).
