# G22: The blade fight (bar brawls, then boarding)

**Audit 2026-12-20:** F1 to F4 built (F4, fights in boardings and raids). Injuries as a lasting state and a real-time version are not.

**Librarian type:** plan
**Status:** written 2026-12-20. F1, F2 and F3 are built (the fight in the bar); F4 (boarding) is not.
**Related:** `plan-g21-life-ashore.md` (the bar, wounds), `design-systems-expansion.md` (M6 blade fight and boarding, O9), `plan-g8-boarding.md` (boarding today: three choices and a die roll, **no minigame**).

## Operator's ask (2026-12-20)

The bar brawl follows the same minigame as ship boarding, on a different map. Something like The Ancient Art of War, altered for the technology and scenery, with larger or smaller numbers on either side. The player chooses who goes along. A wound goes to the most hurt of those brought. The Captain fights better than most but can die (death itself is a later stage; nobody dies while the spy case is open).

## Borrowed ideas (ours is its own game)

From the old game, as described on Wikipedia: three fighting kinds that beat each other in a circle, mixed groups of any size, terrain that matters, morale that makes a losing side run, and retreat. Not taken: its campaign map, supplies, and any names, pictures or levels.

## Rules

- **Shields stop projectiles, so everyone fights hand to hand** (canon).
- **Three styles:** **Guard** (blade and heavy shield) beats **Runner** (two short blades, moves farthest), Runner beats **Pole** (long haft, strikes two squares), Pole beats Guard. Each person has one style.
- **Map:** a small grid of floor, walls, raised places (tables, counters, crates: the fighter there hits harder) and doors.
- **A turn:** the Captain gives each of the party a square to move to (or leaves them holding), then commits. Both sides move, then everyone with an enemy in reach strikes one. Nothing moves until commit.
- **A strike:** 2 points; +1 with the advantage of style, -1 against it; +1 from a raised place; -1 against a Guard who held still; a die adds 1 on a 5 or 6.
- **Down, not dead:** at 0 points a fighter is down and out of the fight.
- **Morale:** a side that loses more than half its people breaks and runs. The Captain down loses the fight.
- **Getting out:** a party member on a door square may leave; when the Captain leaves, the fight is over.
- **Numbers:** one to five on the player's side, one to eight against.

## Stages

| Stage | What |
|---|---|
| F1 | The rules as `game/core/fight.gd`, maps and fighters in `game/data/fight.json`, tests |
| F2 | The fight screen, drawn in code |
| F3 | The bar: choose who goes, the ambush starts a fight, wounds and costs |
| F4 | Boarding on the same rules, on ship maps: the Snare jobs' lock step and boarding a disabled hunter. Numbers set by the size of the ship (O9) |
| Later | Real-time version (noted for the duel too), pictures, injuries and the medic (G21 M1) |

## Built, 2026-12-20 (F1 to F3)

- A round in the bar can bring an ambush when the Captain owes money or has a bad name in Haldmark (one chance in six). Before drinking, the Captain picks who comes; each costs 20 cr more a round.
- Foes: one, plus one per lender owed, plus two for a bad name, plus up to two; never fewer than two.
- After: a beating costs heart; a fighter at half health or less is patched up for 300 cr and two days, the most hurt first. Nobody dies yet.
- Test player that only closes on the nearest foe, wins of 100: one against one 42, one against four 10, five against three 93, five against eight 7. Not tuned by human play.
- Not yet: boarding (F4), injuries as a lasting state and the medic (G21 M1), pictures, a real-time version.

## Rooms and pictures, 2026-12-20 (after the operator's first fight)

The operator asked for pictures of the bar and the people, movement when two are side by side and fighting, and several bars.

- Four rooms in `game/data/fight.json` (taproom, dockside dive, card lounge, rock canteen); each port has one, always the same (`Bar.room`).
- Tiles and round face tokens in `game/art/pic/fight/`, cut by `tools/pictures/to_game.py` from `images/fight/` and the crew portraits. Strangers share four faces. No weapons in any picture.
- Movement is drawn by the game (`game/ui/fight_view.gd`), not a picture file: adjacent enemies feint and spark in turn, and each blow's damage floats up after the orders.

## Deaths and mercenaries, 2026-12-20 (operator)

"Crew can die if hopelessly outnumbered. We also then need replacement crew." Then: "add mercenaries, who cost $$ to hire, and are the first to die if they are available; perhaps they can be hired sometimes from bars, but aren't as good fighters ... rename the deckhands as mercenaries."

- A death needs a **lost** fight that began against **twice your number or more**; each of yours who went down then dies on a 3 in 6 (`dies` in `fight.json`).
- **Mercenaries** (four, `bar.json`): 400 cr, at most two aboard, found in some bars for a few days at a time, weaker (4 or 5 to the crew's 6 to 10). Every death falls on a mercenary who came, before any of the ship's own. They can die whether or not the spy case is closed.
- **The ship's own** (crew and Captain) still die only after the spy case closes. The Captain dying ends the game.
- A dead crew member's post stands empty until filled at a bar from Command's two candidates for it; only if both are gone can a mercenary aboard take it.
- At most four can stand with the Captain.
- Save version 26 (`dead`, `mercs`).

## F4 boarding, built 2026-12-20

The operator: "add the fighting to ship battles; it can be a sometimes thing; sometimes the battle, sometimes the choices and dice outcome." Three cases; numbers are first guesses (`board_fight` 3 in 6, `raid_fight` 2 in 6 in `rules.json`).

- **A job boarding:** once through the lock, their crew may make a stand (3 or 5 of them by the ship). Win and the choices go on; otherwise you are driven back and the job is lost.
- **A disabled hunter:** boarding it may be a fight instead of the die (3 or 4). Win and take the prize.
- **Raid:** when a hunter wins the duel it may board instead of simply winning (3 to 5 against up to four of yours and the Captain). Beat them off and the loss is avoided.
- Who goes across is chosen with chips before the boarding; by default the security officer and one other. In a raid everyone aboard fights.
- Three deck maps: their cargo hold, their forward cabin, your own deck. Injuries at sea cost money but no days.

## Skill, 2026-12-20 (operator)

"Crew that actually fight should be able to advance in skill ... crew that fight and survive all become the best type of fighter."

- A fighter who trades blows and lives gains a rank: untried, blooded, seasoned, veteran.
- Staying power grows evenly to **12 for everyone**; seasoned strikes 1 harder; a veteran is no longer weak against any style.
- Skill belongs to the person, so a replacement starts untried. The Captain learns too. Mercenaries stop at seasoned and 8.
- Strangers do not improve. Save version 27 (`skill`).
