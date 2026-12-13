# Results: trade and jobs

**Librarian type:** plan
**Status:** RECORDED, 2026-12-13. **The trade-loop paper test is a pass (operator).** Contains the names of the playing styles that win: skip it before playtest run 2 if you are the player.

## Verdict
| Item | Outcome |
|---|---|
| Trade-loop paper test (part of D8) | **Pass** (operator, 2026-12-13) |
| Spy case paper test (part of D8) | Accepted earlier (`RESULTS-play-3.md`); it took about 60 minutes against a 30-45 target |
| D8 sign-off | **Not yet:** the vertical slice plan is still to be written |

## Run 1 (one human player, first kit)
24 days, about 60 minutes. Ended with 807 cr, one shark owed (1,300), morale 3, one upgrade; the goal was not met. Fun 5, tension 5, clarity 5, would play again. Detail: `RESULTS-trade-1.md`, `runs/trade-1-log.md`.

![Where the money went in run 1](charts/run1-money.svg)

## Version 2 rules, simulated (not yet played by a person)
36,000 games per difficulty: 4,000 for each of nine styles. The average leaves out random choices. Method, settings and limits: `trade/trade-balance.md`; code: `tools/money-sim/`.

### Meeting the goal
No shark owed, morale 3 or more, at least one upgrade. Targets: 70 / 50 / 30%.

![Games meeting the goal, by style](charts/goal-by-style.svg)

| Style | Easy | Medium | Hard |
|---|---|---|---|
| Spender | 95% | 70% | 48% |
| Loyalist | 80% | 70% | 50% |
| Careful | 76% | 69% | 52% |
| Calculating | 80% | 63% | 37% |
| Jobs only | 85% | 58% | 33% |
| Trader | 50% | 29% | 15% |
| Borrower | 48% | 29% | 7% |
| Gambler | 38% | 27% | 11% |
| Random choices | 4% | 1% | 0% |
| **Average of eight** | **69%** | **52%** | **32%** |

### Ending debt-free
| Style | Easy | Medium | Hard |
|---|---|---|---|
| Spender | 100% | 98% | 94% |
| Loyalist | 100% | 100% | 98% |
| Careful | 100% | 100% | 100% |
| Calculating | 100% | 100% | 96% |
| Jobs only | 100% | 99% | 94% |
| Trader | 100% | 99% | 96% |
| Borrower | 96% | 91% | 42% |
| Gambler | 99% | 93% | 73% |
| Random choices | 42% | 25% | 12% |
| **Average of eight** | **99%** | **98%** | **87%** |

### Took a loan at least once
| Style | Easy | Medium | Hard |
|---|---|---|---|
| Spender | 58% | 26% | 38% |
| Loyalist | 9% | 15% | 29% |
| Careful | 7% | 12% | 24% |
| Calculating | 5% | 15% | 36% |
| Jobs only | 2% | 5% | 16% |
| Trader | 5% | 16% | 40% |
| Borrower | 22% | 36% | 100% |
| Gambler | 11% | 33% | 61% |
| Random choices | 75% | 86% | 94% |
| **Average of eight** | **15%** | **20%** | **43%** |

### Median net worth at day 24 (cr)
![Median net worth, by style](charts/net-worth-by-style.svg)

| Style | Easy | Medium | Hard |
|---|---|---|---|
| Spender | 5148 | 4451 | 3372 |
| Loyalist | 5506 | 4327 | 3524 |
| Careful | 5219 | 4458 | 3815 |
| Calculating | 6417 | 4685 | 3659 |
| Jobs only | 4375 | 3174 | 2276 |
| Trader | 6646 | 4939 | 3844 |
| Borrower | 5607 | 3947 | -328 |
| Gambler | 6040 | 4193 | 2311 |
| Random choices | 978 | -191 | -1675 |
| **Average of eight** | **5620** | **4272** | **2809** |

## What it shows
- The three difficulties land at 69 / 52 / 32%.
- Playing style moves the result more than difficulty does.
- Always gambling ends richer than always playing safe (median 4,734 against 3,682 cr at Medium) and meets the goal less often (60% against 66%).
- The Trader style is rich but often lacks an upgrade, because upgrades are sold only at Kilnholm.
- The engine tune is bought in under 1% of games: 24 days is too short for it.

## Carried forward
Upgrades at more ports; a longer run for large upgrades; a standing-ease difficulty setting; whether risk should pay more still. Recorded ideas not yet designed are in the economy draft, section 7.
