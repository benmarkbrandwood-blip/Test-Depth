# G12: music

**Audit 2026-12-29:** built. The list under "Events to sounds" is partly out of date; `STINGS` in `game/ui/music.gd` is the full one. Added since: paid or a real distress call `coins`; a false call, a lure or a thief `lure`; stalking begins `fold`; the Waking `waking`; a duel, a fight, a hunt or a hired hunter `alert`; a duel won `objective_solved`, lost `defeat`; in Part 2, naming the right person `objective_solved`, the wrong one `defeat`, the end `victory`. Fights also play `battle`. A volume slider is still not offered.

**Audit 2026-12-27:** built. Newer: the room in the Bar tab picks the mood (bar liveliest, cafe lighter, garden and watch room calmest; `game/ui/music.gd`), and trouble in the bar plays the risk track. A volume slider is still not offered.

**Audit 2026-12-20:** built. A volume slider is still not offered.

**Goal:** background music and short sounds for the slice, made offline (`docs/skill-music.md`) and played by the game.

## What is made
- Loops (2 to 8 clips of about 36 usable seconds, joined and looped): the first set of 8 (ship, map, voyage, Silent Running, tension, port, crew, stalk) of 30 minutes, then a second track for each, then two each for market, job board (`jobs`), ship damage, risk (assassin, loan due or no money) and the title menu.
- Short sounds of 20 seconds, two of each: victory, game over, objective solved, ambush emerge, defeat, discover or salvage, alert, objective progress.
- All from Stable Audio Open 1.0; licence record in `music/LICENSES.md`.

## How the game plays it
- `game/ui/music.gd` is a node that main.gd owns. `mood_for(ui)` picks a mood from the screen and the story; `follow(ui)` cross-fades (2.5 s) to a track of that mood when the mood changes; `react(events)` plays a short sound for an event and ducks the bed under it. It only reads the game.
- Mood by screen: title/intro/ending page: `title`; chapter card: `docking`; under: `dive`; alongside a snared ship or in a jump duel: `battle` (2026-12-20); hunting in subspace: `stalk`; on a voyage: `stalk` if a ship is to be boarded on the way, else `warp_travel`; Map: `warp_map`; Market: `market`; Money: `jobs`; Crew and Mess: `crew_bed`; Ship pages: `bridge_idle`, or `damage` when the recycler is broken; Dock: `docking` with a job, `jobs` without, `tension` while someone is confined. No money, or a loan due within 3 days that the cash cannot cover, gives `risk` on Dock, Market and Money.
- Events to sounds: chapter closed `victory`; spy got away `game_over`; ship stopped `ambush_emerge`; hunter, deep, assassin, overdue loan `alert`; loot `discover`; handed over or repaid `objective_progress`; seized, forfeited, released `defeat`; a message drone captured (`captured`) `objective_solved`.
- Files: `game/audio/music/*.ogg`, `game/audio/sting/*.ogg`, `game/audio/music.json` (made by `music/to_game.py`). The tests and headless runs are silent. A "Music: on/off" button is on the first page and in the top bar; the choice is kept in `user://music.cfg`.

## Not done
- No volume slider; stingers for "discover" only fire on loot (a salvage event may come later); the first page shows no credits (see `music/CREDITS.md`).
- Nobody has listened to the tracks yet; the mood choices are a first guess to be tuned by play.
