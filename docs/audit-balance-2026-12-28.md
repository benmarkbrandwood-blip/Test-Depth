# Audit: balance of the careers and settings, 2026-12-28

**Librarian type:** reference
Follows `docs/plan-g62-luck-and-balance.md`. Raw run: `grid final`, seeds 40000 to 40011, `stage=clock`, 120 days.

## Second pass, the same day: this is what 0.1.3 has

The operator asked for about 80% on Easy, 50 to 60% on Normal and 30% on Hard, with the careers close to one another. Fresh seeds, 120 days, `stage=clock`, final figures:

| Career | Easy | Normal | Hard |
|---|---|---|---|
| Bounty hunting | 75% | 51% | 28% |
| Botany | 81% | 50% | 33% |
| Tracking | 78% | 55% | 36% |
| Kidnapping | 76% | 56% | 25% |
| Killing for hire | 76% | 60% | 35% |
| Relic hunting | 80% | 56% | 33% |
| Trade and plain jobs (three styles) | 80% | 55% | 31% |
| Piracy | 81% | 50% | 38% |
| **Average of the ten styles** | **79%** | **54%** | **32%** |

Mostly 60 games a cell (120 to 180 for trade), so a cell can be out by about 6 points either way. Four cells were changed after the 1,800-game check (seeds 80000 on) and measured again on seeds 95000 to 98039; the rest are from that check.

**How it was done.** Every job pays 86% of its listed sum (`job_pay_percent`), the board is thinner, the people who attack are stronger, and each career has a danger figure of its own on each setting (`rules.json` "career" "edge"), which scales hunters, attackers and the crews of boarded ships. The edges were fitted over five rounds. To move a career, change its edge: up is harder. Trade on Hard hardly answers to it, because money is what ends those games.

**Not measured:** two careers mixed, after this pass. In an earlier round they did worse than one career alone, tracking with bounties worst.

## Can the game be finished?

`game/tests/story_bot.gd` plays the whole game from the first day to the end of the war, with nothing given and nothing skipped. It plays each stretch of about ten days eight ways from the same save and keeps the best, like a player who reloads a great deal. So it shows that the game can be finished, not how often a player would.

On the final rules, 4 of 8 games reached the end of the war from day 1, at least one on each setting: Easy seed 10 (day 707), Normal seeds 5 and 22 (days 599 and 575), Hard seed 8 (day 1,067). Of the other four, one reached its limit of 1,500 days between the third and fourth Moons, and three were stopped by the clock (nine minutes), one of them with four releases made. The story takes the bot about 575 days at the fastest. Before the changes below, no game got past the fifth Moon. What it found:

- **Warp bombs shut the last chapter.** After the fifth Moon a bomb fell on most turns and hunters nearly always waited twice as long, so 242 of 250 dives were found out, and there were no releases in 1,800 stretches. Warden's gift now stops the long waits and three bombs in four, and the ship stands four more (`chord.json`). After that, 28 of 367 dives were found out.
- **The story could not pay for itself.** Every step cost money and paid nothing. Command now pays for the brief, each leader's file, the second bay and the laboratory report, and the Moons for each trial and release (`rules.json` "story_pay").
- **Two trials ignored a trail sold to Command.** Fixed in `moons.json`.

**Survival from the first day is not the same as the table above.** The table's games start with the spy case closed. In 168 games of 150 days from a true first day (12 for each of seven styles, on Easy and on Normal), the plain bots lost far more often, many of them to the spy, because they ask questions at random.

The rest of this page is the first pass, kept as it was.

## The rule
Alive at day 120, all sensible styles together, on seeds never used for tuning: Easy above Normal above Hard, and at least 30% on Hard. The player who acts at random is reported apart.

## Result: 156 games on each setting

| Style | Easy | Normal | Hard |
|---|---|---|---|
| Trader | 100% | 91% | 41% |
| Jobs only | 100% | 91% | 58% |
| Mixed | 100% | 100% | 58% |
| Tracker | 100% | 91% | 83% |
| Kidnapper | 100% | 100% | 41% |
| Assassin | 100% | 91% | 41% |
| Bounty hunter | 100% | 100% | 41% |
| Relic hunter | 100% | 91% | 41% |
| Botanist | 83% | 75% | 8% |
| Pirate | 100% | 41% | 8% |
| Kidnapping with bounties | 100% | 91% | 66% |
| Tracking with bounties | 83% | 58% | 25% |
| Relics with plants | 100% | 66% | 16% |
| **All together** | **97%** | **83%** | **41%** |
| Random play | 0% | 25% | 16% |

Twelve games a cell: one game is 8 points, so only the bottom line is reliable. Deaths on Hard are spread over lenders, the lenders' ruin, fights lost with a hurt crew, boardings and lost ships; no cause has more than about a third.

## What was learned
- **Older bot results made the game look deadlier than it is.** The bots of 2026-12-27 never dealt with crew troubles, picked jobs by listed pay, and fought again with a hurt crew. Resting a hurt crew alone took pirates on Normal from 33% to 100% alive in that test.
- **Ship improvements are for money that is really spare.** Bots that bought them while in debt fell from 38% to 17% alive on Hard. Buying only with nothing owed and a reserve left, they came back to 38%. The prices were kept (operator): nobody has to buy them.
- **Debt kills.** On Hard a career that starts slowly borrows and never catches up. Piracy, tracking and plants were given more to live on there.
- The third piracy fault first reported (stalked prizes not counting towards the warship) was wrong; see the piracy audit.

## Limits
- The bots do not play the main plot. `stage=clock` only brings its hunters and bombs. The story's fixed costs are about 3,500 cr (4,000 more for one optional way), against typical cash at day 120 of 7,000 to 28,000 on Easy, 2,000 to 15,000 on Normal and 900 to 11,000 on Hard. So the story can be paid for on Easy and mostly on Normal; on Hard it has to be saved for.
- Easy may be too gentle for anybody who has played before. Botany and piracy on Hard are the next to look at.
