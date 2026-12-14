# F9: playtest and polish

**Librarian type:** plan
**Status:** polish done, playtest waiting, 2026-12-14. Branch `slice/f9-polish`.

## Goal
Slice check 7: a new player finishes in 60 to 90 minutes and can solve the case.

## Polished before the first playtest
- A **Help** tab ("How to play"); a new game opens on it. Nothing in it depends on who the spy is.
- Board: "nothing against them yet" in place of "None".
- "Check the ship's record" renamed "Check records for tampering" (it sat among the record buttons).
- A search note's punctuation; a doubled "Something has happened" line; "0 crates" on espionage jobs; a double space.
- A play record: `playtest.log` beside the saves (`~/.local/share/godot/app_userdata/Test Depth/`), one line per action with the clock time. Not part of a save.

## The playtest
The operator knows how the game works, so their run is a **practice run**: it finds faults and rough edges. **Check 7 needs someone who has not seen it.**

Before playing: close FX Dashboard (the two models do not fit on the card together). Start from the Test Depth icon, or `game/play.sh`.

Write down, or let the watcher write:
1. Start and finish time (the play record also has them).
2. Solved, wrong, or ran out of days.
3. The first moment of not knowing what to do, and where.
4. Any time the game seemed to lie, cheat or hint.
5. Afterwards: when did you first feel sure, and why? Was anything dull? Was 5 questions a day too few or too many?

Watchers do not explain or hint. Do not hand a new player anything from `docs/playtest/` marked SPOILERS or FACILITATOR.

## Not done
- No autosave (play-structure §3 asks for one on reaching port and before a dive).
- No tutorial scenes or context hints (play-structure §5); the Help tab stands in.
- Length is unmeasured. An automated player that only investigates solves by day 9; how long a person takes is what the playtest is for.

## Practice run (operator, 2026-12-14)
From the play record: about 62 minutes, accused day 7, handed over day 9 ("exposed"). Inside 60 to 90 minutes, but the player knew how the game works, so check 7 stays open. Findings and the next round: `game-slice-test-plan.md`.
