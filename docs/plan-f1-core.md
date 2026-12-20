# F1: headless core

**Audit 2026-12-20:** built and merged; the status line below is as first written.

**Librarian type:** plan
**Status:** building, 2026-12-13. Branch `slice/f1-core`.

## Goal
The base every later feature sits on: data files, a clock, repeatable randomness and saving, with no screens.

## In
- Data as JSON in `game/data/`: 6 ports, 10 goods, 10 jobs (5 with a decision), 8 rooms, 4 crew, starting rules. SQLite is deferred: it needs an add-on and the data is small.
- Clock in watches, four a day.
- Named random streams (spy, events, market, dice), so a new roll in one does not shift the others.
- Game state in whole numbers only; changed only by actions. The one action so far is `wait`.
- Save and load, with a version number; unknown versions are refused.

## Out
Travel, jobs, trade, crew behaviour, screens, the language model.

## Done when
1. The same seed and actions give byte-identical saved state.
2. Saving part-way, loading and carrying on matches an unbroken run.
3. Extra rolls on one stream leave the others alone.
4. The data matches `tools/money-sim`.
5. A save of an unknown version, or a damaged one, is refused with a message.

Run: `game/tests/run.sh`

## Result (2026-12-13): all five met
901 checks pass. Five faults introduced on purpose in a copy (random state not saved, history lost on load, random formula altered, a price mistyped, a script error) each made the run fail.

Limits:
- `wait` is the only action and uses no chance, so the repeat tests add random rolls from the test itself. Check 1 is only fully proved once later features add actions that roll.
- Tested on this Linux machine only; "byte-identical" across other systems is not checked.
- Saved history is kept but not validated or replayed.

The data in `game/data/` is edited by hand from here. It came from `tools/money-sim/export_f1.py`, which also writes `tests/fixtures/expected.json`. If a price or journey is changed on purpose, edit that fixture too or drop the check.

`tests/fixtures/save-v1.json` is a kept save. A change to the save format means a new version number and a new file (`godot --headless --path game -s tests/make_golden.gd`).

## Stages (`staged_implementation.md`)
Stages 1-3 are the tests on this branch, stage 4 is the branch itself, and stage 5 is the merge after the operator's review.

## Note for F5
Crew `portrait` names point at files in `images/`, outside `game/`, so the game cannot load them yet.
