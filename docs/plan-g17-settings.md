# G17: a settings page with difficulty

**Audit 2026-12-29:** built, and wider than sections 2 and 7 say. **Twelve** figures now, each a percent of Normal, 50 to 200 in steps of 10; the page scrolls. This table is the current one (`rules.json` "difficulty"):

| Preset | Pay | Costs | Faults | Hunters | Attackers' strength | Thieves | Trouble | Lucky breaks | Work on offer | Cash | Deadline | Loan |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Easy | 100 | 95 | 80 | 90 | 95 | 80 | 80 | 130 | 110 | 130 | 150 | 70 |
| Normal | 100 | 100 | 100 | 100 | 100 | 100 | 100 | 100 | 100 | 100 | 100 | 100 |
| Hard | 95 | 120 | 150 | 110 | 105 | 150 | 150 | 50 | 70 | 70 | 80 | 130 |

The survival figure on the page is now for 120 days: Easy 79%, Normal 54%, Hard 32% (600 games, 2026-12-28; `audit-balance-2026-12-28.md`). How often a job comes hurried, slack, harder, easier or generous (`job_turns`) follows the preset and isn't a figure the player sets.

**Audit 2026-12-27:** built. The rule `jobs_held` (three plain deliveries at once, `game/data/rules.json`) is a rule, not a setting; it is not in the table of what the player can change, and does not change with difficulty. The job hints ('on the route', 'in your direction') follow the setting on Hard: off.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-20:** built 2026-12-19, though the title then said plan only.

**Status:** built 2026-12-19. The preset numbers are placeholders for the operator to confirm.

## 1. The idea
A Settings page (from the main menu and in play) where the player picks how hard the game is by a few named numbers, and the page says how likely a competent player is to survive: "At these settings, about 72 percent of bot captains are still afloat after 60 days."

## 2. What the player can change (all are numbers in `game/data/rules.json` already)
| Setting | Rule it changes | Why it matters (bot findings, `plan-g16-bot.md`) |
|---|---|---|
| Job pay | a percent applied to every job's pay | the cheapest way to make the game easier or harder (operator: lane pay is easy to adjust) |
| Running costs | a percent on wages, reactant and docking | the main drain: about 70 cr wages and 20 to 40 cr reactant a day |
| Faults | `director` gap and chance | one fault in about 20 days now; more often is harder |
| Starting cash | `start_cash` | |
| Spy deadline | `case_deadline_day` | 20 days now |
| Loan interest | the sharks' repay amount | debt has no floor today (bot finding 3) |
Presets (Easy, Normal, Hard) set all of them; a custom row lets each be changed. The numbers live in one `difficulty` table so `game_data.gd` can read them and the tests can check them.

## 3. The survival figure
Not computed live (the bot takes minutes). Instead `tests/bot.gd` is run for each preset (it already takes `set=rule.path:number`), and the result is stored in a small data file `game/data/difficulty_table.json` with the date and the number of games. "Survives 60 days" means: the game is not over and the ship is not more than a stated debt (for example three times its starting cash) on day 60, for the jobber bot. A custom setting shows the figure of the nearest preset and says so. The page names the bot and the count so it is honest that it is a guide.

## 4. Saves
The settings travel with the game: stored in the save (a new save version, with a test that old saves load at Normal). Changing difficulty mid-game is allowed but marked in the save ("difficulty changed on day N") so a future score or credit page can say so.

## 5. Open questions
- Which of the settings should be hidden behind an "advanced" fold?
- Should a harder setting change anything the player is told (for example fewer jobs on offer)?
- Does a Reset keep the difficulty? (Probably yes: it is the player's, not the world's.)

## 6. Build order (when started)
1. The `difficulty` table and presets; the rules read through it (no change at Normal; replays identical).
2. The page.
3. The bot runs per preset and the stored table.
4. Save version and tests.

## 7. As built (2026-12-19)
- **Settings** button on the start page (next new game) and in play (this game; noted with the day in the save). Six percents of Normal: job pay, running costs, faults, starting cash, spy deadline, loan interest, each 50 to 200 in steps of 10. Starting cash and the deadline cannot change once a game has begun.
- **Presets (placeholders):** Easy 120/80/60/150/150/70; Normal all 100; Hard 90/120/150/70/80/130.
- The figures are on the game (`Game.difficulty`), not written into the loaded rules, so one game cannot alter another. Normal is exact.
- **Survival figure:** measured with the jobber bot in **sandbox** mode (spy chapter set aside), not story mode: in story mode the bot seldom solves the case and nearly every game ends about day 21, which would read as 0% at any setting. So the deadline setting does not move the figure.
- Not kept between runs of the program: the chosen setting for the next new game.

**Measured 2026-12-19** (200 games each, day 60, not ended and not owing more than three times starting cash): Easy 100%, Normal 93%, Hard 56%. No anomalies reported.

Remeasured 2026-12-20 after the jump duel: unchanged. The jobber bot never meets a hunter in sandbox, so these figures say nothing about duels.

## Status note (2026-12-23)
Update: the survival figure is built as written in this section: `game/data/difficulty_table.json`, made by `tests/bot.gd` for each preset.

## Check of 2026-12-27 (FT10)
Jobber bot, 40 games each (seeds 3000 to 3039), sandbox, 120 days, median cash at the end: **Easy 18,483, Normal 14,829, Hard 7,646** (Easy about 1.25 times Normal, Hard about 0.52 times). Nobody in debt or ended on any setting, no anomalies. The spread is sensible; whether Hard feels hard enough is the operator's call by play.
