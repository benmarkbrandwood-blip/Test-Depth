# G43: the cut-scene catalogue (short video clips for the whole game)

**Librarian type:** plan
**Status:** drafted 2026-12-24 from the operator's ideas and a pass through the game's data and plot documents. Supersedes the 12-row table in `plan-g42-video-scenes.md` (that file stays as the record of the first tests). **How the clips are made, and what fails:** `docs/skill-video-clips.md`. Nothing here is built into the game yet.

## 1. The idea in one paragraph
The game stays picture-led. A clip plays for two to six seconds at a moment that matters or that repeats, then the game **goes back to the still picture it already uses**. So a clip should **end on the still** (or begin on it): the last keyframe of an arrival clip is the place's own picture, so the cut back is invisible. Clips are silent; the music and the short sounds carry on underneath.

## 2. Rules every clip follows (from the tests, in order of how often they bit)
1. **Keyframes come from the game's true pictures** (or are composed from them). The video model invents motion well but does not hold a design; real keyframes hold it.
2. **One kind of motion per shot.** Either the people move (camera locked) or the camera moves (people still). Never both.
3. **Wide scenes hold nearly still.** Big movement by a person is a **cut to that person**, with many linking keyframes, one per pose.
4. **Keys must be sharp and well drawn.** No blur, no malformed bodies, hands or faces; look at each key at full size. A bad key is redrawn before any render.
5. **No talking.** Ships, planets, places, hands, people gesturing, doors, objects. Faces are shown wide or full-body.
6. **Fixed ship rules:** the prow is on the right; the prow enters a vortex first and leaves it first, "fading into full form"; the vortex is white and pale cyan, little purple.
7. **No lettering, no real marks, no weapons on people, nothing that looks like the sea** (same as the pictures), **no rain on stations** (low red light for night). Gore: shown by reaction, not by the creature (the parasite scene).
8. **Few keys, agreeing shapes:** about one key per 1 to 1.5 s where something changes, two to three seconds apart for a turn; a plain drift needs one key; a loop uses the same picture as first and last key.
9. Check frame counts (8n+1) and sizes (multiples of 32). 576x320 is the working size.

## 3. The catalogue
Counts come from the game's data: **54 places in 13 systems and 7 factions** (about 40 kinds of place), **188 jobs of 14 types**, **13 ship kinds** on the scanner and in pictures, **4 bar-venue kinds** (10 bar pictures), **31 event pictures**, **12 intro panels**, **5 Moons** (Hollow, Hearth, Ledger, Warden, Mirror), **7 release worlds**, **6 endings**, **16 crew** and several ship rooms.

Tier 1 = the first release of clips (the ones seen most or that carry the story). Tier 2 = a rich game. Tier 3 = completeness.

### A. Mood reel (before the title; also the title loop) — 7
Sets the world: bright and busy, humanity going on.
| # | Clip | Notes | Tier |
|---|---|---|---|
| A1 | Ships arrive from jumps in bright flashes above a world, settle into a line | `voyage/fold-out` look, keys composed | 1 |
| A2 | Anti-grav cars flying over a bright city at dusk, gardens on terraces | needs a **new, photoreal city still** | 1 |
| A3 | A warren market in a station corridor: hawkers, lanterns, steam, a guide waving | locked camera, people move; needs a **clean, well-drawn key** | 1 |
| A4 | Real space: ships attempt to jump in front of each other, bright flashes, drifting particles | two ships, linked keys | 1 |
| A5 | A huge cybernetic moon orbiting a planet, cold but every light on and twinkling | Hollow-like; **new still** | 1 |
| A6 | A ship settling into a berth under work lamps | first docking | 1 |
| A7 | Title loop (the ship drifting past a world; first key = last key) | | 1 |

### B. The opening story (12 panels) — 12, one for each panel of `intro.json`
Each plays 3 to 5 s over the existing text, then holds on the still.
| Panel | Clip |
|---|---|
| 01 The lanes | Many ships moving along lit lanes (wide, locked camera, slow drift) |
| 02 The ring | The Haldmark ring slowly turning, ships passing its gates |
| 03 The Concord speaks | Politician at a lectern, **gesturing only**, no mouth shots; applause as crowd shapes |
| 04 Haldmark speaks | Leader gesturing at a table of officers |
| 05 The table | Hands set papers down, a single document slid across |
| 06 The lanes closed | Lane gates closing, lights going out one by one |
| 07 The declaration | A page being stamped / handed over (hands only) |
| 08 The jump | A ship jumps in a bright flash |
| 09 The answer | Answering flashes bloom along the lane |
| 10 Yard Night | A yard under low red light, a fleet readying, workers moving |
| 11 The Event | The station and the sister ships lost in a silent white flash (**pivotal**) |
| 12 Under | The Siebenschläfer fades into subspace, prow first (built from `link_fold`) |

### C. The ship's passages (used again and again) — 16
Short (2 to 3 s once seen the first time) and **shown in full only the first time** (see §6).
| # | Clip | Where it plays | Tier |
|---|---|---|---|
| C1 | **Fold-in**: vortex opens ahead of the prow, ship drawn in, prow first | every departure | 1 |
| C2 | **Fold-out**: ship comes from the vortex **nose first, fading into full form** | every arrival | 1 |
| C3 | **Scanner wake**: a trace on the scope picked up in subspace, ring pulses (the scanning room) | Signals tab, contact found | 1 |
| C4 | **Jump in front of a foe; the foe vanishes into subspace, lost** | jump duel, hunt won | 1 |
| C5 | **Snare**: a wormhole snare closes on a drive | duel/hunt | 1 |
| C6 | **Collapse**: coming out right in front of a ship destroys it (white silent flash) | duel win (destroyed) | 1 |
| C7 | A raider jumps in front of the player and grapples | raiders board | 1 |
| C8 | Silent running: lights going dark, dark arrival | silent run | 1 |
| C9 | **Blockade arrives**: many warships arriving in flashes round a Haldmark world, forming a ring | the Waking's blockade | 1 |
| C10 | **Lanes open**: gates light up one after another | lanes-open splash | 1 |
| C11 | Stalking: the player's wake follows another ship's residue | stalking | 2 |
| C12 | Heat vent: the ship surfaces and vents glowing heat | surfacing | 2 |
| C13 | Patrol warship appears at top notoriety | patrol | 2 |
| C14 | Hunter ship closing in under the lanes | hunters | 2 |
| C15 | Drone launched / message drone caught | intercept | 2 |
| C16 | The ship going under for the last time (game over) | game over | 2 |

### D. Arrival at each place — 54 (one for each place)
A station turning, or a world rolling, and the ship comes into view; **the last frame is that place's own still picture** (e.g. `places/<name>.webp`), so the game returns to it unnoticed. Play on first arrival at a place; the still alone afterwards (or a 2 s version).
- **Tier 1 (13):** the main place of each of the 13 systems (Grenzstern, Halden Gate, Cairn, Vossen's Gap, Ceder, Terrace, Gloam, Ashfall, Brine, Meridian Cross, The Scatter, Choir's Vigil, Lantern).
- **Tier 2 (27):** the places that are one of a kind (capital city, Haldmark fortress and yards, Cold Choir monastery, penal colony, relic site, marine laboratory, embassy city, derelict yard, smugglers' moon, relief station, customs gate, elixir dens, sealed habitats, free market, deep mine, ceramics works…).
- **Tier 3 (14):** the rest (waystations, gas platforms, research stations and similar repeats: they share a **kind template** with a per-place last frame).
- Each place kind needs its own approach shot: ring station, orbital world, moon surface dome, belt outpost, gas platform, monastery, fortress, city, farm world, water world, derelict yard, penal colony, smuggler moon, mine, relic site.
- **Picture audit first** (§5): worlds whose stills look wrong (farms too big, toy-like towns) are **redrawn in hyper-real, photographic prompting** before they become keys.

### E. Docks, markets, bars: ambient loops — 35
Each loop is 3 s, first key = last key, **people move, camera locked**, then the still returns.
- **Docks** (7 factions + night): work lamps, a crane swing, **people loading crates onto the back of the ship**. Tier 1: 4; Tier 2: 4.
- **Markets** (7 factions + the pop-up palengke ×2 + night): hawkers moving, steam, lanterns swaying. Tier 1: 4; Tier 2: 6.
- **Bars** (10 pictures across the 4 venue kinds: bar, cafe, garden, watch): people drinking, a server pouring, a garden fountain, a watch-room window turning. Tier 1: 2; Tier 2: 5; Tier 3: 10.
- Shopping, tea seller banging her kettle in time with her song (the game's own line): one clip.

### F. Inside the ship — 30
- **Rooms** (control room, chart room **with the holographic map table projecting the lanes**, signals, keel, cargo, mess, bunks, captain's quarters, rec room, the new modern rooms): ambient loops, a map turning, a scope sweeping, steam over a mess table. Tier 1: 4 (control, chart/holo-map, signals, keel); Tier 2: 6.
- **Spy-case clues** (no talk, hands only): opening a locker (closed to ajar, **never showing inside**), a hand lifting an evidence item (graphite, polish, sealant, solvent) and a trace under a light, the captain's safe, a log being read, a door sensor, an order slate, an override key, a heat sensor, a missing cartridge, a cargo cage, a beacon, a card box, a games case. Tier 1: 2 (locker, evidence); Tier 2: 6; Tier 3: 10.
- **Crew at work:** hands at a console, a dispenser, a recycler. Tier 2: 2.

### G. Faults and repairs — 6 (Tier 2)
"Before and after" pairs already exist as pictures (array, fin, harmonics, recycler, scanner, dispenser: **broken → patched** or working). Two keys, a hand and a tool between them. These are the cleanest clips to make.

### H. Brig and justice — 6
Thrown in the brig (the door closing; a hand pushing a figure through from behind, no face), handcuffs, a **prisoner handover** at a dock, a **kidnap taking**, the spy named and led off, the spy's fate. Tier 1: 3; Tier 2: 3.

### I. Ships — 19
One 3 s pass for each kind: freighter, courier, liner, tanker, ferry, salvage tug, distress ship, raider, patrol cutter, drone, hunter, relief ship, ore carrier (single subject, sharp keys already exist, the easiest after the fold). Tier 1: 6 (freighter, courier, liner, raider, patrol, drone); Tier 2: 7; Tier 3: 6 more (boarding clamps, prize taken, escort, collectors' ship following, a wreck, the sister ship).

### J. The 14 kinds of job — 14 signature shots
Cargo loading, smuggling (a panel closing on a hidden space), hunt, relief supplies being handed down, medical (a stretcher to the ship), passage (passengers filing aboard), courier (a case handed hand to hand), rescue (an escape pod taken in), salvage (a tug cutting a wreck), witness, espionage (a dead drop), favour (a handshake), intercept (a message drone caught), snare. Tier 1: 4 (cargo, passage, medical, hunt); Tier 2: 6; Tier 3: 4. These play on the Jobs page when a job is taken or done, replacing the job picture for a moment.

### K. The plot — 29
| Beat | Clips | Tier |
|---|---|---|
| Chapter 1 close: **Orla Brandt sits down with the Captain**, a folder on the table (hands, a slow push-in, no talk) | 1 | 1 |
| Chapter 2 Cold Conduct: the file thickening, sightings pinned | 1 | 2 |
| Chapter 3 The Waking: the ship's lights come on in sequence, the console wakes (no face) | 1 | 1 |
| Chapter 4 The Passenger: **the parasite scene** (a person grips their throat and looks round wildly, a shape at the lip, then still, eyes empty), the assay in the lab, the freed host | 3 | 1 (the parasite), 2 |
| Chapter 5 The Five: the five Moons, each its own arrival (Hollow, Hearth at Ember, Ledger at Fathom, Warden at Beacon, Mirror at Antiphon), cold but lit | 5 | 1 (Hollow), 2 (four) |
| The four trials | 4 | 3 |
| Chapter 6 Seven Worlds: the seven releases (Kilnholm, Slipway, Tarn, Tally, Farside, Verge, Tether), the note leaving the hull | 7 | 2 (3), 3 (4) |
| **The wave** from all five Moons | 1 | 1 |
| Endings (surrendered, sealed, ascended, stayed under, bargained, Haldmark) | 6 | 1 (one), 3 (five) |

### L. Careers and life ashore — 10 (Tiers 2 and 3)
Botanical landing and survey, a relic dig, a bounty arrest (no weapons), a mercenary joining, the bank, a loan collector arriving at a dock, a laboratory certification, the blade fight in the bar **left out** (no weapons on people).

### M. The interface — 2 (Tier 1)
Credits backdrop and a loading moment (the title loop is A7).

## 4. How many? The ideal number
| | Clips | Footage (about 4 s each) | Render time (about 5 min each) |
|---|---|---|---|
| **Tier 1: first release** | **79** | about 5 min | about 7 h |
| Tier 2: a rich game | +98 = 177 | about 12 min | about 15 h |
| Tier 3: everything | +63 = **240** | about 16 min | about 20 h |

**Recommendation: build Tier 1 (79 clips) first, then Tier 2 in batches.** Reasons:
- A clip pays for itself by **how often it is seen**, so passages (C), the arrival shots (D) and the ambient loops (E) come first; one-off story beats come second, but the **big pivotal ones** (the Event, Brandt, the parasite, the Waking, the wave) are in Tier 1 because they are what players remember.
- 240 is possible (about 20 hours of rendering, spread over many nights), but each clip also needs its keyframes made, checked and the finished clip judged. The **limit is checking, not the graphics card**.
- Keyframes: about 1.6 new pictures per clip on average (many keys are existing stills or composites): Tier 1 needs about 125 new pictures, under one day's allowance of about 200 runs (spread over 2 to 3 days with redraws).

## 5. The work, in order
1. **P0: Picture audit** (before any clip). Contact sheets of all 287 pictures; mark those with malformed people, blur, wrong scale (farms too big), or toy-like looks. **Redo the marked ones with photographic prompting** ("hyper realistic photograph, sharp focus, no motion blur"). Check every future key the same way.
2. **P1: A reusable ship master** for every ship kind (angles from the master with the angle tool, as for the player's ship), so flyby and passage keys agree.
3. **P2: Make the passages** (C1 to C10), the ones seen the most. Check frames for design, prow direction, colour.
4. **P3: Arrival template** (D): one approach shot for each place kind, the last key the place's own still. Render the 13 system arrivals (Tier 1).
5. **P4: The opening** (A and B) and the pivotal story clips (K Tier 1).
6. **P5: Ambient loops** (E, F) as people-move, camera-locked clips on well-drawn keys.
7. **P6: Tier 2 batches**, each with a review before the next.
8. **P7: The player screen** (below).
Each batch ends with: judge every clip against `skill-video-clips.md` rules; keep the failures and why in that file.

## 6. How the game plays them (design to confirm)
- **Format:** Godot 4 plays **Ogg Theora (`.ogv`)**. Clips are made as MP4 and converted with ffmpeg (`libtheora` is present). A small file for each: about 0.3 to 0.8 MB, so even Tier 3 is under 200 MB. To test: that a 576x320 clip scales cleanly to the picture area (about 400 px wide today); a 2x upscale on this computer if it looks soft.
- **A `Video` page/overlay** with a skip key and a click; the music keeps playing; no sound in the clip.
- **When:** first time only for each place and passage (kept in the save), then the quick 2 s version or just the still; story beats always once. A **setting: Videos: all / first time only / off**.
- **Data:** `game/data/videos.json` maps an event or place to a clip and a fallback still; if a file is missing the game shows the still (as it does now).
- **Credits and licence:** the video model is **LTX-Video 0.9.5 under the Open RAIL-M licence** (use restrictions, outputs may be used commercially; the licence text is the file `ltx-video-2b-v0.9.5.license.txt` in the model's repository); the text encoder is Google's T5-XXL (Apache 2.0). Add both to `game/data/credits.json` **before any clip ships**; the operator to read the licence and confirm.
- **Variants (operator, 2026-12-25):** a room, dock, market or bar may have **more than one clip** (for example a lights-coming-on clip and a model loop). The game **alternates** between them on each visit (a `variants` list in `videos.json`; pick the next one in turn, kept in the save or simply random without repeating the last). Clips named `room_<name>.mp4`, `room_<name>_b.mp4` and so on. Loops are one-way; between plays the player fades rather than rewinds.
- **Before implementing (operator, 2026-12-25):** first **copy the finished clips from `~/spaceship_test/outputs/clips/` into the game's directories** (convert with `tools/video/to_game.sh`; an `art/video/` folder in `game/`), because the game cannot play files outside its project.
- **Screens with two pictures:** play **one clip at a time** (the one in view first; the second only when the first has ended). If a picture is only reached by **scrolling**, play its clip **only when the player scrolls to it**. **Scrolling back up to a clip replays it: a setting, default off.**
- **Credits (done 2026-12-25):** the operator read the LTX-Video licence and confirmed; `game/data/credits.json` has a "Moving pictures" section naming LTX-Video 0.9.5 (Open RAIL-M) and the T5-XXL text encoder (Apache 2.0).
- **Wording:** no text in game or on screen mentions how the clips are made.

## 7. Open questions
1. Is 576x320 enough on a large screen? (Test an upscale before making Tier 1.)
2. Should the arrival clips be at every arrival the first time only, or once for each system?
3. The Event (the sister ships destroyed) and the parasite scene: how strong? (Suggest: the Event as a silent white flash; the parasite shown at a distance and in shadow.)
4. The politicians (B 03, 04, 07): hands, backs and crowds only, or a face at distance?

## Ticks
- [x] P0 picture audit (11 redraws, 2026-12-24 to 25)
- [ ] P1 ship masters for each kind
- [ ] P2 passages C1 to C10
- [x] P3 arrivals: all 54 places rendered (review notes in the skill doc 8c, 8d)
- [ ] P4 opening and pivotal story clips
- [x] P5 ambient loops (30 loops, 13 rooms)
- [ ] P6 Tier 2
- [ ] P7 player screen, setting, credits

## 8. Findings that change the plan (2026-12-24, after the first tests)
- A gesture or action by a person needs **a key for the middle pose**, so people clips cost more keys (3 for a simple gesture).
- A locked camera is not guaranteed on pictures with strong converging lines; choose keys with that in mind, or link a matching last key.
- Source stills with malformed people cannot be rescued by the video; the picture audit (P0) is the first job.

## 9. Operator's decisions (2026-12-24)
1. **Resolution:** test an upscaled version first (2x on this computer against a native larger render).
2. **Arrival clips play at every arrival**, with a **Videos setting: always / first time only / off**. (This replaces the "first time only" suggestion in section 6.)
3. **The parasite scene:** it may not work well; try it anyway, best effort, shown at a distance and in shadow.
4. **Politicians may show faces**; if they do, **their face and body are recorded first as a reference sheet** (front, side, rear, face close-up) and reused in every later clip.
5. The video skill is `docs/skill-video-clips.md` (the operator's first sheet was deleted at their request).
6. Order: **audit the existing pictures for realism and ratios, then start the core clips (Tier 1).**

## 10. Picture audit result (2026-12-24, P0)
- **Ratios:** all 268 source pictures are 16:9 (1536x864) and shipped ones 960x540; people are 2:3 portraits, fight tiles square by design. Nothing needed fixing.
- **Realism review** (contact sheets of every place, ship-at, thing, event, voyage, locker picture): most are sound. Redrawn in photographic prompting (seeds 4001 to 4014): `places/greenreach` (fields at true scale), `places/crossing` (real steel rings), `places/sill` (a real relief station), `places/canopy` (real rainforest, the old one was cartoonish), `places/dock-brokers` (spaceships, the old ones looked like aircraft), `things/prey-ferry`. The ship-at and voyage composites were rebuilt.
- **Left as is (stylised on purpose or acceptable):** verge (the great tree is the point), citadel, gaslight, envoy, brinehall, spindrift (fantasy places), ship-at overlays (small ship in a corner by design).
- **Still to check person by person** before they are used as keys: the market and bar pictures with crowds (people at a distance are soft in a few); look at each at full size when its clip is made.

## 11. What exists (2026-12-25, 13:45; clips are in `~/spaceship_test/outputs/clips/`, not in the repo)
- **Arrivals (D):** all 54 places (`arrive_<place>.mp4`). Envoy, buoy, fathom and glimmer are programmatic push-ins; the rest are model glides, reversed.
- **Loops (E):** 30 clips for docks, markets and bars (`loop_*.mp4`); dock-brokers, dock-haldmark and dock-night are push-ins with a distant ship's lights.
- **Ship rooms (F):** 13 (`room_*.mp4`): lights-on clips for the empty rooms; model loops for control and chart.
- **Ships (I):** 13 passes (`ship_*.mp4`).
- **Opening (B):** all 12 panels, each as a model clip (`intro_NN-name.mp4`) and a push-in (`intro_NN-name_zoom.mp4`) so the game can alternate.
- **Passages (C):** fold-in, fold-out, silent running (`passage_silent-running.mp4`).
- **Baseline push-ins** (`still_<folder>_<name>.mp4`) for the 9 voyage pictures, 31 event pictures (scanner room, lanes open, duel outcomes, handover, cuffed, kidnap) and 13 system pictures.
- **Still to make (Tier 1):** passages C3 to C7, C9, C10 with composed keys; mood reel A (needs two new city and moon pictures); story beats K (needs the face and body reference sheets for the politicians); job signature shots J.
- **Still to build in the game:** P7 (player screen, `videos.json` with `variants`, the Videos setting, credits entry, `.ogv` conversion with `tools/video/to_game.sh`).

## 12. Changes from the operator's review (2026-12-25)
- **The game ship must be the ship in every clip and picture of the player's ship.** `voyage/fold-in`, `voyage/fold-out` and `intro/12-under` showed another, dark angular ship. Redrawn as composites of the real ship's cut-out over the vortex (`tools/pictures/fold_stills.py`).
- **Silent running** holds the red light for 4 s at the end. **Intro 04** (Haldmark speaks) zooms slower.
- **Intro panel 01 (the lanes) is replaced** by two clips about the five Moons leaving: (1) a cybernetic moon from close-up to far, (2) the moon shooting off into space, leaving an earthlike planet behind. The AI moons leaving humanity. The panel text stays ("the five Moons withdrew from human affairs"). Needs new stills; the lanes picture remains for the Course page.
- **Politicians for every faction**, each dressed and drawn to suit the faction (Haldmark, Concord/Guild, Union, Syndicates, Brokers, Choir, Consortium): face and body reference sheets first (`images/people/<faction>-speaker/`), reused in every clip that shows them.
- **Always some motion:** no static scenes (a push-in, a pan, or something small moving).

## 13. Added 2026-12-25 evening
- **Passages:** collapse and vanish for 7 prey ships (`passage_collapse_*`, `passage_vanish_*`, programmatic flash); silent running. Still to do: scanner wake (C3, push-in on `events/scanner-room` exists), snare (C5), raider grapple (C7), blockade arrival (C9), lanes open (C10, push-in on `events/lanes-open` exists), jump in front of a foe (C4, needs the ship's cut-out against a foe).
- **Mood reel (A):** city at dusk and cybernetic moon as push-ins (`mood_city-dusk`, `mood_cyber-moon`). The title loop and the berth settling are still to do.
- **Intro:** panel 1 becomes two clips, `intro_01a_moon-far` (close-up pulling back) and `intro_01b_moon-leaves` (the moon speeds away and leaves the earthlike planet). Game change still to do: `intro.json` panel 1 needs two pictures (the moon, then the planet) and the lanes picture moves to the Course page.
- **Politicians:** eight speakers with body and face pictures (see the skill, 8e); clips `speaker_<faction>.mp4`.
- **Job signature shots (J):** push-ins for all 17 job pictures (`still_things_job-j*.mp4`); model clips to do after review.
- **Later the same evening:** `tools/video/passages.py` draws C3 scanner wake (`passage_scan`), C5 snare (`passage_snare`), C7 raider grapple (`passage_grapple`), C9 blockade arrival (`passage_blockade`: ten warships of the player's own ship class arrive in flashes round the world) and C10 lanes open (`passage_lanes`) frame by frame from existing pictures. They are rough: the grapple cables run over the raider, the scan rings are plain circles. C4 (jump in front of a foe) is covered by `passage_vanish_*` and `passage_collapse_*`. All speaker clips (8) and the intro 12 clip are done; model clips for the 17 job pictures render as `job_j*.mp4`.
- **Tier 1 status:** C1 to C10 all have a clip; D (54), E (30 loops), F (13 rooms), I (13 ships), B (12 panels plus the two moon clips), A (city, moon; title loop and berth still to do), J (17), K (the speakers are ready; story beats need scripts of shots), M and the player screen (P7) remain.
- **Moon pictures kept for the game (operator, 2026-12-25):** `images/mood/cyber-moon.webp` and `images/mood/earthlike.webp` (and the clips `intro_01a_moon-far`, `intro_01b_moon-leaves`) are also for **later in the game, when the player meets a Moon** (the Moon scenes in chapter 5). The intro uses copies (`images/intro/01-moon.webp`, `01-world.webp`).
- **Intro changes done (data only, no code):** `intro.json` panel 1 is now two panels, "The Moons" (the cybernetic moon) and "The lanes" (the earthlike planet, with one new line each: "They left the lanes behind them, and the people on the lanes." and "Every lane is a border now."). Operator to read and confirm the two new lines. The old `intro/01-lanes` picture is unused (the Course page move is not needed: that page uses the system pictures). Intro 08 (the jump) now shows a single non-player ship entering a tear of light (the earlier ship picture, seed 3611).
- **Blockade passage** now shows ten warships of a new heavy warship design (`images/things/warship.webp`) round a Haldmark-style industrial world (`images/mood/haldmark-world.webp`), not the player's ship or Earth.
- **Job clips 02 and 03** are re-rendered as slow pans (02 pans right, 03 pans left) because 02 lost a crate and 03 broke a chain.
- **Tier 2 started:** repair pairs (`repair_array`, `repair_fin`, `repair_harmonics`, `repair_recycler`, `repair_recycler-working`: a push-in on the broken picture, a sweep of light, the repaired picture; `tools/video/repair_pair.sh`; the before and after pictures are from different angles, so it reads as a cut to the fixed view), and the credits backdrop (`ui_credits-backdrop`). Spy-case clue and event pictures have push-ins (`still_events_*`). Still Tier 2: C11 to C16 passages, the four other Moons' arrivals (arrival clips exist for their places), crew at work, careers and life ashore, the plot beats K that need scripted shots.


- **2026-12-25 evening, renders finished:** chain_f (17 job clips) and chain_g (intro, with the new 08 jump) are done; review sheets rebuilt at 19:20 in `clips/review/`. Jobs 02, 114 and 123 are programmatic pans (`pan_still.sh`), because the model split, jumped or warped their objects. New clips: `title_loop`, `passage_berth`, `story_wave`, `story_waking`, repair pairs. Player screen built (`game/ui/clips.gd`, `clip_player.gd`, `data/videos.json`; Videos setting). Remaining: converting all clips into `game/art/video/` (`make_videos_json.py --convert-all`, about 50 to 60 MB), intro panels playing their clips, C11 to C16, and the story beats that need new pictures (`docs/plan-g43-story-shots.md`).
