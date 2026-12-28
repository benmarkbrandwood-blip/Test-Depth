# Plan: the ship's console (row 14)

**Audit 2026-12-29:** built; the checks on a model reply are unchanged. Newer: the ship's written lines are in plainer English (G59), and it answers questions about places, systems, and where a good is cheap or dear from the same facts as the Map (G60, `game/core/places.gd`). It speaks only of places the player has been cleared to reach. The live run under Results is of 2026-12-14 and hasn't been repeated.

**Audit 2026-12-27:** built. Newer: with no language model the console answers from written advice and key words (`docs/plan-g53-console-without-model.md`); the checks on a model reply below are unchanged.

**Audit 2026-12-24:** built. Newer: the console answers questions about the world (Haldmark, the Combine, the Moons and so on) from authored entries that change as the ship wakes, and shows a hint line of subjects it can speak of (`plan-g40-encyclopedia.md`). Facts and lore are still chosen by code; the model words only small talk. (Earlier audit: 2026-12-20:** built.)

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

## Playtest fixes, 2026-12-17
From the operator's first full play:
- **The ship knows its own story.** New written topics in `ship_voice.json`: where it was built (secret, for Haldmark; first voyage; untested), what happened to the yard and its sister ships, the war and its orders, and what it can do (subspace, heat). Written, not model-made, so the game still owns the facts. Nothing of Resets, Demons or Moons.
- **Preamble** now points to the tabs: Officers' Mess, Jobs and the console.
- **Order box** keeps half-typed text while other buttons are pressed; it clears when the order is sent.
- **Money page:** crew morale and standing now sit above the loan sharks. The portraits of Mother Vell and Dace were the wrong way round and are swapped.
- **Music stopping:** a fade-out left over from an earlier change of track could stop the track now playing. Each player now has one fade at a time. The bridge tracks have no silent stretch (checked), only quiet parts about 9 dB under the average. If it still drops out, tell me which screen you were on.
