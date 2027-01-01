# Making pictures for the game

**Audit 2026-12-29:** the method and the allowance stand (plan on about 200 runs a day; what we add to the game doesn't change it). `pictures.json` has 557 records. New since: eight lane events and their backdrops, a title picture, and Part 2's 19 scenes (`images/after/`) and 13 faces (`images/people/after/`). Lesson from the Citadel picture, redrawn because nobody could tell what was in it: name one clear subject, keep it large, and lay the real ship over it with `ship_at.py` instead of asking the model for a small dark ship.

**Audit 2026-12-27:** the method stands. The day's allowance is about 200 runs (not a measured ceiling); count runs and stop before asking for more. Picture kinds now include the guide's screenshots (taken from the game, not made by the model; `tools/guide/shots.sh`).

**Audit 2026-12-24 (night):** pictures now also cover bar rooms by kind of place (hall, city, den, cellar, farm, transit, garden, watch room, cafe); same recipe and tool.

**Audit 2026-12-24:** pictures made since: the twelve-panel intro (`images/intro/`, `tools/pictures/record_intro.py`), the voyage fold-in and fold-out and the scanner room (`tools/pictures/t4_prompts.json`). `tools/pictures/record.py new DEST SUFFIX SEED PROMPT` files a picture (the suffix is the saved filename tail without `.webp`) and `tools/pictures/to_game.py` ships it to `game/art/pic/` with `pictures.json` (387 records). Z-Image Turbo at 1536x864, 8 steps; the day's allowance rule below is unchanged. Pictures that look like the sea are discarded.

**Audit 2026-12-24 (later):** markets and docks now differ by faction: `images/places/market-<faction>.webp` and `dock-<faction>.webp` for the seven factions (brokers, guild, consortium, union, syndicates, choir, haldmark), shipped by `tools/pictures/to_game.py` and chosen in `ui/pages.gd` (`_place_picture`) by who holds the port, with the plain `market` and `dock` as the fallback. Broken-equipment pictures: `events/scanner-broken`, `events/dispenser-broken`. `pictures.json` has 403 records.

**Librarian type:** skill

## What one day allows

- **Hugging Face PRO: 40 minutes of hosted graphics-card time a day**, resetting 24 hours after the first use (Hugging Face's ZeroGPU documentation, read 2026-12-15). Past that it can spend prepaid credits at $1 per 10 minutes: **never spend credits without asking the operator.**
- There is also a limit on the number of runs.
- Measured on 2026-12-14/15: **at least 123 new pictures, 88 turned views and 29 background removals (240 runs) in one day, and no limit was hit.** The real ceiling is higher and not known. Plan on about 200 runs a day.
- At the same rate, a new person with all seven views and a cut-out is 8 or 9 runs, so about 20 people a day; a room, place or event is 1 run, more if redrawn (roughly one in six needed it).

## Tools and licences (the game may be sold)

| Job | Tool | Model, licence |
|---|---|---|
| A new picture from words | `mcp__hf-mcp-server__gr1_z_image_turbo_generate`, 8 steps, shift 3, `random_seed` false | Z-Image Turbo, Apache 2.0 |
| The same thing from another side | `dynamic_space`, `mcp-tools/Qwen-Image-Edit-Angles`, `randomize_seed` false | Qwen-Image-Edit-2509 + dx8152 angles add-on, Apache 2.0 |

**Do not use** FLUX.1 Kontext dev or FLUX.1 Krea dev (non-commercial), though the same list offers them. Check the licence of any other model first.

The recipe reproduces: ship 1 redrawn from its prompt and seed was identical pixel for pixel (same service, 2026-12-15).

## Drawing on this computer (since 2026-12-30)

The same model as the hosted tool, Z-Image Turbo, with no allowance to run out and nothing sent anywhere. **Use it for any new picture made from words.** Turned views and cut-outs still need the hosted tools.

```
tools/pictures/draw_local.py OUTDIR JOBS.json       JOBS: {"name": [seed, "prompt"], ...}
```

- About 35 seconds a picture at 1536x864, after 2 to 4 minutes of starting up, so draw in batches. Pictures already in OUTDIR are skipped: to redraw one, move it away.
- It takes the graphics card's lock, so it waits its turn with the video tools and the language model. It needs about 13 GB of free memory: don't run the full test suite beside it.
- The model files (21 GB) are in `/mnt/windows/hf-video-cache`, with the video models: `Tongyi-MAI/Z-Image-Turbo` (all but the transformer) and `Comfy-Org/z_image_turbo` (the transformer, bf16). Both Apache 2.0.
- File with `record.py local DEST PICTURE SEED PROMPT`, so that the recipe says where it was drawn.
- The same prompt and seed give nearly the same picture as the hosted tool, not the identical one. Keep the file.
- **Speed:** the weights must be copied out of the file into memory (`in_memory`). Left in the file they are read from the disk at every step: a minute a step, and it looks as though it has hung.

**If `hf-mcp-server` is missing from `/mcp`:** it is set up for one project folder at a time. From this folder run `~/.local/bin/claude mcp add --transport http hf-mcp-server "https://huggingface.co/mcp?login"`, restart, and sign in with `/mcp`. The claude.ai Hugging Face connection is a different one, and has picture-making turned off.

## What works in a prompt, and what doesn't (keep adding)

Look at every picture at full size, beside the person's own portrait in `images/crew/<id>/face.webp`.

| Wanted | Doesn't work | Works |
|---|---|---|
| Kovac, Haro looking like themselves | hair and clothes alone ("tousled black hair"): the face came out as somebody else's | where the face is from, and its features: "handsome Croatian man, tanned, strong jaw", "young Spanish woman with olive skin" |
| Teller's grease smudge | "a small grease smudge on one cheek": drawn as a bruise or a cut | leave it out: "a clean unmarked face" |
| No writing on lanterns | "paper lanterns", "lantern-lit night market": Chinese lettering, whatever else is said | "an evening street market with strings of bare light bulbs" |
| No numerals on a roulette wheel | "no numbers" | nothing in the words does, not even "spinning so fast that it is a blur". Put the wheel at the bottom edge and crop it out: Castell's was cropped to the top right 72% |
| Somebody watching a boxing match | "at a boxing match, both arms up", "two gloved boxers": the gloves go on the person watching | the person "in the stands, bare fists in the air", the ring small and far below |
| The backs of playing cards | "a fan of playing cards seen from their backs": half fronts, half backs | "both hands folded over a few cards lying face down on the table, plain solid dark blue cards" |
| Rennick's face | "a broken nose": a dark mark under the nose, like dirt | "a wide flat nose" |
| Brun's face | "a pale scar through one eyebrow": a bleeding cut | "a clean unmarked face", and "very short boyish iron-red hair", or it grows to the chin |
| Ferro's face | "a stocky grey-haired man": from another continent in one picture of three | "a stocky grey-haired European man". Say where every face is from |
| Giving an order to charge | "one arm raised": **it came out as a raised-arm salute. Never ask for one straight arm raised** | give the hands something to hold: "both hands holding reins" |
| A paper bag or cone of popcorn | printed with lettering | "a big plain white paper bag" |
| A market stall | price tags with scribble on them, whatever is said | look for them, and crop (Varga's lemon tree lost its left quarter) |
| Fruit on a little tree | "a small potted lemon tree": no lemons | the number and the colour: "with five bright yellow lemons" |
| An exact number of things in a ring | "exactly five moons at the corners of a pentagon": six, every time (two seeds, 2026-12-31) | draw it, then replace the one too many by hand with a piece of the same picture, and redraw the threads whole |
| A game booth without a headset | | say what is there, not only what isn't: "face bare and clearly seen" |

In general: this model pays little heed to "no ...". Describe the thing you do want in the place where the unwanted one would go. Anything named in the prompt may turn up on or in the hands of the main person.

## Reference views first

Every person and every thing that will appear again gets six views, people also a face close-up, **before** any scene uses it.

1. Make the first picture from words. Person: full body, front, plain grey background, 832x1248.
2. Give the tool's **Image URL** of that picture to the angle tool. The address is temporary: do all the edits in the same session. If it has expired, make the first picture again from its recipe.
3. Views: `rotate_deg` 90 or -90 for the sides (a second turn from a side gives the rear), `vertical_tilt` -1 for top and 1 for bottom, `move_forward` 10 for the face.
4. Look at them. If the face or shape changes, redo with another seed, or say so.

Limits: turns are 45 or 90 degrees at a time; top and bottom are steep high and low angles, not true plan views; unseen sides are invented.

## Filing (straight after each picture, not at the end)

```
tools/pictures/record.py new  images/<folder>/<name>.webp <saved name ending> <seed> "<prompt>"
tools/pictures/record.py edit images/<folder>/<name>.webp <saved name ending> <seed> images/<source>.webp '{"rotate_deg":90}'
```

`--dry-run` shows what it would do. Recipes are in `game/art/pictures.json`.

```
images/ship/{right,front,left,rear,top,bottom}.webp      right.webp is the master (ship 1)
images/crew/<id>/{front,left,right,rear,top,bottom,face}.webp
images/places/<port>.webp        the world or station itself
images/ship-at/<port>.webp       the ship there
images/rooms/<id>.webp
images/voyage/<kind>.webp        the ship against a backdrop, shown on departure
images/systems/<id>.webp         a star system, shown on the Course page
images/ship/cutout-top.png       the ship from above, for the duel and hunt scopes
images/{backdrops,events,lockers,evidence,people,things,cutouts}/
images/sheets/*.jpg              contact sheets for review
```

`images/crew-*.svg` and any screenshots there are the operator's: leave them. Commit the folders above by name, never all of `images/`.

## What a picture may show

- **Evidence in the spy case** (`spy_case.json`: `secret_item`, `trace_items`) appears only in *reveal* pictures (`lockers/`, `evidence/`, `events/`), which the game shows only when the player's own notes say the same thing. It must not appear in a person, room or place picture: no family photograph for Rauth, second log cartridge for Teller, datachip or note for Kovac, prayer beads, cipher card or sidearm for Okoye.
- Nothing may hint at who the spy is. No weapons on people.
- No artists, films, studios or other people's designs in a prompt. No lettering.
- Reuse the fixed description word for word.

## Putting pictures together, and into the game

- People: ask for a "Realistic cinematic studio photograph"; without it the model may draw a flat illustration. If a face close-up crops badly, `move_forward` 5, then 10 on the result.
- Cut-outs: `dynamic_space`, `not-lain/background-removal` (BiRefNet, MIT), `{"image": <URL>}`; of the two PNGs returned, the **second** is transparent. Save to `images/cutouts/<id>.png`.
- A picture on a plain dark background can also be cut out on this computer by keying out the background with Pillow (`images/ship/cutout-top.png` was made so); no run of the hosted services is used.
- A thing drawn "isolated on a plain flat bright green chroma key background" can be keyed out on this computer (`tools/pictures/deck_plan.py`), also two versions of it with the same seed ("a worn ...", "a new ..."). Good first time for 20 of 20 parts (2026-12-30). Shiny metal picks up the green.
- People beside a ship come out too large if they stand on it. "Tiny welders ... on the hall floor below, dwarfed by the huge ship" gave the right size. Look for figures whose head is hidden behind something.
- Scale (2026-12-31): "extreme wide shot" and "no bigger than an ant" make a figure really small. A lone square hole reads as a grave, and a line above an astronaut reads as a hanging.
- What the model makes of a word (2027-01-01): "keel of a starship" gives a whole model ship on a stand, so ask for "extreme close-up of a beam". "Like a clock without hands" gives a clock with hands: say what is there, never what isn't. "Lantern-like" gives a paper lantern. Two of something need "two identical ... side by side". For somebody the story doesn't describe, ask for them from behind.
- Interiors, objects, animals and crowds came out right first time, 23 of 28. While the tests ran on the same computer a picture took 85 seconds, and the words for 28 pictures four minutes before the first.
- Style and the ship (2027-01-01): "painterly illustration" gives a drawing that fits none of the others; begin with "Realistic cinematic photograph, science fiction film still". Asked for "a small grey spaceship", the model draws one of its own, never ours. Frame the ship out instead: a robotic arm against the rock, scoops seen from under the hull, the view from an open hatch. Four of four were right that way.
- The ship over a place or backdrop: edit the `SHOTS` table in `tools/pictures/ship_at.py` and run it.
- Crew in rooms is laid together by the game itself (`game/ui/scene_view.gd`).
- Into the game: `tools/pictures/to_game.py` copies what the game shows, made smaller, into `game/art/pic/`. A new kind of picture also needs a line there and in the screen code (`game/ui/pages.gd`); see `docs/plan-g11-pictures.md`.

## Fixed descriptions

Full prompts are in `game/art/pictures.json`. Change a person or place there and here together. The looks of the replacement candidates are a first choice, not canon.
