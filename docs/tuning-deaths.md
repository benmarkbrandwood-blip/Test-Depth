# Tuning: if players say they die too easily (our own reference)

Written 2026-12-27 from the live files (`game/data/peril.json`, `rules.json`, `fight.json`). Values below are what the files held that day;
if a number here disagrees with the file, the file wins. After any change run `game/tests/run.sh` (some tests count on the numbers) and
re-run the bots (`docs/audit-bots-peril-2026-12-27.md` says how; `stage=N` fakes the story stage).

**Superseded 2026-12-28 (G62):** the dangers now follow the setting. Change `peril.json` `settings` (easy, normal, hard: thief, dies_at, late, foe_hp, radar, sound, board_on, alongside) and `chances.json` `settings` first; `neglect.gross` is now `settings.*.sound`. The rest of this page is as it was written.

**Important:** the perils ignore the Easy/Normal/Hard setting. That setting (`rules.json` `difficulty.presets`: pay, costs, faults, cash, deadline, loan)
only touches `faults` indirectly: Easy's 60 percent faults makes random breakages rarer, so neglect builds more slowly. Nothing in `peril.json` is scaled by it.
If testers on Easy still die, change the numbers below; there is no switch yet. A cheap one to add later: scale `neglect.gross`, `bombs.percent`,
`radar.percent` by the preset.

Read each line as: file, key, now, gentler, side effect.

## "My ship vanished or I got stuck at a star" (lost in warp: vanished, trapped)
Fires on a departure when the ship is neglected: `neglect` (0 to `most`) is built by broken faults, low morale and un-mended docking days.
- `peril.json` `neglect.gross` 12: the level at which a warp loss becomes possible. Gentler 16. Fewer ever-risky ships; the warnings (`warn_before` 4) come later in step.
- `neglect.most` 18: the cap. Gentler 22 (so a ship far gone can still be rescued before the cap).
- `neglect.broken_step` 1 and `broken_most` 1: neglect added per broken fault per docking, and the most a ship can add at one docking. Gentler: `broken_step` 1, `broken_most` 1 is already low; lower `most` instead.
- `neglect.morale_low` 0: morale at or under this adds neglect. 0 means it never does at the moment. Leave.
- `neglect.warn_before` 4: the crew warn this many points before `gross`. Gentler 6 (more warning, no change to deaths for players who read it).
- `warp.step` 3 (percent per point over gross), `warp.low_morale` 5 (extra percent when morale is low), `warp.cap` 25 (highest chance per departure). Gentler: step 2, low_morale 3, cap 15.
- Hard-coded in `core/peril.gd` (line about 47): a mended ship drops 2 points per docking, 3 if morale is 3 or more. Make it 3 and 4 for a faster recovery. Search the `now = clampi` line.

## "Hunters come too often"
- `peril.json` `radar.percent` [0, 8, 14, 22, 32, 45]: chance per ordinary departure that a hunter is sent, by story stage 0 to 5. Gentler: [0, 5, 8, 12, 18, 25]. Side effect: fewer dives, fewer bombs, fewer duels, so a less tense late game.
- `radar.warship_from` 3 and `radar.warship_percent` 35: from this stage, this percent of sent ships are patrol warships. Gentler: from 4, 20.
- `linger.percent` [0, 12, 22, 32, 45, 60]: the chance that a hunter lingers (the hunt runs twice as long). Gentler: [0, 6, 10, 16, 22, 30]. Side effect: dives are shorter and heat is easier to shed.
- The older hunter rules (`rules.json` `hunt`, `dive.first_journey` 2, `dive.last_journey` 4) are the base rate before the radar.

## "The warp bombs are unfair"
- `bombs.percent` [0, 8, 16, 28, 45, 70]: chance per turn under that a bomb falls. Gentler late: [0, 6, 10, 16, 25, 40].
- `bombs.hole` 3: how many bombs the open hole can take before it shuts (hole size). Gentler 4. Side effect: fewer forced surfaces into a duel.
- Not in the file, in `core/peril.gd` `bomb()` (about line 99 to 101): each bomb adds 1 heat (2 if any fault is broken) and 1 search (2 if morale is 2 or less). Edit there to soften. A test (`test_bombs`) checks the hole and the heat.
- Hole size loss per bomb and `hole_most` are also in `peril.gd`, not the data.

## "I was surrounded and killed by my own tired crew"
- `tired.days` 4: how many days after a bad fight (lost, or a crewman knocked out) the crew count as tired. Gentler 2.
- `tired.gives_out_turn` 3: the turn of the next fight at which tired crew give out. Gentler 5.
- `fight_watches.easy` 1 and `.hard` 2 (not the difficulty setting: they mean an easy or a hard fight): shifts a fight takes. Gentler: 1 and 1. Side effect: less time passes, so crew heal less and the world moves less.
- `fight.json` carries the fighting numbers (`strike`, `dies`, `skill`, `turns`, `foe`, `crew`): lower a foe's `strike` or raise a crew `skill` for a general gentler fight; test `test_fights` and the bar fight tests count on them.
- Ignored: `tired.share` (nothing reads it).

## "I got robbed and then died in my cabin" (wounds)
- `rules.json` `rich_cash` 15000: cash above which a captain counts as worth robbing. Gentler 25000.
- `rules.json` `thief_percent` 15 and `thief_take_percent`: the chance of being robbed in port. Gentler 8.
- `wealth.per_rich` 5 (percent added to the thief chance per robbery), `wealth.cap` 40, `wealth.dies_at` 3 (robberies in the window that kill), `wealth.window_days` 25, `wealth.wound_days` 2. Gentler: `dies_at` 4, `window_days` 15.

## "The lenders killed me" (debt: ambushed, boarded, impounded)
- `peril.json` `ruin.debt` 20000: total shark debt that ends the game after the demands. Gentler 40000.
- `ruin.demands` 2 and `ruin.demand_days` 3: warnings given, days between. Gentler 4 and 5. Side effect: the game stays longer in a hopeless money state.
- `ruin.foes` 5 (size of the doomed fight) and `ruin.boarded_percent` 40 (chance it is a boarding rather than a fight). Lower to 0 to make it only a fight.
- `rules.json` `bank` (`loan` 2000, `repay` 2200, `days` 20, `history` 10, `gain` 500, `warn` 3): the bank. Longer `days` (30) and `warn` (5) are gentler. The bank reclaiming the ship ends the game with an ambush (`core/peril.gd` `reclaim`).
- `rules.json` `sharks`, `shark_hunt` {warnings 2, found 1, knife 1, killed 2, taken 2, foes 3}, `big_debt` 2300, `late_percent`, `rollover_percent`: the older lender rules.

## "Swallowed by space" (duel)
- `peril.json` `swallow.from` 5, `step` 5, `cap` 40: when the foe jumps in front of a worn ship, chance to be swallowed rises 5 percent per neglect point from 5, up to 40. Gentler: from 8, step 3, cap 25.
- `strain.step` 2, `strain.cap` 15: extra chance a worn ship fails its own jump in a duel or hunt. Gentler: step 1, cap 8.

## The settings page and the careers (since 0.1.3)
- Twelve figures for each setting are in `rules.json` "difficulty" (also on the settings page). `peril.json` "base" holds what they multiply: `thief`, `foe_hp`, `radar`.
- `rules.json` `career.edge`: one percent for each career and setting. Up is harder: it multiplies hunters, bombs, attackers and boarded crews. This is what keeps the careers close to one another.
- `rules.json` `job_pay_percent` 86: what every job pays of its listed sum.

## "I can't get through the last chapter" (warp bombs, money)
- `chord.json` `bombs_less` 75 and `hole_more` 4: what Warden's gift does against warp bombs. With it no hunter lingers either. Before this, a dive after the fifth Moon almost never succeeded (0 releases in 1,800 bot tries).
- `rules.json` `story_pay`: what Command and the Moons pay for each step of the story, with a percent for each setting.
- `game/tests/story_bot.gd` plays a whole game from the first day to the end of the war. Run it after any change to these.

## Quick levers, if only one change is wanted
1. `radar.percent` all values halved (fewer dives and duels, the biggest effect on late deaths).
2. `neglect.gross` 12 to 16 (fewer early warp losses; the first thing new players hit).
3. `ruin.debt` 20000 to 40000.
4. A `difficulty` preset scale for the peril numbers (not built).

## How to find out afterwards
`godot --headless --path game -s tests/bot.gd -- style=jobber stage=5 from=4000 count=40 days=120` prints a `BOT {json}` line. `anomalies` has
`end:<outcome>` counts and `endctx:<outcome>:<what was going on>` (dive, hunt, duel, raid, fight, travel, other); `mean_events_per_game` has
`dive_over.<outcome>` counts. Compare to `docs/audit-bots-peril-2026-12-27.md`.
