# Plan: the ship's console (row 14)

The operator asked for this on 2026-12-14: a ship panel with its own chat panel; the ship may not know it is sentient yet, with some indications in the interface; try to convince the local model it is the ship, otherwise use prepared responses.

- **Console tab:** terse status lines, then the chat with its own input box.
- **Two stages, both short of the waking:** an instrument; and, once the ship has been under, one that corrects itself and finds records that do not match (narrative §3, levels 0 and 1). It says nothing of Resets, Demons or Moons. This brings "Ask the Ship" forward from level 2, at the operator's request.
- **Who answers:** the game answers facts and sensitive subjects (status, crew, the spy, being alive, the deep plot) from written lines in `game/data/ship_voice.json`. Only other talk goes to the model.
- **The model's reply is shown only if it passes checks** (`game/llm/ship_voice.gd`): short, no numbers, no names of people or places, nothing about spies, the plot, damage or enemies, no sea words. Otherwise a written line. Under, the model is never asked.
- **Supersedes:** "none of the model's text is shown", for this chat only.
- **It never touches the game:** nothing said is saved, logged as a question, or replayed. Crew records stay behind the Ship page and their daily cost.

## Results, 2026-12-14
Built; full tests pass. Live run of 30 lines at each stage (`game/tests/ship_live.gd`, qwen3:4b-instruct): 4 written, 47 model replies shown, 9 stopped by the checks (mostly invented light levels). Model reply time: median 1.5 to 1.9 s, worst 4.7 s. Nothing shown named a person or place or touched spies or the plot.
**What the checks cannot catch:** mild made-up flavour, such as "cabin lights are dimmed" or "the next course is set by the stars". Treat the ship's small talk as colour, never as fact. A player should judge whether it adds anything.
The written lines are Claude's; the operator has not read them.
