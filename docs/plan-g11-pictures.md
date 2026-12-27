# G11: pictures in the game

**Audit 2026-12-27:** built. Newer: a dock or market picture of the faction that holds the port (`Pages` picks it; plain where none), 20 market, 20 bar and 16 dock pictures in `game/art/pic/places`. The rules below still hold.

**Audit 2026-12-24:** pictures added since: intro panels 1 to 12 (`images/intro/`), `voyage/fold-in`, `voyage/fold-out`, `events/scanner-room` (`plan-g35-intro-story.md`, `tools/pictures/t4_prompts.json`). `game/art/pictures.json` now has 387 records. Still missing: the Snare, full views of the rest of the crew, finds from expeditions, broken-equipment pictures and pictures that differ by place. (Earlier audit: 2026-12-20:** built. Art still missing: the Snare, full views of the rest of the crew, finds from expeditions. No chapter step waits on them.)

Asked for by the operator (2026-12-14): work all the new pictures into the game, with composite
pictures such as crew in the ship's rooms. Sources are under `images/`; recipes are in
`game/art/pictures.json`; how to add more is in `docs/skill-images.md`.

## Files

`tools/pictures/to_game.py` copies the pictures the game uses, made smaller, into `game/art/pic/`.
Reference views and review sheets stay out of the game. Run it again after changing a source.

## Where each picture shows

| Screen | Picture |
|---|---|
| Start menu, opening story | the ship; the wrecked station |
| Dock | ship at the port and the port's dock hall; the wreck when adrift; the voyage while travelling; the target ship during a boarding; the recycler broken or patched; a face for each replacement offered |
| Departing | the ship against one of the voyage backdrops (replaces the drawn shapes; same rule for which) |
| Market | the market hall |
| Money | the two lenders |
| Ship | the chosen room, empty; below it what an inspection of that room found, once inspected |
| Ship map | the chosen room, empty |
| Crew | the face (the replacement's, once hired); the person at their post; the locker, and after a search what was in it |
| Officers' Mess | everyone aboard, in the mess |
| Helm | the hunter or the messenger drone; whoever is on the EAR, in the Signals Room |
| Ending | the brig |

Composites are laid together on screen (`game/ui/scene_view.gd`): a room picture with the crew
cut-outs over it, so hired replacements and empty posts are right without a file for every case.

## Spoiler rules

- A picture of evidence shows only when a note the player holds says it: an incident scene and a
  trace after `inspect`, a locker's items after `search`.
- No picture is chosen from who the spy is.
- Room pictures on Ship and Ship map have no people: who is where is what the player must work out.
- Crew appear only at their own post (by job title), in the mess (everyone aboard) and on the EAR
  (`Dive.on_array`). Never in an incident picture.

## Not changed

No game rules, save format or dice. Incident pictures are matched by the report's wording to
`picture` in `data/spy_case.json`.

## Checks

`game/tests/run.sh`, plus in `tests/ui.gd`: every picture the screens can ask for loads; nothing
about an incident or a locker shows before its note; departing still changes nothing.

## Redrawn (2026-12-15)

Saltmere station, Sanctum and the rec room were redrawn once the picture service came back
(seeds 1123-1125) and the composites rebuilt. The rec room now shows the box closed, with a few
loose cards on the table (harmless; not a clue).
The market (seed 1131, blank awnings and crates) and the courier (seed 1132, now a capsule ship, not a jet) were also redrawn.

## Second round of fixes (2026-12-15)

- Haro redrawn in a plain teal work coverall, no badges or bars (seed 1141); all seven views redone, left view is the right view mirrored (safe now there are no badges); cut-out redone.
- Ore carrier redrawn as a lattice-frame hauler with engines, not a sea freighter (seed 1152).
- Route-moved chart has no lettering (1143); armoury cage is visibly forced, padlock cut and on the floor (1154); heat sensor has no gauge (1155, cropped).
- Sanctum is now a waystation, a spacecraft with a bell-shaped tower and no church (1146). Saltmere and Sanctum composites re-placed so the ship clears the station.
- Ship top view is now a true plan view (tilting the master once more, seed 1171). Bottom is still a worm's-eye view from the nose.
- Old SVG portraits in `game/art/crew/` removed.
- Not fixed: unseen sides are still invented by the model; the photographic style of the people, rooms and places (the ship master is painted) would need all ~180 pictures redone from scratch, about a day of runs, and the crew views would change.

## Third round (2026-12-16)

- Ship redrawn with photographic wording ("Hyper realistic photograph, ultra detailed ... black starry space"), same seed 1907; views, cut-outs and every ship-at/voyage picture rebuilt. The painted first version is in git history (commit e552389). Left view is the right view mirrored (the turned one grew lettering). Small flaw: a short spike at the bow, which the prompt said no guns to.
- Keel room redrawn around a tall vertical warp-drive tube with glowing rings, no horizontal cylinder that read as a torpedo (seed 1201). Wording was our own; reference ideas came from a web search on warp-core room designs.
- Map page now has a spiral galaxy behind it (`backdrops/galaxy`, seed 1221), drawn in `game/ui/map_view.gd`.

## Still to make (to-do, 2026-12-17; nothing here is made yet)
Found by checking `game/art/pic/` against the pages and events, and from the operator's notes (`random thoughts.txt`). Making them needs a go-ahead before any run (see `docs/skill-images.md`).

| Need | Why | State |
|---|---|---|
| **Crew Vass (medic), Lindqvist (signals), Marsh (cook) and the mercenary Reck**: front view, turned views, face and cut-out, as the first four have | The full crew is seven plus Reck (`design-systems-expansion.md` §2.2); `images/` has only old drawn placeholders (`crew-vass.svg` and so on) for them | Missing |
| Old `images/crew-*.svg` placeholders | Replaced by the above | Remove once the new crew exist |
| **The Snare: subspace collapsing in front of a ship** | The boarding job's best moment has no picture | Missing |
| **Message drone** as a thing in flight (the intercept jobs) | `things/drone` is shown while waiting; the intercept itself and the capture have no picture | Check `things/drone` first; may need a second view |
| **Boarding**: the cutter docked to the stopped ship; the loot | The boarding page has no picture | Missing |
| **Customs inspection** and **the assassin's attempt** | Events with only text | Missing |
| Replacement crew (Haro, Krol, Bakker, Castell, Anand, Varga, Brun, Rennick) | Faces exist; no full views | Fine for now: they show as faces only |
| Night-out venues, cafe with the Haldmark officer, per-place markets | For the expansion; wait for `design-systems-expansion.md` to settle | Not yet |
