# Pictures: prompts and how to make them again

Started 2026-12-14, to work out with the operator. No picture has been generated yet. The game draws its journey pictures and ship plan from plain shapes, and its portraits are hand-made SVG files in `game/art/crew/`.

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

> a small experimental starship with a long narrow dark hull, pointed bow, a row of small amber windows, two amber engine exhausts at the stern, no wings, no guns

One fixed description and one reference picture (image-to-image from the best first result) will keep the ship recognisable between pictures.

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
3. Is the ship description right?
