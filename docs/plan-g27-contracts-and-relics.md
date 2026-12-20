# G27: kidnapping, killing for hire and relic hunting

**Librarian type:** plan
**Status:** 2026-12-20 built and tuned; figures in `guide-careers.md`. Follows that guide. Also built: bars show work from careers not followed one at a time (`core/notices.gd`); relic talk is one site at a time for those who do not hunt relics.

## Contracts (kidnapping, killing for hire)

They run on the bounty trail (`core/bounty.gd`, `data/bounty.json`, a `kind` of `snatch` or `mark`): a bar offers one, the person is asked after in other bars, then a blade fight. No new save fields. Neither is offered until the first chapter is closed.

| | Needs | On success | Paid |
|---|---|---|---|
| Kidnapping | A brig | Morale −1; standing −1 and notoriety with whoever rules that place | On bringing them to the client |
| Killing | A mercenary aboard | The same | On claiming the fee from the client |

Design sources: "Contract killings with major consequences" and "a mercenary enables assassin jobs" (findings 4.4); nothing graphic (O10, 16+).

## Relic hunting

The expedition recipe's relic kind already existed with six secret sites. Now every system has one; rare relic ground rests 60 days. Anyone may still dig where they have heard of a site. Command's offer names all the sites at once.

## Command's offer

Any career may be backed (operator: "any career the player chooses"), including the unlawful ones: Command has its own reasons and asks no questions. **Decided (operator, 2026-12-20): it fits.** It is war, and Command knows it will lose unless it cuts off the head quickly.

## Not built

Crew refusing a job outright; survivors and witnesses as scenes; relics illegal near Moon-aligned ports; follow-on jobs tied to the main plot.
