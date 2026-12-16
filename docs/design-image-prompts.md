# Pictures: prompts and how to make them again

**How to add pictures now: `skill-images.md`** (this file is the earlier thinking). Started 2026-12-14, to work out with the operator. No picture is in the game yet. The ship's reference picture, chosen 2026-12-15, is `images/ship/right.webp`, made with Z-Image Turbo (Apache 2.0) on a hosted Space; recipe in `game/art/pictures.json`. The game draws its journey pictures and ship plan from plain shapes, and its old hand-made portraits (`game/art/crew/`) were removed in G11, replaced by pictures.

## Making a picture reproducible

The operator requires that pictures can be made again. For each picture kept, record one entry in `game/art/pictures.json`:

| Field | Why |
|---|---|
| `file` | the picture it describes |
| `model` and `revision` | the exact model and its version hash, not just its name |
| `seed`, `steps`, `guidance`, `sampler`, `width`, `height` | all change the result |
| `prompt`, `negative` | the full text, with the style block already joined on |
| `tool` | program and version that ran it |

- **The committed picture is the master.** The record lets us make near relatives of it; it cannot promise the same pixels on another card or program version.
- **Hosted generators (Hugging Face Spaces) may ignore the seed or change model without notice.** Use them to try ideas. Make the kept pictures on the operator's own 8 GB card, one at a time, behind the GPU lock (`flock -x ~/.cache/llm-gpu.lock`).

## Model choice (check each licence again before use)

| Model | Licence | On 8 GB | Note |
|---|---|---|---|
| FLUX.1 schnell | Apache 2.0 | needs a compressed (quantised) version | first to try |
| SDXL 1.0 | CreativeML OpenRAIL++-M | fits | many style add-ons, each with its own licence |
| Qwen-Image | Apache 2.0 | large; heavily compressed only | |
| FLUX.1 dev and Krea dev | non-commercial limits | | avoid for a game that may be sold |

The game is meant for itch.io with AI art declared.

## Style block (joined to the end of every prompt)

> painted science fiction illustration, muted deep blue and slate with warm amber lights, soft rim light, calm and lonely mood, clean composition, no text, no lettering, no logos

Negative: `text, watermark, signature, logo, extra limbs, deformed hands, photographic, neon, bright rainbow colours`

Prompts describe scenes from this game only: no artists' names, studios, films or other people's characters.

## The ship, said the same way every time

Operator, 2026-12-15: a ship for 7 to 12 people with 22 rooms (`design-draft-spy-cases.md` §1). **The reference is `images/ship/right.webp`** (operator's choice from seven trials). Where it differs from the earlier wishes, the picture wins.

> a matte black spaceship about 80 metres long with a long riveted hull like a Second World War submarine, a blunt bow, a tall conning tower amidships with a row of small amber windows on its front and no other windows, a large dish and antenna masts above the tower, a boxy bank of red heatsink vanes behind the tower, three small ion engines with pale blue glow at the stern, no wings, no guns

## More views of the same ship (checked 2026-12-15, not yet tried)

An image-editing model takes `images/ship/right.webp` as input and redraws it. All Apache 2.0: Qwen-Image-Edit 2509/2511 with a camera-angle add-on (`dx8152` or `fal` multiple-angles), and FLUX.2 klein 4B (edits and takes several reference pictures; about 13 GB as published, so 8 GB needs a compressed version, untested). Avoid FLUX.1 Kontext dev (non-commercial). Hosted tries stopped on the free allowance.

1. Views, on a plain background: above, below, side, front, behind close, behind far.
2. The operator picks; kept views become references too. Unseen sides are invented by the model, so check each against the others.
3. Scenes: cut the ship out of a kept view and set it on a separate backdrop (planet, star field, other ships). The ship then stays identical; an editing pass can match the light.

## First list

| File | Prompt (before the style block) |
|---|---|
| journey-planet | [ship] passing a ringed rust-brown gas giant, wide view, ship in the left third |
| journey-rocks | [ship] threading slowly through a field of dark asteroids, wide view |
| journey-nebula | [ship] crossing in front of a faint violet gas cloud, wide view |
| journey-station | [ship] leaving a spoked ring station with small lit windows behind it |
| journey-sun | [ship] as a dark shape before the glare of a nearby golden star |
| under | [ship] half faded into a violet rippling void, only the near half solid |
| drone | a small messenger drone flashing into existence beside [ship], a ring of distorted starlight around it |
| boarding | a darkened cargo corridor of a disabled freighter, two crew in work suits with hand lamps, seen from behind, no weapons drawn |
| wreck | a destroyed shipyard station among asteroids, drifting broken hulls, one small ship slipping away, no people |

Sizes: journey pictures 1280 by 512. Portraits, if repainted, 512 by 640.

## Open questions for the operator

1. Painted (as above) or flat drawn art like the portraits?
2. Should the portraits be repainted to match, or stay as they are?
3. Answered 2026-12-15: see the ship description above.

---
**Superseded in part, 2026-12-17:** the ship described above (a submarine-like hull, a tall conning tower, a bank of heatsink vanes) is to be redesigned as a modular ship that looks less like a submarine. See `plan-g15-expansion.md` stage E1. `images/ship/right.webp` stays the reference until the new ship master is made and approved.
