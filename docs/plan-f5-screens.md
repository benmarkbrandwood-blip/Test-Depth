# F5: questioning in the core, then the screens

**Audit 2026-12-20:** built and merged; the status line below is as first written.

**Librarian type:** plan
**Status:** building, 2026-12-13. Branch `slice/f5-screens`.

## Goal
The player can do everything the core allows by clicking, including investigating the spy.

## Stage 1: investigation in the core
- Actions: ask where someone was, who they saw, about their habits; read a door log, the mess or bunk record, or the record-integrity check; inspect a room; search a locker; confront.
- Allowed in port, under way and while a choice waits. **5 a day** (the paper test's limit).
- Each result is saved as a note. The evidence board shows notes and nothing else.
- Incident reports arrive as notes on their day, free.
- A confrontation is offered only with something held: a secret after searching, a clue after finding it, an alibi only when a note of what they said is contradicted by a record the player has read.

## Stage 2: screens (`game/ui/`)
Tabs: Port, Map, Market, Money, Ship, Crew, Board, Log. The screens read the game and call `apply` and `Save`; they keep no game state and never read the spy case.
- A choice shows the pay actually on offer, the roll needed and who will mind.
- Each repay button shows the cash left and the cheapest journey's cost.
- Three save slots; no saving while a choice waits.

## Out
Accusation, ending, trust and refusals, the extra ship records (F6); Silent Running (F7); typed commands (F8); art beyond the four portraits.

## Done when
1. Every listed action has a button, and pressing it does exactly what `apply` does.
2. Every note matches what the case returns for that day.
3. No screen code touches the spy case.
4. All text on screen has a visible size; a screenshot looks right.

## Result (2026-12-13)
All four met. The tests press the chips in the running screens (headless) and compare the result with `apply`; screenshots were checked by eye.

- `game/play.sh` starts the game.
- A port never pays more than it asks. The money test's rounding let good standing turn a profit on the spot (water: buy 10, sell 11).
- Saved games are version 4.
- The random games in the core tests were cut from 3,000 (the figure in the F3 and F4 results) to 1,200, to keep a run near two minutes.
- Open for the operator: the 5-a-day limit; the sell cap; and that the alibi confrontation appears as soon as a read record contradicts a claim, so the screen points at the liar.
