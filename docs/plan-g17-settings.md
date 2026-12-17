# G17: a settings page with difficulty (plan only, not built)

**Status:** planned 2026-12-17, from the operator's idea. Waits for the pictures work and a decision on the numbers.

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
