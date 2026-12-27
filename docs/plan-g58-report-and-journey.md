# G58: a fault report, and a clear way on for a trip in progress

**Librarian type:** plan

From the operator's playtest of 2026-12-28 (a trip from Rafe to Haven that was interrupted by a hunter and a jump duel, after which the player could not see how to go on) and two questions: do interrupted trips need a "continue journey" button, and should the game keep a record testers can send when something goes wrong.

## Continue the journey
- While a voyage is under way and the ship is not under, in a fight or deciding, the Dock page (which says "not possible until the ship has docked") and the Helm page say plainly: "The journey goes on: N watches to X." and offer **Continue the journey** (the same as Wait until arrival, `ContinueJourney`).
- No "go back under" button: being found removes the hidden arrival on purpose, as the penalty for being found.

## A fault report
- **Report a fault** (bottom bar, beside Guide, and on the Help tab) writes one text file, `reports/report-<time>.txt` in the game's user folder, and says where. It holds: the game version (from `data/build.json`, written from `VERSION` at build time), the system and engine, the screen as it was (the tab, any card, each visible line of text, each visible button with greyed ones marked), the last 200 lines of the playtest log, and the whole save (which carries the seed and every action in order, so a game can be replayed from it).
- It holds no name, no account and nothing about the computer beyond the system's name and the game's version.
- **The replay tool** (`game/tests/replay.gd`): `godot --headless --path game -s tests/replay.gd -- file=<report or save> [verbose=1] [stop=N]`. It makes a new game from the seed and settings, gives every recorded action in order, says which were refused, whether the result is exactly the saved game (and which parts differ if not), and what the game offers at the end. `stop=N` replays only the first N actions, to stand at the moment before a fault. A game begun from a test save, or with settings changed part way, cannot replay exactly: the tool says so.

## Tests
`test_replay` (a played game replays to exactly itself), `test_report` (the text is made from a game, holds the parts, and the save in it loads), UI: the button writes a file; the Dock and Helm pages in transit offer Continue the journey and it docks the ship; `build.json` agrees with `VERSION`.
