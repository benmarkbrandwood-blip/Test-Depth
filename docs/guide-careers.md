# Building a career: what botany taught

**Librarian type:** plan
**Status:** follow this for every career after botany (bounty, assassin, kidnapping, tracking, and relics where it applies). Written 2026-12-20.

History: `plan-g19-botanicals.md`, `plan-g21-life-ashore.md`.

## What went wrong, and what fixed it

| Problem with botany | Fix | Rule for the next career |
|---|---|---|
| It needed a costly laboratory before it paid anything | Raw finds sell without one; a free one in a wreck on the first search; one on payments after 3 selling visits (40% of each sale, no date, no interest) | A first job can be done with the ship as it is. Special equipment is earned by doing the work, not bought up front |
| It lost money: the sum of wages, fuel, far travel and compounding loans beat the earnings | Specialist buyers pay 3 times for fine and 8 times for rare; richer finds | Cost the whole round trip (days × wages and fuel, lenders out of reach) before choosing a pay figure |
| Good buyers were few and far, so the work was mostly travel | Certification after 3 dealings: agents buy at any market | Success should remove a chore. Give each career one such step |
| The first version of that step paid less than the buyer next door | Agent price raised to the research station's rate | A new convenience must not quietly pay worse than what it replaces |
| Players could not know where to sell or what paid | Lines on the page where it matters, and talk in the bar | Every rule the money depends on is said on screen. The bar is how a career is discovered |

## The order to build in

1. **A short plan doc** for the one career, with the pay sums worked out.
2. **The first job with no new equipment**, reusing what exists: expeditions (`core/expedition.gd`), the fight (`core/fight.gd`), hunting in subspace (`core/hunt.gd`), bar gossip (`core/bar.gd`).
3. **A way in**: heard of in a bar, or offered by someone the player meets more than once.
4. **A bot style** in `tests/bot.gd`, run for 100 games, sandbox, 90 days. Compare median net worth at days 30, 60 and 90 with job work.
5. **Tune**, then add the step that removes its chore.
6. **Pictures and words**, then tests.

## The bar to reach

Measured 2026-12-20, 100 games each, sandbox, after lenders, boarding and skill:

| Test player | Day 30 | Day 60 | Day 90 | Killed |
|---|---|---|---|---|
| Job work | +3,100 | +7,800 | +12,600 | 26 |
| Botany | -2,300 | -5,200 | +29,000 (survivors only) | 91 |

The deaths come from the loan sharks' people hunting late payers. Until that is settled, later-day figures for a career that borrows mean little. So a lean first month is acceptable **if the game gives the player a reason to hold on** and the later pay is clearly better. A riskier career (one that ends in a fight) should pay more than botany, not less.

## Checks that caught real faults

- **Read the bot's odd results.** A "loss" or a repeated action may be failed die rolls, a stall counter, or a real bug: look at the examples before changing numbers.
- **Save and load in the middle.** Random games that are reloaded must play out the same. Saved tables (`visit`, `debts`, `lab_deal`) hold only what `save.gd` checks for; a new field needs a version, a default for old saves and a test that loads one.
- **Order must not matter.** Loading re-sorts keys, so never take "the first" entry of a saved dictionary; go through a fixed list from the data.
- **Anything done at sea or with a post empty** must be allowed by the guards in `game.gd`.
- **Screen words**: no seafaring terms (a test checks), no lettering in pictures.
