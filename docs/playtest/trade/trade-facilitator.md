# D8 money playtest, version 2: Facilitator File (the Player must not read this)

**Librarian type:** plan
**Status:** DRAFT, 2026-12-13. Bot-tested (`trade-balance.md`), not yet played.

## 1. How to run it
- Ask for Easy, Medium or Hard and use that column of the player kit's settings. Start: day 1, Haven, hold 16, morale 4, all standing 0, no debt.
- **Every die roll:** take the next number from the dice list (section 7), add the difficulty's luck, subtract 1 if morale is 2 or less, add 1 if the Player has the risk bonus and this is a job-option roll. Never invent a roll.
- **Arrival, in order:** (1) journey costs; (2) the event (section 5) if not already resolved; (3) job result; (4) treat due dates passed; (5) accident roll if morale 2 or less (1-2: 150 cr); (6) overdue debts; (7) assassin roll if owing both sharks or 2,300 or more: a final result of 1 or less is an attempt, then roll: 3+ escape (morale -1), else 300 cr and 2 days.
- **At the port:** show this port's market, then **known prices elsewhere** (only visited ports and rumoured shortages), then the job board. Before any purchase, show: cost, cash left, next journey cost, cash after.
- **Ledger at the end of every reply:** Day | Port | Cash | Hold (with price paid) | Job (deadline) | Morale | Standing | Debts (due day) | Faults | Upgrades | Risk bonus.
- **End:** once day 25 or later is reached, finish that journey, let the Player sell and repay, then ask section 8.

## 2. Markets
Standing above 0: Player buys 5% cheaper and sells 5% dearer. Below 0: buys 10% dearer, sells 10% cheaper. Round half up. -2: closed. Max crates is per visit for selling; a good bought here restocks after 4 days. A shortage sale can be repeated 6 days after the last one.

### Haven (Brokers)
| Good | Buy at | Port pays | Max crates |
|---|---|---|---|
| Staples | 10 | 9 | 8 |
| Water | 8 | 7 | 8 |
| Alloys | 60 | 53 | 8 |
| Parts | 110 | 97 | 6 |
| Medicine | 130 | 114 | 5 |
| Electronics | 180 | 158 | 4 |
| Coolant | none for sale | **160** (shortage) | 8 |
| Luxuries | 280 | 246 | 2 |
| Stimulants (restricted) | 150 | 132 | 5 |
| Elixir (illegal) | 160 | 141 | 4 |

### Greenreach (Guild)
| Good | Buy at | Port pays | Max crates |
|---|---|---|---|
| Staples | 6 | 5 | 8 |
| Water | 6 | 6 | 8 |
| Alloys | 84 | 74 | 8 |
| Parts | 143 | 126 | 6 |
| Medicine | 104 | 92 | 5 |
| Electronics | 234 | 206 | 4 |
| Coolant | 90 | 79 | 8 |
| Luxuries | none for sale | **440** (shortage) | 2 |
| Stimulants (restricted) | 150 | 132 | 5 |
| Elixir (illegal) | 192 | 169 | 4 |

### Kilnholm (Consortium)
| Good | Buy at | Port pays | Max crates |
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

### Rafe (Union)
| Good | Buy at | Port pays | Max crates |
|---|---|---|---|
| Staples | 14 | 12 | 8 |
| Water | 11 | 10 | 8 |
| Alloys | 36 | 32 | 8 |
| Parts | 132 | 116 | 6 |
| Medicine | none for sale | **220** (shortage) | 5 |
| Electronics | 216 | 190 | 4 |
| Coolant | 108 | 95 | 8 |
| Luxuries | 336 | 296 | 2 |
| Stimulants (restricted) | 195 | 172 | 5 |
| Elixir (illegal) | none for sale | **320** (shortage) | 4 |

### Saltmere (Syndicates)
| Good | Buy at | Port pays | Max crates |
|---|---|---|---|
| Staples | 7 | 6 | 8 |
| Water | 6 | 5 | 8 |
| Alloys | 78 | 69 | 8 |
| Parts | none for sale | **175** (shortage) | 6 |
| Medicine | 130 | 114 | 5 |
| Electronics | 234 | 206 | 4 |
| Coolant | 72 | 63 | 8 |
| Luxuries | 280 | 246 | 2 |
| Stimulants (restricted) | 135 | 119 | 5 |
| Elixir (illegal) | 96 | 84 | 4 |

### Sanctum (Choir)
| Good | Buy at | Port pays | Max crates |
|---|---|---|---|
| Staples | 11 | 10 | 8 |
| Water | 8 | 7 | 8 |
| Alloys | none for sale | **115** (shortage) | 8 |
| Parts | 110 | 97 | 6 |
| Medicine | 156 | 137 | 5 |
| Electronics | 162 | 143 | 4 |
| Coolant | 90 | 79 | 8 |
| Luxuries | 224 | 197 | 2 |
| Stimulants (restricted) | 180 | 158 | 5 |
| Elixir (illegal) | 160 | 141 | 4 |

## 3. Jobs
Show only those offered **here**. One job at a time, hold space permitting. A taken job returns 8 days later; then roll: 1-2 pay -10%, 3-4 unchanged, 5-6 pay +10% (of the listed pay, rounded to 10). Late: -10% a day. Standing below 0 with the offering port: -20% pay. Every second routine job completed for a port (by where it was offered): +1 there.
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

**Command packet** (MANDATE below) is extra: it needs no hold space and does not count as the one job. At Command +1, offer one further packet at the next Haven visit: Haven to Kilnholm, 6 days, 700, routine.

## 4. Decisions (read on arrival)
Choice delays carry no late penalty. Any option with a roll gives the Player the risk bonus (+1) for the *next* one. Name who will mind before the Player chooses.
| Job | Situation | Choices and results |
|---|---|---|
| J02 | Drive parts for Kilnholm. At the dock a buyer offers 1,000 cr for them now. | **A)** Deliver to the Consortium. 700 cr, Consortium +1.<br>**B)** Sell to the buyer. 1000 cr, Consortium -1, Brokers -1. |
| J03 | Sealed medicine for the miners; a patrol hails you outside Rafe. | **A)** Dive and wait it out (2 extra days). Adds 2 day(s), charged at wages plus fuel. 1100 cr, Union +1.<br>**B)** Bluff. On a fail the cargo is lost and you are fined 300. Roll 3+. Pass: 1430 cr, Union +1. Fail: pay 300, no standing change.<br>**C)** Pay the patrol 400. Costs 400 now. 1100 cr, Union +1, Syndicates +1, Brokers -1. |
| J05 | A drifting boat from the farm world. Two survivors; one is a wanted union organiser. The crew dislike the risk of carrying them openly. | **A)** Deliver both, as asked. 800 cr, Guild +1, Union +1, morale -1.<br>**B)** Hand the organiser to the port for a 300 bounty. 1100 cr, Union -1.<br>**C)** Put the organiser ashore secretly first. On a fail the Guild hears of it. Roll 3+. Pass: 1040 cr, Union +1. Fail: still paid 1040 cr, Union +1, Guild -1. |
| J08 | Copy a Guild seed ledger for the Consortium. | **A)** Copy everything. On a fail you are caught: no pay. Roll 3+. Pass: 1500 cr, Guild -1, Consortium +1. Fail: no pay, Guild -1.<br>**B)** Copy only the prices. 450 cr, no standing change.<br>**C)** Warn the Guild instead: no pay. 0 cr, Guild +2, Consortium -1. |
| J11 | Ore that is on no manifest, for a Haven buyer. | **A)** Run it through. On a fail it is seized and you are fined 300. Roll 3+. Pass: 1500 cr, Syndicates +1, Brokers -1. Fail: pay 300, Brokers -1.<br>**B)** Declare it at customs. 500 cr, Brokers +1, Syndicates -1. |
| J12 | A sick miner for the monastery infirmary. The reactor is running warm. | **A)** Hot fast lane, on time. A hard run on a warm reactor. Roll 4+. Pass: 1070 cr, Union +1. Fail: still paid 1070 cr, less 250 repairs, morale -1, Union +1.<br>**B)** Cool slow lane: he travels in comfort, one day late (738 already includes the late penalty; apply no other). Adds 1 day(s), charged at wages plus fuel. 738 cr, Choir +1. |
| J14 | Elixir for Haven. The seller adds two unmarked crates. | **A)** Take them for extra pay. On a fail everything is seized and you are fined 400. Roll 3+. Pass: 2600 cr, Syndicates +1. Fail: pay 400, Brokers -1.<br>**B)** Refuse them and deliver as agreed. 1200 cr, Syndicates -1.<br>**C)** Open them (small arms) and give them to the Brokers at Haven, one extra day. Adds 1 day(s), charged at wages plus fuel. 1200 cr, Brokers +1, Syndicates -1. |
| J17 | The monastery wants a Consortium transmission intercepted. | **A)** Stay under and listen long. On a fail you are detected: no pay. Roll 3+. Pass: 1560 cr, Choir +1. Fail: no pay, Consortium -1.<br>**B)** Listen briefly. 500 cr, Choir +1. |
| MANDATE | Offered by Command's liaison on the first Haven visit: carry a sealed packet to Sanctum within 10 days for 600 cr, no hold space. The Player may decline it. On delivery a Choir brother asks to read it. | **A)** Refuse him. 600 cr, Command +1.<br>**B)** Let him read it. 600 cr, Choir +2, Command -1. |

## 5. Events, one per journey, in this order; start again after 14
| Journey | Event |
|---|---|
| 1 | **The water recycler fails.** Morale -1 now, and -1 again after each further journey until fixed. Repair: 400 at Kilnholm; patch at any port 120 (fails again 3 journeys later). **No new rescue (passenger) jobs while it is broken.** |
| 2 | Heat fault: repair 250 at this port or any later one. **Until fixed: no new jobs, and each journey takes 1 extra day.** |
| 3 | Quiet passage. |
| 4 | A Syndicate man offers double the port price for up to 2 crates of anything aboard. Accept: Syndicates +1, Brokers -1. |
| 5 | Quiet passage. |
| 6 | A crewman asks for shore time soon. Nothing happens yet. |
| 7 | Raiders shadow you. A) Dive: one extra day. B) Run hot: die 4+, else repair 400 and morale -1. |
| 8 | A good meal from the galley. Morale +1. |
| 9 | Quiet passage. |
| 10 | A scrubber needs a part: 150 cr at the next port, else morale -1. |
| 11 | A broker's message: Luxuries sell for double at Sanctum for the next 6 days. |
| 12 | Quiet passage. |
| 13 | Customs inspection: if you carry Stimulants or Elixir as trade goods, die 4+ to hide them, else lose them and pay 200. |
| 14 | Customs inspection (as above). |
Notes: scrubber is paid at the port reached. A heat fault is repaired (250) at this port or any later one. A recycler patch holds for good with workshop tools. The Syndicate offer pays double the arrival port's price. **Elixir aboard on arriving at Rafe:** roll 3+, else it is seized and the Player pays 300.

## 6. Sharks, rumours, upgrades
- **Vell** and **Dace:** 1,000 lent, 1,300 due in 8 days, at any port; one loan each at a time. If the Player cannot pay a cost and owes both, Vell lends again (adds 1,300 to her debt).
- **Overdue:** debt x1.25 (round to 10), 8 more days, collector takes up to 4 crates.
- **Rollover:** the other shark (Vell if both are owed) takes all debt at x1.35 (round to 10), due in 8 days. **Borrowing from one and repaying the other in one visit is a rollover.** No assassin roll for a single debt under 2,300.
- **Rumour** (one per visit): +1 day, 60 cr plus a day's wages. Reveal the next unknown shortage in this order, skipping ports visited: Rafe wants Medicine; Sanctum wants Alloys; Saltmere wants Parts; Rafe wants Elixir; Greenreach wants Luxuries; Haven wants Coolant. Say where it can be bought and both prices. Then roll for trouble: a final result of 1 or less (2 or less if in debt or any standing below 0) costs 200.
- **Upgrades** at Kilnholm only; prices in the player kit.
- **Recycler:** repair 400 at Kilnholm (200 with tools); patch 120 anywhere.

## 7. Dice (use in order)
2, 5, 4, 6, 5, 2, 1, 4, 3, 2, 1, 5, 6, 6, 1, 5, 4, 4, 6, 6, 5, 6, 2, 5, 1, 5, 1, 1, 1, 2, 2, 5, 1, 4, 3, 4, 5, 2, 5, 2, 6, 3, 4, 1, 6, 1, 4, 6, 3, 4, 5, 1, 6, 3, 3, 2, 5, 3, 1, 1, 5, 1, 4, 1, 3, 4, 1, 1, 6, 1, 2, 2, 1, 4, 4, 6, 4, 4, 1, 5, 6, 2, 6, 3, 3, 1, 3, 3, 1, 4, 1, 2, 2, 6, 1, 1, 1, 4, 4, 2, 6, 5, 2, 4, 5, 2, 6, 2, 4, 6, 4, 1, 4, 4, 2, 1, 3, 5, 3, 1, 2, 2, 4, 5, 6, 5, 1, 1, 2, 2, 4, 3, 1, 5, 3, 3, 4, 1, 1, 1, 2, 5, 6, 2, 1, 5, 3, 3, 5, 4, 2, 5, 4, 5, 2, 4, 2, 6, 2, 3

## 8. Afterwards (ask one at a time)
1. Which difficulty, and did it feel like that?
2. Was travel still too dear?
3. Did you find the shortage runs? Did you go back to one? Were rumours worth it?
4. Did you take risks? Did they feel worth it?
5. Did renewing jobs keep the board interesting, or feel repetitive?
6. Did you borrow or roll over? Did the growing debt worry you?
7. 1-5: fun ___ tension ___ clarity ___ . Would you play again?
Record also: end cash, debts, morale, upgrades, standing, minutes, and any case these rules did not cover.
