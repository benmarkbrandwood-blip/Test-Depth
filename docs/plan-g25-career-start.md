# G25: Haldmark's career offer and difficulty targets

**Librarian type:** plan
**Status:** agreed by the operator 2026-12-20; building. See `guide-careers.md`, `plan-g24-bounty.md`.

## The offer

Once the spy case closes, Haldmark Command suggests a career (bounty hunting, botany, trade) on every setting. One choice, once.

| Setting | What Command puts up | Target success |
|---|---|---|
| Easy | funds toward the chosen career (and the brig, for a bounty hunter) | 80% |
| Normal ("medium") | no money; a bounty hunter gets the brig on payments | 50% |
| Hard | the same as Normal | 30% |

The brig on payments is paid from bounty earnings, with no date and no interest, as the laboratory is from plant sales.

**Success** means alive after 90 days with at least 10,000 cr clear of debt (proposed; the operator was asked and agreed to go ahead).

## Tuning

Test players take the offer, then 100 games of 90 days for each career on each setting. Levers, in order: the easy grant; how much each setting scales warrant and finds pay, costs and wound bills; the share taken toward the brig.

## Built and first measured, 2026-12-20

`core/career.gd`, `rules.json` "career" (grant 5,000, brig share 40%), save version 29. 100 games, 90 days, share that succeeded:

| Career | Easy (80) | Normal (50) | Hard (30) |
|---|---|---|---|
| Bounty | 81 | 21 | 9 |
| Botany | 100 | 18 | 7 |
| Job work | 100 | 70 | 0 |

Not tuned yet. Normal and Hard fail in the first weeks, to shark debt; how to lift them is with the operator.
