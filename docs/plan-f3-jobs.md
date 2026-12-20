# F3: ports, travel, jobs, decisions, standing

**Audit 2026-12-20:** built and merged; the status line below is as first written.

**Librarian type:** plan
**Status:** building, 2026-12-13. Branch `slice/f3-jobs`.

## Goal
The player's working life, without screens: take a job, travel, decide on arrival, be paid, and have factions remember.

## In
- Actions: `accept` a job, `travel`, `decide` on arrival, `wait`. The game lists which are legal at any moment.
- Travel takes days and costs wages, fuel and docking.
- Journeys pass watch by watch: under way the only move is waiting (investigating arrived in F5), so the spy case unfolds aboard. A chosen delay is waited the same way.
- One job at a time. Late delivery pays 10% less a day. Jobs return 8 days after being taken, pay up or down 10%.
- Five jobs carry a choice, some needing a die roll. A roll taken within 5 days of the last one gets +1 (never more); low morale gives -1.
- Every job's pay, chosen options included, follows standing and the 10% change on renewal. Fines and costs do not.
- Standing per faction, -2 to +2: below zero its ordinary jobs pay 20% less, at -2 its ports offer and receive none. Every second ordinary job delivered for a port earns +1.
- Save version 2.

## Out
Trade, market prices, loan sharks, morale upkeep, the ship fault (F4). Screens (F5).

Loans arrived in F4; cash no longer goes below zero.

## Done when
1. Replaying a game's actions gives byte-identical state, and so does saving part-way.
2. In thousands of random games every listed action works.
3. Travel charges match the money simulator for all 30 routes.

## Stages
Stages 1-3 are the tests on the branch; 4 is the branch; 5 is the merge after review.

## Result (2026-12-13)
All three met. 3,000 random games ran to day 24 using only listed actions: none refused, all replayed to identical bytes. Travel charges match the simulator on 30 routes. 25 rules were each broken in a copy; the tests catch all 25 (one, job morale, only after a test was added).

Waiting is always legal, so "never stuck" means nothing until money or time can end a game (F4, F6).

Notes:
- "Every second delivery" counts by the port that **offered** the job, as in the money test.
- **Operator, 2026-12-13:** replaced the money test's lasting +1 (one point in six was too much to keep) with the 5-day boost, and asked for choice jobs' pay to vary like the rest. The money test did neither; its balance figures no longer describe these two rules.
- The spy case has its own random label, so no game stream repeats its rolls. The kept case for game 2026 was re-recorded.
- Version 1 saves are no longer read (nothing has been released).
- Story text quotes no amount that varies. The data is now edited by hand: rerunning `tools/money-sim/export_f1.py` would undo this and drop the newer rules.
