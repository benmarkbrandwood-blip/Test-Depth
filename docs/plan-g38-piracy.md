# G38: piracy, raiders and patrols (to-do T2, first part)

**Audit 2026-12-27:** built. Since then the jobs file has grown to 194 jobs of 16 kinds; the piracy career and its hunt jobs (5) are as built here.

**Audit 2026-12-24 (night):** the piracy career became Haldmark's letter of marque against ships of the Arc Concord and the Meridian Reaches; raiders are 85% likely on a first fringe run and board a losing ship 90% of the time, less with fighting experience.

**Audit 2026-12-24 (evening):** raiders are now certain on the first run into the Scatter or Ashfall, 30% after, and 4% for a ship they know; pirate-hunt jobs and a piracy career are built (`plan-g40-playtest-fixes.md`). Not built: a raider that boards.

**Audit 2026-12-24 (later):** this plan now has two parts: prizes (above), then raiders that attack, the patrol, the food dispenser and mending in a bar (the last section). Not built: pirate-hunt bounty jobs, a piracy career.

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

## Second part (2026-12-24): raiders that attack, a patrol, a food dispenser, mending in a bar

**Raiders (T2).** On a leg that starts or ends in a fringe system (`scanner.json` `fringe`), a departure that has no hunter due has an 18% chance (`ambush_percent`) of a raider. It is a hunter in every way: it comes at the halfway point as a silent-running search (`voyage.raider`, event `raider`), and if it finds the ship the jump duel follows. Beat it and board it and it pays its bounty (`duel.prey = "raider"`). Lose to it and the usual cost applies **and** the raiders strip a share of the hold (30% of each good) and of the strongbox (10%): `Scanner.rob`, event `raided`. The roll is a pure function of seed, leg and watch, so no random stream moves.

**Patrol (T2).** Robbing merchants of one faction already adds to notoriety with it (a deed). At the highest notoriety (`patrol_at` 4) a departure to that faction's port has a 60% chance of a patrol warship instead of an ordinary hunter (`voyage.patrol`, event `patrol`): the dive's search limit is one lower (it finds the ship sooner), the duel's hunter guesses better (+20), and a ship that comes out in front of it is disabled, not destroyed.

**Food dispenser (T3).** A new fault `dispenser` (the mess). Each scan has a 4% chance of breaking it. While broken it costs morale on each docking and raises the daily chance of a crew trouble by 12 points (`ration_trouble`). Patch 90 cr, yard repair 300 cr. It starts with no morale cost of its own, so the duel's "found" test is unchanged. The EAR array is the existing `array` fault.

**Mending in a bar (T3).** The scanner, the array and the dispenser can also be mended in any port with a bar (`bar_repair` in `faults.json`, each a little cheaper than the yard: scanner 300 against 380, array 280 against 350, dispenser 240 against 300). The recycler, the fin and the harmonics stay yard jobs. A mechanic who mends something over a drink talks while working: `Bar.after_repair` gives a lead about the world (a story lead when one is told, else the ordinary bar talk). That sends the Captain back toward the main plot.

**Not built:** pirate-hunt bounty jobs, a piracy career, shift reports as their own system, a raider that boards.

Tests: `test_raiders`, `test_bar_repairs`, and the fault tests now count six faults.
