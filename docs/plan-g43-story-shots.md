# G43: the story beats as scripted shots (K), and the other open clips

Written 2026-12-25. Method names are those in `docs/skill-video-clips.md`. A "still" is a picture that must be made (picture allowance: about 200 runs a day; today about 45 used). Status: done / ready (the stills exist) / needs stills.

**Consistency (operator, 2026-12-25):** the AI Moons shown later in the game (Hollow, Hearth, Ledger, Warden, Mirror, and the Moon meetings in chapter 5) must look like the cybernetic moon of the intro (`images/mood/cyber-moon.webp`, seed 4407): grey rock overgrown with plated machinery, branching cyan circuitry, small clusters of white lights, antenna masts. Use that prompt as the base for every Moon picture, changing only the details that make each Moon its own.

| Beat | Shots | Method | Status |
|---|---|---|---|
| Ch1 close: Orla Brandt sits down with the Captain | 1. an empty chair at a table, a folder; 2. Brandt's hands set down the folder (no face); 3. slow push-in on the folder | stills for table and folder, a 3-key clip with a middle pose, or push-in on a still | needs stills (table scene; `images/people/brandt` exists for the face) |
| Ch2 Cold Conduct: the file thickening | a wall of papers and pins, a new page pinned | still + push-in, a page overlaid by a script | needs a still |
| Ch3 The Waking | the ship's lights come on room by room: control, chart, signals | `lights_on.sh` joined | **done** `story_waking.mp4` |
| Ch4 The Passenger | 1. the arrival (passage_fold-out); 2. **the parasite**: a person grips their throat, a shape at the lip, then still, eyes empty, in shadow, at a distance; 3. the assay in the laboratory; 4. the freed host | 2 and 4 need stills and probably do not work with the model (best effort, per the operator); 3 push-in on `pods/lab` | partly: 3 exists as a push-in |
| Ch5 The Five: the five Moons | Hollow, Hearth at Ember, Ledger at Fathom, Warden at Beacon, Mirror at Antiphon, each its own arrival, in the style of the intro moon | the arrivals exist for the places; the Moon pictures themselves are still to make from the cyber-moon prompt | arrivals done; Moon stills needed |
| The four trials | one signature shot each | | Tier 3 |
| Ch6 Seven Worlds | the seven releases (Kilnholm, Slipway, Tarn, Tally, Farside, Verge, Tether), the note leaving the hull | arrivals exist for each place; the note leaving needs a still | arrivals done |
| **The wave** | pale rings spread from five points across the stars and meet | `passages.py wave` | **done** `story_wave.mp4` |
| Endings (surrendered, sealed, ascended, stayed under, bargained, Haldmark) | one clip each | stayed under: the fold-in; the others need stills | fold-in exists; five need stills |
| The speakers (Haldmark, Concord, Brokers, Guild, Consortium, Union, Syndicates, Choir) | each standing, breathing | model, portrait | **done** `speaker_<faction>.mp4`; for speeches: compose with the audience pictures |

Other open clips: C11 stalking (a faint wake behind another ship: push-in on a ship picture with a trailing glow), C12 heat vent (glow along the hull), C13 patrol appears (flash-in, the reverse of `flash_out.sh`), C14 hunter closing, C15 drone, C16 the ship going under (the fold-in again, fading). The title loop `title_loop.mp4` and berth `passage_berth.mp4` are done.

Next: the Moon pictures from the cyber-moon prompt, the table scene for Brandt, the parasite stills.

**2026-12-25 later:** berth redone (the ship stays small, fades in inside the dock doorway, drifts right and down, grows only slightly). `story_terminal.mp4` (`tools/video/terminal.py`): a monitor in a dark room, code lines turning into plain words as the ship's mind wakes ("I am here"). Use it for the Waking (chapter 3) and the ship console; not yet mapped to a picture in `videos.json`.

**Terminal clip (operator, 2026-12-25):** when `story_terminal` is wired into the game, it shows the last screen of output with a blinking cursor for 3.5 seconds after the typing; this is built into the clip itself (15.5 s in all), so the player needs nothing extra.

**C11 to C15 done (programmatic):** `passage_stalking`, `passage_heat-vent` (hull glows orange in pulses), `passage_arrive_prey-patrol`, `passage_arrive_prey-raider`, `passage_arrive_hunter` (flash in, the vanish clips reversed), `passage_hunter-closing`, `passage_drone-closing` (`tools/video/tier2_passages.sh`). C16 is the existing fold-in. The hunter picture has a lit purple background, so its arrival flash shows a blue-grey wash rather than stars; if that looks wrong, redraw it on black.

**2026-12-25 night:** heat vent redone (`tools/video/heat_vent.py`): the ship sits in a grey pocket of subspace with a round window of open space at top right (the vortex still open); only the radiator vents at the stern glow, in pulses. The hunter clips now use a black-background copy of the hunter (`tools/video/hunter-black.png`, keyed from the purple picture; the game picture is unchanged).

**Push-ins for the rest of the pictures:** evidence, lockers, pods, rooms, places, mood, fight, backdrops now have a still push-in each (`zoom_all.sh`); `videos.json` maps 305 clips onto 224 pictures (only pictures the game ships). Still to make: Tier 3 (trial signature shots, careers, the endings) and the story-beat pictures.

**Haven test (operator, 2026-12-25):** arrival clips are now followed by a clip of the ship coming in (`come_<place>.mp4`, made by `tools/video/ship_in.py`; three ways: slide in from the edge, rise from below, or come in small from the distance, ending exactly on the ship-at picture). In `videos.json` a clip name `a+b` plays a then b (54 places). Shipped for the Haven test: `arrive_haven+come_haven` (over the ship picture), `loop_dock-brokers` (Haven's dock is the Brokers' one; the plain `loop_dock` was the wrong picture), `loop_bar-transit` (Haven's bar), `passage_heat-vent` (over the subspace picture while the ship is under). Heat vent redone: one pulse from red to white hot, on the vent. Hunter redrawn on black (`images/things/hunter-black.webp`, seed 4701), arrival and closing clips remade from it.

**All clips in the game (2026-12-25 night):** every mapped clip is converted (`make_videos_json.py --convert-all`, which skips files already converted; 768x432, Theora quality 4, no sound): about 370 files, about 85 MB in `game/art/video/`. Run `--import` after converting. Each picture's clips take turns on each visit (a model clip, a lights-on or push-in clip). Arrival clips are two in a row (`arrive_X+come_X`: the place, then the ship coming in). The voyage pictures (sun, lane, rocks, nebula, planet, station, subspace) have `come_voyage-*` clips: the ship moving across the screen. The picture `voyage/vent` (the first frame of the heat-vent clip) shows on the silent-running page after a Vent heat order and its clip plays there (`dive.last` records the last order). Repair pairs play over the patched picture of a fault (the radiator fin and the rest). Still without clips: faces and cut-outs (portraits), `things/warship`, `things/hunter-black`.
