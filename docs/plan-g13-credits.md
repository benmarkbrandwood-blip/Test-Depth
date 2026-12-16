# G13: end-of-game credits

**Librarian type:** plan
**Status:** built 2026-12-17.

- The credits are a page (`Pages.credits`) reached from the first page and from the ending page ("Credits"). It has Back, a scrolling list and two buttons that show the Stability AI licence (`game/legal/`) and the Godot engine licence and copyright notices (read from the engine, not typed in).
- The words live in `game/data/credits.json`, not in code: who made it (placeholder "Made by the developers"), the AI use (Claude, Anthropic; Hugging Face), the music (Stable Audio Open 1.0, with **"Powered by Stability AI"** in larger type and the licence notice), the picture models (Z-Image Turbo, Qwen-Image-Edit-2509, the multiple-angles add-on, BiRefNet), the console model (Qwen3 4B Instruct through Ollama), Godot, the make-time tools, thanks.
- Licences were read from each model's Hugging Face page on 2026-12-17: Z-Image Turbo, Qwen-Image-Edit-2509, the angles add-on and Qwen3-4B-Instruct-2507 are Apache 2.0; BiRefNet-V2-DIS5K is MIT (the cut-out Space `not-lain/background-removal` runs it); Stable Audio Open is the Stability AI Community License. Ollama is MIT (from memory; not checked).
- `game/legal/NOTICE.txt` and `game/legal/stability-ai-community-license.md` are copies of `music/NOTICE.txt` and `music/licenses/`. **An exported build must include them** (Godot leaves out non-resource files unless the export filter lists `*.txt, *.md`); there are no export presets yet.
- Tests (`tests/ui.gd`, `credits()`): the Stability line is shown; every model named in `pictures.json` and the music model are in the credits; the licence files exist; the engine licence displays; the first page has a Credits button.
- The music plays the title mood on the credits.

**Before shipping:** replace "Made by the developers"; register with Stability AI (`music/LICENSES.md` checklist); add a line for anything new (a font, a new model) in `credits.json`.
