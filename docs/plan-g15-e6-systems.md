# G15 E6: the other eleven systems, as data

**Audit 2026-12-27:** built. Decisions in section 2 stand. Newer: pictures were added after (night docks, faction markets and docks, bar kinds); see `game/art/pictures.json`.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (later):** the fringe systems (the Scatter, Ashfall) are where raiders now lie in wait (`plan-g38-piracy.md`); their ports each have a market and a dock picture by faction.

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
| E6a | Spec and builder; a dry run into a scratch copy; validator; hand check | done 2026-12-17 |
| E6b | Merge into `game/data`; the map shows several lanes from one head; the finance page lists only this system's places; tests; bot run across the lanes | done 2026-12-17 |
| E6c | Record results; set the picture needs for E10 | results below; picture needs wait for E10 |

## 4. Not in E6
Pictures for the new places (the dock picture stands in until E10); standing and notoriety per faction (E7); storylet jobs and gates (E8); minigames (E9); hiding lanes until the player has heard of them (open: all lanes show from the start, which may overwhelm a new player; judge in play).

## 5. Results
**Built 2026-12-17.** 11 systems, 43 places (52 in all), 119 jobs (139 in all, 17 with a decision), 12 lanes: Haven to Halden Gate, Brine (4), Lantern (4), Meridian Cross (5); Greenreach to Terrace (5); Kilnholm to Vossen's Gap (4); Rafe to Ashfall (5), Gloam (6), The Scatter (6); Sanctum to Choir's Vigil (7); and from the new systems Bulwark to Cairn (4) and Tollhouse to Ceder (4). Validator: 0 hard failures. No new factions, no save change (old saves and the operator's saves load as before). All tests pass. The builder is `tools/world/build_systems.py` (run once; `--out DIR` for a dry run); the choices are in `tools/world/systems_spec.py`.

**Bot run on the new world (600 games, sandbox, 90 days):** no stuck game, refused action, negative cash or script error. The careful jobber bot now ends day 90 at a median net worth of about +11,900 (it was +1,700 on the one-system map), because a ship never has to wait for work: every place offers two jobs and every lane has jobs both ways. **This is a big rise in how generous the game is for a good player** (the weak bots are as poor as before). Left as it is for the operator to judge in play; if it is too easy, the cheapest fix is the lane pay (about 160 net a day now) or fewer jobs per place.

**Hand-check notes:** the one-day hops pay 110 net as the builder's floor; signature jobs on one-day legs were cut to about 250 net a day. Port names are single common words (Hush, Hollow, Pall, Tally, Quad...): the ship's small talk is refused if it uses one, which only means the written fallback shows. Places have no pictures of their own (the Haven dock picture stands in); lanes now stay shut until the spy is off the ship (the lanes-open card explains them; route planning follows a far place leg by leg), and 12 places have their own pictures (`plan-g18-pictures-all.md`).

## Status note (2026-12-23)
Update: the pictures for the new places were made later (`plan-g18-pictures-all.md`; one picture per place and per system); standing and notoriety are built (E7, `plan-g15-e7-standing.md`); the minigames exist (the jump duel, the hunt, the fight, the bar). Storylet jobs and gates (E8) and further minigames (E9) still wait. Lanes all show from the start (judged in play).
