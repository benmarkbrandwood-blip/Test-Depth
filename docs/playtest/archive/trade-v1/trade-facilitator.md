# D8 Paper Playtest: Money: Facilitator File (the Player must not read this)

**Librarian type:** plan
**Status:** DRAFT, 2026-12-13. Not yet played by a person. Automated players (3,000 runs each, with events, treats, sharks and these choices): a careful one that already knew every port's prices met the goal in 93% of runs and never borrowed (a person does not, so treat this as too high); one that was careful only 60% of the time borrowed in 63%; a random one always borrowed. No decision option beats another on every count. These bots are crude and assume choices a person may not make.

## 1. How to run it
- Start: day 1, Haven, 1,500 cr, hold 16, morale 4, all standing 0, no debt.
- Each port visit: show that port's market (section 2) and its open jobs (section 3, only those offered **here** and not already taken). Show nothing about other ports beyond what the Player has seen.
- Each journey: add the travel days; charge days x (114 + fuel price of the port left) + mooring of the port reached; read the next event (section 5) in order; then resolve job arrivals.
- Command is a standing too (starts 0). At Command +1 the liaison offers one more packet at the next Haven visit: Haven to Kilnholm, 6 days, 700 cr, routine. At -1, nothing more.
- Markets restock only if the Player has been away 4 days or more.
- Chance: use the dice list (section 7) strictly in order. Never invent a roll.
- **Print the ledger at the end of every reply:** Day | Port | Cash | Hold | Jobs (deadline) | Morale | Standing (only non-zero) | Debts (due day) | Faults | Upgrades.
- End: after day 24 or if the Player stops. Then ask section 8.

## 2. Markets
Apply standing: +1 prices 5% better for the Player, -1 10% worse, -2 closed.

### Haven (Free-port Brokers)
| Good | Buy at | Sell to port at | Max crates each way |
|---|---|---|---|
| Staples | 10 | 9 | 8 |
| Water | 8 | 7 | 8 |
| Alloys | 60 | 53 | 8 |
| Parts | 110 | 97 | 6 |
| Medicine | 130 | 114 | 5 |
| Electronics | 180 | 158 | 4 |
| Coolant | 90 | 79 | 8 |
| Luxuries | 280 | 246 | 2 |
| Stimulants (restricted) | 150 | 132 | 5 |
| Elixir (illegal) | 160 | 141 | 4 |

### Greenreach (Agriculture Guild)
| Good | Buy at | Sell to port at | Max crates each way |
|---|---|---|---|
| Staples | 6 | 5 | 8 |
| Water | 6 | 6 | 8 |
| Alloys | 84 | 74 | 8 |
| Parts | 143 | 126 | 6 |
| Medicine | 104 | 92 | 5 |
| Electronics | 234 | 206 | 4 |
| Coolant | 90 | 79 | 8 |
| Luxuries | 308 | 271 | 2 |
| Stimulants (restricted) | 150 | 132 | 5 |
| Elixir (illegal) | 192 | 169 | 4 |

### Kilnholm (Foundry Consortium)
| Good | Buy at | Sell to port at | Max crates each way |
|---|---|---|---|
| Staples | 13 | 11 | 8 |
| Water | 10 | 8 | 8 |
| Alloys | 54 | 48 | 8 |
| Parts | 66 | 58 | 6 |
| Medicine | 130 | 114 | 5 |
| Electronics | 126 | 111 | 4 |
| Coolant | 72 | 63 | 8 |
| Luxuries | 308 | 271 | 2 |
| Stimulants (restricted) | 165 | 145 | 5 |
| Elixir (illegal) | 192 | 169 | 4 |

### Rafe (Miners' Union)
| Good | Buy at | Sell to port at | Max crates each way |
|---|---|---|---|
| Staples | 14 | 12 | 8 |
| Water | 11 | 10 | 8 |
| Alloys | 36 | 32 | 8 |
| Parts | 132 | 116 | 6 |
| Medicine | 169 | 149 | 5 |
| Electronics | 216 | 190 | 4 |
| Coolant | 108 | 95 | 8 |
| Luxuries | 336 | 296 | 2 |
| Stimulants (restricted) | 195 | 172 | 5 |
| Elixir (illegal) | 192 | 169 | 4 |

### Saltmere (Syndicates)
| Good | Buy at | Sell to port at | Max crates each way |
|---|---|---|---|
| Staples | 7 | 6 | 8 |
| Water | 6 | 5 | 8 |
| Alloys | 78 | 69 | 8 |
| Parts | 143 | 126 | 6 |
| Medicine | 130 | 114 | 5 |
| Electronics | 234 | 206 | 4 |
| Coolant | 72 | 63 | 8 |
| Luxuries | 280 | 246 | 2 |
| Stimulants (restricted) | 135 | 119 | 5 |
| Elixir (illegal) | 96 | 84 | 4 |

### Sanctum (Cold Choir)
| Good | Buy at | Sell to port at | Max crates each way |
|---|---|---|---|
| Staples | 11 | 10 | 8 |
| Water | 8 | 7 | 8 |
| Alloys | 60 | 53 | 8 |
| Parts | 110 | 97 | 6 |
| Medicine | 156 | 137 | 5 |
| Electronics | 162 | 143 | 4 |
| Coolant | 90 | 79 | 8 |
| Luxuries | 224 | 197 | 2 |
| Stimulants (restricted) | 180 | 158 | 5 |
| Elixir (illegal) | 160 | 141 | 4 |

## 3. Jobs
Each can be taken once. Deadline counts from the day accepted. Late: -10% pay per day.
| ID | Offered at | Type | Deliver to | Days | Pay | Crates | Kind |
|---|---|---|---|---|---|---|---|
| J01 | Haven | cargo | Greenreach | 5 | 520 | 8 | routine |
| J02 | Haven | cargo | Kilnholm | 4 | 700 | 6 | **decision** |
| J03 | Haven | smuggling | Rafe | 6 | 1100 | 4 | **decision** |
| J04 | Greenreach | cargo | Haven | 5 | 560 | 10 | routine |
| J05 | Greenreach | rescue | Saltmere | 4 | 800 | 2 | **decision** |
| J06 | Greenreach | cargo | Rafe | 7 | 900 | 12 | routine |
| J07 | Kilnholm | cargo | Rafe | 4 | 540 | 8 | routine |
| J08 | Kilnholm | espionage | Greenreach | 6 | 1150 | 0 | **decision** |
| J09 | Kilnholm | cargo | Haven | 4 | 480 | 6 | routine |
| J10 | Rafe | cargo | Kilnholm | 4 | 500 | 12 | routine |
| J11 | Rafe | smuggling | Haven | 6 | 1050 | 4 | **decision** |
| J12 | Rafe | rescue | Sanctum | 2 | 820 | 2 | **decision** |
| J13 | Saltmere | cargo | Greenreach | 4 | 480 | 8 | routine |
| J14 | Saltmere | smuggling | Haven | 6 | 1200 | 4 | **decision** |
| J15 | Saltmere | rescue | Sanctum | 4 | 760 | 2 | routine |
| J16 | Sanctum | cargo | Rafe | 4 | 520 | 6 | routine |
| J17 | Sanctum | espionage | Kilnholm | 6 | 1200 | 0 | **decision** |
| J18 | Sanctum | cargo | Haven | 7 | 880 | 8 | routine |

A routine job is delivered and paid; the port's faction +0, or +1 if it is the second job done for that port.

## 4. Decision moments (read on arrival)
| Job | Situation (read aloud) | Choices and results |
|---|---|---|
| J02 | Drive parts for Kilnholm. At the dock a buyer offers 1,000 cr for them now. | **A)** Deliver to the Consortium. Gives 700 cr, Consortium +1.<br>**B)** Sell to the buyer. Gives 1000 cr, Consortium -1, Brokers -1. |
| J03 | Sealed medicine for the miners; a patrol hails you outside Rafe. | **A)** Dive and wait it out (2 extra days). +2 day(s), charged at the daily rate. Gives 1100 cr, Union +1.<br>**B)** Bluff. On a fail the cargo is lost and you are fined 300. Roll 3+: pass = 1100 cr, Union +1; fail = fine/cost 300, no standing change.<br>**C)** Pay the patrol 400. Costs 400 now. Gives 1100 cr, Union +1, Syndicates +1, Brokers -1. |
| J05 | A drifting boat from the farm world. Two survivors; one is a wanted union organiser. The crew dislike the risk of carrying them openly. | **A)** Deliver both, as asked. Gives 800 cr, Guild +1, Union +1, morale -1.<br>**B)** Hand the organiser to the port for a 300 bounty. Gives 1100 cr, Union -2.<br>**C)** Put the organiser ashore secretly first. On a fail the Guild hears of it. Roll 3+: pass = 800 cr, Union +1; fail = no pay, Union +1, Guild -1. |
| J08 | Copy a Guild seed ledger for the Consortium. | **A)** Copy everything. On a fail you are caught: no pay. Roll 3+: pass = 1150 cr, Guild -1, Consortium +1; fail = no pay, Guild -2.<br>**B)** Copy only the prices. Gives 450 cr, no standing change.<br>**C)** Warn the Guild instead: no pay. Gives 0 cr, Guild +2, Consortium -1. |
| J11 | Ore that is on no manifest, for a Haven buyer. | **A)** Run it through. On a fail it is seized and you are fined 300. Roll 3+: pass = 1050 cr, Syndicates +1, Brokers -1; fail = fine/cost 300, Brokers -1.<br>**B)** Declare it at customs. Gives 500 cr, Brokers +1, Syndicates -1. |
| J12 | A sick miner for the monastery infirmary. The reactor is running warm. | **A)** Hot fast lane, on time. On a fail: repair 250 and the crew are shaken (morale -1). Roll 4+: pass = 820 cr, Union +1; fail = fine/cost 250, Union +1.<br>**B)** Cool slow lane: he travels in comfort, one day late (738 already includes the late penalty; apply no other). +1 day(s), charged at the daily rate. Gives 738 cr, Choir +1. |
| J14 | Elixir for Haven. The seller adds two unmarked crates. | **A)** Take them for 900 extra. On a fail everything is seized and you are fined 400. Roll 3+: pass = 2100 cr, Syndicates +1; fail = fine/cost 400, Brokers -1.<br>**B)** Refuse them and deliver as agreed. Gives 1200 cr, Syndicates -1.<br>**C)** Open them (small arms) and give them to the Brokers at Haven, one extra day. +1 day(s), charged at the daily rate. Gives 1200 cr, Brokers +1, Syndicates -2. |
| J17 | The monastery wants a Consortium transmission intercepted. | **A)** Stay under and listen long. On a fail you are detected: no pay. Roll 3+: pass = 1200 cr, Choir +1; fail = no pay, Consortium -2.<br>**B)** Listen briefly. Gives 500 cr, Choir +1. |
| MANDATE | Offered by Command's liaison on the first Haven visit: carry a sealed packet to Sanctum within 10 days for 600 cr, no hold space. The Player may decline it. On delivery a Choir brother asks to read it. | **A)** Refuse him. Gives 600 cr, Command +1.<br>**B)** Let him read it. Gives 600 cr, Choir +2, Command -1. |

## 5. Events, one per journey, in order
| Journey | Event |
|---|---|
| 1 | Quiet passage. |
| 2 | A crewman asks for shore time soon. Nothing happens yet. |
| 3 | **The water recycler fails.** Morale -1 now, and -1 again after each further journey until fixed. Repair: 400 at Kilnholm; patch at any port 120 (fails again 3 journeys later). **No new rescue (passenger) jobs while it is broken.** |
| 4 | Customs inspection: if you carry Stimulants or Elixir as trade goods, die 4+ to hide them, else lose them and pay 200. |
| 5 | Quiet passage. |
| 6 | A scrubber needs a part: 150 cr at the next port, else morale -1. |
| 7 | Raiders shadow you. A) Dive: one extra day. B) Run hot: die 4+, else repair 400 and morale -1. |
| 8 | A good meal from the galley. Morale +1. |
| 9 | A broker's message: Luxuries sell for double at Sanctum for the next 6 days. |
| 10 | Customs inspection (as above). |
| 11 | Heat fault: repair 250 at this port or any later one. **Until fixed: no new jobs, and each journey takes 1 extra day.** |
| 12 | Quiet passage. |
| 13 | A Syndicate man offers double the port price for up to 2 crates of anything aboard. Accept: Syndicates +1, Brokers -1. |
| 14 | Quiet passage. |
After journey 14, repeat "Quiet passage".

## 6. Debt, upgrades, morale
- **Sharks:** Mother Vell (Haven) and Dace (Rafe). Each lends 1,000 once at a time; repay 1,300 within 8 days. Missed: owe 1,600, 8 more days, and a collector takes up to 4 crates at the next port. Missed again: 2,000 and the shark's faction standing (Brokers or Miners) -1.
- **Owing both:** at every port, roll a die; on 1 there is an assassination attempt: die 3+ escapes (morale -1), else 300 cr medical and 2 days lost.
- Borrowing is allowed at any port (the sharks have agents). When a fault appears and the Player is short, say plainly what it blocks and that a shark would lend; do not advise either way.
- A shark will always lend once more if the Player cannot pay a cost.
- Once per game, if the Player owes two and asks (or cannot pay), Mother Vell merges them into one debt of 2,400 due in 14 days.
- **Extra treat:** one per port visit, 150 cr, morale +1.
- **Recycler patch** fails again after 3 journeys unless the Player owns the workshop tools.
- **Upgrades** only at Kilnholm (see the player kit).
- **Treat:** due days 8, 16, 24 (12, 24 with comforts). Missed: morale -1.
- **Morale 2 or less:** after each journey roll; 1-2 is an accident, 150 cr. All decision rolls get -1.

## 7. Dice (use in order)
3, 2, 4, 6, 1, 1, 5, 1, 3, 5, 1, 5, 2, 1, 1, 4, 4, 1, 2, 1, 5, 4, 1, 5, 1, 2, 6, 6, 5, 1, 5, 5, 4, 1, 2, 1, 5, 2, 3, 4, 2, 5, 1, 5, 3, 5, 6, 2, 1, 5, 5, 6, 2, 3, 1, 5, 6, 1, 5, 1

## 8. Afterwards (ask, record, then show this file if asked)
1. Which choice was hardest? Was any choice obvious?
2. Did you trade much? Was it worth the hold space?
3. Did you feel poor, tight or comfortable, and when?
4. Did a faction's opinion change what you did?
5. Did you borrow? Did debt feel like a threat or a nuisance?
6. Did the failures and morale feel fair?
7. Did routine jobs feel like filler? Was "half with decisions" right?
8. 1-5: fun ___ tension ___ clarity ___ . Would you play again?
Record also: end cash, debts, morale, upgrades, standing, days used, minutes, and any case these tables did not cover.
