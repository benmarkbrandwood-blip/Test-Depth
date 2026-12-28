# Rewording narration with the local model

**Audit 2026-12-29:** the outcome stands. `narration.json` now holds 36 wordings for 25 events, reworded in plainer English by G59 (the figures of 37 and 26 below are those of 2026-12-14). Trouble aboard, dangers in the lanes, the diary and Part 2 are all authored text chosen by code; none of it is model-worded.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (later):** narration wordings are unchanged. Newer text (the scanner, crew matters, the encyclopedia, raiders) is authored in data files and chosen by code; none of it is model-worded.

**Librarian type:** plan
**Status:** live rewording rejected on test; wordings written ahead by the model are in, accepted by the operator, 2026-12-14. How to make more: `skill-alternate-wording.md`. Asked for by the operator ("tested and if successful put in").

## Pass mark (fixed before the first model call)
1. Every hand-made bad reword is rejected. 2. Measured on 200 narration lines not used for tuning. 3. No invented, changed or lost fact among accepted rewords, read one by one. 4. At least 40% of lines get an accepted reword. 5. Typed orders stay under 5 s.

## Method
`qwen3:4b-instruct` rewords one narration line. A mechanical check accepts it only if it uses the line's own words plus a fixed list of small words, keeps every name and number in order, keeps "not" and who is spoken of, and is at most 1.5 times as long.

## Result
| Prompt | Accepted | What the accepted ones look like |
|---|---|---|
| "Use only the words already there" | 115 of 200 | Almost all add "now" or "Now". Some are broken: "the money went where", "takes 1 crates, and late payment", "It works. The." **Fails 3** |
| "Terse ship's log voice" | 37 of 200 | Sound, but mostly just drop "The". **Fails 4** |

Typed-order time (5) was not measured, since nothing went in.

## Why
The good rewords need new words ("Greenreach at last", "Teller is removed from the ship"). A program cannot tell a safe new word from an invented fact, so a check strict enough to be safe leaves only trivial changes.

## Second go (operator's method)
Several wordings of one meaning as examples, then "say the last line in one new way: synonyms, different order". This works: the model rewrites freely and most of it is good. Run live it still fails 3: a name-and-number check passed "Mother Vell has been charged 2200 cr for late payment" (the player owes her), "You give the crew a nice meal" and "hunter in the sky".

## What is in the game
The model (`qwen3:4b-instruct`) wrote versions of each narration pattern ahead of time. They were read one by one (by Claude, then accepted by the operator) and 37 kept, for 26 patterns, in `game/data/narration.json`. The game picks among them and the original; no model is needed, nothing waits, and the Log repeats what was shown. Dice lines, "Job taken", "En route", sales, charges and the sweep have only the original (a wording for each of the last three was dropped: it lost "confined", did not say bought or sold, or read as being found). Notes and evidence are never reworded.

## Status note (2026-12-23)
Outcome that stands: other wordings are written by the model ahead of time and checked by hand (`game/data/narration.json`); live rewording stays rejected. The only live model text shown is the ship console's small talk and Hollow's first lesson line, each checked with an authored fallback.
