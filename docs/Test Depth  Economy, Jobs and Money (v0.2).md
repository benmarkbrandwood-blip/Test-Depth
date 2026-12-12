# 03. Economy, Markets, Job Board and Money (v0.2)

Status: brainstorm with first-pass numbers. All prices, rates and percentages are placeholders for tuning in a simulator (section 9). Claims from research carry links; the rest is my design suggestion.

---

## 1. Design principles

1. **Every world wants something.** Prices come from what a place makes and what it lacks, not from random noise. The well-known problem in Elite-style games is a single profit monopoly: in Oolite, the community built the Demand Driven Economy add-on specifically to break up the fur-and-luxuries profit monopoly ([Oolite Wiki](https://wiki.alioth.net/index.php/Trade_(Oolite))).
2. **Markets are not isolated.** Elite Dangerous lets supply and demand levels influence neighbouring systems, so a change in one place nudges prices nearby ([PC Gamer](https://www.pcgamer.com/elite-dangerouss-trading-systems-detailed-by-frontier/)). I adopt the same idea at a small scale.
3. **Jobs are born from imbalances.** A famine creates food jobs; a blockade creates smuggling jobs; a war creates rescues. The job board reads the economy and the war, so the two systems tell one story.
4. **Money has to go somewhere.** There is one ship, so every credit earned has a competing claim: repairs, gas, mooring, upgrades and crew happiness (section 6).
5. **Code owns the numbers.** The local model only rewords the brief. Prices, deadlines and rewards are computed by the game.
6. **Deterministic and cheap to save.** Elite (1984) derived each planet's prices and descriptions from a seed, so no memory was needed to store the characteristics of each planet ([Wikipedia](https://en.wikipedia.org/wiki/Elite_(video_game))). I do the same and store only what the player changed.

---

## 2. The hold

| Item | Value (placeholder) | Notes |
|---|---|---|
| Main hold | 48 units | One unit is a standard crate. |
| Hidden void | 6 units | A shielded space behind the drive housing. Customs scans can find it. |
| Cold locker | 8 units of the main hold | Needed for perishables; draws power. |
| Passenger berths | 0 by default (see 5.5) | The rule from v0.1 is relaxed into an Exposure mechanic. |

Heat link: some goods add to the ship's heat load (reactives, drugs that need cooling, power cells). Ceramics are heat-tolerant and can be used as a heat buffer, which gives a use for a cheap good that otherwise has little margin.

---

## 3. Commodities

Six groups, forty goods. Base prices are per unit and are only intended to give a relative scale. Legal status is the default and varies by nation.

| Group | Good | Base price (cr) | Legality | Perishable | Heat | Notes |
|---|---|---|---|---|---|---|
| Raw | Common metals (iron, copper) | 18 | Legal | No | 0 | Bulk, low margin |
| Raw | Rare metals | 140 | Legal | No | 0 | Mined, valuable |
| Raw | Ore (mixed) | 12 | Legal | No | 0 | |
| Raw | Water and ice | 8 | Legal | No | 0 | Needed on dry worlds |
| Raw | Radioactives | 220 | Restricted | No | 1 | Shielding rules |
| Raw | Timber and fibre | 14 | Legal | Slow | 0 | |
| Refined | Alloys | 60 | Legal | No | 0 | |
| Refined | Refined parts | 110 | Legal | No | 0 | Also used for ship repairs |
| Refined | Ceramics | 45 | Legal | No | 0 | Heat buffer; fragile |
| Refined | Industrial chemicals | 70 | Legal | No | 1 | |
| Refined | Polymers and plastics | 40 | Legal | No | 0 | |
| Refined | Reaction gas | 30 | Legal | No | 0 | Also the ship's own consumable (section 6) |
| Refined | Coolant | 90 | Legal | No | 0 | Used to vent heat |
| Tech | Electronics | 180 | Legal | No | 0 | |
| Tech | Technology (complex) | 320 | Legal | No | 0 | High-tech worlds export |
| Tech | Optics and sensors | 260 | Legal | No | 0 | |
| Tech | Computer cores | 400 | Restricted | No | 0 | |
| Tech | Cybernetics | 350 | Restricted | No | 1 | Cold Choir demand |
| Tech | Drive components | 600 | Restricted | No | 1 | Foundry sells; hunters notice |
| Food | Staples (grain, rice) | 10 | Legal | Slow | 0 | |
| Food | Fresh produce | 25 | Legal | Fast | 0 | Needs cold locker |
| Food | Preserved food | 20 | Legal | No | 0 | |
| Food | Seafood | 28 | Legal | Fast | 0 | Marine exports |
| Food | Luxury food and wine | 120 | Legal | Slow | 0 | |
| Food | Seeds and bio-stock | 85 | Restricted | Slow | 0 | |
| Medical and drugs | Medicine | 130 | Legal | Slow | 0 | |
| Medical and drugs | Biologicals | 190 | Restricted | Fast | 1 | |
| Medical and drugs | Stimulants | 150 | Restricted | No | 0 | |
| Medical and drugs | Tidal elixirs (marine drugs) | 160 | Illegal in most | No | 0 | Cheap on marine worlds |
| Medical and drugs | Narcotics (hard) | 240 | Illegal | No | 0 | Syndicate trade |
| Consumer and luxury | Textiles | 35 | Legal | No | 0 | |
| Consumer and luxury | Household goods | 50 | Legal | No | 0 | |
| Consumer and luxury | Luxury goods | 280 | Legal | No | 0 | |
| Consumer and luxury | Art and antiques | 450 | Legal | No | 0 | |
| Contraband and special | Small arms | 200 | Restricted | No | 0 | |
| Contraband and special | Munitions | 170 | Restricted | No | 1 | |
| Contraband and special | Forged papers | 300 | Illegal | No | 0 | |
| Contraband and special | Surveillance gear | 330 | Illegal | No | 0 | Conflicts with ship rule "no surveillance" if kept aboard |
| Contraband and special | Moon relic goods | 800 | Illegal in Moon-aligned ports | No | 1 | Ties to the plot |
| Contraband and special | Data cores | 500 | Varies | No | 0 | Information jobs |

Two rules keep this list from collapsing into one best trade:

- Small cheap goods (staples, water, ore) pay little per crate, so they only make sense along short routes or as a filler.
- Valuable goods need capital and carry legal or heat risk. This is the Oolite lesson in practice: if one profitable good is always best, trade collapses to one route ([Oolite Wiki](https://wiki.alioth.net/index.php/Trade_(Oolite))).

---

## 4. World economies and price modifiers

### 4.1 Economy archetypes

Elite Dangerous's developers describe system economies such as Agricultural, Industrial, Hi-tech, Extraction, Refining and Service, with sub-economies below them ([PC Gamer](https://www.pcgamer.com/elite-dangerouss-trading-systems-detailed-by-frontier/)). I extend that to fourteen archetypes for this game.

Key to the matrix below: P = main producer (price index about 0.6), p = minor producer (0.8), N = neutral (1.0), d = minor consumer (1.2), D = main consumer (1.4). These are starting multipliers. Scarcity, tariffs and drift (section 4.2) move them further.

| Archetype | Food staples | Fresh food | Metals | Alloys and parts | Ceramics | Chemicals | Tech | Medicine | Drugs (tidal and hard) | Reaction gas | Luxury | Munitions |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Agricultural | P | P | D | D | N | d | D | d | N | d | p | N |
| Marine | P (seafood) | P | D | D | N | p | D | N | P | N | d | N |
| High-tech | D | D | D | p | d | d | P | p | N | N | d | N |
| Industrial foundry | D | D | d | P | N | d | N | N | N | D | N | p |
| Mining and extraction | D | D | P | D | N | N | D | D | N | D | N | N |
| Chemical refining | D | D | D | N | N | P | N | N | p | P | N | N |
| Ceramics kiln world | D | D | d | N | P | d | N | N | N | D | p | N |
| Pharma and biotech | d | N | N | N | N | D | d | P | p | N | N | N |
| Free-port hub | N | N | N | N | N | N | N | N | N | p | N | N |
| Military yard | d | D | D | d | N | N | N | d | N | D | N | P |
| Frontier outpost | D | D | D | D | N | N | D | D | d | D | N | d |
| Cold Choir monastery | d | d | N | N | p | N | d | N | N | N | N | N |
| Salvage and scrap | D | D | p | p | N | N | p | D | N | D | N | N |
| Pleasure and luxury | N | D | N | N | N | N | N | N | D | N | D | N |

Concrete examples from your brief:

- An agricultural world sells food at about 60 percent of base and buys technology and chemicals at about 120 to 140 percent. High-tech worlds do the opposite. Marine worlds sell tidal elixirs and seafood cheaply.
- A frontier outpost is hungry for almost everything and pays a premium. Its weakness is a very small stock cap, so you can saturate it with one visit.

### 4.2 The price formula

```
price = base
      x archetype_modifier(good, world)       # table above
      x scarcity(stock_fraction)              # 0.8 to 1.5
      x tech_gap_modifier                     # tech goods dearer on low-tech worlds
      x tariff(nation, good, your_standing)   # 0 to +25 percent on imports
      x risk_premium(legality, inspection)    # contraband markup
      x drift(system_seed, good, day / 5)     # seeded wobble, about +-8 percent
price = clamp(price, 0.4 x base, 2.5 x base)
```

- Scarcity: `1.5 - 0.7 x S`, clamped to 0.8 to 1.5, where S is the stock fraction (0 means empty, 1 means full against the target level).
- Slide: each unit you buy or sell moves the stock about 2 to 4 percent of target, so large trades flatten the price against you.
- Recovery: stock moves toward its target by about 8 percent per day (a half-life of about 8 days).
- Diffusion: every 10 days, each market moves 5 percent toward the average of its lane neighbours. This is the small-scale version of the Elite Dangerous neighbour effect ([PC Gamer](https://www.pcgamer.com/elite-dangerouss-trading-systems-detailed-by-frontier/)).
- Events: famine, strike, blockade, plague, harvest, fleet arrival or a Reset anomaly add a time-limited multiplier (for example, +30 percent).

### 4.3 Scale and persistence

For thousands of systems, simulate in three levels of detail:

| Level | Where | Update |
|---|---|---|
| Full | The current system | Every day |
| Medium | Systems within about 4 lane hops | Every few days, with diffusion |
| Lazy | Everything else | Not simulated; when visited, catch up analytically from the elapsed time using the recovery curve |

The save file stores only deltas: stock changes you caused, active events and the current day. Everything else comes from the seed. Elite (1984) went furthest in this direction: each planet's prices and details came from a seed, with no memory needed to store them ([Wikipedia](https://en.wikipedia.org/wiki/Elite_(video_game))). Our save adds only the player-caused changes on top.

---

## 5. The job board

Every destination has a market and a job board. The job board is where the story lives.

### 5.1 Job categories

Not just couriers. Each category has a different shape, risk and reward.

| Category | Example | Shape | Typical hook |
|---|---|---|---|
| Cargo run | Move 20 crates of medicine to a starving port | A to B, deadline | Famine, strike, blockade |
| Rescue | Pull a survivor from a drifting relic | Go, find, return | Distress call, expiry |
| Person transport | Move a defector or a witness | A to B, hidden | See 5.5 for the exposure rule |
| Espionage | Plant, copy or photograph | Go, act quietly, leave | Heat and Attention limits |
| Spying | Watch a port for a week and report | Wait, observe | Time cost |
| Sabotage | Disable a depot or a relay | Go, act, escape | Port law, Pursuit |
| Salvage | Strip a derelict before a rival | Race | Relic danger, time pressure |
| Smuggling | Move contraband past customs | Inspection checks | Hidden void |
| Escort or decoy | Take a detour so another ship slips by | Time and route | Hunters follow you |
| Survey | Chart a lane or measure heat | Visit and record | Data cores |
| Bounty or tracing | Find a person or a ship | Investigate | Clues from the Ship Log |
| Diplomatic | Deliver a sealed message | A to B, discretion | Sealed packets, spy risk |
| Moon-related | Carry a Choir offering to a relay | Rare | Moon Trust |
| Ghost jobs | Jobs from an erased Loop | Rare | Reset story |

Every job references real world state: stations, nations, goods and people. If an NPC patron exists in one job, the same NPC can appear in a later job.

### 5.2 The contract data model

```yaml
id: JOB-2041-0173
category: rescue
patron: npc_0412           # persistent NPC
origin: sys_0817.loc_03
destination: sys_0833.loc_01
goods: []                  # or [{good: medicine, qty: 20}]
people: [npc_0399]         # optional
deadline_days: 11          # absolute, in game days
eta_days: 8                # best-case estimate
secrecy: 1                 # 0 open, 1 quiet, 2 covert
risk: 2                    # 0 to 3
reward: 3380
penalty: {late_per_day: 0.10, floor: 0.30, rep: -1}
stage: posted              # posted, offered, accepted, in_progress, complete, failed, expired
arc: ARC-0042              # optional chain, see 5.4
consequences:
  success: [rep(nation_a, +1), unlock(ARC-0042.stage2)]
  fail:    [rep(nation_a, -1), spawn(rumour, loc_X)]
  expire:  [taken_by_rival]
```

The model never writes to this record. It only receives the fields and rewords the briefing. That is the same pipeline rule as v0.1: the code owns the facts, and the validator checks every line the model produces against the fact list.

### 5.3 The reward formula

```
pay = (base_fee(category)
     + distance_pay
     + cargo_share)
     x urgency_mult
     x risk_mult
     x secrecy_mult
     x rep_mult
```

| Term | Value (placeholder) |
|---|---|
| distance_pay | 160 cr per estimated travel day (eta_days) |
| cargo_share | 4 percent of the declared cargo value |
| urgency_mult | By slack = deadline / eta: 1.2 gives x1.8; 1.5 gives x1.4; 2.0 gives x1.15; 3.0 or more gives x1.0 |
| risk_mult | 1.0 to 1.8 by risk 0 to 3 |
| secrecy_mult | 1.0, 1.2, 1.5 by secrecy 0 to 2 |
| rep_mult | 0.9 to 1.1 by your standing with the patron's faction |
| Lateness | Pay falls 10 percent per day late, floors at 30 percent, and costs reputation |

A worked example, using a legal cargo run with base fee 600 and an 8-day ETA:

| Slack | Deadline | Pay | Running costs (8 days at about 220 cr/day) | Net |
|---|---|---|---|---|
| 3.0 (relaxed) | 24 days | 1,880 | 1,760 | about 120 |
| 1.5 | 12 days | 2,632 | 1,760 | about 870 |
| 1.2 (tight) | 9.6 days | 3,384 | 1,760 | about 1,620 |

This follows your rule that longer distance and tighter deadlines earn more. Relaxed jobs barely pay and are meant to be filler combined with trade. The ETA should count heat and surfacing time, because those are the real cost of distance in this game.

### 5.4 The story engine

You asked for an engine that creates job stories and keeps them going for a while. I suggest a small storyteller in the style of RimWorld.

RimWorld's storytellers decide when events happen by looking at colony wealth, colonist count, recent injuries and the time since the last major event; they also keep an adaptation score that grows when the player does well and drops when they take damage ([RimWorld Wiki](https://www.rimworldwiki.com/wiki/AI_Storytellers)). We borrow the idea and adapt it:

**Inputs (the director's view of the game):** credits, ship condition, heat, crew morale, Pursuit, Attention, current Loop, the player's recent successes and failures, and the war state.

**Outputs:** which jobs and job arcs appear on which boards, and which events (part failures, spy actions, blockades) fire.

**Method:**

1. Each day, each board has a posting budget based on its size (station 6 to 12 jobs, world 3 to 8, outpost 1 to 3, relic 0 to 1).
2. A weighted selector picks job templates, weighting by world state (famine raises food runs), by the economy table, and by what the player has not seen lately.
3. An adaptation score raises job difficulty when the player is doing well and lowers it after losses. Presets let the player choose a storyteller style, as in RimWorld (for example, Steady, Pressure, Chaos).
4. A dry-run validator checks reachability, a legal deadline, and cargo that fits in the hold before the job is shown.
5. Jobs have a lifetime (3 to 30 days by category). Expired jobs may be taken by an unseen rival, which leaves a rumour on the board. Boards are regenerated deterministically from the seed and day, so reloads show the same board.

**Job arcs (the persistent stories).** A job arc is a chain of two to five linked jobs with branches, held as a small state machine. Success, failure or a hybrid result decides the next stage. Examples:

| Arc | Stages | Branching |
|---|---|---|
| The Defector | Quiet pick-up, safe house, final handover | The defector may be a plant (spy link) |
| The Famine | Food run, second run, then political fallout | Who you feed changes the war front |
| The Relic Race | Locate, extract, deliver | A rival crew may appear again |
| The Forged Ledger | Courier, forger, auditor | Evidence for the Dispatches system |
| The Blockade | Smuggle in, run out, bribe a captain | Alters local prices for weeks |
| The Missing Ship | Rumour, derelict, survivor | Ties to a past Loop |
| The Patron's Debt | Three favours | A patron who remembers you across Loops (rare) |

Persistence rules: an arc stays on a board for its lifetime, the patron remembers your outcomes, and the world's reaction (rumours, price events, reputation) appears in the next stage. The patron's memory should be a structured field, not model memory.

### 5.5 Carrying people (resolving the earlier conflict)

In v0.1 you ruled out passenger transport because it would reveal the ship's capabilities. You now want rescue and person-transport jobs. I suggest keeping both by making exposure the cost:

- Anyone aboard sees the ship's behaviour: staying under, the heat gauge, the Ship Mind. Each passenger adds to an Exposure meter.
- Reduce it with a cold berth (sedated passage in the void or locker), a hooded transit, or by handing the passenger over before diving.
- Higher secrecy pays more (secrecy_mult above) and increases Leak risk.
- A passenger can be the spy's channel, a plant or a Moon-sick witness.
- Exposure feeds Pursuit and Attention, so people jobs are lucrative but dangerous. Standard passenger fares remain unavailable. Only rescue, defection, witness and extraction jobs exist.

### 5.6 World events and their jobs

| World event | Economy effect | Jobs spawned |
|---|---|---|
| Famine | Food +40 percent | Food runs, aid convoys, hoarding exposés |
| Blockade | Imports +50 percent, exports cheap | Smuggling, escort, defection |
| Strike | Parts and alloys scarce | Scab hauling, sabotage, replacement parts |
| Epidemic | Medicine +60 percent | Medicine runs, quarantine rescue |
| War surge | Munitions and metals +30 percent | Arms deals, evacuation |
| Harvest | Food -25 percent | Surplus transport |
| Moon-sickness | Random crew and traders affected | Ghost jobs |

---

## 6. Money sinks and the crew

You listed these directly: fixing the ship, upgrading normal engines, replacing parts, replacing gas, mooring fees and keeping the shipmates happy. I treat "gas" as the ship's reaction and coolant gas, which is consumed when venting heat, so it links directly to the heat theme. If you meant something else, the table adapts.

| Sink | Trigger | Range (placeholder) | Design note |
|---|---|---|---|
| Reaction and coolant gas | Each surfacing and each long dive | 40 to 400 cr per cycle | Scales with heat and the dive length |
| Mooring fees | Each docking | 80 to 400 cr per day, by port | Free ports charge more; Cold Choir sites are cheap or donation-based |
| Hull and system repairs | Damage, wear | 50 to 5,000 cr | Parts sold separately |
| Replacement parts | Failures from the parts-failure table | 60 to 1,500 cr each | May be bought or found; black market is cheaper and riskier |
| Normal-engine upgrades | Speed and efficiency in-system | Tier 1 to 5 at about 3,000 to 60,000 cr | Normal engines are for in-system movement; the warp lane is separate |
| Crew wages | Daily | About 14 cr per crew member per day | Underpay and morale drops |
| Rations | Daily | About 5 cr per crew member per day | Better food raises morale |
| Shore leave and comforts | On request, or when morale is low | 200 to 800 cr | Unlocks personal stories |
| Medical care | Illness, injury | 100 to 1,500 cr | Dr. Vass |
| Bribes and fines | Customs, inspection | 100 to 3,000 cr | Contraband risk |
| Information | Rumours, clues | 50 to 500 cr | Feeds the Ship Log |

A rough daily burn of about 220 cr/day (wages, rations, fuel averages and upkeep) before lumpy items such as repairs and upgrades. A good cargo or contract should net a player 20 to 35 percent over costs. If profits are much higher, the game becomes a number race; if much lower, the player starves.

**Crew happiness.** Each crew member has a morale value from needs: pay, food, rest, shore leave, safety and a personal want. Low morale reduces performance, raises Fear and Suspicion, and lowers the chance of a clean spy investigation, because unhappy crew behave strangely. Morale is also the mutiny input from v0.1.

---

## 7. Interaction with the spy and Pursuit

- Every accepted job leaves a record. The spy can leak it. The canary trap from v0.1 now has a natural data source: each job and cargo manifest is a candidate canary.
- Routes with high secrecy have a higher Leak risk and a higher payoff.
- A job destination that is raided right after acceptance, with no one else knowing, is a strong clue.
- Reset anomalies sometimes post ghost jobs.

---

## 8. Market and job board screens

See 05 for wireframes. Important data on each market row: good, buy price, sell price, stock, trend arrow, legality icon, perishable icon, heat icon, hold space needed.

---

## 9. Balancing plan

1. Before building art or UI, write a small economy simulator (Python or a spreadsheet) with 40 goods, 14 archetypes and about 200 systems.
2. Run an automated trader that picks the best route greedily. Measure: profit per day, which goods dominate, and how fast the route collapses as stock slides. Adjust until no good or route dominates for long.
3. Run an automated job taker that accepts the best pay-per-day job. Check the net matches the 20 to 35 percent target and that tight deadlines are the best but riskier choice.
4. Run a cost-only bot (no income) to see how many days the ship survives.
5. Only after these pass, put numbers in the game.

The Oolite community needed many separate add-ons just to rebalance trade, with the Demand Driven Economy aimed at the profit monopoly ([Oolite Wiki](https://wiki.alioth.net/index.php/Trade_(Oolite))), so plan for balance work from the start.
