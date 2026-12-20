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

## Every career has open work (operator, 2026-12-20)

"It might be a good model for almost all careers to have non-guild jobs that even non-career players can take on; it allows players to have a go at another career and will increase playability. e.g. a bounty hunter could pick up some plants, a trader could do some ruins for alien tech."

- Each career has **open work**: no membership, no special equipment, offered where the player already goes (bars, job boards), worth doing when convenient.
- The **guild, certification or pod** adds better pay and removes chores. It never gates the first taste.
- Measure the **mixed player** (ordinary jobs plus whatever else is on the way), not only the specialist.

Where each stands: plants and relics can be gathered and sold raw with no laboratory (but nothing tells a non-botanist to try: needs open requests, e.g. "bring two crates of silverfern" in a bar); petty warrants are open to anyone.

## Careers must travel (operator, 2026-12-20)

"All careers should be sustainable in most star systems, so the players can follow the main plot line across all systems as required later."

A career is not finished until it can earn a living, with its open work, in most of the 13 systems. Check by system: where the work is offered, where it is done, where it is paid.

## The order to build in

1. **A short plan doc** for the one career, with the pay sums worked out.
2. **The first job with no new equipment**, reusing what exists: expeditions (`core/expedition.gd`), the fight (`core/fight.gd`), hunting in subspace (`core/hunt.gd`), bar gossip (`core/bar.gd`).
3. **A way in**: heard of in a bar, or offered by someone the player meets more than once.
4. **A bot style** in `tests/bot.gd`, run for 100 games, sandbox, 90 days. Compare median net worth at days 30, 60 and 90 with job work.
5. **Tune**, then add the step that removes its chore.
6. **Pictures and words**, then tests.

## The bar to reach

Measured 2026-12-20, 100 games each, sandbox, after the loan sharks were softened:

| Test player | Day 30 | Day 60 | Day 90 | Died |
|---|---|---|---|---|
| Job work | +3,000 | +7,500 | +12,100 | 7 |
| Botany | -2,400 | -6,000 | -2,000 | 56 |
| Bounty only (1,000 cr warrants) | -5,600 | -24,800 | -66,600 | 65 |

A career that runs on shark loans from the start mostly ends badly, whatever it pays later. So a lean first month is acceptable **if the game gives the player a reason to hold on** and the later pay is clearly better. A riskier career (one that ends in a fight) should pay more than botany, not less.

## Checks that caught real faults

- **Read the bot's odd results.** A "loss" or a repeated action may be failed die rolls, a stall counter, or a real bug: look at the examples before changing numbers.
- **Save and load in the middle.** Random games that are reloaded must play out the same. Saved tables (`visit`, `debts`, `lab_deal`) hold only what `save.gd` checks for; a new field needs a version, a default for old saves and a test that loads one.
- **Order must not matter.** Loading re-sorts keys, so never take "the first" entry of a saved dictionary; go through a fixed list from the data.
- **Anything done at sea or with a post empty** must be allowed by the guards in `game.gd`.
- **Screen words**: no seafaring terms (a test checks), no lettering in pictures.
