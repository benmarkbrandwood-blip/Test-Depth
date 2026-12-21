# G32: chapter 5, the Moons (plan only, not built)

**Librarian type:** plan
**Status:** the operator answered 2026-12-21; the answers are in `design-draft-endgame.md`. Waiting for a build go-ahead and the last open answers there.

| # | Question | Answer |
|---|---|---|
| 1 | Where are the Moons? | Far apart, and talked of in bars and on the ship long before a visit |
| 2 | The liturgy phrase? | Open (see the end-game draft) |
| 3 | The trials? | Evidence gathered in play (drones, a captured host, boardings, relics), never instant |
| 4 | Hollow? | Went cold, not quiet: resonance without heat (end-game draft §1 and §3) |
| 5 | Relics unlawful? | Yes, at places the Choir holds |

## Built since (2026-12-21)
The Moons as data (`game/data/moons.json`), Hollow heard of when the host is gone, a map mark for each Moon heard of, the Hollow conversation (six lessons, drawings made by the game, typed or chosen answers, the others speak after two misses, the model may reword the first line), the blockade back for 30 days when Hollow has told the others, and the ship giving the hints once a Moon is met. Save version 36.

Chapter 4's raid (silent arrival and a guard fight), the blockade on Haldmark, two blockade-running jobs.

## Built (second pass, 2026-12-21)
The four trials, counted from events already in the game, shown on the Dock page under "The Moons", with the ship's hints for each. A saved-game maker for the Hollow page: `game/tests/make_hollow_save.gd`.

## Built (third pass, 2026-12-21)
The relic law in Choir's Vigil and Command's errand to Cantor (`game/core/choir.gd`, `game/data/choir.json`).

## Still to build
The rest of the Choir chain (the phrase is heard once, in the errand, and is not yet used), the ship's consent and the other endings. (Gifts and chapter 6 are built: `plan-g34-harmonic.md`.)

## Build order (original)
1. Moon chatter (bars, ship talk, cargo rumours) from chapter 2.
2. Comms indicator and Brandt's overdue call.
3. The ship's line everywhere.
4. The Choir chain and the first Moon with its trial; then the others; then Hollow's conversation with pictures.
