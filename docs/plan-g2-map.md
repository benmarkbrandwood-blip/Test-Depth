# G2: the map, forfeits and repayment places

**Librarian type:** plan
**Status:** approved as part of `game-slice-test-plan.md`, 2026-12-14.

| Row | Change | Where | Test |
|---|---|---|---|
| 9a | The map marks the ship between where it left and where it is going. The journey's start is saved (save version 7; version 6 saves are refused, as older ones always have been) | `jobs.gd`, `save.gd`, `map_view.gd` | Marker at the right fraction of the way |
| 9b | A dot at the job's destination and at each place a debt can be paid, each with days left | `map_view.gd` | Marks match the state |
| 9c | A job pays less per day late, as before; 3 days after its due day it is forfeit: no pay, standing -1, or -2 for a faction job (`j05`, `j08`), which closes that faction to you. The offer says so | `jobs.gd`, `jobs.json`, `rules.json` | Forfeit on the right watch, also at arrival; countdown shown |
| Loans | Each lender is paid only in certain places: Vell at Haven, Kilnholm, Rafe; Dace at Haven, Greenreach, Saltmere. Borrowing and rolling over work anywhere | `money.gd`, `rules.json` | Refused elsewhere; random games still end |

## Money balance
`tools/money-sim`, all debts including the final payoff only where the lender is paid; personalities head for such a place when a debt nears due.

| Finish rate | Easy | Medium | Hard |
|---|---|---|---|
| Before | 69.0 | 51.9 | 31.6 |
| With repayment places | 68.1 | 50.2 | 29.8 |
| Target | 70 | 50 | 30 |

Missed payments rise by about a third (easy 1,550 to 2,173). **Forfeits have no balance evidence:** no simulated player wanders or waits, so none ever forfeits.

## Results
Built 2026-12-14; full tests pass. Saves from before this step (version 6) no longer load.

**Repayment places (operator, 2026-12-20):** both lenders are now paid from anywhere the ship lies. This replaces the set places from G2.
