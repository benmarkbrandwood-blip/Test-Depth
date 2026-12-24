# G36: the long-range scanner (to-do T1)

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the long-range scanner now has its own Signals tab (not the Dock), pirate-hunt jobs raise the raider's weight on the scope, and the Crew tab carries shift reports (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (later):** built as written. Added since: contacts can be raiders on fringe legs (they ambush as hunters; see `plan-g38-piracy.md`), a patrol warship comes at the highest notoriety, and the scanner can be mended in a bar as well as at a yard.

**Librarian type:** plan
**Status:** being built 2026-12-23. Numbers are my picks (suggested). T2 (pirates, loot, patrols), T3 (breakable scanner) and T4 (pictures) build on this and are not in it.

## What it is
On a journey the ship can scan from the Signals Room. A scan takes **2 watches** (through the same waiting code as any wait, so a hunter, a drone or arrival still cuts it short). It mostly finds nothing.

| Where | Chance | Result |
|---|---|---|
| a leg that crosses the Haldmark blockade | 45% | pickets: warships in real space, ahead. Information only (run silent, or be searched) |
| any other leg | 12% | a ship in subspace: a freighter (60%), a courier (25%) or a liner (15%); a third of these are lost at once ("a wake, already cold") |

A real contact can be **stalked** for the next 2 watches. Stalking is the existing hunt (sweep, listen, creep, surface) with a prey: surfacing behind it disables it, which gives the existing crippled duel and the choice to board or leave. Differences from a hunter: it never fights back, losing it costs nothing, and destroying it by surfacing in front costs morale (a ship of ordinary people). Loot, ransom and a career of it are T2.

## Rules
- A leg may be scanned up to 3 times. Not while under, hunting, dueling, fighting or at a station.
- **No random-stream change.** Scan rolls are a pure function of the game's seed, the voyage and the watch (`Rng._fnv1a`), so no saved stream state changes and old results stay put.
- State lives in `voyage` (`scans`, `contact {kind, until}`, `picket`) and in `hunt.prey`. No save version bump; the save check accepts a hunt with `prey` and no `quiet` while under way.
- The radar is a small drawn control on the Dock page during a leg (`ui/radar_view.gd`), plus a "Scan from the Signals Room" chip.

## Files
`core/scanner.gd`, `data/scanner.json`, changes in `core/game.gd` (a `_pass` function shared by wait and scan; actions `scan`, `stalk`), `core/hunt.gd` (prey), `ui/pages.gd`, `ui/words.gd`, `ui/radar_view.gd`, `core/save.gd`, tests in `tests/run.gd` and `tests/ui.gd`.
