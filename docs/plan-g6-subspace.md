# G6: under way in subspace

**Librarian type:** plan
**Status:** approved as part of `game-slice-test-plan.md`, 2026-12-14. Numbers are proposals.

Built in this order, so the pictures come last.

| Row | Change |
|---|---|
| 6 | A new game starts in space, one day out from Haven, leaving the wrecked station. No market, jobs or lenders until docked. A rules flag turns this off for tests |
| 4 | A Signals room on the ship map, with the **EAR** (Emission Array Receiver): the ship's only sense while under. The watch on it cycles among the crew aboard, and they report at the Helm. It is not a case room, so no case changes |
| 5 | Two routes pass close to a sun. Under there, listening learns nothing; **Active search** does, and is loud |
| 5 | **Pursuit**, the hunters' interest: active search and intercept jobs raise it. At 3 it brings a hunter on the next journey, and resets. Shown in the top bar |
| 23 | Two intercept jobs: halfway there the ship goes under to wait for a courier drone. Listen to learn when it passes, then **Capture** on that turn. Miss it, or be forced up, and the job is lost with standing |
| 11 | A picture of the ship on leaving port, one of several, with a button to go on. Simple vector art; the choice does not use the game's dice |

Save version 11. `tools/money-sim` does not model intercept jobs or pursuit, so they have no balance evidence.

## Results, 2026-12-14
Rows 6, 4, 5 and 23 are built; the pictures (row 11) come last. Full tests pass and the case for game 2026 is unchanged.
- No wages or wear on the opening day. A hunter due on an intercept run is met while waiting: one dive.
- Sun routes: Rafe to Sanctum, and Haven to Kilnholm.
- The two new typed orders were understood in all 8 phrasings tried.

Row 11, 2026-12-14: built in plain shapes (`game/ui/voyage_view.gd`): ringed planet, rocks, gas cloud, station, and a sun on the two sun routes. To be replaced by drawn art if wanted, once an image tool is connected.
