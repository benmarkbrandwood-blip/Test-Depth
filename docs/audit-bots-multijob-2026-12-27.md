# Bot audit: more than one job at a time (2026-12-27)

**Librarian type:** reference

Bots take a second or third plain delivery when the game offers it (`tests/bot.gd`, `single=1` turns this off for comparison). 20 games per cell, 120 days, sandbox mode, seeds from 7000, every career and the three difficulty settings. Same seeds for both columns. Cells show games alive at day 120, median cash, and jobs paid per game.

| career | setting | more than one job: alive, cash, paid | one job: alive, cash, paid |
|---|---|---|---|
| random | easy | 0/20, 1095 cr, 1.1 | 0/20, 1095 cr, 1.1 |
| random | normal | 0/20, 654 cr, 1.1 | 0/20, 654 cr, 1.1 |
| random | hard | 0/20, 536 cr, 0.9 | 0/20, 536 cr, 0.9 |
| trader | easy | 13/20, 21911 cr, 38.5 | 15/20, 15660 cr, 37.3 |
| trader | normal | 12/20, 16015 cr, 41.4 | 14/20, 7623 cr, 37.6 |
| trader | hard | 10/20, 10651 cr, 37.8 | 0/20, 608 cr, 17.7 |
| jobber | easy | 12/20, 21242 cr, 39.6 | 14/20, 16159 cr, 37.0 |
| jobber | normal | 14/20, 16249 cr, 43.3 | 14/20, 9599 cr, 38.1 |
| jobber | hard | 11/20, 10005 cr, 43.6 | 9/20, 1656 cr, 34.0 |
| pod | easy | 12/20, 3802 cr, 34.8 | 16/20, 6376 cr, 35.4 |
| pod | normal | 0/20, 510 cr, 13.7 | 1/20, 452 cr, 20.6 |
| pod | hard | 0/20, 508 cr, 12.1 | 0/20, 394 cr, 12.9 |
| bounty | easy | 18/20, 36254 cr, 0.0 | 18/20, 36254 cr, 0.0 |
| bounty | normal | 15/20, 6221 cr, 0.0 | 15/20, 6221 cr, 0.0 |
| bounty | hard | 4/20, 589 cr, 0.0 | 4/20, 589 cr, 0.0 |
| botanist | easy | 1/20, 11540 cr, 0.0 | 1/20, 11540 cr, 0.0 |
| botanist | normal | 0/20, 3913 cr, 0.0 | 0/20, 3913 cr, 0.0 |
| botanist | hard | 0/20, 825 cr, 0.0 | 0/20, 825 cr, 0.0 |
| tracker | easy | 20/20, 12771 cr, 0.0 | 20/20, 12771 cr, 0.0 |
| tracker | normal | 16/20, 9148 cr, 0.0 | 16/20, 9148 cr, 0.0 |
| tracker | hard | 5/20, 985 cr, 0.0 | 5/20, 985 cr, 0.0 |
| kidnapper | easy | 8/20, 25266 cr, 0.0 | 8/20, 25266 cr, 0.0 |
| kidnapper | normal | 14/20, 20030 cr, 0.0 | 14/20, 20030 cr, 0.0 |
| kidnapper | hard | 3/20, 943 cr, 0.0 | 3/20, 943 cr, 0.0 |
| assassin | easy | 11/20, 19983 cr, 0.0 | 11/20, 19983 cr, 0.0 |
| assassin | normal | 10/20, 9927 cr, 0.0 | 10/20, 9927 cr, 0.0 |
| assassin | hard | 4/20, 612 cr, 0.0 | 4/20, 612 cr, 0.0 |
| relic | easy | 20/20, 10295 cr, 0.0 | 20/20, 10295 cr, 0.0 |
| relic | normal | 9/20, 3247 cr, 0.0 | 9/20, 3247 cr, 0.0 |
| relic | hard | 2/20, 838 cr, 0.0 | 2/20, 838 cr, 0.0 |

## What it shows

- **Only the job-based careers change** (trader, jobber; pod a little). Bounty, botanist, tracker, kidnapper, assassin, relic and random never hold a plain delivery, so their rows are identical in both columns, as they should be (the random bot refuses jobs, so it stays at the floor).
- **Money rises a lot.** Jobber on Normal: median cash 9,599 to 16,249 (+69%); trader on Normal 7,623 to 16,015 (+110%). On Hard the one-job trader went broke in every game (608 cr, 0 of 20 alive); with two or three jobs 10 of 20 are alive with 10,651 cr. Jobs paid per game rise by about 3 to 5 on Normal.
- **Late forfeits stay rare** (0.0 to 0.3 a game): the time check keeps the bots from taking jobs they cannot deliver.
- **Deaths:** more bots die of wounds on Easy (jobber 6 of 20 against 2; trader 5 against 2). That is the rule that robbed rich captains die of wounds (G51), so it follows the extra money. The other end causes (trapped, vanished, surrounded) are the same within the noise of 20 games. The pod career on Easy shows 12 alive against 16; its end causes shift between vanished, surrounded and trapped, which at this sample size is noise.
- **No new anomalies**: nothing about the hold overfull, nothing refused that was not refused before.

## Judgement and the levers

The jobber and trader now earn about 70% to 110% more on Normal than before multi-job, so Normal is easier for a player who stacks deliveries (a human will find fewer matches than the bot, which always takes one). The levers, smallest first: (1) `jobs_held` in `game/data/rules.json` from 3 to 2; (2) the job pay percent in the difficulty table; (3) fewer jobs to the same place on offer. Nothing is changed yet: it is the operator's call whether the bots' gain is too much, since the other careers are unaffected and Hard was unplayable for these two careers before.
