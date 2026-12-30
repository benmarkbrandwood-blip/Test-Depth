# G74: the Log is written down

Operator, 2026-12-30: "I've just noticed the game log only goes up to day 8. please check that, seems like a fault. saved in slot 1".

**Cause.** Nothing was kept. Each time the Log was opened, the whole game was played over again from the seed and the list of moves, and the Log was what that second game said. If one move was refused the second time, most of those after it were too, and the days stopped. In this save it was the career: Quick storyline is a setting outside the save, so the second game was not yet offered one. Any change to the rules during a game did the same.

**Now.** Everything told is written down at the time, with its day, in the save (`game.told`, by `_write_log` in `game/ui/main.gd`). The last 4,000 lines are kept; the page shows 200 at a time. The save format is still 38: a save without a Log is given an empty one, and an empty one is not written.

**A game already begun.** What was told before cannot be had back. The page lists the trips and jobs from the list of moves, in order, without days.

**Still so:** `game/tests/replay.gd`, used on fault reports, plays a game over again and has the same limit. It says so when it happens.
