# G79: trouble in the crew that's worth looking into

**Librarian type:** plan
**Status:** built 2026-12-31. For the next version; no packs yet (operator: "We'll keep finding more problems as we play and then do it all in one go").

Adds to `docs/plan-g39-crew.md`. The operator asked what "Look over (somebody's) room and records" was for. It was the early warning for crew troubles, but it did next to nothing: every trouble came out by itself in two days, before it could cost anything, the button was always there for everybody, and the only sign (a line in the watch report, 45% of days) named nobody.

## What it does now
- A trouble stays hidden for up to five days (`notice_days`), and the people in it come forward less often (`come_percent` 12 a day, was 30). Hidden or not, it costs 1 morale every third day.
- A day or two after it begins there's **a clue**: the sign of it, and three people it could be (`matter_clue`, `clue_names`). The dice don't look at who the spy is.
- The clue stands at the top of the **Crew** page until it's settled who it was, with a star by the names, and a star on the tab. The tab no longer lights up for a trouble there's no sign of.
- **"Look over ..."** is offered only for the people the clue names, once a day. Somebody it isn't is left out from then on; when nobody else is left, the Captain knows (`matter_left`).
- Found before the third day (`early`), a quiet word or sitting two people down together works 95 times in 100, taking to task 80. After that the odds are as before.
- **A word is offered only once the Captain knows who it is** (operator: "otherwise players might just keep pressing that button anyway"). "Have a friendly word, to keep things easy" is gone from the page. Pressed every ten days for each of the crew it stopped all trouble. The move still counts, because older games have it in their history.
- Several days may pass at one press of Wait: a trouble costs nothing in the same press that first tells of it.
- The clues have left the watch report, which now tells of faults, mood and money.

## Saves
Two new optional keys on an open matter (`clue`, `early`); no new save format. A hidden trouble in an older save gets its clue the next day.

## Checked
`test_matters` and `_test_clues`; the Crew page in `tests/ui.gd`. The job bot looks into clues as a player would.
