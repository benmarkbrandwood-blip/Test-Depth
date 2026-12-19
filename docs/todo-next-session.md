# To do next session

**Librarian type:** plan
**Written:** 2026-12-17, at the end of a session. Everything below is committed and pushed up to `59ac2ce`; tests passed.

## Start here
1. Re-read `CLAUDE.md` and `docs/project-guide.md`. Run `git log -5` and `git status` (only `images/sheets/sys-fix.jpg` should be untracked; it is a stale contact sheet, safe to delete).
2. Tests: `cd game && tests/run.sh` (5 to 10 minutes; run it in the background and wait for PASSED or FAILED).

## In the operator's order
1. ~~E7b: dark arrival~~ built 2026-12-19, with the widening and the job-done card below.
2. ~~E7c trade and war states~~ built 2026-12-19 (only after the lanes open).
3. ~~E7d supply check~~ built with E7c, as the check on blockades. Next: settings page, then the turn-based jump duel (G20 H2).
4. ~~Settings page~~ built 2026-12-19; **the operator to confirm the Easy and Hard numbers** (`plan-g17-settings.md`).

## Operator's notes of 2026-12-19
- **E7b widened** (`plan-g15-e7-standing.md`): silent run on any leg, crew protest and hunters when there is no reason, no inspection when unseen.
- **Job-done splash screen:** a card the player closes when a job is delivered (there was no clear notice).
- **Hunters, the jump duel, hunting in subspace, battle music:** `plan-g20-hunters-and-duel.md`. Turn-based first (decided 2026-12-19). **Later: the real-time version** (steer, Enter to jump), as a front end over the turn-based duel.
- Intercept (message drone) jobs exist: j20 Haven to Rafe, j21 Kilnholm to Saltmere. Snare jobs: j22, j23.

## Botanicals (G19, `docs/plan-g19-botanicals.md`)
- **B4:** a botanist style for the bot, then a balance run (600 botanist games against 600 jobber games at day 90; adjust buyer prices, not rules). Record the result in the plan.
- **B5:** pictures, about 8: five plants, a lab bench, the planetside survey, the landing site. Redo the Verge place picture (it came out as an odd tree-ball). Show the plant pictures on the take chips.
- Check later: biochemicals as a restricted good (not built); buyers list in `expeditions.json` may need more place kinds.

## Other careers on the same recipe
- **Relics and tech:** a new kind in `expeditions.json` (asteroid belts, unsettled worlds), plus a pod (scanner or salvage) in `pods.json`.
- **Kidnapping, tracking, bounty hunter, assassin:** none built. Designed in `design-systems-expansion.md` (J14, J16, J18, J19, J26, L18, M1). Start with following a ship in subspace. Write a short plan first.

## Pictures
- About 175 of roughly 200 daily runs were used on 2026-12-17; the allowance resets each day. Ask before going over.
- Brine system picture reads a little like a seascape (an ocean surface with spheres on it). One redo as an orbital view would fix it.
- Event pictures still missing: a dark arrival (needs E7b), a long crossing.
- Update `docs/plan-g18-pictures-all.md` counts when pictures are added.

## Operator's own items
- Stability AI registration, and the developer name in `game/data/credits.json` (a placeholder now).
- Auditioning the music; adding `game/legal/` to the export filter.
- Play the real game once: nothing built this session (system pictures, lanes-open splash, garden worlds, planetside visit, notoriety labels) has been seen in the running game, only in tests.

## Housekeeping
- Add `docs/todo-next-session.md` to `docs/_docs_index.md` if the librarian asks.
- `CLAUDE.md` section 2 does not yet mention E7a, G19 or save version 17; update it when E7 is finished.

- 2026-12-20: jump duel (G20 H2) built. Next: play it in the running game; then H3 (subspace hunting) and H4 (battle music, duel pictures).

## Operator's notes of 2026-12-20
- Money chart, pods on the Ship map, a Bar, injuries and a Medic tab, crew death and new hires, and a botanist who starts without a lab: all in `plan-g21-life-ashore.md`, not built. Suggested order: money chart, ship-map pods, botanist start, bar, brawl, medic, death.
- Opening credits with the universe backstory: operator notes at the end of `design-draft-narrative.md`, not built.
