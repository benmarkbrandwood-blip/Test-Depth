# G15 E6: the other eleven systems, as data

**Status:** started 2026-12-17. Part of `docs/plan-g15-expansion.md`. Follows the bot run (`docs/plan-g16-bot.md`), as the operator asked.

## 1. What this builds
Systems S2 to S12 (Cairn, Vossen's Gap, Ceder, Terrace, Gloam, Ashfall, Brine, Meridian Cross, The Scatter, Choir's Vigil, Lantern), each with 3 to 5 places, prices for all ten goods, jobs, and a lane to the rest of the map. Halden Gate (S1) stays as it is. About 45 new places and 100 new jobs.

A system is **built, not typed in**. A hand-written spec (`tools/world/systems_spec.json`: names, location types, who runs the market, how far out each place sits, the lane, and one signature job per system) goes through a builder (`tools/world/build_systems.py`) that works out the travel times, the prices, the plain jobs and the map positions. Then the result is hand-checked and the validator (`tools/world/validate.py`) must pass.

## 2. Decisions taken (no operator question needed; each follows an earlier decision)
- **Real systems win** (design 4.3). The spec follows `tools/world/real_systems.json`; the distances there set the order of places and the length of legs.
- **Lanes, not a galaxy map.** "Multi-system route planning later" (O8). Each system joins the home system by one lane, from one of Grenzstern's lane heads, and the far systems hang off the near ones (Cairn off Halden Gate, Ceder off Vossen's Gap), so the lane days in design 8.2 hold (Cairn 7, Ceder 8 from Haven's side).
- **No new factions.** A place's `faction` is its *trade* faction (the six that already exist plus Haldmark: brokers, guild, union, consortium, syndicates, choir, haldmark). The sovereign (Arc Concord, Verdant Compact, Tidal Reach and the rest) is a label on the system only until E7 (Standing and Notoriety). So saves keep the same standing keys and old saves load unchanged.
- **Prices from the place's nature** (design 6.3): a place pays most for what its own nature makes impossible, and sells cheapest what it makes. A fixed table per location type, a small steady jitter per place and good, and sell = 88 percent of buy (as now).
- **Jobs.** Each place offers a short hop, a longer hop, and (at lane heads) the lane jobs; pay follows the same cost-plus-days rule the bot run found sound (about 130 to 200 net a day). Each system gets **one hand-written signature job** with a decision (R4).
- **Nothing outside the ship's system draws from the random generator**, so every old game and replay stays the same.

## 3. Stages
| Stage | What | Done |
|---|---|---|
| E6a | Spec and builder; a dry run into a scratch copy; validator; hand check | |
| E6b | Merge into `game/data`; the map shows several lanes from one head; the finance page lists only this system's places; tests; bot run across the lanes | |
| E6c | Record results; set the picture needs for E10 | |

## 4. Not in E6
Pictures for the new places (the dock picture stands in until E10); standing and notoriety per faction (E7); storylet jobs and gates (E8); minigames (E9); hiding lanes until the player has heard of them (open: all lanes show from the start, which may overwhelm a new player; judge in play).

## 5. Results
(none yet)
