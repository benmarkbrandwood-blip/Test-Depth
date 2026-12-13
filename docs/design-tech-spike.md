# Godot trial (throwaway spike)

**Librarian type:** plan
**Status:** thresholds written before the first run, 2026-12-13.

Code: `~/Documents/dev/Starship_Game_spike/` (outside the project; to be discarded). Engine: Godot 4.8-stable, standard build, in `~/Applications/godot-4.8/`, checksum verified.

## Pass marks

| # | Test | Passes if |
|---|---|---|
| a | One window: image, text, chips, clickable node map | It renders, and a simulated click on a port and on a chip changes the state |
| b | Headless core | Two runs with one seed give byte-identical output; journey costs and cargo profits for all 30 routes match the Python simulator exactly |
| c | Local model from the game (`qwen3:4b-instruct` through Ollama) | Warm reword under 3 s and warm intent parse under 1 s (median of 10); frames keep being drawn meanwhile; with the server unreachable the authored line appears |

## Results (2026-12-13)

| # | Result | Measured |
|---|---|---|
| a | **Pass**, after one fix | Image, text, chips and six-port map render; simulated clicks selected a port and travelled. The first run had a text box of zero height, which the click test missed; a height check was added |
| b | **Pass** | Two runs byte-identical (90 cases and a 500-step walk); all 90 route and difficulty cases match the Python simulator |
| c | **Pass, with a changed design** | See below |

| Model call (warm, median of 10) | Time | Limit |
|---|---|---|
| Reword a line | 2.0 s (worst seen 10.2 s) | 3 s |
| Read an order, reply as JSON with action and target | **1.7 s: failed** | 1 s |
| Read an order, reply with the action word only | 0.5-0.8 s; right 20/20 in a separate script | 1 s |
| Server unreachable | authored line shown at once | |

`qwen3:4b-instruct` used about 3 GB, fully on the GPU. Frames kept being drawn during calls.

## Decisions for the build
- The model picks only the **action**; code finds the person, port or good named in the order. Target matching is not yet built or tested.
- Set timeouts and show the authored line when a call runs long.
- A reword can drop detail ("the water recycler has failed" became "that water recycler's dead"), so the validator is needed.

## Not covered
- The game drew on the laptop's **Intel** chip, leaving the NVIDIA card to the model. A machine with only the 8 GB card would share it; not measured.
- Windows, packaging and shipping the model with the game.
- Generation speed was low (about 12 tokens a second on the longer reply); cause not investigated.
