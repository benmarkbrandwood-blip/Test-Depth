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

## The bar to reach (operator, 2026-12-20)

> **Since 2026-12-28 the measure is a different one** (`docs/audit-balance-2026-12-28.md`): the share of test players still **alive after 120 days**, with the story moving on (`days=120 stage=clock`), same targets. Use that one, and `rules.json` "career" "edge" to move it. The older measure below gives nearly nought for every career now, because every job pays less and there is more to spend on.

**Succeeded** = alive after 90 days with at least 10,000 cr clear of everything owed (5,000 on Hard). Targets: **Easy 80, Normal 50, Hard 30** of 100 test players (`tests/bot.gd`, `preset=`, the `succeeded` count). A few points either way is chance.

| Career | Easy | Normal | Hard |
|---|---|---|---|
| Bounty hunting | 81 | 56 | 30 |
| Botany | 89 | 44 | 27 |
| Tracking | 85 | 51 | 33 |
| Kidnapping | 87 | 53 | 31 |
| Killing for hire | 82 | 47 | 26 |
| Relic hunting | 86 | 50 | 29 |

Mining and gas skimming, by the newer measure: 91, 58, 33 and 79, 58, 37 (`plan-g90-command-and-the-rigs.md`).

**Bars show other work in turns** (operator, 2026-12-20, `core/notices.gd`): a career taken up, or a kind of job ever taken on, shows in full; the rest rotate, one per bar, by place and every 3 days. Command's own warrant always shows.

## The recipe

1. **Open work first**: offered in bars, no membership or equipment, in all 13 systems, several grades of pay.
2. **A repeat changes**: bigger jobs come back more slowly and as something new (name, place, target). The richest rewards never refill at once.
3. **One step that removes a chore** (certification, the listening rig, the Hall), and sometimes a pod that takes the one bay, so careers are a choice.
4. **Command's offer** (`core/career.gd`): add to `KINDS` (and `POD` if it needs one), a grant and an advance in `rules.json`. Money given on Easy only; elsewhere an advance with no interest or date, taken from all income at 40%.
5. **A test player**, then tune per setting. Levers that worked: the advance, and a per-setting percent on that career's pay. Levers that did not: pay alone for a player who goes broke in the first weeks.
6. **Question odd test results.** Twice a collapse was the test player's route choice, and once a single new rule; try each rule alone with a bot argument before changing figures.

## Checks that caught real faults

- **Read the bot's odd results.** A "loss" or a repeated action may be failed die rolls, a stall counter, or a real bug: look at the examples before changing numbers.
- **Save and load in the middle.** Random games that are reloaded must play out the same. Saved tables (`visit`, `debts`, `lab_deal`) hold only what `save.gd` checks for; a new field needs a version, a default for old saves and a test that loads one.
- **Order must not matter.** Loading re-sorts keys, so never take "the first" entry of a saved dictionary; go through a fixed list from the data.
- **Anything done at sea or with a post empty** must be allowed by the guards in `game.gd`.
- **Screen words**: no seafaring terms (a test checks), no lettering in pictures.
