# G1: screens

**Librarian type:** plan
**Status:** built 2026-12-14, not yet played. Screens only: no rule, case or save change.

| Row | Change | Where | Test |
|---|---|---|---|
| 2b | "Treat" reads "night on the town" everywhere the player sees it. The action keeps its inner name, so old saves load | `words.gd`, `pages.gd`, `core/ship.gd` message, `narration.json` (made again with the skill), `llm/reader.gd` | No screen says "treat"; typed orders measured again |
| 3 | A dive shows "UNDER: the ship is in subspace" and a different backdrop. Ordinary travel does not | `main.gd`, `pages.gd` | Shown during dives only |
| 10 | Market shows each good's average buy and sell price over all places, and says "cheap here" or "sells well here" when it differs by 5% or more | `core/market.gd`, `pages.gd` | Averages match the data |
| 16 | A Notes tab: free text, written to a file for that game number as you type. Not part of a save or the replayed game | `main.gd`, `pages.gd` | Survives redraw and reload; a new game is blank; the game state is unchanged |
| 17 | During silent running every tab can be read; only the dive orders act. A Helm tab holds the orders | `main.gd`, `pages.gd` | Other buttons are disabled |
| 22 | A Ship map tab: a deck plan drawn from the room data. Click a room to see what is in it and what it records | new `ui/deck_view.gd`, `rooms.json` | Every room drawn; sensors and logs match `spy_case.json` |

The rotating watch on the array comes with the Signals room in G6. The operator accepted "EAR: Emission Array Receiver", to be explained where it appears.

## Results
- Full tests pass; each new rule was broken in a copy and caught.
- Typed orders: 184 of 203, median 261 ms.
- The operator accepted two wordings for the missed night out.
