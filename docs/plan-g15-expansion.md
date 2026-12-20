# G15: the expansion plan (Grenzstern, more systems, the modular ship)

**Audit 2026-12-20:** E0 to E7 built (E3 moved each system's constants into `systems.json`; E5 built bays and pods with one bay, the abandoned station, faults and the job director). E10 pictures of places, systems, jobs and faults made. E8 (storylets) and E9 (minigames, boarding headcount) wait.

**Librarian type:** plan
**Status:** written 2026-12-17. E0 built. E1: the new ship and four modern rooms are **in the game** (see E1 "Wired into the slice"); the pods, heat versions and old-look leftovers are still to do. E2 started (validator). Everything else waits.
**Design reference:** `design-systems-expansion.md` (the accepted design; this file is how to build it, in order). Follows `staged_implementation.md` (prototype, dry run, test, copy, release; one stage at a time, sign-off between).

## Rules for the whole plan

1. **No change to how the game plays before the playtest.** Stages marked **DATA** or **SPEC** change no play and add no saved fields. Stages marked **AFTER PLAYTEST** change play and wait for the operator's go-ahead.
2. **One stage at a time**, each with its own tests; the full suite must pass before the next starts.
3. **Pictures cost the operator's Hugging Face credits.** Nothing is generated without a yes (counts are given in E1).
4. **Credits stay complete** (`game/data/credits.json`): any new model or tool is added in the same change.
5. **Canon wins** (`design-findings-v0.3.md`): no ship battles, shields stop guns, Resets re-roll politics and not the map, the game owns the facts.
6. Decisions already made by the operator (2026-12-17): the slice system is **Grenzstern**; the one-bulk-body rule is **declined** (real system data wins); R7 (tips and a contraband contact) is **declined**; the map does **not** change between Resets (O5); boarding headcount depends on the boarded ship's size (O9); the ship becomes modular and looks less like a submarine; more ship faults than the recycler; an abandoned asteroid station can be claimed as storage.

## Stage table

| Stage | What | Kind | Gate | State |
|---|---|---|---|---|
| E0 | Grenzstern as data (`systems.json`, map spots from data) | DATA | none | **built** |
| E1 | The modular ship: written spec, picture plan, room text | SPEC, then pictures | pictures need a yes | **spec written** |
| E2 | World builder and validator in `tools/world/` (real system data) | TOOL, no game code | none | to do |
| E3 | Grenzstern's other data moved out of code (travel, rules names) | DATA | after E0 | to do |
| E4 | Halden Gate by hand, then rerun the money simulator | DATA + TOOL | after playtest (done) | **built 2026-12-17** |
| E5 | Pods, bays, the asteroid store; ship faults in a job director | PLAY | after playtest (done) | **built** 2026-12-17 (E5a to E5f) |
| E6 | Systems S2 to S12 as data, from the builder | DATA | after E4 | **built 2026-12-17** (`plan-g15-e6-systems.md`) |
| E7 | Standing and Notoriety, trade and war states, supply check | PLAY | after E5 | E7a to E7d built (`plan-g15-e7-standing.md`) |
| E8 | Jobs as storylets; crew-gated options; heat and fuel columns | PLAY | after E5 | waiting |
| E9 | Minigames folded into the scene engine; boarding limit by hull | PLAY | after E8 | waiting |
| E10 | Pictures for each system (tiered) | ART | needs a yes per run | **started 2026-12-17** (12 places done; list in `plan-g18-pictures-all.md`) |

---

## E0: Grenzstern as data (built, 2026-12-17)

**Why:** the slice system's name and its map positions were constants in code (`map_view.gd` `SPOTS` and `WRECK`). More systems need them as data. This moves them with no change to play.

**Done:**
- [x] `game/data/systems.json`: id `grenzstern`, name "Grenzstern", meaning "Border Star", sovereign, its six ports, the wreck's map place, each port's map place.
- [x] `core/game_data.gd` loads it; `home_system()`; `spots` and `wreck` read from it; checks: every port is in exactly one system, every map spot is one of its ports, and every port has a spot.
- [x] `ui/map_view.gd` reads `data.spots` and `data.wreck` (the constants are gone).
- [x] Tests: `tests/run.gd` (the system is Grenzstern, every port has a place, two bad-data cases are refused); `tests/ui.gd` uses `view.data.spots`.
- Not saved, not in the save file (no version bump). Player-facing text is unchanged: the game does not yet say "Grenzstern" on screen.

**To do later (E3):**
- [x] Move the leg times (`travel.json`) and the names in `rules.json` (`start_port`, `sun_routes`, `repay_at`, the repair port) under the system they belong to, so a second system can have its own.
- [x] Show "Grenzstern" on the map page and in the credits-style first page once a second system exists (a one-system label is noise).

---

## E1: the modular ship

### The operator's asks
1. The ship must be **modular**: a core hull with **side pods** (maybe other mounts), so pods change what the ship looks like and what it can do.
2. Redo the outside pictures so it **looks less like a submarine**.
3. The **Lung** (heat radiator and vent) must be **smaller than the tower**.
4. **Modernise the rooms**: the Chart Room gets a **holographic 3D map**; the **Officers' Mess** gets a **holographic computer screen**; "things like that" elsewhere.

**Confirmed by the operator (2026-12-17):** a holographic map in the map room (the Chart Room, `images/rooms/chart.webp`) and a holographic **computer screen** in the Officers' Mess (the tab, `plan-g4-mess.md`; its room is the Mess, `images/rooms/mess.webp`).

### Written ship spec (for review; nothing drawn yet)

**Core hull (the ship you start with, the seven core rooms):**
- A long **faceted spine hull**, not a round riveted tube: flat panels, a broad dorsal plate, a recessed keel channel carrying the drive. No deck rails, no wooden deck, no Second World War look.
- The **tower** stays as the ship's recognisable top feature (the Control Room's windows), but is **lower and blockier**, a command spar and not a periscope tower, with the dish and masts (the EAR) kept on or beside it.
- The **Lung** is a compact **radiator block** (folded heat fins that open when venting), **clearly lower and smaller than the tower**, set beside it on the dorsal plate. When the ship surfaces to vent, the fins show open (a second picture state).
- **Engines** at the stern: keep the small pale-blue ion engines. The drive tube in the keel stays (G11).
- **Matte dark hull, amber windows, red accents** stay, so the ship is still the same ship.

**Side pods (the modular part):**
- **Hardpoints**: one on each side of the hull amidships, port and starboard, plus a ventral and a dorsal mount reserved for later. The ship starts with **one pod bay in use** and gets **the second later** (design section 9.1).
- A **pod** is a boxy module that clamps to a hardpoint. Pod kinds follow the design (P1 to P10: cargo, medical, lab, decryption, antenna, skimmer, berths, and so on). Each has its own silhouette and one colour tag so the player can tell them apart at a glance.
- The ship's picture is **built from layers**: the core hull picture, a pod cut-out on each used hardpoint, and the radiator open or shut. This uses the cut-out method already in use (`images/ship/cutout-*.png`), so a pod is drawn once and placed many times.
- **Why layers:** with nine or more pod types and two bays, drawing every combination would be dozens of pictures. Layers need one picture per pod per view.

**Rooms, modernised (text first, then pictures):**

| Room | Change |
|---|---|
| Chart Room | A **holographic 3D map** over a table: a projected lane map with the ship's place and the lanes; replaces the paper lane charts and the chart table. |
| Officers' Mess | A **holographic computer screen** (a floating display the officers work at) for the duty roster and the plot files, instead of the wall roster. |
| Control Room | Flat holographic panels and the same console; the intercom stays. |
| Signals Room | A holographic waterfall of the EAR's signals. |
| Keel | A cleaner drive core readout; keep the heat sensor and the drive-log cartridges (they are clues). |
| Other rooms | Small touches only (lights, wall screens). No change to what clues are in them. |

**Clue safety (check before changing any room text):** `game/data/rooms.json` lists physical things in each room ("the paper lane charts", "the chart table", "the duty roster on the wall"). Searched `spy_case.json`, `narration.json`, `life.json`, `ship_voice.json` and the tests on 2026-12-17: only `rooms.json` itself uses these words. So the room text can change freely. **If a clue or test starts using such an object, change both together.**

### Pictures this would redo (count, for a yes or no)

| Group | Files now | Needed |
|---|---|---|
| Ship master and views (top, bottom, front, left, right, rear) | 6 | 6 (core hull, shown with pods optional) |
| Ship cut-outs (front, right, rear) | 3 | 3 |
| Pod cut-outs (new): up to 10 pod kinds × side view | 0 | about 10, more if front and rear views are wanted |
| Radiator open state (new) | 0 | 1 to 3 |
| Ship at each port (`images/ship-at/`) | 7 | 7 (rebuilt by compositing, no new model run if the cut-outs are good) |
| Voyage and departing pictures that show the ship | composites of cut-outs and 6 backdrops | rebuilt by compositing |
| Rooms: Chart Room, Officers' Mess (the Mess), Control, Signals | 4 of 9 | 4 (the other 5 optional) |
| Events pictures that show the ship (to check which of 15) | up to 15 | to be counted |

So the real model work is about **6 ship views + about 10 pods + the radiator + 4 rooms, around 20 to 25 new pictures**, then compositing for the rest. That is a larger run than any so far, so it is split in two (see to-do). **Nothing is run until the operator says yes.**

### Wired into the slice (2026-12-17)
- **Ship:** the new hull replaced `images/ship/{right,front,rear,left,top,bottom}.webp` and the three cut-outs (`cutout-right|front|rear.png`); `tools/pictures/ship_at.py` re-laid the ship over the six ports, the wreck and the six voyage backdrops (placements unchanged, checked on a contact sheet); `tools/pictures/to_game.py` copied the smaller versions into `game/art/pic/`. The first page, the dock and the departure pictures show the new ship. The first test pictures stay in `images/ship/new-hull-tests/` as the record (the earlier ship is in git history).
- **Rooms:** Chart Room, Officers' Mess (the Mess), Control Room and Signals Room pictures replaced; `game/data/rooms.json` text now says "holographic map table" and "holographic computer screen" (no clue or test used the old words).
- **Not wired:** pods (they are a play feature, E5), the radiator heat versions (nothing in the game shows ship heat on the ship picture yet), the other views.

### Old-look pictures redone (2026-12-17, operator: "modernise the other game slice images")
Seventeen pictures redrawn with the same seeds and a "modern starship, matte dark grey faceted panels" wording, filed with recipes and wired into the game: rooms (bunks, cargo, captain's cabin, rec room, warp-drive room), the brig, the recycler (working, broken, patched) and eight clue close-ups (override key, spare-cartridge drawer, drive heat sensor, cargo beacon, games case, captain's safe, captain's log, route moved). Changes of fact: the route-moved clue is now a **holographic map** with an old faded lane beside a new bright one, and its scene text in `spy_case.json` now says "The holographic map still shows the old lane." The graphite-pencil clue is unchanged (a pencil on a captain's desk is plausible).
Known weaker ones, to redo if the playtest notices: the spare-cartridge drawer does not clearly show the one empty slot (the scene text says it); the recycler keeps copper pipes and gauges (a plain look that suits a water plant); the games case board has busy pseudo-lettering at small size.

### To do (E1)
- [x] Write this spec and the picture count.
- [x] Mark `design-image-prompts.md` as superseded for the ship (a note, not a rewrite).
- [ ] **Operator:** review the spec: tower and Lung shapes, pod look, which other rooms get holograms, yes or no to starting pictures.
- [x] **Test pictures made 2026-12-17** (2 runs, Z-Image Turbo, seeds 2601 and 2602, filed in `images/ship/new-hull-tests/`, recipes in `game/art/pictures.json`). New prompt wording: "faceted spine", "command spar", "compact radiator block ... shorter and smaller than the command spar", "docking clamps"; no submarine words.
  - **a-cargo-pod (2601):** faceted hull, dish and masts, blue engines at the stern, a pod on the underside. The radiator block is large and sits on top as a cream and red slab, about as tall as the spar: **fails the Lung-smaller-than-tower rule.**
  - **b-bare-clamps (2602):** faceted hull, a small flat radiator slab clearly lower than the spar and the dish, amber windows. **Passes the Lung rule.** Its pipe-like engines sit on top at the stern, and it has no visible clamps.
  - Both views are three-quarter, not true side views. Neither is a master yet.
  - **Round 2 (operator picked B and asked for the Lung at the rear top, with pods like A's):** c (seed 2602) and d (2603). **c is the new master candidate:** a small radiator block at the rear of the upper hull, lower than the dish and command spar; blue engines at the stern; two clamped cargo pods with orange stripes on the upper hull; faceted hull. d has the same layout with a larger radiator slab.
  - **Views from c** (Qwen-Image-Edit-Angles, seeds 2631 to 2635): `front-3q`, `rear-3q`, `rear`, `top`, `bottom`; **cut-outs** (BiRefNet) of c, front-3q and rear-3q: `cutout-*-3q.png`. Honest quality: the turned views are three-quarter and invented where unseen (the top view shows two radiator blocks and two engine pods where the master shows one block; the bottom view is a muddy dark slab). **No true left side yet.** Use them as guides; redo any that disagree with c.
  - **Round 3 (operator: "continue ... retrying images that are not consistent"):**
    - Top view redone (seed 2641): both runs show **two small radiator blocks at the rear top corners** with an engine beside each, so the Lung is a pair, one each side, both lower than the dish; the master shows only the near one. **Adopt: two blocks.** A bottom retry (2642) had lettering on the hull and was not kept; the first bottom view (2634) is still weak. A left three-quarter view was added (`left-3q`, 2643, from the front view). The straight rear and left three-quarter agree with the master.
    - **Ten pods** (`images/ship/new-hull-tests/pods/p1-cargo` to `p10-berths`, seeds 2711 to 2720, plus transparent `cutout-*.png`): cargo, medibay, lab, brig, antenna array, decryption core, mining, void liner, gas skimmer, berths. Pale grey-cream shell, dark clamps, one colour stripe each (cargo orange, medibay green, lab blue, brig dark red, antenna yellow, decryption purple, mining dark yellow, void liner brown, skimmer rust red, berths teal). A first set (2701 to 2710) was rejected: studio-lit on a grey floor with feet, not matching the hull; not filed. Cut-outs checked on a contact sheet: clean edges.
    - **Four modern rooms** in `images/rooms/new/` (seeds 2801, 2802, 2804, 2805): chart room with a holographic 3D map over a table; officers' mess with a floating holographic computer screen; control room with a holographic panel, a flush glass slate, intercom grille and key switch; signals room with a holographic waterfall. A control-room try with a wooden-framed slate (2803) was not kept. The old room pictures are untouched; the new ones are not wired into the game.
  - **Round 4 (bottom and heat):**
    - **Bottom, 4 more tries.** The tool has no true bottom view: a tilt of 0.6 does nothing, and a full tilt (1) gives a worm's-eye shot facing the stern. Kept: `bottom` (seed 2652, 8 steps; the underside seen from the rear: engine bay, keel channel, no lettering) and `bottom-3q` (seed 2653; a low rear-left three-quarter showing the underside). A wide-angle try (2654) was no better and was not kept. Both are usable as underside guides, neither is a plan view.
    - **Radiator heat versions** (`images/ship/new-hull-tests/heat/`): not new model runs. `tools/pictures/ship_heat.py` paints the radiator block and the side vents glow on the existing master, in three levels: **warm** (dull red), **hot** (orange), **white** (white-hot), with a soft bloom; the same for the transparent cut-out (`cutout-right-3q-*.png`). The glow regions are polygons placed by eye on the master view, so the other views (front, rear, top, left) each need their own polygons before they get heat versions. Free to redo, so tune the colours or levels on request. Intended use: the heat level of the ship picks warm, hot or white (heat bands in design 4.2); wiring comes with the ship-at compositing.
  - **Still to make:** true left and front views
- [ ] If approved: make the six views and three cut-outs, then the pods, then composite the ship-at and voyage pictures. **Needs a yes for each run; ask with the count.**
- [ ] Change `rooms.json` text for the Chart Room and the Mess ("holographic map", "holographic screen") with the new pictures; the ship-voice and narration text that mentions "chart table" or "paper" (none found today).
- [ ] The deck plan and the Ship map tab (`playtest/d8-ship-map.svg`, the in-game deck plan) show where pods attach. **AFTER PLAYTEST** (changes the page).
- [ ] The game does not use pods until E5; until then the ship picture is the core hull only.

---

## E2: world builder and validator (`tools/world/`)

Modelled on `tools/money-sim/`: a design tool, not game code.

**Why:** the design has 13 systems with rules that can be checked (design 4.4, 6.5, R4 and R8). Writing them by hand invites mistakes; a tool can build, check and report.

**To do:**
- [x] (sources recorded in `tools/world/sources.md`; choosing the actual systems to follow needs the operator) Choose and record the **real system data** the builder follows: our own system's layout and a published list of exoplanet systems (design 4.3). Write down which numbers are used, with links. Check each licence (data from NASA's Exoplanet Archive is public; record it in `music/LICENSES.md`-style notes under `tools/world/`).
- [x] (`tools/world/locations.json`, checked by the validator) The location catalogue (L1 to L23) as data: what each makes, needs and who holds it.
- [x] (first version built) `tools/world/validate.py`: a read-only validator; see `tools/world/README.md`. First run on Grenzstern: no HARD failures; notes on stimulants (no clearly cheap producer), staples, water and coolant (never the best trade), and static prices.
- [x] (built so far: membership, size, travel graph, supply, catalogue, best-good-per-route, sameness skipped with one system; the time-based economy tests wait for moving prices) A validator that reads the systems and reports every Hard rule (design 4.4) it breaks, the supply check (every good has a producer within about six hops of every market), the sameness check (R4; the thresholds are placeholders), and the economy acceptance tests (R8).
- [x] (printed report) Output a readable report, as `money-sim` does.
- [x] A dry run on Grenzstern (E0 data) first: passes, 0 hard failures, 6 notes.

---

## E3: Grenzstern's remaining constants as data

**Built 2026-12-17.** The home system's `start_port`, `repair_port`, `sun_routes`, `repay_at` and its travel `legs` now live in `game/data/systems.json`; `game_data.gd` (`_read_home`) shows them to the rest of the code as they were (in `rules` and the travel times), so play is unchanged. They are removed from `rules.json`, and `travel.json` is no longer read and was deleted on the operator's word (it is in git history). Not done: showing "Grenzstern" on the map page once a second system exists (waits for E4).

---

## E4: Halden Gate by hand, rerun the money simulation

Started 2026-12-17, after the operator's playtest and go-ahead.

**Travel rule (decided here; follows design 3.4 and the accepted O8 "no route planning across systems yet"):** a journey is one leg. Inside a system any two places are linked, as now. Between systems the only link is the **lane**, from one lane head to the other (Haven to Halden's fortress, 3 days). To go to Halden Gate the player travels to Haven, then takes the lane: two journeys, each with its own cost and chances. The game offers a journey only where a leg exists. A pair with no leg is not an error between systems.

**Halden Gate (S1) is TRAPPIST-1** in the real-system list: seven rocky planets inside 0.062 AU. Three places (design 8.2): a fortress (L19), a yard (L9) and a refugee camp (L21). Sovereign Haldmark, so a new trade faction `haldmark`; jobs there are Mandate jobs. Day counts come from the real orbits, checked against the archive first (`tools/world/sources.md` lists TRAPPIST-1 as from memory).

**Order of work, one commit each after the tests pass:**
- [x] **E4a. Many systems in the loader (built 2026-12-17; tests pass, golden saves unchanged).** Legs and lanes read from every system; the pair check is per system; travel is offered only along legs. Grenzstern-only data: the golden saves and replays must come out byte-identical.
- [x] **E4b. Halden Gate data (built 2026-12-17; tests pass).** Bulwark (fortress), Slipway (yard), Respite (refugee habitat) with legs of 1 to 2 days, prices, three jobs among them, faction `haldmark`; save version 13 reads version 12 saves (Haldmark standing added as 0); the usual-price average is per system; places with no picture use the Haven dock picture. **No lane yet, so the system cannot be reached in play; the lane and its jobs come with E4c.** The validator shows hard failures only because of that (no producer reachable); it must pass once the lane is in. Original description: Three ports with prices for all ten goods, jobs from each, faction `haldmark` (save version 13, and the operator's own `save-1.json` must still load). The market's "usual price" average must be per system, and no loop over ports may draw from the random generator for ports outside the ship's system, or every old game changes. Dry-run the validator on a scratch copy first.
- [x] **E4c. The system level on the map (built 2026-12-17; tests pass, validator 0 hard failures).** The lane Haven to Bulwark (3 days) is in; two lane jobs (j30, j31); the Map page names the system and draws only its places, with a dashed lane stub off the lane head that can be clicked to set course; on the lane the ship leaves the map edge. Original text: A map for the system the ship is in, with the lane head marked and a way to cross it. Ports with no picture use a stated fallback until E10.
- [x] **E4d. Early cash with two systems (done 2026-12-17, with a new `tools/world/jobs_sim.py`; see its entry in `tools/world/README.md`).** The old `tools/money-sim` is paper-kit code with the six ports built in, and rewriting it would overwrite game data, so a small jobs-only trial reads the real data instead. It cannot reproduce the old debt rate (no accidents or costs), so the early-cash risk is still judged by play. It did correct the lane jobs' pay. Original text: **Rerun `tools/money-sim` with two systems** (jobs-only players were in debt in 16% of runs).
- [ ] New credits lines if anything new is used.

---

## E5: pods, bays, the asteroid store, ship faults

**Plan written 2026-12-17: `docs/plan-g15-e5-pods-faults.md`, awaiting the operator's answers (its section 7).** The list below is the earlier outline.

- [ ] **Bays and pods** as game rules (design 9.1, 9.2): one bay at the start, a second later; the cargo pod first; Command may lend a pod on a Mandate job.
- [x] **Abandoned asteroid station** (operator, 2026-12-17): the crew can find an abandoned station, claim it and use it as storage; or Haldmark Command can tell the Captain where it is. Needs a map place, a claim job, and storage rules (what is stored, what a Reset does: it is wiped like everything else).
- [x] **Ship faults** (operator, 2026-12-17): more than the water recycler. First set: a micro-meteoroid strike on the array, harmonics in the warp engine, a radiator fin stuck (the Lung), a pod coupling fault. Each is a record: trigger, which room or part, what the crew can see, a cheap fix and a costly fix, and what it does to heat. They go in the job director's pool (design R9).
- [x] **Job director** (design R9): one seeded director for incidents, with a gentle start in Loop 1.
- [x] A new save version, with a test that old saves still load or are refused with a clear message.

---

## E6 to E10 (waiting; each gets its own short plan when it starts)

- **E6:** systems S2 to S12 as data, built by the E2 tool, then hand-checked. Each system gets one hand-written signature (R4).
- **E7:** Standing and Notoriety as two counters per trade faction, dark arrival on Silent Running, trade and war states as timed records, the supply check running in play.
- **E8:** jobs and gates as storylet records; crew-gated options (one chip per crew member present); a heat and fuel profile for every job.
- **E9:** the minigames M1, M3, M5, M6 as presets of the scene engine; M2 and M7 as elimination or console puzzles; **boarding headcount set by the boarded ship's size** (all aboard for a freighter or transport, a limit for a pinnace or sloop; a small table in data).
- **E10:** pictures per system, tiered (hero picture, location pictures, job pictures); plus the picture to-do list in `plan-g11-pictures.md`.

---

## Needs the operator

**Decided 2026-12-17 (operator: "follow your recommendations").** The questions in design sections 14 and 16.5 that were open are settled by taking the recommendation in each row; the design doc rows are marked. In short:

| # | Decision |
|---|---|
| O2 | 13 systems first, then grow |
| O3 | One bay at the start, a second at Renown 3 |
| O4 | A pure Trader or Courier can finish, through Command-lent pods |
| O6 | Keep the seven careers |
| O8 | Multi-system route planning later, not in the first expansion |
| O10 | Slave rescue, assassination and piracy: consequences visible, nothing graphic (16+) |
| O11 | The Combine has non-enemy work (commercial jobs on neutral systems, with inspection) |
| O12 | The war front moves during play |
| O13 | Tags first; add the small profile when the catalogue is data |
| O14 | One tag per location; one story-bearing hook per system |
| O15 | One fixed job pacing for Loop 1; presets only if playtests ask |
| O16 | Standing and Notoriety split for all six trade factions |
| O17 | Haldmark commission tried as a playtest scenario, after O4 |
| O19 | Merge the minigames into the scene engine; the two "hold in frame" ones tick-based or marked skippable |
| O20 | Count templates after step 6; not decided before |

(O18 was declined with R7. O1, O5, O7 and O9 were decided earlier.)

**Also decided on the same rule:**
- **The ship look:** the master `c-lung-rear-2602` and the pod set stand as the approved look (already in the game). **Confirmed by the operator in person, 2026-12-17.**
- **Heat versions of the other ship views:** not needed yet. Nothing in the game shows ship heat on the ship picture (heat is a number and a meter), so they would sit unused. The tool (`tools/pictures/ship_heat.py`) and the master's three versions are kept; when a screen shows the ship heating up, add polygons for the views it uses.
- **Grenzstern's economy trial (R8 failing in `price_sim.py`):** no change to prices now. **Confirmed by the operator, 2026-12-17: no fix needed at the moment.** Revisit only if the playtest shows cheap goods are never bought.

**Still the operator's own:** the Stability AI registration and the developer name in `credits.json` (G13); auditioning the music.
