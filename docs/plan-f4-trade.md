# F4: trade, loan sharks, morale, the recycler fault

**Audit 2026-12-20:** built and merged; the status line below is as first written.

**Librarian type:** plan
**Status:** building, 2026-12-13. Branch `slice/f4-trade`.

## Goal
Money can be made and lost between jobs, and running short has consequences the player can dig out of.

## In
Rules are those of the money test (`playtest/trade/trade-facilitator.md`), Medium values, in `game/data/rules.json`.

- **Market:** 10 goods, 16-crate hold shared with the job's cargo. Each port trades a few crates of each good per visit; a good bought restocks after 4 days. Standing: above 0, buy 5% cheaper and sell 5% dearer; below 0, 10% and 10% worse; at -2, no market.
- **Seizures:** restricted or illegal cargo can be inspected on arrival; elixir is also checked at Rafe.
- **Sharks:** two lend 1,000, repay 1,300 in 8 days. Any cost that cannot be paid forces a loan, so cash never goes below zero; a further loan from a shark already owed keeps that debt's due date. Late: +25%, 8 more days, 4 crates taken. Rollover: +35%, once a visit. Owing both, or 2,300 or more, can bring an assassin (300 and nothing, or 2 days laid up).
- **Morale:** 0-5. A treat is due every 8 days; one extra a visit buys +1. At 2 or less, -1 on rolls and risk of accidents.
- **Recycler:** fails once in the first three journeys. Morale drops then and after each further journey. Repair at Kilnholm, or a patch anywhere that lasts three journeys. No passenger jobs while broken.

## Timing
- A visit starts on arrival. Waiting in port does not start a new one.
- On arrival, in order: inspection and fault, job result, treat, accident, overdue debts, assassin.
- Debts and treats are not checked at sea.
- A wound's two days are waited out in port, like a chosen delay, and the two add up.
- Borrowing from one shark and repaying the other in one visit, in either order, adds the rollover's 35% of what was repaid. A loan forced by the fare on leaving counts.

## Departures from the money test
- **Waiting in port costs a day's wages per day.** The paper test had no waiting; free waiting would let the player sit until jobs return.
- **A customs inspection is a 1-in-6 chance per arrival** with such cargo, in place of the test's journey event deck.
- **The other journey events are not included** (raiders, Syndicate offer, scrubber, good meal): the slice plan lists only the recycler fault.

## Out
Upgrades, rumours, shortage runs, difficulty (slice plan). Heat faults (F7).

## Done when
1. In thousands of random games cash is never negative, the hold never over 16, morale and standing stay in range, and each game replays and reloads to the same bytes.
2. Market prices match the money simulator at standing -1, 0 and +1.
3. Each rule above has a test that fails when the rule is broken.

## Result (2026-12-13)
All three met. 3,000 random games ran to day 24: cash never negative, hold never overfull, morale and standing in range, every listed action accepted, all replayed to identical bytes. Prices match the simulator in all 180 cases. 40 rules were each broken in a copy and a check fails for all 40. Review found two faults the first run missed: a wound jumped the clock two days, and a forced second loan pushed back the old due date.

The save format is now version 3. Money balance was not retested (operator); the simulator's percentages do not describe the slice, which lacks upgrades, shortage runs and most events.
- **For F5:** a loan forced by the fare counts as refinancing, so the screen must show cash after the fare before the player repays a shark.
- `tools/money-sim/export_prices.py` rewrites the price fixture.
