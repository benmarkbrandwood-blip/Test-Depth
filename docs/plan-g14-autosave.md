# G14: autosave

**Audit 2026-12-20:** built and committed.

**Librarian type:** plan
**Status:** built 2026-12-17, not committed.

Closes the "No autosave" line in `plan-f9-polish.md` ("Not done"), following `design-draft-play-structure.md` section 3: the game keeps its own saves at rest, the newest five.

- **When:** after any click that leaves the game at rest (not under a hunter, not inside a scene, not over), and when a new game starts. Not while a hunter is overhead or a decision is open, the same places the Save buttons are off. A hunter or a scene therefore always has the save from just before it.
- **Which file:** `autosave-1.json` is the newest. One file per game, place and day: another click in the same place and day overwrites the newest; a new place or day moves the older ones down (1 to 2, ... 4 to 5, the oldest goes). So the five reach back about five days of play.
- **Loading:** the first page has a "Continue" button (the newest) and "Auto 2" to "Auto 5". Loading one sets the key, so it is not saved again at once. The three manual slots are untouched.
- **Code:** `main.gd` (`_autosave`, `_rest_key`, `auto_path`, `load_auto`, `_load_file`); the buttons are in `pages.gd` `start`. Same text format as a manual save (`core/save.gd`, version 12, no change).
- **Tests:** `tests/ui.gd` `autosave()`: a new game writes one; the same day overwrites; a new day keeps the older; at most five; an old one loads back exactly; Continue shows.
- **Not done:** no "last played" label on the buttons (they say Continue and Auto n); autosaves of other game numbers share the same five files (the newest game wins); an autosave file left by a game that has ended is not removed.
