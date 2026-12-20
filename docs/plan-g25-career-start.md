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

## Tuned, 2026-12-20

Operator: Hard's bar is 5,000 cr; a Command advance (no interest, no date, 40% of career earnings) on Normal and Hard.

| Career | Advance Normal / Hard | Easy funds | Easy (80) | Normal (50) | Hard (30) |
|---|---|---|---|---|---|
| Bounty (warrants +15% on Normal) | 5,000 / 4,000 | 5,000 | 81 | 56 | 30 |
| Botany | 2,000 / 2,300 | 2,500 | 97 | 52 | 35 |
| Job work | none | 1,000 | 100 | 70 | 39 |

Botany on Easy and job work everywhere stay above target: job work beats it with no help, and lowering it means making ordinary jobs harder (not done). One run of 100 games each, so a few points either way is chance.

## Spread across systems, 2026-12-20

Bars, warrants and growing places added so every system offers bounty work and plants. The targets hold for a player who travels (botany 97 / 52 / 35, bounty 81 / 56 / 30). A botanist who only works the nearest site and buyer succeeds 8 / 4 / 4: **staying in one system does not yet pay** for botany.

## Jobs that come round slower and changed, 2026-12-20 (operator)

- Warrants return after 30 days (petty), 90 (serious), 150 (pirate) or 240 (Command), and as somebody new: name, crime, hiding places (`core/bounty.gd` `entry`, save field `times`).
- Ground that gave something rare gives no more of it for 60 days (fine growth carries on: resting that too cut botany from 52 to 13 on Normal); each system's wild place moves every 90 days and one plant is missing each season; a buyer just supplied with a scarce plant pays 60% for 60 days. Save version 30.

After resting only rare growth: botany 89 / 44 / 27, bounty 81 / 56 / 30. Within 90 days the bounty test player never sees a big warrant come round again, so the slower returns are not measured by these figures.

Operator, 2026-12-20: the advance is taken from **all income** (40%; for goods, from the profit only). Tracking added to the offer: 4,000 funds on Easy, 3,000 advance otherwise, with the rig.
