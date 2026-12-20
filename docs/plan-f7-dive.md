# F7: heat clock and Silent Running

**Audit 2026-12-20:** built and merged; the status line below is as first written.

**Librarian type:** plan
**Status:** building, 2026-12-13. Branch `slice/f7-dive`.

## Goal
One tense scene where the ship hides under a hunter: heat builds, noise gives it away, and the player's orders decide the cost.

## Heat sabotage, settled
A tampered heat sensor **reads low**, so the crew believe they have longer and surface too late. This agrees with the design bible (8.6, "the dive ends sooner than shown"); the slice plan called the logic backwards, but no note of the backwards version was found in `docs/`. The slice does not simulate the sabotage: the spy takes no part in the scene.

## The scene
- Once a game, halfway through the second, third or fourth journey (chosen from the game number, not the spy case). Waiting stops there.
- Nine turns. **Search** and **heat** both run 0 to 10; either reaching 10 means the ship is found.
- A sweep passes every third turn. Listening reveals which.
- One order a turn: run quiet, listen, drift away, vent heat. Each shows a band (Safe, Risky, Dangerous) worked out by the same rule that decides it.
- **Clean** (search 2 or less): the crew's spirits rise. **Costly:** 150 cr of repairs. **Found:** forced up, 400 cr, morale -1, two more days with their wages and fuel. No saving during the scene (play-structure §3).
- Running quiet all nine turns is always Costly, never worse.

## Heat
**The slice plan's heat clock is not built.** Heat exists only inside the dive and starts at 0. Journeys have no heat or surfacing of their own. Open for the operator: cut it, or add heat that rises at sea and is vented in port (the dive would then start at the ship's heat, and the all-quiet guarantee would need a cap).

## Out
Crew stations and skills (play-structure §8.1), spy actions, pursuit, the other scene types.

## Done when
1. All-quiet is Costly in every game; other orders can reach both Clean and Found.
2. No shown band is ever wrong about what follows.
3. A save mid-dive reloads and continues the same; random games still end.
4. Every order has a button.

## Result (2026-12-13)
All four met; 17 rules broken in copies each fail a check. Over 600 games: all-quiet was Costly every time; a sensible player (listen once, quiet on the sweep, drift otherwise, vent when hot) got Clean in 273; random orders were Found in most. The best possible play is Clean about 72% of the time.

Tuned before first use: venting on a quiet turn adds 0 to 1 noise (it added 1 to 2, which capped the best play at 45%).

**Open:** the screen shows whether each sweep passed, so a player can work out the rhythm without Listen, while the bands still treat it as unknown until Listen is used. Listen is worth little; the 72% figure is a lower bound for a player who tracks the sweeps.

Saved games are version 6.

## Operator decisions (2026-12-14)
- **Heat matters only during dives.** What is built is right; no heat clock over ordinary journeys. Closes the open item above.
- The scene and listening are confirmed. Hunters are to be expected: this is a ship of war and the parasites want it, as do other factions.
- **Later, not built:** the player also dives by choice on smuggling and espionage jobs (intercepting radio and messages). The dive makes the job go better (not found out), and raises **exposure**: the chance the opposition find the ship when people report the heat anomaly.
