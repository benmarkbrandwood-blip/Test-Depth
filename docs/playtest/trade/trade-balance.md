# Money test version 2: automated balance test

**Librarian type:** reference
**Status:** 2026-12-13. Simulated players, not people.

## Result
Share of games meeting the goal (no shark owed, morale 3+, one upgrade). 4,000 games per style per difficulty.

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
| **Average of the eight personalities** | **69%** | **52%** | **32%** |

Targets were 70 / 50 / 30. "Random choices" is left out of the average.

## Median net worth at day 24 (cr)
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

## Settings
|  | Easy | Medium | Hard |
|---|---|---|---|
| Starting cash | 1800 | 1500 | 1200 |
| Crew wages and food per day of travel | 60 | 70 | 80 |
| Luck (added to every die roll) | +1 | +0 | -1 |
| Crew comforts | 2000 | 2200 | 2600 |
| Workshop tools | 2500 | 2700 | 3100 |
| Engine tune | 3500 | 3700 | 4100 |

Fuel and mooring are 60% / 70% / 80% of the first kit's; wages were 114 and are now 60 / 70 / 80. Job pay for safe options is unchanged.

## What changed from version 1, and why
| Change | Reason |
|---|---|
| Cheaper travel | Operator: cost of travelling was quite high |
| Shortage runs and rumours | Trade earned 54 cr in run 1 |
| Jobs return after 8 days | Operator: renewing jobs |
| Risky options pay 30% more; +1 luck after taking a risk | In the simulation, always gambling ended poorer than always playing safe (median 3,242 against 3,931) and met the goal less often (43% against 63%). With the change: 4,588 against 3,931, and 53% against 63% |
| No choice moves standing by more than 1 | One failed roll closed Greenreach in run 1 |
| Rollover at +35%, assassins at 2,300 | Operator: refinancing delays the assassin and bites later |
| Upgrade prices raised | Cheap travel and shortage runs made 800 cr comforts trivial; price is now the main difficulty lever |

## Limits
- The bots know the odds and do sums instantly. They take a 2nd or 3rd best choice a quarter of the time, but a person may do worse: run 1's player did worse than the "careful" bot of that version.
- The styles are my own invention. A different mix would give different percentages.
- Risk settings were compared using one bot style at Medium. At the final rules, always gambling against always playing safe: median 4,734 against 3,682 cr, bad-luck tenth 2,319 against 1,920, good-luck tenth 7,582 against 5,958, goal met 60% against 66%.
- The Trader style meets the goal least often among the careful styles although it is the richest on Easy and Medium: it often lacks an upgrade (bought in 59 / 40 / 22% of games), because upgrades are sold only at Kilnholm.
- The Command packet is not simulated.
- Engine tune is rarely affordable in 24 days (bought in under 1% of games).
- Easy luck (+1) means a roll can only reach 1 when morale is low, so assassins and rumour trouble almost never happen on Easy.
