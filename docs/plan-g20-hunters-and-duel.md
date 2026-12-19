# G20: What being found costs: hunters, the jump duel, and hunting back

**Librarian type:** plan
**Status:** written 2026-12-19 from the operator's notes. Operator decided the same day: **turn-based duel first**. H1 is being built.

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

**Decided (operator, 2026-12-19): turn-based first.** Moves on a small grid, Enter commits the jump; testable by the bot and playable by anyone.

**Later: a real-time version** (operator's note: the player steers and presses Enter to jump). It replaces only the front end of the turn-based duel, keeps the same outcomes, and needs a skip and an easy setting. It is the same question R16 raised for M1 and M4.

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
| H1 | **Built 2026-12-19.** "Found" throws the ship to another place in the system it was making for, and causes one fault (not on a drone intercept). |
| H2 | The jump duel (turn-based), offered when found; outcomes above; save state for a duel in progress. |
| H3 | Hunting in subspace: the sweep hologram, then position and surface (uses M1; also the bounty and tracking careers, see `plan-g19-botanicals.md`). |
| H4 | Battle music (`docs/skill-music.md`; respect `music/LICENSES.md` and add to `credits.json`), used for the duel and boarding. Hologram and duel pictures. |

## H2 as built (2026-12-20)
`game/core/duel.gd`, numbers in `rules.json` "duel" (placeholders). On a 6 by 6 grid both ships jump at once, up to 3 squares. The array reads the hunter's direction, not its distance (1 or 2); holding still reads both for the next jump. Just ahead of it: thrown off. Just behind: drive out, then board (die roll: loot or wounds) or leave. Caught that way yourself, or choosing not to fight: money, days, thrown to another port, a fault. Six turns without either: it gives up, with minor repairs. It replaces the automatic penalty of H1 when a hunter finds the ship on a leg; intercept waits and station trips are as before. No new pictures or music (H4).

## Operator, after playing H2 (2026-12-20)
- **Coming out in front of a ship destroys it** (space collapses in its path). This is how wars are fought: ships try to collapse space in front of each other, or to disable and board. It replaces "thrown into random subspace" above and widens the `CLAUDE.md` rule (no weapons still; the jump itself kills).
- **The duel is shown from the ship:** ship picture in the middle, the hunter as a field disturbance with its direction, distance counted on the grid. Built: `game/ui/duel_scope.gd`; the squares are coloured by what a jump there may do. The play area is now centred on the ship and has no walls.
- **Later:** there may be more than one hunter at once.
- **Open:** losing still costs money, days and a fault. Should a hunter coming out in front of us destroy our ship?
- Fixed 2026-12-20: the hunter's "guess well" rule was inverted in the first build (it helped the player). With it right, aimed play wins about 60 percent, the hunter gives up about 33, and the ship loses about 7 (600 duels, skill 35).

## H3 as built (2026-12-20)
`game/core/hunt.gd`, numbers in `rules.json` "hunt" (placeholders). Choices made without the operator, open to change:
- **What starts it:** a hunter's dive on a journey offers **Turn and hunt it** beside the orders. Drone waits and station trips do not. Careers (bounty, tracking) can call it later.
- **What is known:** a free first fix. **Sweep** fixes its place and heading but is felt; the third sweep and it turns to fight. **Listen** gives its heading only. **Creep** moves a square. It moves one square a turn and turns one time in four.
- **Surfacing** up to 3 squares away, after it has made its move: right in front destroys it, behind leaves it drifting (board or leave), anything else starts the duel from where both are. The scope shows only the guess, never its true place.
- **Breaking off**, or 8 turns: it slips away and the ship takes minor repairs.
- A bot that surfaces wherever the guess says wins: destroyed 127, disabled 51, duel 122 of 300.
