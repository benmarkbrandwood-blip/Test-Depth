# G81: the Save and load screen

**Librarian type:** plan
**Status:** built 2026-12-31, for the next version.

The operator saved over a game by accident, and asked for a load screen with save points that show "the real time and date and the game day and watch, plus a player comment", beside three quick saves.

- **Save and load**, in the bottom row (and **Load a game** on the first page), opens one page (`game/ui/saves.gd`) with:
  - **Save points**: as many as the player likes, newest first, each with the real date and time, the day and watch, the place, the money and a comment of up to 120 letters. A new one never replaces another. The comment can be changed; Delete asks first.
  - **Quick saves** 1 to 3, also in the bottom row. Same files as before (`save-1.json` to `save-3.json`), so older saves are all there. What a quick save held before it was last pressed is kept beside it (`save-1.before.json`), and can be loaded.
  - **Saved by the ship**: the last five, as before. *Continue* on the first page loads the newest.
- The single *Load 1* to *Load 3* and *Auto* buttons are gone from both rows.
- A save point is an ordinary save in `points/`, with one more key, `about` {when, comment}. It plays no part in the game, and a game loaded from it saves without it. No new save format.
- The page reads each file once and again only when it changes.

Checked by `save_points` in `tests/ui.gd`. The screen test can now be run in seven parts side by side: `game/tests/ui.sh`.
