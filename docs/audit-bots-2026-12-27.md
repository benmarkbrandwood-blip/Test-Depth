# Bot audit, 2026-12-27: careers, careless play, and the three settings

**Librarian type:** audit

Written overnight for the operator's morning read. Source: `game/tests/bot.gd` (new options `repay=1` and `nocareer=1`), about 1,500 games. Every game starts **after the spy case is solved** (chapter 1 closed, the whole map open, Command's career offer waiting), plays up to 120 days on Normal unless stated, and is the same 40 seeds (4000 to 4039) for every row. "Cash" is the purse at day 120 (median); "worth" is cash plus goods, minus debts. The bots are plain players: they only use what the game offers, they do not read the spy, and they have **no sense of danger** (see "What the bots cannot tell us").

## 1. How games end

In these runs there is no story pressure (the spy is already caught), so most games simply reach day 120 alive. The other ways a game ends:

| Ending | What causes it | Where it comes from |
|---|---|---|
| **killed** | A loan shark's collectors. A debt to Vell or Dace that is late brings them to the Captain at every port they dock at. The first two meetings are beatings and money taken; from the third, a meeting can end in a knife, and a lost beating can be fatal (`shark_hunt` in `rules.json`: two warnings) | `core/collectors.gd` |
| **fell** | The Captain is killed in a fight (a blade fight in a bar, a boarding or a raid) | `core/losses.gd` |
| **impounded** | The bank's date passes with the loan unpaid: the day after, it takes the ship | `core/money.gd` |
| (alive at day 120) | the game goes on | |

**So yes: many of these characters were killed for non-payment.** All 53 "killed" in the six career rows and all 37 in the four free rows are lender deaths. The bank never kills; it takes the ship. In every "killed" game the Captain owed both sharks, late, between about 7,000 and 45,000 cr, while holding 100 to 12,000 cr (examples: seed 4005 died on day 112 holding 9,585 cr and owing 25,010 + 39,440; seed 4000 on day 81 with 2,166 against 7,110 + 2,550). A shark loan is 1,000 cr taken, 1,300 owed in 8 days; once late it grows by about a quarter every 8 days with nothing to stop it.

**Where the debt comes from:** when a cost cannot be met under way, at a station or in a scene, the game itself borrows from the first shark ("cash never stays below zero there", `core/money.gd`). In port the player is asked who to borrow from or what to sell (the SHORT page), but the bots never use that page. Borrowing happened in 33 of 40 botanist games and 39 of 40 pod games, but only 0 of 40 jobber games.

## 2. Results by kind of player (Normal)

| Player | Cash day 120 (median, spread p10 to p90) | Worth day 120 | Killed | Other ends | In debt at the end |
|---|---|---|---|---|---|
| **Jobber, no career** (takes the best-paid job, delivers) | 14,543 (13,889 to 15,509) | 14,543 | 0 | 0 | 0 |
| **Trader, no career** | 13,089 (2,658 to 14,133) | 13,199 | 6 | 0 | 6 |
| Kidnapping career | 14,180 (488 to 48,151) | 20,084 | 6 | 2 fell | 12 |
| Killing for hire | 8,845 (207 to 43,784) | 14,457 | 8 | 0 | 16 |
| Tracking | 6,673 (378 to 18,253) | 8,167 | 2 | 2 impounded | 12 |
| Bounty hunting | 5,730 (221 to 37,632) | 6,008 | 4 | 2 fell | 16 |
| Relic hunting | 5,980 (682 to 14,361) | 8,713 | 11 | 4 impounded | 19 |
| **Botanist** | 3,955 (251 to 18,637) | 11,478 | **22** | 0 | 29 |
| **"Pod" style, no career** (carries Command's 22-crate job, then idles) | 834 (301 to 1,420) | -18,940 | **24** | 0 | 39 |
| **Random actions, no career** ("does whatever it wants") | 709 (141 to 2,010) | **-331,262** | 7 | 11 fell | 40 |

- **Careers pay well but are risky; the plain jobber is safe and dull.** The kidnapper and killer-for-hire have the best medians and the widest spreads (top tenth over 40,000). The jobber never borrows and never dies.
- **The botanist is the dangerous career**: over half end at the lenders. Its worth at day 120 is level with a jobber's (about 11,500 to 15,400 against 14,500), but it spends days 30 to 90 under water (worth -1,750, -7,700, -10,300), borrowing to live while the first plants sell. The garden worlds are in Terrace and the sharks are paid only in Grenzstern, so the debt grows out of reach. The earlier run of 2026-12-27 recorded in `docs/plan-g19-botanicals.md` agrees.
- **Careless play is ruinous in every setting**: the random bot borrows, never repays, and ends with debts in the hundreds of thousands; 18 of 40 are dead (killed or fell) by day 120. Nothing the difficulty setting changes saves it (section 3).
- **Repaying made almost no difference.** The `repay=1` bot goes to a lender whenever its purse covers a debt and 200 cr more, ignoring jobs. Results were unchanged for six of seven styles (relic: the same 37 of 38 repaid either way and it still lost 12). The bot's debts are already too large by the time it has the cash. What would help is not borrowing at all, or paying inside the first 8 days.

## 3. The three settings (Normal / Easy / Hard)

Median cash at day 120 and games ended by the lenders, 40 games each:

| Player | Easy | Normal | Hard |
|---|---|---|---|
| Jobber | 17,452, 0 killed | 14,543, 0 | 7,307, 0 |
| Trader | 16,692, 0 | 13,089, 6 | 1,442, **24** |
| Botanist (repaying bot) | 18,157, 5 | 2,683, 27 | 2,423, **30** |
| Random | 719, 8 killed + 7 fell | 709, 7 + 11 | 589, 9 + 11 |

- **Easy** rescues the careful trader and the botanist (killed 24 down to 5). It does nothing for random play.
- **Hard** is no harder for the jobber than a halving of income, but it **makes the trader a coin toss for survival** (24 of 40 killed) and finishes the botanist (30 of 40). It is a trading and botany setting for players who already avoid debt.

## 4. Recommendations (not made; they are the operator's call)

**By what the player is likely to do:**

| Likely behaviour | Setting | Why |
|---|---|---|
| New to the game, or explores widely, or "does whatever" | **Easy** | Careless play is ruinous everywhere; Easy at least gives the careful half of them a safe path |
| Takes jobs, delivers, avoids debt | **Normal** (Hard if they want a squeeze) | Nobody died; Hard halves the pay but costs no lives |
| Trades goods | **Normal**; Hard only for those who know the price board | On Hard the trader is dead in 60 per cent of games |
| Botany or relic hunting | **Easy first**, Normal after one clean run | The two careers that start poor and borrow; 55 and 27 per cent are killed on Normal (relic also loses 10 per cent of ships to the bank) |
| Kidnapping or killing for hire | **Normal** | Best earnings, moderate deaths (15 to 20 per cent) |

**Changes worth considering** (each fixes a cause, not a symptom; none is built):
1. **Put a ceiling on a shark debt** (say twice the sum borrowed, then it stops growing and the collectors stop escalating). It is the one change that makes careless play survivable and removes the 100,000-cr debts. Without it the lenders' arithmetic is the real difficulty setting.
2. **Make the game offer the bank, not a shark, when it must borrow for the player** (under way, at a station or in a scene). The bank is dearer in days but never kills.
3. **Let the sharks be paid anywhere after the first late meeting**, or put a lender's agent in Terrace, so a botanist is not punished for distance. This partly reverses a G2 decision.
4. **Warn on arrival** when a debt is within two days of falling due, and make the third meeting say plainly that it may be the last.
5. **Offer Easy at the start when the player picks botany or relics**, with one line why.

## 5. What the bots cannot tell us

- They never see the SHORT page, so "refused: the cost is not covered" (about 50 per batch) is the bot trying to wait while short; a player there is asked to sell or borrow. It is not a game fault.
- The random bot's "no time passes" notes are 200 fight moves in a row (a fight spends no days); a bot artefact.
- They do not read prices or people: real players will do better than the trader and the pod bots, worse than none.
- 40 games per row is enough to see a 20 per cent gap, not a 5 per cent one. All games are sandbox: the spy never runs, so no accusation, Waking or Moon story is tested here (the plot bot covers part of chapters 4 to 5).

## 6. Faults found and fixed during the audit

- **A save refused after a hunt that was not a following job** (seed 4038, tracker): `Tracking.heard` wrote a stub `{"heard": 1}` into an empty trace, and the save loader called it damaged. Fixed with a guard and a test (`test_area_warship`).
- The bot now records, for every death, the day, cash and debts (`end:killed ...` examples in its output).

## 7. How to repeat

```
godot --headless --path game -s tests/bot.gd -- style=botanist repay=1 preset=hard from=4000 count=40 days=120
godot --headless --path game -s tests/bot.gd -- style=random nocareer=1 from=4000 count=40 days=120
```
Styles: random, trader, jobber, pod, bounty, botanist, tracker, kidnapper, assassin, relic. Raw logs from this run were in the session scratch folder (not kept); the figures above are the full record.
