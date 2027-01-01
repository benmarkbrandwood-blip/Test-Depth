# Making short video clips for the game (how-to and what fails)

**Librarian type:** skill
**Written:** 2026-12-24, from the first day of tests. Plan and catalogue of clips: `docs/plan-g43-cutscenes.md`. Pictures that become keyframes: `docs/skill-images.md`. Scripts: `tools/video/`. Supersedes the first instruction sheet `docs/skill-video.md` (deleted; its content is here).

## 1. What a clip is
A silent clip of 2 to 6 seconds, made on this computer from **keyframe pictures** that are the game's own pictures (or composed from them), played in the game and followed by the still picture the game already uses. The video model invents motion; the keyframes hold the design. **Never trust the model to hold a design on its own.**

## 2. Environment (done once; already set up on this computer)
- Folder `~/spaceship_test/` (venv `.venv`, Python 3.10). Packages: torch 2.11 (cu128), **diffusers 0.41 from PyPI** (the newest source needs Python 3.11), transformers 5.20, accelerate, sentencepiece, imageio, imageio-ffmpeg, protobuf, numpy, Pillow.
- Models in `/mnt/windows/hf-video-cache` (set `HF_HOME` to it; about 33 GB, 120 GB was free): `Lightricks/LTX-Video` (transformer 7.2 GB, text encoder 18 GB, VAE 1.6 GB) and `Lightricks/LTX-Video-0.9.5` (transformer 3.6 GB, VAE 2.5 GB; **it takes keyframes at any frame; use it for linked clips**, with the text encoder of the first).
- **Run only when the graphics card is free** (under 1.5 GB used; Ollama and the librarian hold 5 GB): `tools/video/run.sh gen_link.py ...` waits for it and takes the shared lock `~/.cache/llm-gpu.lock`.
- Model-loading fixes that matter: `torch_dtype=` (not `dtype=`); text encoder with `offload_type="leaf_level"` (block level ran out of memory); `PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True`; do **not** set `HF_HUB_OFFLINE=1` with a model in several pieces (load from the local snapshot folder to go offline).

## 3. Commands
**Light, sparks and smoke over a still picture (a yard at work):** `tools/video/yard_work.py OUTDIR PICTURE...` finds the arcs in the picture and moves only the light, so nothing is redrawn; a light may be dimmed only a little, because the still has nothing behind it to show.
**A simple shape that must be exact (a disc, a ring, a light) is quicker and truer drawn by a script over the game's own picture than by the video model:** `tools/video/warp_bombs.py` (2026-12-30) makes two five-second clips in under a minute without the graphics card.

```
# one picture to video (first frame fixed)
tools/video/run.sh gen_clip.py --image key.png --width 576 --height 320 --frames 97 --steps 40 --seed 3 --out out.mp4 --prompt "..."
# several keyframes at chosen frames, each key "path:frame:strength"
tools/video/run.sh gen_link.py --keys a.png:0,b.png:72:0.8,c.png:144 --frames 145 --steps 40 --seed 9 --out out.mp4 --prompt "..."
# the fold keys from the game's pictures
python tools/video/compose_fold.py keyframes/
# to the game's format and a check sheet
tools/video/to_game.sh out.mp4 clips/
```
- Frames must be 8n+1 (49, 73, 97, 145 = 2, 3, 4, 6 seconds at 24 fps); width and height multiples of 32 (576x320, 384x576, 832x480).
- Timing at 576x320: 97 frames 2.5 to 4 min; 145 frames 4.5 to 5 min with 40 to 50 steps; peak graphics memory 1 to 3 GB (8 GB card is plenty).
- `gen_link.py` has a stronger "rigid, no morphing" negative prompt built in.

## 4. The method (do these in order)
1. **Choose the shot type** (§6). Decide the one motion.
2. **Make the keyframes** from true game pictures: existing stills, the angle views of the master (`images/ship/`), or compositing with Pillow (the ship's cut-out over a backdrop). New pictures: `docs/skill-images.md`, prompted "hyper realistic photograph, sharp focus, no motion blur, everything in focus".
3. **Inspect every key at full size.** Reject: blur, malformed people, hands or faces, wrong scale, text, a weapon on a person, anything that looks like the sea, rain on a station. Redraw before rendering.
4. **Write the prompt:** the subject, what moves, how fast, where it ends; one action; say "rigid" for ships; say "static tripod shot" for a locked camera.
5. **Render**, then look at a sheet of frames (`to_game.sh`), then play it. Judge against the rules in §5.
6. **File**: keys under `images/video/` with recipes (`tools/pictures/record.py`), the clip under `clips/` when the player screen exists. Record what failed and why in §8.

## 5. Rules (from the tests)
1. Keys come from the game's true pictures; the model changes the picture it is given a little but does not remember a design.
2. **One kind of motion per shot: the people move (camera locked) or the camera moves (people still), never both.**
3. **Wide scenes hold almost still.** Big movement by a person is a **cut to that person** with a key for each pose (a simple gesture is three keys: start, middle pose, end).
4. **Keys must be sharp and well drawn.** A blurred key reads as movement and is warped to fit; malformed people in the key are amplified by the video. Real blur appears by itself in motion.
5. **No talking faces.** Ships, places, hands, objects, people gesturing, people at a distance. Faces only wide or full-body. A person who will appear in more than one clip needs a **reference sheet first** (front, side, rear, face close-up; `docs/skill-images.md`), and every clip's keys are cut from it.
6. **Ship fixed rules:** the prow is on the right; the prow enters a vortex first; it leaves one **nose first, fading into full form**; the vortex is **white and pale cyan, little purple**; ships are rigid.
7. Same rules as the pictures: no lettering, no real marks, no weapons on people, nothing that looks like a sea, no rain on stations (low red light for night). Gore by reaction, not by the creature.
8. **How many keys:** one every 1 to 1.5 s where something changes; for a turn, two to three seconds apart; a plain drift needs one; a loop uses one picture as first and last key (a loop with the same first and last key and no middle key stays still: add a middle pose if it must move).
9. Keys must agree in shape. Pictures made separately (the angle tool's views of the same ship) disagree on details; keep neighbouring angles (45 degrees apart) and few of them; make the **middle key soft (strength 0.6 to 0.8)**.
10. Short: 6 s is the longest; landscapes fade into haze after about 3 s unless pinned with an end key.

## 6. Shot types and what to expect
| Shot | Recipe | Result so far |
|---|---|---|
| **Fold-out** (ship leaves the vortex nose first, fading in) | 5 composed keys (`compose_exit.py`), vortex on the left | **Works** (`c2_foldout`) |
| **Fold-in** (ship into the vortex) | 5 composed keys, 145 frames, linked | **Works well** (`compose_fold.py`) |
| **Ship turning** | 3 keys: two neighbouring angles and the stern, middle key 0.6, "rigid" prompt, 50 steps | **Works**; a small ripple remains (a light `tmix` blend helps) |
| Ship drifting / engines | One key, strong motion words | Works; slow words give a still picture |
| **Arrival at a place** | first key = the still, camera glides away (no rotation), reverse the clip | **Works** (`batch.py arrivals`) |
| **Landscape / place** | One key, a clear amount of camera push | Stable about 3 s, then haze |
| **People moving (camera locked)** | One clean key, "static tripod shot, only the people move" | Works if the key is clean; strong converging lines can pull the camera forward |
| **Camera moving (people still)** | One key, "everyone frozen, only the camera moves" | Works until something near the lens warps: the near foreground must be clean |
| **Gesture by one person** | Three keys: reference, middle pose, reference; full-body | Face holds with pinned ends; the middle key is needed or she stays still |
| Crowd and camera both moving | | **Fails** (distorted) |
| Text only, no key | | **Fails** (the design changes) |
| One key for a big change of state (a fold, a collapse) | | **Fails** (cuts to a tunnel, or melts the hull) |

**A still with the camera moved over it (`tools/video/moon_walks.py`, 2026-12-31):** for anything the model would melt, or when the game is being played and the graphics card is wanted. Each line in its table gives the zoom and where the camera leans at the start and the end, and can make warm light breathe. 28 clips take under two minutes with seven at a time. A name with `rooms/` before it is in `images/rooms/`.

## 7. Playing them (design; not built)
Godot 4 plays **Ogg Theora (`.ogv`)**: `tools/video/to_game.sh` makes it (`libtheora` is present). Each clip is 0.3 to 0.8 MB. A skippable overlay, music continues, no sound in the clip. `game/data/videos.json` maps an event or place to a clip with the still as the fallback. **Setting: Videos: always / first time only / off.** **Arrival clips play at every arrival** (operator, 2026-12-24) and obey that setting. Resolution test pending (§9).

## 8. What did not work (log; keep adding)
- Text-only ship clip: a different design, small, almost no motion (`ship_t2v`).
- One key plus "folds into haze": a still picture, or a cut to a purple tunnel with no ship, or the camera pushing into the hull until it melted and went to grey fog (`ship_s6`, `ship_s6b`).
- Five angle keys for a turn: neighbouring keys almost identical and the master and its edits disagree on the hull; it wobbled like rubber (`link_turn`).
- A walking camera through a market from a picture whose people were already malformed: very distorted (`market_i2v`).
- The same picture as first and last key for a gesture: perfect but frozen (`brandt_pinned`).
- A "locked camera" in a picture with strong arches: the camera still drifted forward (`arcade_i2v_people`).
- Block-level offloading of the text encoder, `HF_HUB_OFFLINE`, and diffusers from source (see §2).
- Asking for a colour in words alone ("less purple") (the key picture's colour decides).

- **Arrival with only the place picture as the LAST key** (`d_arrive_haven`): the station was a melted, different wheel until the last frame snapped into the real one. **A key at the end does not hold the earlier frames; the first key is what holds the design.**
- Gesture/arrival ideas that need the first key to be the true picture: for an arrival, render **first key = the place's still, camera drifting away, then reverse the clip with ffmpeg (`-vf reverse`)**, so it ends exactly on the still (test queued: `d2_haven`, `d2_kilnholm`).

- **Layering (operator, 2026-12-24):** in composed keys a nearer object must **hide** the farther one (alpha-over), never blend through it. My first fold keys screen-blended the vortex over the ship, so the vortex showed through the hull. Both compose scripts now draw the ship over the vortex.

- **Wheel stations with spokes (Haven) must not rotate** (operator, 2026-12-24): turning spokes blur and warp. Say "does not rotate, every spoke fixed and sharp" and move the **camera** (sideways glide) instead; if it still blurs, change the view along another axis (up/down or a slow push-in).

- **Arrival result (2026-12-24):** first key = the place's still, "camera glides away, does not rotate or change shape", 73 frames, then **reversed** with ffmpeg so it ends exactly on the still: **works** for Haven (spokes stay sharp when the wheel does not spin) and Kilnholm station. Ambient loops from one key (dock, bar) move only slightly: fine as ambient, they cross-fade back to the still. Batch runner: `tools/video/batch.py arrivals`.


## 8b. Picture design rules for anything that will become a clip (operator, 2026-12-25)
The video model tracks a scene by **clear flat planes and distinct separate objects**. Design (or redraw) the still with that in mind:
- **Avoid regular ovals, spheres and cylinders carrying complex detail that has no anchor** (a ringed or spiral stack, a ball covered in domes or honeycomb). They rotate badly and melt (`gutter` as a round rock, `crossing` as stacked rings).
- **Prefer flat planes, straight edges and separate blocks** (market blocks and arms for a station; flat ground, not multifaceted terrain, for a surface place: `cinder`, `slag`).
- **Irregular shapes track better than round ones:** an asteroid is a lumpy kidney or peanut with a flat ledge and a cliff face, not a ball.
- **A cluster of similar objects helps**: the relation between several domes (`spindrift`) lets the model keep track; one lone detail-covered thing does not.
- **Scale and perspective:** a city or station drawn on a planet's surface reads as half the planet's size. A place meant to float must be **small against the planet and clearly far above it** (empty black gap, planet in a corner), not sitting on its surface (`citadel` redrawn as a platform city in orbit).
- **No air in space:** every building on an airless world or in open space is under a dome or inside a hull (`citadel`, `slag`, `cinder`).
- **Camera:** for a spheroid or a body without planes, **do not rotate or pan; slowly zoom in with a small slow shift**. Rotating wheels with spokes: no rotation, move the camera.
- Results 2026-12-25: tollhouse, verger, spindrift, umbra, slag and anvil arrivals were good; gutter (round rock), cinder (rough terrain) and crossing (stacked rings) were poor and were redrawn.
- Ambient loops: render **193 frames, one direction only** (about 8 s). Never boomerang a clip with people in it: they visibly walk backward (operator, 2026-12-25). Boomerang is fine only for things with no walking (a plant swaying). Window scenery gets its own motion in the prompt (a car passing, a planet turning). The player should fade between plays rather than rewind.

## 9. Open tests
- **Resolution (done 2026-12-24):** native 832x480 is only slightly sharper than 576x320 upscaled with Lanczos; **render at 576x320 and upscale; native 832x480 (about 2x the time) only for hero clips.**
- Three-key gesture with a drawn middle pose; politician references; the parasite scene (shown at a distance and in shadow; try anyway).

## 10. Licence and credits
Video model **LTX-Video 0.9.5, Open RAIL-M licence** (use restrictions; outputs may be used commercially; licence text: `ltx-video-2b-v0.9.5.license.txt` in the model's repository). Text encoder: Google T5-XXL (Apache 2.0). **Both go in `game/data/credits.json` before any clip ships**; the operator reads and confirms the licence. No text in the game says how clips are made.

### 8c. Review findings, 2026-12-25 (second pass)

- **Orbiting places must look small and far from the world.** Buoy, Fathom and Seedvault were drawn low over a planet or ocean, so the station looked half the size of the world. Redrawn as a flat platform floating alone in black space with the planet small and far in the lower left corner. Sill is the model: clearly in orbit.
- **No sea-looking surfaces under a station.** Fathom stood on what looked like water; an orbital station is never drawn over a sea.
- **Ringed planets wobble.** A ring seen at an angle crosses in front of and behind the planet and warps in video (Dune). Draw a ringless banded planet, or the ring exactly edge-on.
- **Dunes and other soft ground must not be panned.** The sand shifts and swims. Use a straight zoom only (Dune).
- **A regular ring station (Quad) pulls in on some segments and out on others** when the camera glides. Use one uniform zoom and say that every part moves together (Quad, Envoy).
- **The main building must stay in frame the whole clip.** Rime warped when the building entered the frame during the glide. Use a zoom that keeps it centred.
- **Ambient loops: no boomerang** (people walk backward). See the ambient loop entry.
- **Ship passes:** a freighter must not look like one hull; draw a string of crates towed by tugs.
- **Fallback for places the model cannot track:** `tools/video/zoom_still.sh picture out.mp4 [end_zoom] [frames]` makes a slow push-in on the still with ffmpeg (no video model, so nothing warps). Envoy (a floating city of many thin spires) warped twice with the model, even with a plain zoom; the programmatic push-in is clean. Use it for spire-heavy or soft-ground places; accept the loss of parallax.

### 8d. More findings, 2026-12-25 (third pass)

- **Nothing can arrive part way through a clip.** The model only links the keys it is given; it cannot predict what comes before or after them. A thing that enters the frame during the clip (a ship, a building, a crowd edge) gets mangled (Cantor's left side; Rime's building earlier). Everything in the clip must already be in the first key.
- **A planet changes face in a second if it is the thing the camera works on.** Buoy's planet spun very fast and Glimmer's planet changed its whole face. When a planet is in shot, do not use the model: push in or pan on the station with `zoom_still.sh` (cx, cy lean the push toward the station).
- **A cylinder or ring with fine detail breaks up** (Fathom's central module). Zoom in only, programmatic.
- **Empty rooms: do not just show a static screen, and do not ask the model to invent people.** Cargo grew a ghost. Use `tools/video/lights_on.sh`: dim red emergency light, flicker, then normal light fully on (signals, cargo, mess, bunks, captain, rec, keel, and the four modern rooms). Control and chart keep their model loops (screens and hologram move).
- **Choosing the method by place:** model glide for ground and station scenes with clear flat planes (most arrivals); `zoom_still.sh` for spires, soft ground, planets in shot, detailed cylinders, rings; `lights_on.sh` for empty rooms.
- **Docks (2026-12-25 review):** Dock-brokers (several ships and people to relocate) and dock-haldmark (a ship partly leaving the frame) broke the model: anything that moves between hull, frame edge and people gets reshaped. Dock-night did not move at all. All three are now `tools/video/lights_zoom.sh`: a slow push-in with the flashing navigation lights of a distant ship crossing a dark gap in the hangar. Avoid static scenes: every clip needs at least a slow push-in or something small moving. The lights are small; make them larger if they do not read on a big screen.
- **C8 silent running** is `lights_on.sh` on the control room, reversed (normal light fades through a flicker to dim red). `passage_silent-running.mp4`.

### 8e. Programmatic methods added 2026-12-25 (no video model, so nothing can warp)
| Script | Makes |
|---|---|
| `tools/video/zoom_still.sh` | slow push-in on a still (leans with cx, cy); reverse it for a pull-back |
| `tools/video/zoom_all.sh dir...` | a push-in for every picture in `images/<dir>` (`still_<dir>_<name>.mp4`) |
| `tools/video/lights_on.sh` | empty room: dim red, flicker, normal light; reversed = silent running (add `tpad` to hold the red 4 s) |
| `tools/video/lights_zoom.sh` | push-in with a distant ship's flashing lights crossing a dark gap |
| `tools/video/flash_out.sh` | a ship lost in a flash: `collapse` (white, silent) or `vanish` (pale blue), then empty stars; `passage_collapse_<ship>`, `passage_vanish_<ship>` |
| `tools/video/moon_leaves.py` | intro panel 1b: the cybernetic moon speeds away into space and leaves the earthlike planet (moon cut from its black sky, drawn frame by frame) |
| `tools/video/dropout.py` | the ship falls out of warp: rides the lane, shudders, a white flash, then drifts to a stop with its lights going down; ends on the picture `events/lane-adrift` (`passage_dropout.mp4`; 2026-12-28) |
| `tools/video/ship_in.py` | the real ship cut-out comes in from the left and stops where the still has it; since 2026-12-28 also for `events/lane-fast`, `-debris`, `-hauler` and `-crates` (`come_events-lane-*.mp4`) |
| `tools/video/ship_over.py` | the real ship cut-out laid over a scene that the video model has animated **without** the ship (`scene_events-lane-*.mp4`) |
| `tools/pictures/fold_stills.py` | the game ship in the vortex for `voyage/fold-in`, `fold-out`, `intro/12-under` |
- **The faction speakers** (`images/people/speakers/<faction>-body.webp` and `-face.webp`, seeds 4501 to 4515): Haldmark (iron-grey officer in a dark green coat), the Arc Concord (a calm silver-haired leader in a pale grey robe), Brokers (a sleek financier in a charcoal suit), the Guild (a weathered grower in a green work coat), the Consortium (a polished executive in white and pale blue), the Union (a bearded worker in an orange jacket), the Syndicates (a smiling boss in a dark red coat) and the Choir (a serene elder in a pale hood and linen). The body picture and the face portrait share a seed so the two look alike. Reuse these in every clip that shows a politician. Standing-and-breathing clips: `speaker_<faction>.mp4` (portrait, 320x480).
- **Image models draw the real Moon and the real Earth** unless told "machine" and "invented"; the cybernetic moon needed a 4th try (`images/mood/cyber-moon.webp`, seed 4407). The earthlike planet is `images/mood/earthlike.webp`.
- `tools/video/passages.py scan|snare|grapple|blockade|lanes`: frame-by-frame passages from existing pictures (rings, a closing ring, cables, ships arriving in flashes, a light wave). Keying a ship from a picture with a lit background does not work (boxes show); use the ship's own cut-out PNG.


**Never overwrite a clip in place while the game may be running (2026-12-26).** Re-converting the face and speaker clips with `ffmpeg -y` straight onto the `.ogv` files while the operator's game was open (playing Brandt's face on the Citadel dock) was followed by a crash when the Map tab was opened. The converter now writes `NAME.part.ogv` and swaps it in with an atomic rename. Still: check `pgrep -af godot | grep -v headless` before a bulk convert or an import, and do not run `--import` against a game being played.

### 8f. Lane events, 2026-12-28

- **Never give the video model our ship, even from a sharp key and with "rigid" in the prompt.** In the wreckage scene the dish shrank to a smudge and the aerials went within a second. Render the backdrop alone and lay the ship over it with `ship_over.py`.
- **Fewer objects read better.** The wreckage picture had thirteen wrecks and was cut to four (operator).
- Works: vapour from a burst pipe (locked camera, 97 frames); wrecks and a hauler (73 frames, reversed so that it ends on the still).
- Crates in front of a sun: two of them melt after two seconds; only the first 44 frames are used.
- A hologram "flickering" goes dark and changes shape. Reversed, that is the chart coming back in pieces, which suited the event.
- Steam over a supper table: with only a first key an arm reached in from the edge; with the same picture as first and last key the steam stood still (operator). It is now `tools/video/steam_rise.py`: the steam is lifted off the wall and carried upwards, no model. Lane streaks: with one key they burned out to white; pinned at both ends they flow well.
- **A clip pinned at both ends can come out frozen: compare two middle frames, not only the sheet.**
- **Rotation:** a picture's clips play in turn, and the game now remembers the last one between sittings (`game/ui/clips.gd`).

- **A small creature on a still background** (`tools/video/dish_stir.py`, 2026-12-31): the video model kept the dish clean but the creature hardly moved. Bending the still itself is sharper and loops: threads turn about the middle in a wave, the body swells along its length, and a mask holds everything at the glass still. It needs numpy, Pillow and scipy (the system's Python has them, the video one lacks scipy).

### 8f. Part 2's pictures, 2026-12-28 (`tools/video/part_two.py`)

- **A detailed round hull seen through a window can't take a camera move** (`liner`, "glide"): the ship melted into its own inside for the first half of the reversed clip. A locked camera with only the lanterns and the band moving is clean.
- **A crowd told to walk smears** (`good-year`): fine for about three seconds, then people double. Keep the people still, and move the awnings and the dust.
- Locked cameras worked first time for steam (`supper`), smoke with a planet behind it (`farside`), mist round a ship (`hidden-ship`), an old man with cards (`gaslight`) and scribes by candlelight (`cantor`). A glide worked for a ring of flat girders (`nowhere`).
- **More from the same day, found by the operator and on the sheets:** the ground of a grey moon swam under a drifting ship (`reliquary`), so that clip is made without the model: the ship is lifted off its black sky and glided over a still (`reliquary_glide.py`). A small dark ship over a planet melted into a blob (`citadel`): the picture was redrawn as a row of beacons in empty space, the model blinks their lamps, and the real ship is laid over it with `ship_over.py`. A couple embracing melted together when anything near them was told to move (`peace`): say that they stand still.
- **Judge ground, walls and floors in motion, not only on a sheet of frames.** A slow swim doesn't show on frames 16 apart.
- **Something invented in one corner of a locked shot needn't mean a new render.** In `watch` a second flame grew on the ice; `hold_patch.py` holds that patch at the clip's first frame.

### 8f. The crew's evenings, 2026-12-30 (`tools/video/night.py`, 48 clips of people from the waist up)

- **What works:** one key, 576x320, 73 frames, 40 steps, the camera locked, and one small thing named that moves (steam, bulbs, leaves, stars, a turning wheel, figures of light). 38 of 48 were good at the first try. Steam, smoke, nebulas and glowing figures move best.
- **What failed at the first try (10 of 48):** a wide laugh or an open mouth (the face changes to another expression, and to another face with it); a small, full-length figure (too few pixels for a face); hands that hold something small (one lets go, or the thing melts); an animal seen from the front near the camera (its head turned into two); a moon behind glass (one faded away); a person at the very edge of the frame (they lean in and cover the scene).
- **Second try:** say that the person holds the pose, say where the hands stay, and give the motion to something else in the scene (`OWN` in the script), with another seed.
- **Look at frames 40, 56 and 72 at full size.** The first second is nearly always good; faces go in the last.
- **Result of the second try:** eight of the ten were good. Two went wrong only near the end (a face at frame 60, a kitten that lost its ears when it turned its head) and were cut before that (`ffmpeg -frames:v N`): a short good clip is better than a third try. Do not ask a small animal to turn its head.
