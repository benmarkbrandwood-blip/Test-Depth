# Models and licences used for the music

| Model | Repo | Commit hash | Licence | Downloaded | Accepted by |
|---|---|---|---|---|---|
| Stable Audio Open 1.0 | `stabilityai/stable-audio-open-1.0` (gated) | `f21265c1e2710b3bd2386596943f0007f55f802e` | Stability AI Community License, last updated July 5, 2024. Copy: `licenses/stable-audio-open-1.0-LICENSE.md`. Model card copy: `licenses/stable-audio-open-1.0-model-card.md` | 2026-12-16 | the operator, on Hugging Face, who logged in on this machine the same day |

All 60 clips were made with this one model (`provenance/<track>-<n>.json` has the prompt, seed and date for each). No other model, no input audio, no artist or song names in prompts. No MusicGen or AudioLDM 2.

## What the licence says (read from the file on 2026-12-16; not legal advice, have a lawyer confirm)

- Section 3: commercial use is allowed free of charge, but **you must register with Stability AI** at stability.ai/community-license. The licence **ends if you or your affiliates earn more than US $1,000,000 in a year** (from anything, not only this music); you would then need an enterprise licence.
- Section 4a: if you distribute the model or a product that uses any part of it, give recipients a copy of the licence, keep the notice in a text file (`music/NOTICE.txt`, ship it with the game), and **prominently show "Powered by Stability AI"** on the website, in the interface, an about page or the product documentation.
- Section 4b: follow the law and Stability's acceptable-use policy; do not use the outputs to make or improve another foundation AI model.
- Section 4c: you own the outputs "to the extent permitted by applicable law". Suing Stability over the model or its outputs ends your licence.
- The model card says the training audio (Freesound and the Free Music Archive) is CC0, CC BY or CC Sampling+, and was screened for copyrighted music.

## Still for the operator

- [x] Register at the address in Section 3. Done by the operator when the model was downloaded (2026-12-16); the operator confirmed it on 2026-12-27.
- [ ] Confirm yearly revenue stays under US $1M, or plan the enterprise licence.
- [ ] Put "Powered by Stability AI" in the game's credits screen and on the store page (`music/CREDITS.md` has the wording); ship `music/NOTICE.txt` with the game.
- [ ] Outputs may not get copyright protection everywhere (computer-made audio); the joining, looping and mixing is human-directed editing, which is recorded in each provenance file.
- [ ] Steam and some other stores want AI-generated content disclosed on the store page.
- [ ] Listen to every track and write a review note per track before shipping (not done yet).
