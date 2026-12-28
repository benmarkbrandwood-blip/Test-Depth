# Jobs, careers and trade (draft)

**Audit 2026-12-29:** still the design draft; its simulated figures in section 2 are history. As built: 206 jobs of 16 kinds (cargo 134), wages 95 cr a day, some offers come hurried, slack, harder, easier or generous (`rules.json` "job_turns"), and there are ordered prizes and jobs between systems (G61). Measured with bots alive at day 120, the average of ten styles is Easy 79%, Normal 54%, Hard 32%; trade and plain jobs come to 80, 55 and 31 (`audit-balance-2026-12-28.md`). That measures survival, not profit, so it doesn't settle section 2's question of trade against jobs.

**Audit 2026-12-27:** the design here stands. The jobs file now holds 194 jobs of 16 kinds (cargo 131, smuggling 10, hunt 5, relief, medical, passage and courier 5 each, and others), so section 3.3's wish for a moment for every career is met by data, not by this draft. Up to three plain deliveries may now be held at once (`docs/plan-g55-more-than-one-job.md`).

**Audit 2026-12-24 (night):** Command's list is grouped by kind and the piracy line is now a letter of marque.

**Audit 2026-12-24 (evening):** Command's offer gains piracy and a freelance choice; any career is still open by buying its pod (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (later):** robbing merchants (boarding a disabled freighter, courier or liner) now pays by ship kind and counts as a deed against the lane's owner; raiders pay a bounty. A piracy career as such, and pirate-hunt bounty jobs, are still not built (`plan-g38-piracy.md`). The rest of this draft is as written.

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

**Faults block work (operator).** A player short of money whose ship needs repair cannot take some or all jobs, or carries on and risks serious morale trouble. That is when a player may *choose* a loan shark: borrowing is a tool to get back to work, not only a penalty for running out.

**A spiral needs a floor.** Broke, unhappy and breaking down must be recoverable: a shark will always lend once more, a cheap patch repair is always possible (and fails again sooner), and some low-risk job is always on the board. The paper test and the simulator must try to drive a player into the spiral and get out.

### 3.9 Getting comfortable: upgrades
Good or lucky players may become comfortable and spend on upgrades (operator).

| Upgrade | Effect |
|---|---|
| In-system engines | Faster flight between places in a system, so more done per day |
| Workshop and tools | Crew can fix shield and system faults themselves |
| Recycler, life support, shields | Fewer failures |
| Crew comforts (Rec Room, galley, hygiene) | Morale holds up longer |

## 4. Paper test (built: `playtest/trade/`)
6 ports, 10 goods, 18 jobs plus one Mandate, 24 days, about 45-60 minutes, Claude facilitating with a printed ledger. Includes standing with six trade factions and Command, two loan sharks, system failures and three upgrades. Fuel is a cost per day of travel; **heat is not tracked** in this test. Canary traps and Exposure are left out.
- **It tests** whether choosing between a job, a trade and a risk is fun, and whether debt and morale bite without trapping the player.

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

## 7. Ideas from money playtest 1 (operator, 2026-12-13; recorded, not yet designed)
Results: `playtest/RESULTS-trade-1.md`.

| Area | Idea |
|---|---|
| Information | Rumours: crew spend a day in station or city bars to learn of jobs and trade routes elsewhere. Costs money and risks being found (assassins, upset guilds) |
| Trade | Profitable runs the player can return to; more trade and smuggling jobs, at the war front with the home nation, at risk from both armies |
| Contraband | A risk meter that raises the odds of seizure and quarantine until a fine is paid, which may need a loan |
| Jobs | The board refills during play; some offers are tempting but upset key players |
| Pirates | They approach once the ship is known for espionage and blockade running; pirate strongholds as places to sell |
| War | A blockade against Haldmark appears after a point in the game |
| Ships | Take a ship by hand-to-hand boarding and sell it; standing suffers if caught (fits Snare plus boarding) |
| Favours | Now and then, ask an ambassador of a friendly faction for help in return for a risky job and more standing |
| Crew | Extreme cases are hospitalised; surgery may need a loan |
| Difficulty | Easy to hard, or separate settings for money, luck (die thresholds) and standing; crew experience counts; a saboteur still aboard means more repairs, deep dives, delays and exposure |
| Risk | Risk takers should get more luck or reward, or players will avoid all risk |
| Interface | In-game calculator and average prices |
| Length | Players spend weeks on games like this; aim for longevity |


## 8. Money rules, version 2 (2026-12-13; bot-tested, not played)
Supersedes 3.7 on refinancing and adds to 3.2. Numbers, method and limits: `playtest/trade/trade-balance.md`.

- **Difficulty** (operator: 70 / 50 / 30% should meet the goal): easy, medium and hard vary starting cash, wages, fuel, mooring, die luck and upgrade prices. Simulated result 69 / 52 / 32%.
- **Travel is cheaper** (operator): fuel, mooring and wages are all below version 1.
- **Jobs renew** (operator): a job returns after 8 days with slightly changed pay.
- **Rollover** (operator): a shark buys your debt at 35% more. It delays the assassin, compounds each time, and a single debt of 2,300 or more brings the assassin anyway.
- **Shortage runs:** six ports pay far above normal for one good each; learnt by visiting or by rumour.
- **Risk pays:** options needing a roll pay 30% more, and taking one gives +1 on the next.
- **Run 1 counts as a completed trade-loop test** (operator: the player reached the end).

## Status note (2026-12-23)
The one-voyage sketch in §3.1 predates cargo pods and lending. Built since: mandate jobs that lend a cargo pod and ask for it back (for example j35; `game/core/pods.gd`), and the full economy of `plan-g5-finances.md`, `plan-g21-life-ashore.md` and `plan-g23-lenders.md`. Read those for what the game does now.
