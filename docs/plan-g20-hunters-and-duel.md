# G20: What being found costs: hunters, the jump duel, and hunting back

**Librarian type:** plan
**Status:** written 2026-12-19 from the operator's notes. Design only; nothing built.

## The problem the operator named
Shields stop every weapon, so being found by a hunter has little bite. Today a "found" dive costs money, two days and morale.

## Operator's direction (2026-12-19)
- **The jump duel is the standard battle.** Each ship tries to jump in front of the other, which throws it into random subspace. The other way to win is to jump **behind** the opponent, which knocks out its warp drive; then **board or leave**.
- **A ship flight minigame:** the player steers; pressing **Enter jumps**. The aim is to jump in front of or behind the opponent.
- **The ship can hunt in subspace:** a sweep, like sonar or radar, shown as a hologram, using the Silent Running style of play; then take a position in front of or behind the quarry and drop back to normal space.
- **Being found must have consequences.** Candidates: the hunter jumps in front and the ship lands at a random point on the map; the ship takes damage (a fault from `faults.json`); a duel is forced.
- **Battle music**, used for both the duel and boarding.

## How this fits the rules already set
`CLAUDE.md`: no ship battles, shields negate weapons, the ship action is the Jump Dance and the Wormhole Snare plus boarding. The duel above **is the Jump Dance and the Snare**, with no weapons, so it keeps the rule.

One question to settle: the flight minigame as described is **real time** (steer, press Enter). The scene engine is turn-based and pausable (`design-systems-expansion.md` R16, which raised the same point for M1 and M4). Choices: (a) real time, with a skip and an easy setting; (b) turn-based moves on a small grid, Enter commits the jump. **Recommendation: (b) first**, because it can be tested by the bot and played by anyone; (a) can replace its front end later. The operator has not decided.

## Outcomes of being found (proposed, to confirm)
| Result | Effect |
|---|---|
| Win the duel (behind them) | Their drive is out: board for goods or information, or leave |
| Win the duel (in front) | They are thrown away; the ship goes on |
| Lose the duel | The ship is thrown to a random place (days and reactant lost) and takes one fault |
| Boarded by them | Later; needs the boarding rules reversed |

## Stages
| Stage | What |
|---|---|
| H1 | "Found" throws the ship to a random reachable place and causes one fault. Small, and gives hunters bite at once. |
| H2 | The jump duel (turn-based), offered when found; outcomes above; save state for a duel in progress. |
| H3 | Hunting in subspace: the sweep hologram, then position and surface (uses M1; also the bounty and tracking careers, see `plan-g19-botanicals.md`). |
| H4 | Battle music (`docs/skill-music.md`; respect `music/LICENSES.md` and add to `credits.json`), used for the duel and boarding. Hologram and duel pictures. |
