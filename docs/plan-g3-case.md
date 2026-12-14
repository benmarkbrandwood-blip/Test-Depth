# G3: a harder case, and getting to know the crew

**Librarian type:** plan
**Status:** approved as part of `game-slice-test-plan.md`, 2026-12-14.

## What changes
| Row | Change |
|---|---|
| 20 | In half of games, at **both** incidents 3 and 4, the spy really was in the mess or bunks for part of the watch: the record is true and backs their claim. That room is otherwise empty. One innocent, asked who they saw, says they passed the spy in the central passage |
| 20 | On watches no report covers, anyone may be seen by anyone, the spy included, so a sighting is not guilt by itself |
| 20 | New support for a charge: "seen in the passage during an incident". It can also be put to them |
| 18 | Habits are asked about **others**: "Teller, tell me about Kovac". Nobody describes themselves. Everyone, the spy too, describes others truthfully: a lie here could be caught by a majority on day 1 and name the spy too early |
| 8 | "Where are you from?": free, once per person, the same answer every game |

Save version 8 (notes gain `who` and `passage`). The twist and the sightings come from a separate random stream, so who the spy is and what happened do not change for a game number. One shared rule (`Strength.passed`) says a sighting cancels a record, for both the Board and the checker.

G6's Signals room must carry a flag so the case leaves it out; adding an ordinary room would change every case.

## Fairness, proved over 10,000 game numbers
- Every case passes the checker, which now drops a record's alibi for anyone seen in the passage that watch.
- Nothing before the third report narrows it to one person, sightings included.
- A player who only compares mess and bunk records solves at most 6 in 10 (operator-adjustable).
- The careful bot solves at least 95 in 100 and no innocent ever looks Conclusive.

## Not here
The Signals room and the array watch stay in G6: the array is manned only while under, when no watches pass, so it does not touch the case.

## Results, 2026-12-14
- 5,039 of 10,000 games are the harder kind; records alone solve 4,961 (target: at most 6,000).
- The careful bot solves 300 of 300 (median day 9, 95th percentile day 12) with no wrong accusation. It now asks who was about on a used watch before asking for alibis.
- Typed orders 187 of 206, median 242 ms.
