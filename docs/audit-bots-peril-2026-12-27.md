# Bot audit after the deaths work (G51), 2026-12-27

**Librarian type:** audit

Second audit of the day, after `docs/plan-g51-peril.md` (lost in warp, warp bombs, tired crews, the bank and lender ruin, robbed rich captains). Same method as `docs/audit-bots-2026-12-27.md`: 40 games per row (seeds 4000 to 4039), every game starts after the spy case is solved, Normal, 120 days, unless the row says Easy or Hard. New bot options: `duo=kidnapper+bounty` (takes the first line, then turns between the two kinds of work every 15 days) and `heed=0` (ignores the crew's warnings about the ship; the default bot now mends the ship when warned).

## Results (Normal unless stated; "ended" is games out of 40 that ended before day 120)

| Player | Cash day 120 (median) | Ended | Lost in warp (vanished, trapped) | Crew gave out (surrounded) | Ruin (ambushed, boarded) | Wounds | Lenders (killed) | Fell or impounded |
|---|---|---|---|---|---|---|---|---|
| Jobber, no career (heeds the crew's warnings) | 9673 | 6 | 6 | 0 | 0 | 0 | 0 | 0 |
| Trader | 6973 | 8 | 7 | 0 | 1 | 0 | 0 | 0 |
| Kidnapping | 18256 | 20 | 0 | 4 | 2 | 13 | 0 | 1 |
| Killing for hire | 6050 | 19 | 1 | 3 | 6 | 6 | 3 | 0 |
| Tracking | 6673 | 10 | 1 | 5 | 3 | 1 | 0 | 0 |
| Bounty hunting | 6240 | 12 | 1 | 2 | 2 | 4 | 1 | 2 |
| Relic hunting | 6454 | 17 | 1 | 10 | 5 | 0 | 1 | 0 |
| Botanist | 2049 | 39 | 18 | 6 | 3 | 0 | 12 | 0 |
| Pod runner | 440 | 36 | 16 | 15 | 3 | 0 | 2 | 0 |
| Random, no career | 508 | 35 | 13 | 6 | 9 | 0 | 1 | 6 |
| Two careers: kidnapping then bounty work | 21277 | 19 | 0 | 5 | 3 | 10 | 0 | 1 |
| Two careers: tracking then bounty work | 474 | 35 | 0 | 11 | 14 | 0 | 8 | 2 |
| Two careers: trading then botany | 427 | 40 | 14 | 17 | 7 | 0 | 2 | 0 |
| Two careers: relics then botany | 486 | 37 | 4 | 19 | 10 | 0 | 4 | 0 |
| Jobber, ignores warnings | 4437 | 40 | 40 | 0 | 0 | 0 | 0 | 0 |
| Trader, ignores warnings | 3021 | 40 | 38 | 2 | 0 | 0 | 0 | 0 |
| Botanist, ignores warnings | 906 | 40 | 16 | 9 | 2 | 0 | 13 | 0 |
| Killing for hire, ignores warnings | 7686 | 20 | 2 | 2 | 6 | 6 | 3 | 1 |
| Trader, Easy | 15730 | 9 | 5 | 0 | 0 | 4 | 0 | 0 |
| Trader, Hard | 1020 | 33 | 3 | 15 | 7 | 0 | 8 | 0 |
| Botanist, Easy | 10708 | 35 | 32 | 2 | 0 | 1 | 0 | 0 |
| Jobber, Hard | 1756 | 17 | 9 | 6 | 0 | 0 | 2 | 0 |

## What it says

- **A player who heeds the warnings mostly lives**: jobber 6 of 40 ended, trader 8, tracker 10, bounty 12. Jobber, trader and botanist **ignoring** the crew's warnings end in all 40 games (the jobber and trader both by a warp loss, median about day 36 to 40); the earners are hurt less because they are robbed or fight before the ship gives out. That is the intended habit: not mending the ship is what ends the game, and the crew now say so twice first (a mutter, then "I will not answer for where we come out").
- **Earners die rich.** Kidnapping (13 of 40), killing for hire (6) and the kidnap and bounty pair (10) end in "wounds": cash over 15,000 cr draws thieves, and a third robbery within 25 days ends the Captain. If that feels too hard, raise `wealth.dies_at` in `data/peril.json` from 3 to 4, or cut `wealth.per_rich`.
- **Fights are the big killer of the two-career and relic players.** "Surrounded" (a tired crew after a lost fight or a crewman knocked out, and a second fight inside four days) ends 19 of 40 relic then botany games and 17 of 40 trading then botany games. If it is too much, shorten `tired.days` from 4 or make the crew give out later (`tired.gives_out_turn`).
- **The weak careers are the deadly ones**, as before: botanist 39 of 40 ended (12 to lenders, 18 lost in warp), pod 36, random 35. Easy does not help warp losses, since the neglect rules ignore the setting (botanist on Easy: 35 ended, 32 of them lost in warp). If Easy should be kinder, scale `warp.step` by the difficulty.
- **Ruin and the bank**: 'ambushed' and 'boarded' are the bank taking the ship and 20,000 cr of lender debt. They are uncommon (up to 14 of 40 in the worst row) and fall on the player who borrows without paying, the tracking and bounty pairs most.
- **Warp bombs** are not in these tables (the bots do not run silent often enough to say); they are covered by `test_bombs` only.

## Tuning history (so it is not repeated)

The first numbers (gross neglect at 6, a broken fault and low morale each adding one per docking) ended every game in a warp loss at a median of day 14 to 40, because a broken water recycler also lowers morale on every docking. The set that ships: gross at 12, a broken fault adds 1 per docking (1 more at rock-bottom morale), a mended ship drops 2 per docking (3 with morale 3 or more), the crew warn at 8 and 12, and the chance per departure is 3 percent per point past 11 (plus 5 at morale 1 or less), at most 25.

## What the bots cannot tell us

They never read the news: the warp-bomb text, the lenders' demand and the neglect warnings were never seen by a person. The ending pictures and clips need your eyes (`events/ending-*`; the clips for vanished, swallowed and boarded were made by the video model, the other three are slow push-ins).


## Hunters sent after the ship as the plot goes on (stage test)

Operator's question: how often do hunters and warships come as the story advances, and how often do players die of it? The bot
fakes the story stage (`stage=N`; 0 is before the Waking, 2 is after the passenger, 5 is three worlds released) for 120 days,
40 games per row, same seeds, Normal, bots that heed warnings.

| Row | Ended | Hunters per game | Warships per game | Warp bombs per game | Dives that ended "found" | Duels lost |
|---|---|---|---|---|---|---|
| Jobber, stage 0 | 6 | 1.0 | 0 | 0 | 1.0 | 0 |
| Jobber, stage 2 | 16 | 6.1 | 0 | 7.1 | 6.0 | 0.3 |
| Jobber, stage 5 | 19 | 9.7 | 5.1 | 26.5 | 14.7 | 0.9 |
| Trader, stage 0 / 2 / 5 | 8 / 17 / 20 | 1.0 / 6.3 / 10.7 | 0 / 0 / 5.2 | 0 / 6.8 / 28.9 | 1.0 / 6.3 / 15.9 | 0 / 0.2 / 0.9 |
| Killing for hire, stage 2 / 5 | 16 / 20 | 4.8 / 8.2 | 0 / 4.5 | 5.6 / 23.9 | 4.8 / 12.6 | 0.1 / 0.7 |
| Bounty, stage 2 / 5 | 9 / 8 | 5.2 / 9.3 | 0 / 3.2 | 6.6 / 24.9 | 5.2 / 12.3 | 0.1 / 0.6 |
| Tracking, stage 5 | 12 | 9.3 | 5.1 | 28.3 | 14.3 | 1.0 |
| Botanist, stage 2 / 5 | 37 / 37 | 3.4 / 5.2 | 0 / 2.6 | 3.8 / 15.4 | 3.4 / 7.8 | 0.1 / 0.5 |
| Random, stage 5 | 37 | 4.0 | 0.9 | 7.9 | 5.0 | 0.7 |

- **Correction (same day):** the first version of this table labelled every dive as "found", and it counted deaths by looking at the
  last 14 events, which any fight line could push a hunter out of. The bot now records, for each ending, what was going on when the
  last order was given (`endctx:<outcome>:<dive|hunt|duel|raid|fight|travel|other>`) and counts dives by outcome (`dive_over.<outcome>`).
  Re-run on the same seeds (40 games per row, 120 days):

| Row | Ended | Dives forced up into a duel per game | Ended in a duel | Ended in a raid | Lost in warp on a departure | Hunters per game |
|---|---|---|---|---|---|---|
| Jobber s0 / s2 / s5 | 6 / 16 / 19 | 0 / 3.5 / 14.7 | 0 / 0 / 3 | 0 / 0 / 0 | 6 / 13 / 13 | 1.0 / 6.1 / 9.7 |
| Trader s0 / s2 / s5 | 8 / 17 / 20 | 0 / 3.7 / 15.8 | 0 / 2 / 5 | 0 | 7 / 14 / 11 | 1.0 / 6.3 / 10.7 |
| Killing for hire s2 / s5 | 16 / 20 | 2.8 / 12.6 | 0 / 0 | 0 | 1 / 0 | 4.8 / 8.2 |
| Bounty s2 / s5 | 9 / 8 | 2.8 / 12.2 | 0 / 0 | 0 / 1 | 1 / 0 | 5.2 / 9.3 |
| Tracking s5 | 12 | 14.3 | 1 | 0 | 0 | 9.3 |
| Botanist s2 / s5 | 37 / 37 | 1.8 / 7.8 | 2 / 1 | 0 | 15 / 9 | 3.4 / 5.2 |
| Random s5 | 37 | 5.0 | 8 | 1 | 10 | 4.0 |

- **How often (supported):** at stage 2 about 6 hunters per game and 2 to 4 dives that end with the ship forced up into a duel; at stage 5
  about 10 hunters plus 5 warships, 25 to 29 bombs and 13 to 16 forced-up duels per game for the jobber, trader, tracker and bounty bots.
- **How many die in a duel (supported):** at stage 5, 18 of 153 ended games (12 percent), which is 18 of 280 games (about 1 in 15), ended
  in a duel: 11 "vanished", 5 "trapped" and 2 "swallowed" (a worn ship failing its own jump or being swallowed). Most of those
  are in the random and trader bots, which neglect the ship. A well-kept ship (the tracking and bounty bots) was almost never lost in a duel.
- **The rest:** most endings come from neglect on an ordinary departure (lost in warp) and from tired crews in a fight (surrounded). Hunters
  add dives and duels, and each one is a jump, so they raise those deaths a little, but they are not the main killer.
- **If it is too much:** see `docs/tuning-deaths.md` (`radar.percent` first).
- **Honest limit:** the stage is faked, so the bots still do their usual work; a person who is also working the plot will be
  short of time, cash and crew as well.
- **If it is too much:** `radar.percent` in `data/peril.json` (late 45 percent per run) is the knob; 24 at stage 5 would halve it.
