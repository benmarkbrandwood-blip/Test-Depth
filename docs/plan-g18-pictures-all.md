# G18: pictures for everything (plan)

**Audit 2026-12-29:** the table in section 2 is as of 2026-12-17 and is kept as history. Since then: five plants (`things/plant-*`), so the botanicals row is no longer empty; eight lane events (`events/lane-*`); and Part 2's 19 scenes and 13 faces. `game/art/pictures.json` (557 records) is the full record.

**Audit 2026-12-27:** the list below is as of 2026-12-17. Since then the ship pictures grew (prey ships, a warship, ending ships) and every place gained dock, market and bar pictures; see `game/art/pictures.json` for the full record.

**Audit 2026-12-24 (night):** bar-room pictures were added (nine styles); the Helm now shows the ship going under.

**Audit 2026-12-24 (later):** since this plan: faction markets and docks and two broken-equipment pictures were added (see `skill-images.md`). The per-port system pictures here are unchanged.

Asked for by the operator (2026-12-17): "making images for all the locations, jobs, events (ship etc), including botanicals". This is the working list for stage E10 of `docs/plan-g15-expansion.md`. How a picture is made and filed is in `docs/skill-images.md`. Nothing here changes the game's rules.

## 1. Rules for every picture
- Z-Image Turbo, 1536 by 864, a fixed seed, recipe filed straight away with `tools/pictures/record.py`. No lettering, no people hinting at the spy, no weapons on people, no named designs.
- **Nothing that looks like the sea** (a first Kettle drew a ship with a funnel and was redone): prompts say "no boats, no sea, no ships with a keel or funnel" for stations and moons. The test that checks screens for sea words does not see pictures, so look.
- Places show the **ship laid over them** (`tools/pictures/ship_at.py`), in the same style as the six first ports.

## 2. The list and where it stands (2026-12-17)
| Group | Needed | Made | Still to make |
|---|---|---|---|
| **Places** (one per port, `images/places/<id>.webp` and `ship-at/<id>`) | 52 | 52 (all of them; the last 34 were made 2026-12-17 with `tools/pictures/record_places.py` and `places_e10.json`; some were redrawn because the first try showed a sea boat, a white border, or a real-Earth map) | 0 |
| **System hero** (one wide picture of each system's star and bodies) | 13 | 13 (`systems/<id>`; shown on the Course page when a system is picked; a few were cropped to remove boats, see `postprocess` in `pictures.json`) | 0 |
| **Job pictures** (the 17 jobs with a decision: shown when the choice appears) | 17 | 17 (`things/job-<id>`; shown by `pages.gd` when one exists) | 0 |
| **Ship faults** (omen and broken, per fault: recycler done) | 3 | 3 (array, harmonics, fin: broken and patched, set in `faults.json`) | 0 |
| **Relay station** (own picture; the wreck stands in) | 1 | 1 (`places/relay`) | 0 |
| **Events** (cuffed done; accident, boarding, snare, hunter exist) | 4 to 6 | 3 (cuffed; `events/lanes-open` on the lanes-open splash; `voyage/lane` for a way between systems) | a dark arrival (E7) |
| **Botanicals** (garden worlds, biosamples, rare plants: needs the biosample goods, E-later) | about 8 | 0 | wait until the goods exist; 4 plants, a lab bench, a garden-world landing site, a camp |
| **Pods** (ten pods) | 10 | 10 | none |

About 80 pictures in all, at 1 run each (a redo one in six): two days at the 200-runs-a-day rate measured before. The ship composites are free (ImageMagick on this machine).

## 3. Order
1. Places for the systems the player meets first: Halden Gate (Slipway, Respite), Lantern, Brine, Meridian Cross, Vossen's Gap (the others of each system next).
2. The rest of the places.
3. Job pictures, then fault pictures, then system heroes.
4. Botanicals when the goods are in.

## 4. Checks
`tests/ui.gd` loads every picture a screen can ask for; adding a place picture needs a line in `tools/pictures/ship_at.py` (its position of the ship) and a run of `tools/pictures/to_game.py`, then `godot --headless --path game --import`.

## Status note (2026-12-23)
Update 2026-12-23: botanicals now exist as goods (G19, `plan-g19-botanicals.md`); check the table against `game/art/pic/` before relying on it. Open and wanted: the one dock picture is still used in every dock, and the market and other pages share one picture each; see `todo-ideas-2026-12-23.md` T4 for a place-by-place set and the subspace entry and exit pictures.
