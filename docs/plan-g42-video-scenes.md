# G42: short video scenes (a first test)

**Librarian type:** plan
**Status:** begun 2026-12-24. The full catalogue is now in `plan-g43-cutscenes.md`. The first job is a test of whether the local video model (`docs/skill-video-clips.md`) can make clips worth keeping. Nothing here goes into the game until the operator has seen the test clips.
**Why:** the intro is twelve still pictures (`docs/plan-g35-intro-story.md`). A few moving scenes, 2 to 6 seconds each, would set the mood before the intro and mark the pivotal moments. The mood is the one in `plan-g41-mood-and-variety.md`: determined humanity, a market of stalls and guides, the fortunate beside the destitute, and a cold, bright, strange sky above it.

## Rules for every scene
- No lettering, no marks of a real nation, party or person. No names of films or artists in a prompt.
- No weapons on people. No gore: the parasite scene (S9) is shown by what the person does, not by what the creature does.
- Nothing that looks like the sea (no boats, no water, no railings). Space stations have no rain: low red light and shadow stand for night.
- One fixed description of the Siebenschlaefer in every prompt, and a keyframe picture from `images/` where one exists, so the ship looks the same each time.
- Short and silent. Music and the short sounds from the game go under it.
- The model and any tool used go into `game/data/credits.json` before a clip ships.

## The scenes

Where it plays: **A** before the intro (mood), **B** inside the intro, **C** at a pivotal moment in play, **D** an occasional scene (arrival or event).

| # | Scene | Length | Plays | Keyframe from | Notes |
|---|---|---|---|---|---|
| S1 | **Arrival in flashes.** Ships come out of a jump in bright flashes above a world, and settle into a slow line. | 4 s | A | `voyage/fold-out` | The look of the whole game in one shot. |
| S2 | **Anti-grav cars over a city.** A bright city at dusk, small cars sliding between towers and a garden terrace, strings of lights. | 5 s | A | a new picture | The fortunate: clean, glittering. |
| S3 | **The warren market.** A walk down a crowded station corridor of pop-up stalls: tarp canopies, lanterns, steam from pots, a guide waving. | 6 s | A | `places/market-palengke-1` | The have-nots, and the warmth. A hand-held feel. |
| S4 | **Jump in front of a ship.** Two ships in real space; one jumps right in front of the other in a bright flash, with a shimmer of particles. | 3 s | D (the jump duel) | `intro/08-jump`, `events/duel-destroyed` | Shows what the duel is. |
| S5 | **A wake on the scanner.** The scope in the Signals room, a thin trace crossing the green; a ring pulses as it is picked up. | 3 s | D (a contact) | `events/scanner-room` | Screen-only, no people. |
| S6 | **Falling into subspace.** The Siebenschlaefer seen from behind; the bow fades first, then the whole ship, into violet haze. | 4 s | D (the first dive of a game) | `voyage/fold-in`, `intro/12-under` | The ship's signature shot. |
| S7 | **The blockade.** Many warships arrive in flashes round a Haldmark world and settle into a ring. | 5 s | C (the blockade begins) | `intro/06-lanes-closed` | No flags or marks. |
| S8 | **The cold moon.** A vast moon wrapped in machinery, every light on and twinkling, turning slowly beside a planet. | 5 s | C (a Moon is met) | a new picture | Cold, but lit and alive. |
| S9 | **The parasite.** A person at a table grips their throat and looks wildly round; a shape moves at their lip, then out of frame; they go still, eyes empty. | 4 s | C (the first parasite host) | a new picture | Shown at a distance and in shadow. Reduce if the model makes it gory. |
| S10 | **The sister ships and the station.** A yard at night under red light; the fleet leaves; the station and the sister ships are lost in a silent white flash. | 6 s | B (the Event) | `intro/10-yard`, `intro/11-event` | Replaces still 11. |
| S11 | **Brandt sits down.** A plain room, the liaison takes the chair across from the Captain and lays a folder on the table. | 4 s | C (Command's first brief) | `face/brandt` | Dialogue-free; a slow push in. |
| S12 | **Docking.** The ship settles into a berth under work lamps; a gantry swings; vendors look up. | 4 s | D (first arrival at a dock) | `ship-at/haven` | Warm. |

## The test (first)
1. Run the recipe in `docs/skill-video-clips.md` as it stands: a text-to-video clip of the ship in space, then an image-to-video clip from a keyframe.
2. Then three real scenes, in this order, because each is a different kind of test: **S6** (the ship, from a keyframe), **S3** (a crowd), **S1** (flashes).
3. Record the exact commands, peak memory and time per clip in `docs/skill-video-clips.md`, and judge each clip against the rules above.
4. If the clips are usable, stitch them with ffmpeg and plan the screen that plays them (a video node, skippable, with a setting to turn it off).

## Ticks
- [x] V1. Environment set up (venv, model downloaded to `/mnt/windows`).
- [x] V2. Text-to-video test clip.
- [x] V3. Image-to-video test clip.
- [ ] V4. S6, S3 and S1 made and judged.
- [ ] V5. Operator's choice of scenes; plan for the player screen, the skip button and the setting.
- [ ] V6. Credits updated for the video model.

## Test notes (2026-12-24)
First three clips made; results in `docs/skill-video-clips.md`. Image to video keeps the ship's design; motion needs strong prompts. Clips are 2 to 3 seconds at 576x320, 77 to 130 seconds each, and fit the 8 GB card easily. Next: S6 from the real keyframe at a larger size, then S3 and S1 (V4), and cut the text encoder to a saved prompt file once the scene prompts are settled.

## Shot rule (operator, 2026-12-24)
A wide scene holds nearly still (slow or locked camera, small ambient motion). Big movement by a person is a cut to them, with many linking keyframes. One kind of motion per shot. Keyframes must be sharp and free of malformed people. Details and test results: `docs/skill-video-clips.md`.
