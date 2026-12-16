# Plan: Spaceship Game Music Pipeline (Commercial Release)

Audience: Claude (coding assistant) working in the user's repo.
Goal: Produce looping, adaptive ambient music for a commercially released space-strategy game (one ship, warp map, on-device LLM crew), generated locally from commercially licensed Hugging Face models, with a documented licence trail.

This replaces the earlier MusicGen-based plan. MusicGen weights are CC-BY-NC 4.0 and AudioLDM 2 is also non-commercial, so neither may be used for anything that ships.

## Hard rules

1. Only use models whose licence permits commercial use. Record each one in `music/LICENSES.md` with the version, the Hugging Face commit hash, the licence text and the date downloaded.
2. Do not use MusicGen, AudioLDM 2, or any model whose card says CC-BY-NC, research-only or unclear.
3. Keep a provenance record for every shipped track: model, version, prompt, seed, settings, generation date, and any human editing done afterwards. Store it as a sidecar JSON, and keep it in git.
4. Never prompt with artist names, band names, or titles of existing songs or soundtracks. Describe mood, instruments and tempo only.
5. No input audio that the user does not own (no reference tracks, no melody conditioning from copyrighted music).
6. Never run generation during gameplay. All music is generated offline and shipped as files.

## Model choices (verified December 2026, re-check before release)

| Role | Model | Licence | Notes |
|---|---|---|---|
| Primary | ACE-Step 1.5 (`ACE-Step/Ace-Step1.5`) | MIT (v1 was Apache 2.0) | Commercial use permitted; runs locally in under 4 GB VRAM per its [GitHub page](https://github.com/ace-step/ACE-Step-1.5/); longer structured tracks; supports LoRA. |
| Secondary | Stable Audio 3.0 Small / Medium | Stability AI Community License | Trained on fully licensed data, outputs owned by the user. Medium peaks at about 6.5 GB VRAM, so it fits 8 GB when nothing else uses the GPU. |
| SFX and short textures | Stable Audio Open Small or Stable Audio 3.0 Small-SFX | Stability AI Community License | Optional; for stingers, UI sounds and risers. |
| Fallback (no AI) | MIDI or procedural synthesis written as code | Your own | Zero licence risk. Use for anything that fails review. |

Sources to re-read before relying on them: [Stable Audio Community License text](https://huggingface.co/stabilityai/stable-audio-open-small/blob/main/LICENSE), [Stability's commercial licensing guide](https://kb.stability.ai/knowledge-base/stable-audio-commerical-and-usage-licensing), [ACE-Step 1.5 repo](https://github.com/ace-step/ACE-Step-1.5/), and the Hugging Face model card for each model on the day of download.

### Stability Community License obligations (if Stable Audio is used)

- Register with Stability AI before commercial use (stability.ai/community-license).
- The licence terminates if the user and affiliates exceed US $1M annual revenue, whether or not that revenue comes from the model. At that point, obtain an Enterprise licence. Flag this to the user as a business risk.
- If the game distributes the Stability materials or a derivative work, include the licence copy and the notice text file, and show "Powered by Stability AI" in the credits or documentation. Shipping only rendered audio files is not the same as distributing the model, but confirm this reading with a lawyer.
- Outputs are owned by the user "to the extent permitted by applicable law".
- Do not use outputs to train another foundation model.
- Some Stable Audio 3.0 models use a Gemma text encoder, which brings Gemma Terms of Use restrictions. Read them before using that model.

### What to ask the user before starting

1. Game engine (Godot, Unity, Unreal, custom).
2. Distribution platform (Steam, itch.io, console). Steam requires AI-content disclosure on the store page, and some platforms have their own rules.
3. Expected revenue and legal entity (for the $1M Stability threshold).
4. Does a lawyer need to review? Recommend yes before release.
5. Style target described in words (e.g. "slow, vast, analogue-synth ambient" or "tense pulsing electronics"), not by naming artists.

## Environment

- Pop!_OS, NVIDIA GPU with 8 GB VRAM. Dedicated venv `.venv-music`, separate from the game.
- Install: `torch` (CUDA build), `transformers`, `diffusers`, `accelerate`, `soundfile`, `numpy`, `scipy`, `pyloudnorm`, `pydub`, `ffmpeg` (apt), `pyyaml`, plus each model's own package (ACE-Step repo; `stable-audio-tools` for Stable Audio).
- Pin all versions in `requirements.lock`.
- Close the local LLM crew and any other GPU job during generation.

## Repo layout

```
music/
  prompts.yaml          # state -> prompt variants (no artist names)
  generate_acestep.py   # primary generator
  generate_stable.py    # secondary generator
  postprocess.py        # trim, loop, normalize, export
  provenance/           # one JSON per take: model, hash, prompt, seed, settings, date
  manifest.json         # state -> files, loop points, bpm/key
  raw/                  # gitignored
  out/                  # final OGG loops (shipped)
  LICENSES.md           # models, licences, registration proof, notices
  CREDITS.md            # text for in-game credits
  RELEASE_CHECKLIST.md
```

## Phase 0: Licence setup

1. Create `LICENSES.md` and record each model's name, repo URL, commit hash and licence at download time.
2. If using Stable Audio, register for the Community License and save the confirmation in `LICENSES.md`.
3. Save a copy of each licence file into `music/licenses/`.
4. Smoke test: generate a 10 s clip from each model and confirm it plays on this machine.

## Phase 1: Prompt set (`prompts.yaml`)

Three to four variants per state. Describe sound, never reference existing works.

| State | Mood | Prompt seed |
|---|---|---|
| bridge_idle | calm, spacious | slow ambient sci-fi, soft analogue synth pads, distant hum, instrumental, no drums |
| warp_map | contemplative, vast | ethereal drone, slow sparse arpeggio, deep space, long reverb, instrumental, no drums |
| warp_travel | rising tension | pulsing low synth, building shimmer, cinematic, instrumental |
| tension | uneasy | dissonant pads, sparse low pulse, dark ambient, instrumental |
| combat | urgent | driving electronic, dark synth bass, fast pulse, sci-fi action, instrumental |
| docking | warm, relieved | gentle synth chords, soft bell tones, hopeful ambient, instrumental |
| crew_dialogue_bed | very quiet | minimal ambient texture, barely-there pads, steady, unobtrusive |
| victory / defeat | stingers | short cinematic synth stinger, 5 to 10 seconds |

Add key and tempo to each prompt (for example "D minor, 80 bpm"), reused across states, so crossfades sit together.

## Phase 2: Generation

- ACE-Step: instrumental mode only, with lyrics left empty or set to the instrumental tag. Generate 60 to 120 s beds. Seed and log every run.
- Stable Audio: use for texture beds and stingers; generate several seeds per prompt.
- Generate 6 to 8 takes per state, then audition. Keep the best 2 to 3.
- Catch CUDA out-of-memory errors: free the cache, shorten the clip, retry once.
- Write a provenance JSON for each take at generation time, not afterwards.

## Phase 3: Human review and clearance (required before shipping)

1. Listen to every shipped track in full. Reject any take that resembles a recognisable existing melody, theme or soundtrack.
2. Run a fingerprint check as a sanity pass: submit candidate tracks to an audio recognition service, or search the melody manually. Record the result in `provenance/`. This lowers the risk but does not eliminate it, and the models give no indemnity under the Community License.
3. Reject artefacts: clipping, glitchy tails, accidental vocals or vocal-like textures, and sudden genre drift.
4. Add meaningful human editing where possible (arrangement, layering, EQ, trimming, mixing a hand-written MIDI part). Human contribution strengthens any copyright claim, because purely machine-generated output may not be protected by copyright in many jurisdictions. Do not assume exclusivity: similar prompts could produce similar music for other people.
5. Keep a short written note of the review for each track.

## Phase 4: Post-processing (`postprocess.py`)

1. Trim leading and trailing silence.
2. Make seamless loops: equal-power crossfade of 2 to 4 s between tail and head at zero-crossing points, or pick drone-style material that hides seams.
3. Normalize to about -18 LUFS for beds, -14 LUFS for combat and stingers; true peak at or below -1 dBTP.
4. Export OGG Vorbis (q5 or higher) at 44.1 kHz stereo. Keep lossless masters in `raw/` or a separate archive, not in the shipped build.
5. Write loop points, duration, bpm and key to `manifest.json`.
6. Loop-check script that plays each loop three times in a row for a listening test.

## Phase 5: Adaptive playback

Engine-specific implementation after the user names the engine. Behaviour:

- One looping track per state, equal-power crossfade of 2 to 4 s.
- Minimum dwell time per state to avoid flip-flopping.
- Priority: combat > warp_travel > tension > docking > warp_map > bridge_idle.
- Duck music by about 6 dB when the crew speaks (on-device LLM TTS or dialogue bus).
- Inputs: `ship_state`, `threat_level`, `in_warp`, `docked`, `crew_speaking`.
- Provide a debug scene or script that cycles through every state.

## Phase 6: Optional procedural layer

A code-synthesised layer (drone pad with a filter that follows threat level; sparse pentatonic arpeggios whose density follows speed) that is entirely the user's own work. It adds variety and reduces dependence on generated material.

## Phase 7: Release checklist (`RELEASE_CHECKLIST.md`)

- [ ] Every shipped file has a provenance JSON and a review note.
- [ ] `LICENSES.md` lists every model, version and licence, with copies saved.
- [ ] Stability registration done (if used), notice file included, and "Powered by Stability AI" placed in credits where required.
- [ ] No MusicGen, AudioLDM 2 or other non-commercial model output anywhere in the build. Search `provenance/` to confirm.
- [ ] Store page AI-content disclosure completed (for example Steam).
- [ ] In-game credits include model attributions.
- [ ] Revenue-threshold risk noted for the Stability licence, with a replacement plan for affected tracks (ACE-Step regeneration, procedural layer, or a hired composer).
- [ ] Lawyer reviewed the licences and the AI-output copyright position for the target markets (Australia, US, EU).
- [ ] Licence and model cards re-checked on the release date, since terms can change.

## Order of work

1. Ask the user the questions above.
2. Phase 0, then one sample from each model, and show the user.
3. Generate `bridge_idle` and `warp_map` first and get style feedback.
4. Complete the remaining states, run the review (Phase 3), post-process, and build the manager.
5. Test crossfades in the game, tune prompts, and finish the release checklist.

## Risks and fallbacks

- Out of VRAM: use ACE-Step (under 4 GB), shorter clips, no other GPU jobs.
- Licence change or revenue passes $1M: regenerate with ACE-Step (MIT), use the procedural layer, or commission a composer for key tracks.
- A track resembles existing music: discard it and regenerate with a new seed and prompt.
- Audible loop seams: lengthen the crossfade, or use drone-style prompts.
- Style drift between states: fix key and tempo across prompts and reuse seed families.

## Disclaimer for Claude to repeat to the user

This plan is a technical workflow, not legal advice. Licence terms and AI-output copyright law differ by country and change over time, so have a lawyer confirm the position before release.
