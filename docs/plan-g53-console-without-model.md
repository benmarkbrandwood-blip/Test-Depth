# G53: the console and typed orders without the language model

**Librarian type:** plan

Written 2026-12-27 from the operator's request: players who have not installed Ollama should still get answers on the ship's
console, and typed orders (for example "ask teller where they were watch 4 day 2", and the other case questions) should still work,
even with a letter or two misspelled.

## What was already there
- `ShipVoice.written` answered facts and the encyclopedia from keywords, without the model. Anything else went to the model, then to
  `fallback` (a stock line).
- Typed orders went to the model, which picked one verb; the code found the people, rooms, places and watches. With no model the
  player only saw "No answer from the language model".

## What this adds (all data in `game/data/ship_voice.json`)
1. **advice** (32 entries): how to play, goals, jobs, money, trade, loans, crew, the case, heat, hunters, duels, boarding, scanner,
   careers, bounties, plants, bars, fuel, travel, danger, repairs, notoriety, typed orders, saving, settings, and six small-talk lines.
   Each has `words` (phrases) and one `answer` in the ship's voice. They come from the game's own Help page and plans, hold no numbers
   that can go stale, and say nothing of the Demons, parasites, Resets or Moons (the encyclopedia does that, by stage).
2. **cues** ("how do I", "should I", "can I", "tips"...): a line with a cue and a matching piece of advice gets the advice even if it
   also contains a fact word ("how do I repay the loan shark"). Without a cue the facts still win ("how much money do we have").
   With no fact word at all, advice is used before the stock line.
3. **keywords**: for every order verb, phrases that suggest it. `Reader.guess` picks the verb with the most words found (longer phrases
   count more) among the verbs that can be given now (in a dive, only the dive's orders). `main.gd say` uses it only when the model gives no
   answer; the rest (finding the person, room, place, watch and day) is the same code as before.
4. **Names a letter or two out**: `Reader._near` accepts a word of five or more letters one edit away from a name, or two edits away
   for six or more letters starting the same ("tetter" for Teller). Shorter words stay exact. This also helps when the model is used.

## Tests
`test_console_without_model` in `tests/run.gd`: twenty typed orders and their verbs, the misspelled name, short words staying exact,
the how-to answers, facts still winning, every advice entry's answer (length, no banned words, no late-story words) and each of its
words finding it, and that asking changes nothing.

## Not done
- No score for how well keywords guess in real play (only the listed lines are tested); more phrases can be added to the JSON.
- The model's own "none" answer is trusted: keywords are not tried when the model answered.
