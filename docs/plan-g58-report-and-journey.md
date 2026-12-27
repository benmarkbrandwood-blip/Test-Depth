# G58: a fault report, and a clear way on for a trip in progress

**Librarian type:** plan

From the operator's playtest of 2026-12-28 (a trip from Rafe to Haven that was interrupted by a hunter and a jump duel, after which the player could not see how to go on) and two questions: do interrupted trips need a "continue journey" button, and should the game keep a record testers can send when something goes wrong.

## Continue the journey
- While a voyage is under way and the ship is not under, in a fight or deciding, the Dock page (which says "not possible until the ship has docked") and the Helm page say plainly: "The journey goes on: N watches to X." and offer **Continue the journey** (the same as Wait until arrival, `ContinueJourney`).
- No "go back under" button: being found removes the hidden arrival on purpose, as the penalty for being found.

## A fault report
- **Report a fault** (bottom bar, beside Guide, and on the Help tab) writes one text file, `reports/report-<time>.txt` in the game's user folder, and says where. It holds: the game version (from `data/build.json`, written from `VERSION` at build time), the system and engine, the screen as it was (the tab, any card, each visible line of text, each visible button with greyed ones marked), the last 200 lines of the playtest log, and the whole save (which carries the seed and every action in order, so a game can be replayed from it).
- It holds no name, no account and nothing about the computer beyond the system's name and the game's version.
- Not built here: a replay tool that rebuilds a game from the file's seed and actions (the data is there).

## Tests
`test_report` (the text is made from a game, holds the parts, and the save in it loads), UI: the button writes a file; the Dock and Helm pages in transit offer Continue the journey and it docks the ship; `build.json` agrees with `VERSION`.
