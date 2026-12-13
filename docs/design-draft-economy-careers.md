# Jobs, careers and trade (draft)

**Librarian type:** plan
**Status:** DRAFT, 2026-12-13. Nothing here is playtested. Builds on `Test Depth  Economy, Jobs and Money (v0.2).md` ("doc 03", left intact) and `design-findings-v0.3.md` §4. Where this differs from doc 03, this is the newer proposal.

## 1. Already decided
- Jobs are the main income; trade is a side income (plan Q7.1).
- Seven career tracks, Renown 0-5, board about 60% on-career, 25% adjacent, 15% wildcard (findings §4).
- Slice job types: cargo, rescue, smuggling, espionage. Command Mandate jobs are always offered.
- Money funds the ship and the story. A Reset wipes it.
- New with the 22-room ship: fuel pods.

## 2. What a rough simulation shows

A throwaway script (not in the repo) ran three automated players for 60 days, 300 runs each: jobs only, trade only, and both (a job with the spare hold filled by trade). Seven ports, ten goods, a crew of six, 1,500 cr to start. It used doc 03's price formula and reward formula with simplified jobs and failure odds that I made up. It left out repairs, parts, upgrades, tariffs, customs and events, so **read the shape, not the figures**.

| Setup (average profit per day) | Jobs | Trade | Both |
|---|---|---|---|
| Doc 03 as written (48-crate hold) | 700 | 996 | 1,579 |
| Small hold (16) | 700 | 763 | 1,374 |
| Hold 16, shallow markets (about 1,200 cr of each good per port), 10% buy/sell gap, 5% price slide | 700 | 71 | 909 |

What it says:
1. **Doc 03 as written makes trade better than jobs**, which contradicts decision 1.
2. **A smaller hold alone does not fix it.** Shallow markets and a buy/sell gap do: trade becomes a top-up of about 30%.
3. **The player gets rich fast** in every setup, far above doc 03's 20-35% margin target. Running costs are about 210 cr a day. Cutting job pay to meet the target made jobs-only players go broke often, because one failed job costs so much early on.
4. **One good dominates** in the first two setups (technology, about half of all picks).
5. In the third setup, jobs-only players still went into debt at some point in 16% of runs.

**Not found:** any set of numbers that met every test at once. Balance is open. The third setup is my starting point for a paper test.

## 3. Proposal

### 3.1 One voyage
1. **In port:** read the job board, the market and the news; buy fuel; pick one job (more at higher Renown) and fill the spare hold.
2. **Under way:** dive, manage heat, talk to crew, deal with one event.
3. **On site:** the job's decision moment (3.3).
4. **Back:** pay, reputation, Renown, consequences, and what the news now says.

### 3.2 Trade rules
16-crate hold plus a small hidden void; markets are shallow; a buy/sell gap; prices shown with a trend arrow and last-seen price. A good tip or a world event is what makes a trade run worth it.

### 3.3 Every career needs its own moment
Without this, seven tracks are one delivery job with seven labels. **About half of jobs carry a decision** (operator: "maybe half", to be tested). The rest are routine: accept, travel, get paid, with a chance of a complication on the way. Routine jobs pay less and barely move standing. Mandate jobs and job arcs always carry a decision.

| Track | The moment on site | What can go wrong | Crew who matters |
|---|---|---|---|
| Trader | Haggle or wait a day for the price | Glut, rival buys first | Cook/Quartermaster |
| Courier | The deadline: hot, fast lane or cool, slow lane | Late; seal broken | Navigator |
| Transporter | Who to take aboard, and what they will see (Exposure) | Plant; passenger talks | Medic |
| Smuggler | The customs inspection: hide, bluff, bribe | Seizure, fine, blacklisting | Security |
| Explorer | How far into the wreck or relic before heat or hull says stop | Injury; rival crew | Engineer |
| Spy/Hacker | Stay under and listen longer for better data | Detection; heat | Signals, later the Ship Mind |
| Mercenary/Assassin | Snare and board: who goes, what force | Witnesses; crew refuse | Mercenary |

The first slice needs four of these moments: cargo (courier), rescue (transporter), smuggling, espionage (spy).

### 3.4 Money going out
Crew wages and rations daily (the mercenary and any replacement add to it), fuel, gas, mooring, repairs, parts, upgrades, bribes, information. **Fuel:** shown to the player and paid for; a long hot lane burns more. Running out of money means borrowing (3.7).

### 3.5 Careers over time
Renown raises pay, secrecy and risk, and unlocks patrons and branch offers. Crew skills grow with use. This takes hours to show, so it is tested by simulation and by one short mid-game paper scenario, not a single session.

### 3.6 Standing: choices shape what is offered later
Findings already track reputation per nation bloc. Add **standing with trade and work factions** (for example an Agriculture Guild, a Miners' Union, the free-port brokers, the Syndicates, the Cold Choir). A decision moves standing with one or more of them.

| Standing | Jobs from that faction | Trade in its goods |
|---|---|---|
| Good | More of them, better pay, arcs open | Better prices, tips |
| Neutral | Normal | Normal |
| Poor | Fewer, poorly paid | Worse buy and sell prices |
| Hostile | None; may work against you | Refused at its markets, or through a middleman at a cut |

Example (operator): upset the Agriculture Guild and there are fewer farm jobs and less profit on farm goods afterwards. Rules to keep it fair: the job brief or a crew member **warns who will be offended**; standing can be repaired by work or payment, slowly; no single choice jumps from good to hostile unless it is flagged as grave.

### 3.7 Debt and loan sharks
- When money runs short, loan sharks lend. Repayments are due on fixed days with heavy interest, so a debt is hard to carry.
- A missed payment raises the debt and brings pressure: collectors at port, seized cargo, a demanded favour.
- **The more sharks you owe, the higher the chance of an assassination attempt.** Attempts happen where people can reach you: in port, on site, or through someone brought aboard. Ship shields still make gun battles irrelevant.
- Paying a shark off ends that risk. A Reset clears all debt, as it clears everything.

### 3.8 Ship systems, comforts and morale
A failed system or a missing comfort lowers morale. Low morale means worse work and more accidents, and accidents cost money.

| Trigger | Immediate effect | Then |
|---|---|---|
| Water recycler stops | Washing and drinking rationed; morale falls | Illness if left |
| Life support scrubbers foul | Tiredness, mistakes | Forced port call |
| Shield fault | Snare and boarding unsafe; hunters more dangerous | Jobs refused |
| No luxuries or decent food bought | Morale drifts down | Poor work, more accidents |

**A spiral needs a floor.** Broke, unhappy and breaking down must be recoverable: a shark will always lend once more, a cheap patch repair is always possible (and fails again sooner), and some low-risk job is always on the board. The paper test and the simulator must try to drive a player into the spiral and get out.

### 3.9 Getting comfortable: upgrades
Good or lucky players may become comfortable and spend on upgrades (operator).

| Upgrade | Effect |
|---|---|
| In-system engines | Faster flight between places in a system, so more done per day |
| Workshop and tools | Crew can fix shield and system faults themselves |
| Recycler, life support, shields | Fewer failures |
| Crew comforts (Rec Room, galley, hygiene) | Morale holds up longer |

## 4. Paper test (not yet built)
- 6 ports, 10 goods, 4 job types plus one Mandate job, about 20 game days, 45-60 minutes, Claude as facilitator.
- The facilitator prints a ledger every turn: day, credits, fuel, heat, hold, active job, Renown.
- All events, inspections and prices come from tables; nothing is improvised.
- Includes two factions' standing, one loan shark, one system failure and one upgrade to buy.
- **It tests** whether choosing between a job, a trade and a risk is fun under deadline and heat. **It does not test** balance over hours.
- **Left out on purpose:** canary traps and spy leaks through job records (doc 03 §7), and Exposure beyond one rescue job.

## 5. Answered (operator, 2026-12-13)

| # | Question | Answer |
|---|---|---|
| E1 | Jobs main, trade tops up? | Yes |
| E2 | Small hold (about 16)? | Yes, to limit profits |
| E3 | A decision on site for every job? | Decisions, but for about half; choices change faction standing (3.6) |
| E4 | Money runs out? | Debt to loan sharks, hard to carry; many sharks means more assassination attempts (3.7) |
| E5 | Tight or comfortable? | Good or lucky players get comfortable and spend on upgrades; system failures and missing comforts hit morale (3.8, 3.9) |

## 6. To test, not yet decided
Which factions there are; interest rates and due dates; assassination odds; failure rates; how fast morale falls and recovers; whether "half" is the right share of decision jobs. The simulation in section 2 predates 3.6-3.9 and includes none of them.
