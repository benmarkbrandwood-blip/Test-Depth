# Version history

**Librarian type:** reference

One entry per released version, newest first. Rules: `docs/project-guide.md` ("Releases, versions and fault reports"). The version number is in `VERSION`, copied into `game/data/build.json` by `tools/release/build.sh`, shown in every fault report, and tagged in git as `v<version>`. To recreate a user's game on their version: `git checkout v<version>`, build with `tools/release/build.sh`, then load their report's save (the report holds the seed and every action; `game/tests/replay.gd` replays it). Never reuse a number for different contents.

## Versions

### 0.1.2 (2026-12-28), tag `v0.1.2`
Save format 36. Packs: Linux, Windows, macOS (unsigned).
- Trouble aboard while running silent (G56): fires, faults, leaks, drive harmonics, low-morale crew fights; sending someone takes the turn.
- Up to three plain jobs at once, with an "in your direction" hint (G55).
- Report a fault (one file with the version, the screen, the log tail and the save), a Continue the journey line and button for a trip in progress (G58), and the replay tool.
- Note: the 0.1.2 packs were built twice on 2026-12-28 before anyone outside used them (the first lacked the report button and Continue the journey); only the second was handed out. From the first outside use of a version, a changed build is a new number.
- Known problems: reported 2026-12-28 by the operator, a trip interrupted by a hunter showed no way on (answered by Continue the journey; the exact stuck state could not be recreated from the autosaves).

### 0.1.1 (2026-12-27), tag `v0.1.1`
Save format 36. Packs: Linux, Windows, macOS. Lacks G55's bot changes, trouble aboard (G56), the report and the replay tool. Replaced the 0.1.0-beta1 packs.

### 0.1.0-beta1 (2026-12-27), tag `v0.1.0-beta1`
First packaging (G52). Withdrawn: replaced by 0.1.1 the same day.

## Fault reports received

Reports are kept in `reports/` (git-ignored; they can hold a saved game). One row each.

| Date | Version | Symptom | Recreated? | Fixed in |
|---|---|---|---|---|
| 2026-12-28 | 0.1.2 (first build) | After a hunter and a jump duel on a trip from Rafe to Haven, the player saw no Wait buttons and could not dock | No: the autosaves played on normally; the buttons were back after the duel. Cause not found | Continue the journey line and button added (0.1.2, second build); needs a report if it happens again |
