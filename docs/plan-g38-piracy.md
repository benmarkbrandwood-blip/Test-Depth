# G38: piracy, raiders and patrols (to-do T2, first part)

**Librarian type:** plan
**Status:** first part built 2026-12-24. Builds on `plan-g36-scanner.md`.

## Built
- A ship stalked from the scanner and disabled (surfacing behind it) keeps its kind into the boarding. Boarding it pays by kind (`data/scanner.json` "prizes"): a **freighter** gives 3 to 5 crates of a legal good (as the hold allows); a **courier** gives 300 cr; a **liner** pays 900 cr ransom for its passengers and costs 1 morale; a **raider** pays a 450 cr bounty. A fight aboard (the existing prize fight) pays the same when won.
- Robbing a merchant (freighter, courier, liner) is a deed against whoever holds the lane's destination: standing -1 there, and notoriety rises by the existing rule. A raider is not.
- **Raiders** turn up on the scanner on any leg that starts or ends in Ashfall or the Scatter (the fringe), 40 weight against the usual kinds.
- **Patrols, first form:** a ship whose notoriety with the destination's faction has reached the wary level is met by hunters sooner (the next journey's hunter is due at once, as under a Moon's trial).

## Not built (kept on the to-do list as T2)
Raiders that attack the ship like hunters; bounty jobs that become pirate hunts; a piracy career with its own line of work; a patrolling warship that seeks the ship faster and resists the jump duel.

## T3, first part: ship life while scanning (2026-12-24)
Searching now costs something (`data/scanner.json`): 15 cr of power and rations a scan; the third search in one leg tires the crew (morale -1); a scan has a 6% chance of burning out the rig, a new fault record `scanner` (patch 140 cr, repair 380 cr, in the Signals Room; broken, the scanner cannot be used); and 40% of scans bring a crew remark off the watch (lines from `data/life.json`, spoken by a crew member aboard). Waiting out the leg costs none of it. The golden save was rewritten for the added fault. Still to do for T3: the food dispenser and the EAR array as breakable equipment, crew shift reports as a system, and a repair that sends the Captain to a bar.
