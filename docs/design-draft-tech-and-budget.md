# Test Depth — Draft: Engine, Audio, Rating and the Writing Budget

**Librarian type:** plan
**Status:** DRAFT proposals for design stages D6 and D7. Everything here is a proposal; nothing is benchmarked. Written 2026-12-12.
Precedence: `design-findings-v0.3.md` wins on any conflict.

---

## 1. What you described, restated as requirements

- Static image per location; interactive maps at galaxy, system, and location levels.
- Every page: a main image, a text box, optionally a terminal, a menu system and clickable chips.
- Turn-based, text-heavy, UI-heavy, 2D, no animation beyond effects.
- A local LLM on an 8 GB GPU alongside the game.
- Two part-time makers; one of them is an AI pair.
- Headless simulation for economy balance and spy validation (03 §9, play-structure §9.7).

## 2. Engine recommendation (you asked me to have something in mind)

**Recommendation: Godot 4 with GDScript**, with the **simulation core kept free of any UI code** so it can run headless.

| Why | Notes |
|---|---|
| Built for 2D UI and static art | `Control` nodes, themes, rich text, containers, pan/zoom for maps |
| Free, small, no licence trouble | Matters with a possible commercial release |
| Runs Linux and Windows (and others) | Matches your platform |
| Headless mode exists | Run the simulator and validators from the command line (`--headless`) |
| One language | A single language is easier for one person and an AI pair than Python for the sim plus another for the UI |

**Alternative worth a spike: a web UI (TypeScript, perhaps in Tauri or Electron)**. It is excellent for text-heavy UI and very easy to test, but a desktop wrapper, a GPU/LLM integration and distribution are heavier. **Rejected for now:** Unity (licensing and weight), Unreal (wrong tool), Python/pygame (weak UI toolkit, you would build widgets).

**What I can't claim yet:** Godot's current version, its LLM integration options and its headless behaviour on your machine. D7 includes a **1–2 day spike** to prove: (a) a frame with image, text, chips and an interactive node map; (b) the sim core running headless; (c) a local LLM call from the game.

### 2.1 LLM runtime [PROPOSED, to be proven by the spike]
- **Dev:** talk to a local server (Ollama or `llama-server`) over HTTP from the game or the test harness. Cheapest first step.
- **Ship:** embed or bundle `llama.cpp` as a child process so players install nothing else. Check each model's licence before bundling.
- **Models:** a 4B-class Q4 model as the minimum (about 3.4 GB per the source in 05 §6.1; unverified on your card); pin one model at release.
- **Latency budget (to be measured):** intent parse under about 1 s; a realised line under about 3 s.
- **Rule from 05:** one model resident; short context; cached realisations; no-LLM path always working underneath.

### 2.2 Architecture sketch
```
core/ (pure GDScript, no UI)
  world/      seeded generator, lane graph, nations
  economy/    markets, prices, job director, careers
  ship/       heat, rooms, parts, scene engine
  crew/       schedules, ledger, spy simulation, evidence
  story/      loops, persistence, endings, Ship Mind
  llm/        intent parser, realiser, validator (+ no-LLM fallback)
ui/           pages, frame, console, maps (reads core, never owns state)
data/         YAML/JSON authored content, compiled to a single database
tests/        headless: determinism, validators, bots
tools/        generator CLI, seed explorer, inspector
```
Determinism is a design rule: `output = f(seed, loop, day)`; the same seed gives byte-identical output.

### 2.3 Data
Authored in YAML/JSON (readable diffs), compiled to SQLite or a packed resource for runtime. Save files store only deltas.

---

## 3. Audio [PROPOSED]

| Layer | Idea |
|---|---|
| Ambience | One loop per ship room (Keel hum, Lung hiss, Mess murmur); the hull creaks with Heat |
| Silent Running | Nearly all sound drops away; the only sounds are the hunter's sweep ping and your own pulse of noise |
| Heat | A slow tone that rises with the gauge |
| Surface vs. under | A distinct sonic "pressure" shift when you dive or surface |
| Moons | Pure, cold tones; never speech |
| Music | Sparse; an anchor theme per major faction and a Prologue theme |
| Voice | **None** (text-first; keeps scope and licensing manageable) |
| UI | Typewriter tick for the console, soft clicks, a distinct alert for spy traces |

Source (open question): composer, licensed library or generated. Check platform disclosure rules for generated audio as for art.

## 4. Content rating [PROPOSED, unverified]

Target a **mature, non-graphic 16+** feel (PEGI 16-like). Themes: war, killing, drug trade, cults, interrogation, parasitic control. Rules: no gore, no sexual content, no real-world hate imagery (see Bible §12), moral weight on violence. **I have not verified any rating board's criteria**; confirm when the store is chosen. Hard narcotics on the goods list may need softer wording depending on the storefront.

---

## 5. Writing budget (estimates; to be replaced by real counts in D6)

### 5.1 Unit definitions
- **Beat:** one authored meaning a character can express (e.g. "refuses to discuss the night of the Event").
- **Phrasing:** one authored wording of a beat (3–8 per beat; the LLM rewords on top).
- **Quest atom:** a job template with hook, complication, twist and resolutions (03 §5.2, Bible §8.1).

### 5.2 Slice (4 crew, ~40 systems, ~12 anchors)

| Content | Count | Notes |
|---|---|---|
| Crew beats | 4 x ~60 = **240** | Topics, moods, secrets, spy-cover lines |
| Phrasings | 240 x 4 = **~960** | ~15 words each, about 14,000 words |
| Ship room pages | 5 rooms x ~1 page + 3 states | Description, examine text |
| Job templates | 4 categories x ~8 = **32** | Each with ~5 text fragments, ~160 fragments |
| Prologue and Act I scripts | ~12 scenes | About 6,000 words |
| Spy traces and cover lines | ~60 | Per 9.2, 9.3 |
| Scene engine content | 3 templates x ~15 events = **45** | Silent Running, Strike, Fix |
| Location text | ~40 systems x ~3 = **120 locations** at ~100 words | Mostly template-built |
| Images | 5 rooms + 4 crew + ~60 location pool + ~12 anchors = **~80** | 1,300 is the release figure (04 §8) |
| **Rough words (slice)** | **~45,000** | |

### 5.3 Hours (a guess)
- Drafting by AI, review and edit by you: about 2 minutes per phrasing review -> 960 phrasings ~ **32 hours**.
- Job templates and scripts: about **60–80 hours** of authoring and edit.
- Images: reviewing ~80 images at ~5 min ~ **7 hours**, plus the generation or sourcing time (unknown).
- Slice writing and review total: **roughly 110–150 hours**, i.e. about **4–5 months at 7–8 hours a week**. This matches the Bible's 3–4 month guess only if the Act I script stays small.
- Release content is **10–20x** the slice. The generator and template system are what make that tractable.

### 5.4 Rules that keep the budget honest
1. Write **beats, not paragraphs**; the LLM adds variety on top.
2. Spend the best writing on **twists and the crew voices**, not on every system.
3. Every authored line has a **speaker, a beat id and allowed fact ids** (so the validator can check it).
4. Content is drafted by local models (via Free Workers, P1 privacy) and **always reviewed by a human** before it counts as done.
5. Add a spreadsheet of every AI-generated asset and its tool (for any storefront disclosure).

---

## 6. Open questions for this file

| # | Question | Recommended |
|---|---|---|
| T1 | Proceed with a Godot spike (1–2 days) before D7 sign-off? | Yes |
| T2 | Generative art: yes/no, which tool, who reviews? | Decide in D6 |
| T3 | Music: composed, licensed or generated? | Licensed or composed; decide in D6 |
| T4 | Storefront: Steam, itch.io, other? Decides rating and disclosure steps | itch.io first for the slice |
| T5 | Is voice acting ever wanted? | No |
| T6 | Do you want the Python economy simulator (03 §9) as a throw-away prototype, or only the Godot-headless version? | Throw-away Python first: quickest to iterate |
