# Promo videos (plan, 2026-12-27)

Source idea: the operator's "Fast Notepad" beats. Three candidate cuts are built from existing assets; the play-first cut needs screen captures.
Renders go to `dist/promo/` (git-ignored). Committed: this plan, `tools/promo/make_cuts.py` (shot lists are in it).

## The three cuts (rendered now: `python3 tools/promo/make_cuts.py [A|B|C]`)
- **A, hunted, 28 s teaser** (music: `dive`). Scanner, silent running, the hunter closing, forced to surface, then the ship lost. Light on story spoilers. Ends on the title.
- **B, the story, 77 s** (music: `title_1`). Operator's order: nations at war (intro), the one experimental ship, the Captain; the crew (a face, a second face), a frightening remit,
  "someone aboard is a spy" (on a room shot, never on a crew face: the spy must not be hinted at); careers (a trading shot, the lane map); the scanner, silent running; bars and docks;
  the Moon as the unlikely ally; three Demon reel clips as the ancient foe; "How will it end?" with the vanished, boarded, wave and ascended endings; title.
- **C, play first, 46 s, ROUGH** (music: `tension`). Shows what playing is like: title, ship, map, jobs board, market, bar, scanner, silent running with a bomb, duel, boarding, brawl, a Moon, the wave.
  Eight of its shots are **capture slots** (gold text on a dark card) until real captures exist. Do not publish C until they are replaced.

All three: one caption at a time, 3 to 4 seconds each (about 12 to 15 letters a second at most; the longest caption is 41 characters over 4 s), the game's own VT323 font, music from the game, loudness normalised (mean about -19 dB).
Contact-sheet checked for caption and shot mismatches (one fixed: the spy caption moved off a face).

## Known gaps in the cuts
1. **Ship in the sun.** The notepad asks for "the ship ending in the sun" (`ending-trapped`). That picture still shows a generic ship, and the operator's rule is that story endings use the player's ship.
   Needs the cut-out composited over a ship-free star in `tools/pictures/ending_ships.py` (like vanished and boarded), then game picture and clip re-made. Not in the cuts yet; add it once redone.
2. **Wave endings.** `story_wave` is the rings; `still_events_ending-ascended` is the picture. The best harmonic endings are still to be chosen by the operator (`bargained`, `sealed`, `surrendered`, `haldmark` exist as clips). The Tally and Slipway release clips are static push-ins and are not used.
3. **Softness.** The model clips are 576 x 320, enlarged to 1280 x 720. They look soft on a big screen. Keep shots short, and use the original stills in the editor for the ones that matter most (title, endings).
4. **Notepad words.** "Smuggler" and "pirate" are not Command careers. The captions say "Privateer" (letter of marque) and "Your own way"; the page says "ways to play". Check any new caption against `Career.KINDS`.
5. Not yet used: politicians (`speaker_*` clips), a boarding clip (`ship_prey-raider`), the face clips of named crew. They can go in any cut (edit the lists).

## Licences for promotional use (check before posting)
`game/data/credits.json` and `music/LICENSES.md` carry the terms. The Stability AI Community License (music) allows commercial use of outputs under its revenue limit
and needs the line "Powered by Stability AI" visible: put it in the video description and the end card. LTX-Video 0.9.5 (Open RAIL-M) allows use of outputs including commercial use,
within its use restrictions. Z-Image and Qwen are Apache 2.0. Confirm in each licence text that promotion counts as use of the outputs; they say "outputs" without limiting where they are shown.

## What I need to make real screen captures (the one thing blocking C and the itch screenshots)
1. **A display for Godot to draw on.** `--headless` draws nothing. Godot can record by itself (`--write-movie file.avi --fixed-fps 30`, no screen recorder needed, perfectly smooth and the right size),
   but only on a real or virtual display. Standing rule: no windows on your screen. The fix that never touches it is **Xvfb**, a private invisible display. It is **not installed** here
   (ffmpeg is). Installing it is `sudo apt install xvfb`, which I cannot do for you. Alternatives: record on your own screen, or on another machine.
2. **Separate save folder.** Captures run with `XDG_DATA_HOME` pointed at a temp folder, so the game's autosave rotation cannot touch your real saves in `~/.local/share/godot/app_userdata/Test Depth/`.
3. **Scripted scenes.** I drive the game through its own screens from a script (the same way `tests/ui.gd` does) with a fixed seed, so every shot is repeatable and spoiler-safe. Shot list:
   title; ship and crew tab; map and lane chart; jobs board; market; bar with gossip; scanner stalking a ship; silent running with a warp bomb; jump duel; boarding and blade fight;
   crew brawl with a tired-crew warning; a Moon page; the wave. Each 5 to 8 seconds, 1280 x 720, with the game's own music.
4. Software rendering under Xvfb is slower but fine for movie capture (the movie option renders every frame regardless of speed). Video clips inside the game may not play under software rendering; if not, those are added in the edit from the mp4 masters.
5. Screenshots for itch come from the same run (`get_viewport().get_texture().get_image().save_png`).

## Later
- A music-only end card and a 15 s social cut from B once the ship-in-the-sun picture exists.
- Review each final cut with a contact sheet about one frame per second, and listen once on speakers.


## Update (2026-12-27): captures made, all four films rendered
Xvfb is installed. `tools/promo/capture.sh SHOT` runs the real game on an invisible 1280 x 720 display, with a throwaway save folder (`XDG_DATA_HOME`) and no language model,
recording through Godot's own `--write-movie` (30 fps, `dist/promo/cap/SHOT.avi`). `tools/promo/capture.gd` sets each scene up from a fixed seed and drives the real chips:
title, ship and crew, map and lane chart, jobs, market, bar, scanner with a stalked contact, silent running, jump duel, blade fight, fight in a prize's hold.
`python3 tools/promo/make_cuts.py` now makes `promo-A.mp4` (28 s), `promo-B.mp4` (77 s), `promo-C.mp4` (53 s, real captures; the slot cards are gone) and
`promo-ACB.mp4` (147 s: A, then C, then B, with the title card dropped from A and C so it shows once, and the third Demon clip (`story_reel-7`) removed from B, its caption
"How will it end?" moved to the next shot). Standalone B keeps all three Demon clips.
Not captured in the game: the Moon and the wave (clips used). The captures show the game's plain text screens; the pictures and clips carry the look.
The scanner shot sets a contact by hand (a real scan seldom finds one in a few seconds). The ship-in-the-sun picture is still to redo (gap 1).
