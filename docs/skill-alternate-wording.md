# Skill: alternate wordings for narration

**Audit 2026-12-29:** the method and steps stand. The plainer English pass (G59, `plan-g59-language-improvement.md`) reworded lines in `narration.json` and `patterns.json`; the steps don't quote them, so nothing here changes. Read a new wording against `guide-voices.md` too. `make_wordings.py` starts work at once and has no dry run: give it an output file.

**Librarian type:** skill
**Status:** in use, 2026-12-14. The method that worked for `plan-f10-rewording.md`.

Use when adding or changing narration, or when asked for more variety in the game's text.

The local model writes them **ahead of time**; a person reads each one; the good ones become game data. The game needs no model to show them.

## Do not reword during play
Tested and rejected (`docs/plan-f10-rewording.md`). About 10 of 110 live rewordings that passed a name-and-number check still changed or invented a fact.

## What gets the model to reword
| Instruction | Result |
|---|---|
| "Reword this line, add nothing" | Returns it unchanged |
| "Use only the words already there" | Adds "now"; breaks sentences |
| "Terse ship's log" | Mostly drops "The" |
| **Several groups of one meaning said several ways, then "say the last line in one new way: synonyms, different word order"** | **Works** (operator's method) |

Three or four wordings per group. Example names are not the game's, so they cannot leak in. One seed gives one answer: use several seeds for variety.

## Steps
1. Add or update the line in `tools/wording/patterns.json`: the game's exact wording (from `game/ui/words.gd`), and which sample values are placeholders.
2. Generate (GPU lock; it shares the card with the game):
   `flock -x ~/.cache/llm-gpu.lock timeout 600 python3 tools/wording/make_wordings.py /tmp/candidates.json [key ...]`
3. **Read every candidate as a player meeting it in the game**, against the original. Reject it if it:
   - changes who owes, pays, does or receives (a lender "charged for late payment");
   - adds anything ("a nice meal", "in the sky");
   - loses a game state the screen uses ("confined");
   - uses a word that means something else here ("incident" is a spy-case event; "found" is how a hunt is lost);
   - no longer says which of two things happened (bought or sold, swept or silent);
   - uses a sea word ("vessel", "port", "ashore"): this is a star ship;
   - says "he" or "she" where the game says "they".
4. Put the keepers in `game/data/narration.json` under the event's key, with `{placeholders}`.
5. Run `game/tests/run.sh`. It checks every wording fills in, keeps the figures and names, and has no sea words. It cannot judge meaning.
6. Show the operator the originals beside the kept wordings. They are not done until the operator accepts them.

## Never reword
Notes, evidence, the Board, Help, the opening story and buttons: a lost or changed detail there can make the case unsolvable. The choice of wording must not use the game's dice or depend on who the spy is (`words.gd`, `event()`).
