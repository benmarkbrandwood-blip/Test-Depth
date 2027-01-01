# Systems, jobs and the wider world: the expansion plan

**Librarian type:** plan
**Status:** DESIGN ACCEPTED by the operator, 2026-12-17, with the changes marked below. The building plan, with its own to-do lists, is `plan-g15-expansion.md`. This file is the design reference. **Planning only: no code, no art, nothing built.** Contains plot spoilers (it uses the faction and Moon secrets).
**Sources:** the operator's `random thoughts.txt` (quoted as [N] = notes), `game-primer.md`, `design-factions.md`, `design-draft-economy-careers.md`, `design-draft-spy-cases.md` (rooms), `Test Depth  Galaxy Generation and Nations (v0.2).md` ("doc 04"), `Test Depth  Economy, Jobs and Money (v0.2).md` ("doc 03"), `design-findings-v0.3.md` (wins on any conflict), `playtest/d8-ship-map.svg`, and the game's own data in `game/data/`.
**Markers:** **[Accepted]** the operator accepted it (2026-12-17). **[declined]** / **[Declined]** the operator rejected it; kept for the record. **[N]** the operator's own idea, from the notes. **[CANON]** already decided in an earlier doc. **[PROPOSED]** my suggestion, for you to accept, change or drop. **[OPEN]** a question only you can settle (all collected in section 14). **[SUGGESTED]** an idea added on review from comparable games, for you to adopt, try or drop (section 16 and short pointers in the sections it affects).

**How this file is organised (2026-12-17):** sections 1 to 15 are the plan. Section 16 holds the **[SUGGESTED]** ideas from comparable games, numbered **R1 to R19** (R for research idea; the systems keep S0 to S12). Short pointers in the sections they affect lead to section 16. The operator has gone through the markers: **[Accepted]** items are decided, and the two declined ideas are the one-bulk-body rule (4.3, G1) and R7 (tips and a contraband contact). None of it changes the storyline, the canon or the slice. Where a suggestion collides with a **[CANON]** point, the canon wins.

**Credits:** the game now has a credits screen (G13, `plan-g13-credits.md`; list in `game/data/credits.json`). Any new model, font or tool the expansion brings in must be added there.

---

## 1. Your thoughts, put in order

The notes hold five different things. Each now has a home.

| What the notes say | Where it is handled |
|---|---|
| The slice is "an opening chapter"; Haldmark is in on the conspiracy; the later game is data collecting, capturing or freeing people, trading cover, then the Cold Choir ("cyberneticists who worship the moon") and ending the parasites and the resets | Section 2 (what exists), section 12 (what the story needs from the world) |
| "Determine all system possibilities and system rules": a gas giant means no asteroids; healthy commerce means no relics; farm worlds mean rescue or crash-site jobs; green empty worlds mean biosamples | Sections 4 and 5 (rules and the body catalogue) |
| "Each map like the one we have is a system"; some systems shaped differently (a day away vertically, several days horizontally); zoom out to many systems and in to one system | Sections 3 and 13 |
| Which factions own which places, so it "all makes sense politically" | Sections 7 and 8 |
| Trade chains (food, then ore, then tech, then city) and what is dear where (water in a desert, ore in a foundry) | Section 6 |
| Jobs: a long list of mission ideas, tied to career pods and mini-games | Sections 9, 10 and 11 |
| Notepad: images, a cafe scene with a Haldmark officer and an envelope, a handler who gives paid jobs, nightclubs where gossip and ambushes happen, sword fights | Sections 9.6, 10 and 11 (and the image plan, section 15) |

**Things in the notes that clash with earlier decisions (labelled X1 to X8)** (none is fatal; each has a proposed fix):

| # | The notes say | Earlier decision | Proposed fix |
|---|---|---|---|
| X1 | A gas giant means no asteroid belt | Real planetary systems usually pair a giant with a belt (see section 4.3) | **Decided (operator): real systems win.** Giants and belts can sit in one system |
| X2 | "Only one ship upgrade allowed at a time", and "two potential pod installations" (medical plus cargo) | One rule or the other | One bay at the start, a second bay later (section 9.1). [OPEN] O3 |
| X3 | Piracy: "destroy their warp drive, board and take ship" | **[CANON]** no ship battles; force shields stop weapons; you disable a drive by collapsing subspace in front of the ship (the Snare), then board | Same result, canon method. Nothing is "destroyed": the drive is disabled. The game already does this (`game/core/boarding.gd`) |
| X4 | Sword fights with personal shields | **[CANON]** shields make guns useless | These fit well: shields stop projectiles, so people fight with blades. Say so in the fiction (section 10, M6) |
| X5 | "Save slaves, no money, just renown" | Pay is the usual reward | Needs a renown or standing track that pays in access, not money (section 9.5) |
| X6 | The ship has 7, 9, 13 or 22 rooms depending on the doc | See section 2.3 | One canonical list, section 2.3 |
| X7 | The slice has four crew; the full game has seven | **[CANON]** | Section 2.2 gives all seven |
| X8 | "Haldmark at the edge" | The six slice ports are all non-Haldmark | Consistent: the slice system is a neutral crossroads on Haldmark's border (section 8.1) |

> **[Accepted] X9, found on review:** the minigames in section 11 (M1, M3, M5, M6) overlap scene templates already defined in `design-draft-play-structure.md` sections 8.2b, 8.2c, 8.3 and 8.4. Proposed fix: R16 in section 16.3.


---

## 2. What already exists (the base we build on)

### 2.1 The slice system today
One system, six places and the wreck of the secret yard. **[CANON, built]**

| Place | Kind (in `ports.json`) | Faction in the game | Cheap here | Dear here |
|---|---|---|---|---|
| Haven | Free Ports hub | Brokers | Staples, water (cheap everywhere) | Luxuries, electronics |
| Greenreach | Verdant farm world | Agriculture Guild | Staples, water | Electronics, luxuries, parts |
| Kilnholm | Foundry world | Foundry Consortium | Parts, electronics, alloys | Staples, luxuries |
| Rafe | Mining station | Miners' Union | Alloys | Medicine, electronics, luxuries |
| Saltmere | Tidal Reach water world | Syndicates | Water, staples | Parts, electronics |
| Sanctum | Cold Choir monastery (a waystation) | Choir | Luxuries are cheaper | (Fuel is the dearest in the system) |

- Travel is 2 to 4 days between places. Two routes pass a sun (Rafe to Sanctum, Haven to Kilnholm), which costs extra heat.
- Ten goods: staples, water, alloys, parts, medicine, electronics, coolant, luxuries, stimulants (restricted), elixir (illegal).
- Jobs: cargo, smuggling, rescue, espionage, intercept (message drones) and snare (board a ship). Fourteen jobs: eight plain cargo and smuggling runs, two message-drone intercepts, two faction jobs and two boarding jobs.
- Six trade factions track your standing: brokers, guild, consortium, union, syndicates, choir. Command gives Mandate jobs.
- Money, debt to two loan sharks, morale, the recycler fault, the spy case, Silent Running dives, boarding and drones are all built.

### 2.2 The full crew (seven, plus the mercenary) **[CANON]**
The slice uses the first four. Names are the game's own (`design-draft-*`, `game-primer.md` §4.2).

| # | Crew | Role | Slice? | Skill the expansion leans on | Jobs and pods they matter to |
|---|---|---|---|---|---|
| 1 | Anselm Rauth | First Officer | Yes | Command, discipline | Boarding parties, Haldmark handler jobs |
| 2 | Mara Teller | Chief Engineer | Yes | Drive, repairs | Mining laser, fuel and heat, decryption core hardware |
| 3 | Ilya Kovac | Navigator | Yes | Lanes, the Jump Dance | Tracking a ship while under, the Snare, planetfall minigame |
| 4 | Dr Ferenc Vass | Medic | No | Medicine, assays | Medibay pod, science lab, rescue, parasite assay |
| 5 | Petra Lindqvist | Signals Officer | No | The array, transmissions | Scanning antenna, message drones, decryption |
| 6 | Sgt Bram Okoye | Security | Yes | Weapons, locks | Brig, sword fights, boarding, bounty jobs |
| 7 | Tilde Marsh | Quartermaster and cook | No | Stores, morale | Cargo pod, food, "night on the town" morale |
| + | Jessa Reck | Mercenary | Added later | Hired force | Assassin and piracy work; strongest fighter |

(The slice's four are Rauth, Teller, Kovac, Okoye.) The Captain is the eighth person aboard and is the player.
**[Accepted] O9:** fights and boardings need a headcount. Seven crew plus Reck plus the Captain is nine. How many can fight in the sword minigame? **Decided (operator): it depends on the size of the ship being boarded.** A freighter or transport allows everyone; a pinnace or sloop allows a limit (a small crew size per hull class, set in `game/data` when M6 is built).

### 2.3 The ship's rooms: one list
Three docs give three counts. They are all true at different stages; the plan is to keep them as stages of one ship.

| Source | Count | Rooms |
|---|---|---|
| **`playtest/d8-ship-map.svg`** (the paper deck plan you pointed to) | **7 rooms** around a central passage | Control Room (CTL), Chart Room (CHT), Mess and galley, Bunks, Officers' Cabin, Cargo Bay (with the cutter dock and the armoury cage), Keel (drive core) |
| The game today (`game/data/rooms.json`) | 9 | Control, Chart, Keel, Mess, Bunks, Cargo Hold, Rec Room, Captain's Cabin, Signals Room (the EAR) |
| `design-draft-spy-cases.md` §1 | 22 | The 13 of the Design Bible plus Rec Room, Captain's Cabin, Head, Brig, Sensor Room, Hygiene, Water Recycling, Life Support, Fuel Pods |

**[Accepted] canonical plan.** The seven rooms on your deck plan are the **core ship** (the ship you start with, and the setting for the spy case). The game's extra two (Rec Room, Signals Room) are in. The 22-room list is the **full ship**: the rest of the rooms arrive as **pods** (section 9), because most of them are exactly the rooms a career needs. **Decided (operator, 2026-12-17): the ship must become modular, and its outside pictures must be redone so it looks less like a submarine.** The full design is in `plan-g15-expansion.md` stage E1 (side pods; the Lung smaller than the tower; modern rooms with holograms).

| Stage | Rooms |
|---|---|
| Core (7 on the deck plan) | Control, Chart, Mess, Bunks, Officers' Cabin (merged with the Captain's Cabin), Cargo Bay, Keel |
| Slice (9 in the game) | Core plus Rec Room and Signals Room |
| Built from pods (section 9.2) | Sick Bay (medibay pod), Brig, Science Lab, Sensor Room and antenna, Workshop, Decryption Core, mining control |
| Always there but inspect-only | Head, Hygiene, Water Recycling, Life Support, Fuel Pods, Lung (heat) |

The Officers' Cabin on the paper plan becomes Rauth's cabin, with the Captain's Cabin as the player's own (as `design-draft-spy-cases.md` already suggests).

---

## 3. Scale: how big and how zoomed

### 3.1 The levels **[PROPOSED, extends doc 04 §3]**

| Level | What it is | What the player sees and does |
|---|---|---|
| Galaxy | Regions, each held by a power | Colour map; set a long-range plan; read rumours and the war front |
| Region or cluster | 10 to 40 systems on lanes | Lanes with lengths in days, faction colours, job and debt marks |
| **System** | One sun, 3 to 9 locations | The map the slice already has: places, days between them, ship marker |
| **Location** | A world, station, wreck or field | Its pages: dock, market, job board, bar, special rooms |
| Venue | One room or scene | An image and a menu |

The existing slice map is the **System** level. The expansion adds the two levels above it. Nothing about the system map needs to change except that one of its places can be a **lane head** (3.4).

### 3.2 First growth step **[Accepted]**
The primer's target for the first playable slice is about 40 systems; doc 04's prototype is 300 to 400 and its release target is thousands. For planning the world, start smaller: **13 systems** (the slice system plus 12 neighbours, section 8.2), about 60 locations. It is enough to test every rule in section 4, every faction border, and every job family, and it can be hand-checked.

### 3.3 Shapes of a system **[N, extended]**
You said some systems are "a day away vertically, several days horizontally". **[PROPOSED]** reading: a system's places sit on a 2D map. *Horizontal* is distance along the orbit axis (sun outwards). *Vertical* is separation off that axis: moons around one body, or side branches. Moving along the axis is slow; moving between neighbours that share a body is quick.

| Shape | Look | Travel pattern | Example use |
|---|---|---|---|
| **Ray** (default) | Places in a line outwards from the sun | 2 to 6 days between neighbours; far ends 8 to 12 | The slice system is a loose ray with side branches |
| **Stack** | A giant with moons and stations around it | 1 day between moons (vertical); 4 to 6 to the next band (horizontal) | Gas-mining system; ice-moon station system |
| **Twin** | Two suns far apart | Fast within each half, 6 to 9 across | Border or trade-gate system |
| **Belt-and-world** | One world with a large belt | 1 to 2 days between world and belt, a long way to the lane head | Mining systems |
| **Dark** | No sun or a dying one (Deepfolk) | Short hops; the ship cools very fast and any light is a beacon | Silent Running and spy-work |
| **Scatter** | Wrecks and fields with no orbit order | Odd, unequal distances | Pirate and salvage frontier |

**Rule for days [Accepted]:** days between two places = 1 + the number of orbit bands between them (horizontal) + 1 if a sun lies between (heat cost as now) + a faction-control delay (a checkpoint adds a day for inspection). Places on the same body or moon group are 1 day apart. The slice's 2 to 4 days fits this.

### 3.4 Lanes between systems **[N, extended]**
"Solar systems will link from inner planet / station." **[Accepted]:** each system has one to four **lane heads**: places that carry a gate or a lane dock. A lane runs from a head in one system to a head in the next, and takes 3 to 10 days (doc 04 §4.4 gives lane properties: length, heat per day, stability, age). Which place is the head decides where traffic, customs and the faction presence concentrate. Leaving the slice system, the head is probably **Haven** (the Free Ports hub), plus a Haldmark-ward head at the border.

---

## 4. Rules for building a system

**The method [Accepted]:** a system is built from **tags**. Each location has a type (section 5). Types carry tags. Rules say which tags may share a system, which require another, and which push each other up. Rules come with a *reason*, so a rule can be audited and, if the reason fails, dropped.

### 4.1 System variables
| Variable | Values | Effect |
|---|---|---|
| Star | Bright, ordinary, dim, none (dark) | Where the heat bands fall; whether a sun passage is a hazard; the art palette |
| Bands | Hot, temperate, cold (past the frost line), far | Which body types can sit where (4.2) |
| Sovereign | One of the powers (section 7) | Law, tariffs, inspection, who runs markets |
| Tech level | 1 to 7 | Which goods it makes, what repairs cost, whether relics are still there |
| Population | Empty, low, medium, dense | Market size, crime, jobs, nightlife |
| Security | 0 (none) to 5 (strict) | Inspection chance, hunters, piracy |
| Trade state | Peace, famine, strike, blockade, plague, war surge, harvest (doc 03 §5.6) | Prices and special jobs |
| Hazards | Sun passage, debris, radiation, nebula, hunters, patrols | Heat and risk on lanes and legs |
| Lane heads | 1 to 4 | Where it joins the map |
| Hooks | 0 to 3 story tags | Rumours, relic secrets, anchors |

> **[Accepted] R1 to R3:** the Hooks line above has no format yet. Section 16.3 proposes world tags with five prompt lists (R1), a short numeric profile per location (R2), and port quality and hazard numbers (R3).


### 4.2 Bands, as common sense
Planetary scientists use two lines. The **habitable zone** is where liquid water can sit on a surface. The **frost (snow) line** is where water turns to ice, and giants form beyond it ([Snow line, arXiv](https://arxiv.org/pdf/astro-ph/0602217)). We borrow them for placing bodies:

| Band | Bodies that fit | Never here |
|---|---|---|
| Hot (near the sun) | Molten and desert worlds, sun-skimming platforms, scorched ruins | Ice, oceans, farms |
| Temperate | Garden and ocean worlds, farm worlds, cities, hubs | Ice moons, gas giants |
| Cold (the frost line and beyond) | Ice moons, gas giants, belts, cold stations | Farms, open oceans |
| Far (outer dark) | Comets, derelicts, monasteries, listening posts, relic tombs | Dense cities |

### 4.3 Giants and belts: real systems win (clash X1, decided)

**Decision (operator, 2026-12-17):** the note "if there's a gas giant, there won't be an asteroid" and the rule G1 built on it are **declined**. Systems are made from real planetary-system data, not from that rule. A system may have a gas giant, a belt, both, or neither.

**Why it is safe:** in our own system the belt sits near the frost line and is usually explained as what is left when a giant (Jupiter) stops a planet forming just inside its orbit ([belts and life, arXiv](https://arxiv.org/pdf/1211.0023)), so real systems tend to have both. A giant that moved inwards can scatter its belt, and systems with a habitable planet often lack a giant near the frost line ([M-dwarf belts, arXiv](https://arxiv.org/pdf/2209.02860)); those are real cases the generator can use as flavour, not as a law.

**What replaces it:**
- The generator takes its body mix, spacing and bands from real system data: our own system's pattern and published exoplanet systems. **[TODO E2]** pick the data sources and write down which numbers are used, with links, in `tools/world/`.
- Rule A2 (4.4) now says "follow real-system patterns", softly.
- A gas giant keeps the fuel role (L10, gas platform); a belt keeps the ore role (L12). Both in one system is allowed and makes that system a richer, busier place.

### 4.4 The full rule table **[Accepted]**
"Reason" is the in-story or common-sense cause. "Strength" is **Hard** (never broken) or **Soft** (break it for flavour, but rarely, and mark it).

**A. Physical and layout rules**
| # | Rule | Reason | Strength |
|---|---|---|---|
| A1 | Bodies sit in the band that fits them (4.2) | Heat and ice | Hard |
| A2 | Body mix follows real planetary-system patterns; giants and belts may share a system (4.3) | Real systems often have both | Soft |
| A3 | Moons only orbit giants or large worlds; stations orbit populated or mined bodies | Gravity, and stations need a customer | Hard |
| A4 | A green, living world must be in the temperate band | Liquid water | Hard |
| A5 | A system has 3 to 9 locations and at least one lane head | Map size | Hard |
| A6 | An empty system is allowed only as a lane waystation (one fuel stop) | Gives real distance | Soft |
| A7 | A sun passage on a route costs heat and may be flagged on the map | Existing rule | Hard |

**B. Population and commerce rules**
| # | Rule | Reason | Strength |
|---|---|---|---|
| B1 | Dense population needs food and water within 2 jumps (made here or imported) | People eat; this creates trade | Hard |
| B2 | Healthy tech commerce and relic fields do not share a system | A tech culture strips relics bare and sells them; **your rule [N]** | Soft |
| B3 | Where relics survive, tech is low or guarded (a Choir shrine, Dustborn claim or Moon anchor protects them) | Someone controls the site | Soft |
| B4 | Low-population farm worlds can have crash sites, rescue jobs and derelicts | Thin traffic and thin rescue services; **your rule [N]** | Soft |
| B5 | Unpopulated green worlds hold biosamples, rare plants and dangerous fauna | Life with nobody to farm it; **your rule [N]** | Soft |
| B6 | High-tech worlds are buyers of biosamples and rare materials | They cannot grow them | Hard |
| B7 | Foundry and high-tech systems need ore and alloys from a mining system within 3 jumps | Industry needs inputs | Hard |
| B8 | A pleasure or city world needs luxuries, drink and food, and offers nightlife and gossip | Spenders attract services | Soft |
| B9 | A desert mining world has cheap ore and expensive water, food and tech | **your example [N]**; nothing grows there | Hard |
| B10 | A system with a Combine concession has inspection and press; fewer free-trade jobs | Control | Soft |

**C. Law and politics rules**
| # | Rule | Reason | Strength |
|---|---|---|---|
| C1 | Every system has one sovereign; locations may be run by a different faction (an enclave) | Treaties, leases, shrines | Hard |
| C2 | Border systems have a customs gate and higher inspection | Doc 04 §5.3 | Hard |
| C3 | The Combine appears only in Arc Concord and neutral commercial systems, never as a sovereign | Doc 04 overlay rule | Hard |
| C4 | Piracy and slavers need low security (0 to 2) and a place to fence goods | A pirate needs a market | Hard |
| C5 | Assassins need a crowd: a city, a station or a nightlife venue | They follow people | Hard |
| C6 | Message drones fly on lanes between large states, not in empty or lawless space | Someone must be sending them | Soft |
| C7 | Blockades only where two powers at war are adjacent | The war front | Hard |

**D. Plot rules**
| # | Rule | Reason | Strength |
|---|---|---|---|
| D1 | Moon anchors and Choir shrines are never re-rolled by a Reset | Doc 04; **[CANON]** | Hard |
| D2 | Wrecks appear near contested lanes and at the yard | Doc 04 §4 | Soft |
| D3 | At most one story hook per system, except anchors | Pace | Soft |

> **[Accepted] R4 and R6:** the Hard rows of this table can double as the generator's deal-breaker list, with a sameness check and one signature per system (R4). Trade and war states can be timed state machines (R6). See section 16.3.


### 4.5 Seeds and resets **[Accepted]**
**[CANON]** a Reset returns the world to the yard attack, with details re-rolled and anchors fixed. For this expansion: **geography** (which systems, lanes, bodies) is fixed per game number; **politics, events, prices, who the spy is, who the liaison is and where parasite hosts sit** re-roll each Loop. That keeps a place recognisable from one Loop to the next, which the player's knowledge needs, while the war and the cast still change. **[Accepted] O5.**

---

## 5. The body and location catalogue

Each type has what it makes, what it needs, who normally holds it, what venues it has and what jobs start there. "Image" notes a standing need for later (section 15). Goods use the names in section 6.

| # | Type | Band | Makes | Needs | Usually held by | Venues | Jobs that start here |
|---|---|---|---|---|---|---|---|
| L1 | **Free Port hub** (station) | Any | Services, luxuries, finance | Everything | Free Ports League | Market, job office, bars, cafes, loan sharks, brokers | Courier, diplomatic, handler meetings |
| L2 | **City world** | Temperate | Luxuries, tech, services | Food, water, ore | Any large power | Market, nightlife, cafes, embassies | Assassin, bounty, espionage |
| L3 | **Farm world** (populated) | Temperate | Staples, fresh food, seeds | Tech, parts, medicine | Verdant Compact | Market, guild hall, small bar | Famine runs, rescue, crash sites on moons |
| L4 | **Garden world** (green, empty) | Temperate | Biosamples, rare plants | Nothing (empty) | Nobody; claimed by Verdant or a survey house | Landing site, camp | Biosample runs (needs science lab), survey, danger events |
| L5 | **Ocean world / habitats** | Temperate | Seafood, elixirs, drugs | Tech, parts | Tidal Reach | Sealed habitats, market, clubs | Smuggling (elixirs), medicine, rescue |
| L6 | **Desert mining world** | Hot or temperate | Ore, rare metals | Water, food, tech | Dustborn Clans | Camp market, union hall | Ore contracts, strike jobs, water runs |
| L7 | **Dark deep mine** | Far | Ores, ceramics | Light, food | Deepfolk | Low-light halls | Silent-running jobs, ore |
| L8 | **Foundry world** | Hot or temperate | Parts, alloys, electronics, drive parts | Ore, power | Foundry Houses | Market, yard, works | Parts runs, espionage (copied designs), upgrades |
| L9 | **Shipyard / military yard** | Any | Ship parts, munitions | Alloys, parts | Haldmark, Arc Concord | Yard, dock, liaison office | Mandate jobs, upgrades, bay swaps |
| L10 | **Gas giant platform** | Cold | Reaction gas, fuel, coolant gases | Parts, food | Dustborn, Foundry lease | Skimmer platform, rig bar | Gas contracts, rescue |
| L11 | **Ice moon station** | Cold | Water, ice, quiet | Parts, food | Any | Small port, bar | Water runs, quiet refuge, surfacing site |
| L12 | **Asteroid belt** | Cold or hot | Ore (grades), salvage | Containment gear | Dustborn or Union | Mining claims, outpost | Mining (needs laser pod), claim-jump |
| L13 | **Research station** | Any | Data, sensors, biochemicals | Biosamples, power | Foundry, Verdant, Meridian | Lab, small cafe | Samples, data runs, survey |
| L14 | **Relic site / tomb world** | Far | Alien tech, inscriptions | Nothing (empty) | Cold Choir, Dustborn claim | Dig camp | Survey, photograph hieroglyphs, retrieval |
| L15 | **Crash site / derelict** | Any | Salvage, tech, data | Nothing | Salvage fleets | Wreck interior scenes | Raid, rescue, venting-wreck rescue |
| L16 | **Cold Choir monastery** | Far or cold | Cybernetics, liturgy | Rare materials | Cold Choir | Shrine, hall | Pilgrimage, relic runs, Moon links |
| L17 | **Pirate hold / smugglers' moon** | Any (low security) | Fenced goods, cheap parts | Food, medicine | Syndicates, pirates | Black market, bar | Contraband, piracy contracts, ship sale |
| L18 | **Penal colony / slave market** | Cold | Cheap labour | Everything | Combine concession, frontier | Barracks, market | Free-the-slaves jobs, bounty |
| L19 | **Border fort / checkpoint** | Any | Inspection | Supplies | A sovereign | Customs, barracks | Blockade runs, passes |
| L20 | **Listening post / relay array** | Far | Intercepts | Power, food | A sovereign or the Combine | Control room | Sabotage satellites, data retrieval |
| L21 | **Refugee camp / relief station** | Any | Nothing | Food, medicine, water | Charity, Verdant | Camp, clinic | Medicine runs, evacuation |
| L22 | **Fuel and waystation** | Any | Fuel, shelter | Supplies | Anyone | Small dock | Quiet surfacing, rumours |
| L23 | **Wrecked yard / Moon anchor** | Special | Story | n/a | n/a | Special scenes | Plot |

> **[Accepted] R1, R2:** the Jobs column and the types above could be computed from tags and a short numeric profile, so the rules in 4.4 become testable checks. See section 16.3.


---

## 6. Goods, markets and chains

### 6.1 Goods in play
The slice has ten goods. Doc 03 lists forty. **[PROPOSED]** the expansion grows to about **24**, chosen so every body in section 5 makes or needs at least one.

| Group | Goods (slice goods in bold) |
|---|---|
| Raw | **Water**, ore (three grades: low, mid, high), rare metals, ice, reaction gas, radioactives (restricted) |
| Refined | **Alloys**, **Parts**, **Coolant**, ceramics, fuel |
| Tech | **Electronics**, drive components (restricted), data cores, cybernetics (restricted) |
| Food | **Staples**, fresh produce (needs cold locker), seeds and biostock (restricted) |
| Medical and bio | **Medicine**, biosamples, biochemicals (restricted), **stimulants** (restricted), **elixir** (illegal) |
| Luxury | **Luxuries**, art and antiques |
| Contraband and special | Small arms, relic goods (illegal near Moon-aligned ports), forged papers |

Why ore has grades **[N]:** "different price grades of ore". Low grade is bulk (cheap), mid grade is the foundry's feed, high grade is rare and valuable. The grade a belt holds comes from its band and age.

### 6.2 What a place makes and needs
Doc 03 §4.1 gives a matrix for 14 economy types (P = main producer, D = main consumer, and so on). The new location types in section 5 map onto it and add four missing rows:

| New type | Makes cheap | Wants dear | Special |
|---|---|---|---|
| Gas platform | Reaction gas, fuel | Food, parts | Skimming rigs break down |
| Garden world (empty) | Biosamples | Nothing | Sold only through a lab |
| Relic site | Alien tech | Nothing | Illegal near Moon-aligned ports |
| Research station | Biochemicals, data | Biosamples | Pays well for rare finds |

### 6.3 What is dear where **[N, extended]**
The rule: **a place pays most for what its own nature makes impossible.**
- A desert mining world: water, food, tech dear; ore cheap.
- A foundry: ore and alloys cheap or dear depending on its supply line; food and luxuries dear.
- A high-tech world: biosamples and rare metals dear; tech cheap.
- A farm world: tech, parts and medicine dear; food cheap.
- A gas platform: food and parts dear; gas cheap.
- A city: luxuries and fresh food dear; everything else normal.
- A monastery: rare materials dear.
- A frontier outpost: everything dear, but it saturates after one big delivery (doc 03).

> **[Accepted] R2:** the "dear where" rules above could be a lookup keyed on a location's profile and tags rather than prose. See section 16.3.


### 6.4 The chain, with the four loops you described **[N]**
Prices follow doc 03's formula (archetype modifier, scarcity, tech gap, tariff, risk premium, seeded drift). The point of the expansion is that **a careful player can chain systems**:

| Loop | Buy | Sell | Why it works |
|---|---|---|---|
| Food-ore-tech-city | Food at a farm world | Ore at a desert mine (they pay for food) | Then ore to a foundry; then tech to a city; the city pays for tech and sells luxuries |
| Bio chain | Biosamples from a garden world (lab needed) | Biochemicals to a research or high-tech world | A science-lab career |
| Gas and ice | Reaction gas from a platform | Foundry and frontier | A career with a skimmer or hold pod |
| Dark run | Contraband from a pirate hold | A blockaded border | Smuggler's high-risk loop |

Each loop crosses at least two sovereigns so tariffs and standing matter, as the factions doc says.

### 6.5 The supply check **[Accepted]**
Every build checks that every good has a producer within about six lane hops of every market (doc 04 §9), and that no good is always best (the Oolite lesson noted in doc 03). A *bulk* good stays cheap and low-margin; a *valuable* good needs capital and carries risk.

> **[Accepted] R5, R7, R8:** supply and demand as small numbers with reach (R5), tips and a black-market contact (R7), and acceptance tests so no single good or route dominates (R8). See section 16.3. **R7 was declined.**


---

## 7. Who controls what

### 7.1 Three layers **[Accepted]**
1. **Sovereign:** the power that owns the system (law, tariffs, fleet).
2. **Operator:** the faction that runs a location's market or yard (Agriculture Guild, Miners' Union, Foundry Consortium, brokers). It can differ from the sovereign.
3. **Presence:** overlays inside it (the Combine, Syndicates, Cold Choir shrines, Salvage Fleets). A system lists which are present and how strong (0 to 3).
Plus a **security** number (0 to 5) and a **contested** flag (two powers claim it; war events and blockade jobs).

### 7.2 Relations between the powers (settles a gap in `design-factions.md` §7) **[Accepted]**
A = allied, F = friendly, N = neutral, W = wary, H = hostile. The player's side first.

| | Haldmark | Arc Concord | Free Ports | Meridian | Verdant | Foundry | Tidal | Dustborn | Deepfolk | Frontier | Choir |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Haldmark** | n/a | H | F | W | F | F | N | N | N | H | N |
| **Arc Concord** | H | n/a | N | W | W | W | N | N | N | H | W |
| **Free Ports** | F | N | n/a | F | F | F | F | N | N | W | N |
| **Meridian** | W | W | F | n/a | F | N | N | N | N | W | N |
| **Verdant** | F | W | F | F | n/a | N | F | W | N | W | N |
| **Foundry** | F | W | F | N | N | n/a | N | W | F | W | W |
| **Tidal** | N | N | F | N | F | N | n/a | W | N | H | N |
| **Dustborn** | N | N | N | N | W | W | W | n/a | F | N | N |
| **Deepfolk** | N | N | N | N | N | F | N | F | n/a | W | N |
| **Frontier** | H | H | W | W | W | W | H | N | W | n/a | W |
| **Choir** | N | W | N | N | N | W | N | N | N | W | n/a |

Reading: the Arc Concord is at open war with Haldmark. The Free Ports are friendly to nearly everyone and carry the neutral trade. The frontier is hated by all, which supports pirate and slaver jobs. The Foundry sells to whoever pays but is wary of the Dustborn (the squeeze on ore prices, as the Miners' Union dislikes). These are starting points to adjust in play.

### 7.3 Standing and jobs **[CANON, extended]**
The slice already tracks standing with six trade factions and uses it for job pay and access (`design-draft-economy-careers.md` §3.6). The expansion keeps the same mechanism, adds the other powers as **bloc standing** (-5 to +5, doc 04 §11), and adds **access rules**: hostile standing closes a faction's boards and markets; a Haldmark-ward lane head asks for no papers; an Arc Concord gate does, unless you have a cover cargo.

> **[Accepted] R13:** Standing and Notoriety as two separate counters per trade faction, access tiers, and an optional Haldmark commission. See section 16.3.


---

## 8. Where the slice sits, and the first thirteen systems

### 8.1 The slice system, in the world **[Accepted]**
- It is a **neutral crossroads on Haldmark's border**, a treaty system the Free Ports League keeps open, where six peoples trade and none rules: a Free Ports hub, a Verdant farm world, a Foundry world, a Dustborn-style mining station, a Tidal habitat, a Choir waystation. That is why six factions are in one system.
- Its asteroid field is where the secret yard hid (the wreck on the map). The yard was Haldmark's, in a belt near a border treaty system: a good place to hide a yard.
- Haldmark has **no port** in it, and so the Command liaison reaches the Captain through Mandate jobs, not a base.
- Its mix is one belt (Rafe) and no giant on the lane map. That is the slice's choice, not a rule (4.3).
**Name [N, decided 2026-12-17]:** the slice system is **Grenzstern** (Border Star). The game data has no system name yet; add it when the map levels are built.

### 8.2 Twelve neighbours (working names)
Directions are relative; lane days are from the slice system's lane head (Haven unless noted). **All names and numbers are placeholders.**

| ID | Working name | Sovereign | Shape | Main places (types) | Job flavour | Lane days |
|---|---|---|---|---|---|---|
| S0 | Grenzstern | Free Ports (treaty) | Ray with side branches | L1, L3, L8, L12 (mining station), L5, L16 | Everything in the slice | n/a |
| S1 | Halden Gate | Haldmark | Stack (fortress and yard) | L19, L9, L21 | Mandate jobs, handler meetings, refugees, later blockade | 3 |
| S2 | Cairn | Haldmark | Ray | L9 (deep yard), L8-like works, L2 | Upgrades, bay swaps, the liaison | 7 |
| S3 | Vossen's Gap | Arc Concord | Twin | L19 (gate), L1-like trade post, Combine office | Customs, blockade runs, tracking Arc ships | 4 |
| S4 | Ceder | Arc Concord | Ray | L2 (capital city), L8, Combine seat | Espionage, assassins, hunters | 8 |
| S5 | Terrace | Verdant Compact | Ray | L3, L4 (garden moons), L13 (research) | Famine runs, biosamples, rescue, crash sites | 5 |
| S6 | Gloam | Deepfolk | Dark | L7, L11 | Ore, ceramics, silent running, spy-work | 6 |
| S7 | Ashfall | Dustborn Clans | Stack (giant with moons) | L6, L10, L11, L15 | Ore, gas contracts, strike jobs, salvage | 5 |
| S8 | Brine | Tidal Reach | Ray | L5, L17-lite (elixir dens), L2-lite | Elixirs, medicine, smuggling | 4 |
| S9 | Meridian Cross | Meridian Reaches | Twin | L2, L13, L1-like market | Courted by both sides: diplomatic runs | 5 |
| S10 | The Scatter | Frontier | Scatter | L17, L15, L18, wrecks | Piracy, slavers, drones, crash sites | 6 |
| S11 | Choir's Vigil | Cold Choir | Ray (far) | L16, L14 (relic tomb), L20 | Pilgrimage, tomb survey, Moon rumours | 7 |
| S12 | Lantern | Free Ports | Stack | L1 (big hub), L2 (nightlife), L13 | Gossip, handler, special jobs, luxury | 4 |

Why this layout makes political sense: Haldmark is on one side (S1, S2). The Arc Concord faces it across the treaty system (S3, S4), so the front is S3 and S1. The farms and the tidal peoples are neutral providers (S5, S8) who feed both. The industry and miners (S0, S7, S6) lie across the middle. The lawless frontier (S10) sits where nobody patrols, between the Arc Concord and the Dustborn. The Choir enclave is far out (S11) and the Free Ports run a second city (S12) as a gossip centre.

---

## 9. Ship pods and careers

### 9.1 Bays **[Accepted]**
The ship has **one expansion bay at the start**, and a **second bay is unlocked later** (by Renown 3 in a career, or by buying a yard conversion). This reconciles your notes: "only one ship upgrade at a time" holds at the start; "two potential pod installations" holds later. **[OPEN] O3.**
- A pod uses a bay. A bay can be swapped at a yard (Foundry, Haldmark) for money and days. A Reset wipes pods (complete Reset, **[CANON]**).
- Your example: a **medibay uses a bay**, so a ship with a medibay in its only bay has **no extra cargo pod** [N].
- The slice ship has the small cargo hold (16 crates) with a hidden void. A **cargo pod** adds more crates.

### 9.2 The pods **[N, listed; effects PROPOSED]**
| # | Pod | Room it opens (from the 22-room list) | What it unlocks | Crew who runs it | Cost and risk to carry |
|---|---|---|---|---|---|
| P1 | **Cargo extension** | Cargo Bay grows | Bulk and valuable goods; trade chains | Marsh | Slower, less manoeuvrable; the Snare is harder |
| P2 | **Medibay** | Sick Bay | Medical transport, rescue, cheaper crew injury repair [N], epidemic jobs | Vass | Uses the bay |
| P3 | **Science lab** | Science Lab (new room) | Biosamples and rare plants: collect, test for days, sell biochemicals [N] | Vass | Days spent in the lab; samples can be dangerous |
| P4 | **Brig** | Brig | Bounty hunting, prisoners, the accused held until a port | Okoye | Prisoners are a risk and a moral cost |
| P5 | **Scanning antenna array** | Sensor Room and antenna | Search and board, search and sabotage satellites, capture message drones, tracking [N] | Lindqvist, Kovac | Large heat signature when active |
| P6 | **Decryption core** ("GPU") | Decryption Core | Data retrieval and cracking intercepted transmissions [N] | Lindqvist and the Ship Mind | Power draw; the Ship Mind notices |
| P7 | **Mining laser and containment** | Mining control (small) | Ore mining in belts, three ore grades [N] | Teller | Claim disputes; the hold fills |
| P8 | **Smuggler's void liner** | Smuggler's Void (the hidden void grows) | More contraband, harder to find | Okoye, Marsh | A bigger void is found more severely |
| P9 | **Gas skimmer** (optional) | Skimmer bay | Reaction gas from giants | Teller | Dangerous passes; engine wear |
| P10 | **Passenger berths** (optional) | Berths | Transport people (Exposure rule) | Marsh | Passengers see the ship (**[CANON]** Exposure) |

### 9.3 Careers and pods **[CANON careers, PROPOSED pairing]**
The seven careers (Renown 0 to 5, board about 60/25/15 on/adjacent/wildcard). **[N]** "Career choices (pod installation type)".

| Career | Main pod | Second pod | Typical jobs | Plot gate it can pass (9.4) |
|---|---|---|---|---|
| Trader | P1 cargo | P7 mining, P9 gas | Shortage runs, ore and gas contracts, trade chains | Funds the others, no gate alone |
| Courier | None (speed) | P5 antenna | Sealed packages, message drones, deadlines | G2 (liturgy reading) with P6 |
| Transporter | P2 medibay | P10 berths | Rescue, evacuation, medicine, defectors | G1 (parasite assay) with P3 |
| Smuggler | P8 void liner | P1 cargo | Contraband, blockade runs, planetfall | G4 (reach the closed Moons) |
| Explorer | P3 lab | P5 antenna | Relic and tomb survey, biosamples, derelict raids | G1, G2 |
| Spy / Hacker | P5 antenna | P6 decryption | Drones, tracking, data retrieval, ledger copies | G1, G2 |
| Mercenary / Assassin | P4 brig | (Reck aboard) | Bounty, assassination, piracy, boarding | G3 (holding hosts) |

### 9.4 "Some careers may not be able to finish the game" [N]
The main plot needs a short list of things the player must be able to do **[PROPOSED]**; the pods and crew that make each possible decide who can finish.

| Gate | What it is | Needs | Careers that can do it |
|---|---|---|---|
| G1 | Identify a parasite host | An assay (P3 lab, Vass) or decrypted evidence (P6) | Explorer, Spy/Hacker, Transporter+lab |
| G2 | Read the Choir liturgy (the protocol) | Intercepts plus decryption (P5+P6) or Choir standing | Spy/Hacker, Explorer, Courier+P6 |
| G3 | Hold and move a captured host | A brig (P4) | Mercenary/Assassin |
| G4 | Reach the closed Moon relays | A blockade run or relic knowledge | Smuggler, Explorer |
| G5 | Keep the ship under long enough (Hearth power) | Moon trust | Anyone |

**No single pod clears every gate, so every career must change pods or take help.** Three ways to help **[PROPOSED]**: (a) swap the bay at a yard, or **[Accepted]** find an **abandoned asteroid station**, claim it and use it as storage (or be told where it is by Haldmark Command, which is how the rest then makes sense); (b) the second bay; (c) **Command lends a pod** for a Mandate job (Mandate jobs "ignore careers", **[CANON]**), so a pure trader can still finish, at the cost of Command's strings. Whether pure Trader or Courier should be able to finish **[OPEN] O4**.

> **[Accepted] R10, R14:** treat gates G1 to G5 as storylets with requirements (R10), and treat careers as bonuses, not locks (R14). See section 16.3.


### 9.5 Renown without pay **[N]**
"Save lives of slaves from slave trader. No money, just renown." **[Accepted]** a *Renown job* pays in standing and access: the Free-the-slaves job raises Transporter Renown and standing with the Free Ports, Verdant and the Choir and lowers it with the Syndicates and the Combine. It costs fuel and risks the ship, so the game must make sure the player is not forced into losing money on it.

> **[Accepted] R13:** separate Renown and Notoriety counters, and a "dark arrival" on Silent Running to reach a black market when markets are closed, give this section's renown-without-pay answer more depth. See section 16.3.


### 9.6 The Haldmark handler **[N]**
Your cafe scene: the Captain and a Haldmark officer, conspiratorial, an envelope pushed across a table. **[Accepted]**
- A **handler relationship** with one liaison (the game's Liaison Orla Brandt, **[CANON suggested]**) develops through chat; each meeting can open a paid job (take out satellites, smuggle weapons or tech for the war effort).
- Handler jobs run in a **cafe on a Free Port or Haldmark station** (S1, S2, S12) and always carry a decision.
- Money from the handler is a safety net for control work: "need to earn enough money not to go broke doing control jobs" [N]. Give handler jobs a floor payment that covers fuel.
- A liaison may be a parasite host in some Loops (**[CANON]**): the handler meetings are also where that risk lives.

> **[Accepted] R7, R13:** the handler's floor payment is supported by early-cash evidence from other games (R7), and an optional Haldmark commission would supply it as a state (R13). See section 16.3. **R7 was declined.**


---

## 10. Job families

### 10.1 The atoms and the fractal **[Accepted]**
Your note: "reproduce job and trade types, remove from some systems and add in others". To do that, build every job from a few **atoms** plus a **site**:

| Atom | Meaning |
|---|---|
| HAUL | Move goods or people from A to B |
| FETCH | Go to a site and bring something out |
| FIND | Locate a person, ship or item |
| WATCH | Observe or intercept without being seen |
| STRIKE | Disable, board or take |
| HIDE | Get something past a check |
| CURE | Bring aid to a place in need |

A job is **atom + site type (section 5) + trigger + pod or crew needed + payoff**. The same job shape appears at three scales (the fractal):

| Scale | Where | Time | Example (HAUL) |
|---|---|---|---|
| Local | Between places in one system | 1 to 4 days | Water from the ice moon to the desert mine |
| Regional | Between neighbouring systems | 3 to 10 days | Food from Terrace to Ashfall |
| Strategic | Across regions | 10+ days, or a campaign | A Mandate convoy through the front |

Only the numbers (pay, risk, deadline, headline) change. A system's **job set** is the list of atoms its location types make possible (the type table in section 5). So "remove from some systems, add in others" is just choosing the location types.

### 10.2 The triggers
Every job starts from one of five causes: **an imbalance** (a good dear in one place, cheap in another), **a hazard** (a crash, a famine, a blockade), **a conflict** (two factions), **a secret** (someone wants it hidden) or **a handler** (Command or a patron). This keeps jobs tied to the world, as doc 03 §5.6 says of world events.

> **[Accepted] R9, R10:** one seeded job director could draw all five triggers (R9), and each job and gate could be a storylet record with requirements and callbacks to the Ship Log (R10). See section 16.3.


### 10.3 The catalogue **[N, organised]**
Your listed ideas, assigned to a career, an atom, a pod and a site. "Min" is a named minigame (section 11). Pay bands are relative to a plain cargo run (x1): low (<x1), mid (x1 to 2), high (x2 to 4), very high (x4+).

| Id | Job | Career | Atom | Pod / crew | Starts at | Minigame | Pay band | Standing and consequence |
|---|---|---|---|---|---|---|---|---|
| J01 | Cargo run | Trader | HAUL | Cargo | Any market | None | x1 | Faction standing |
| J02 | Shortage and relief runs | Trader | HAUL | Cargo, Marsh | Famine or strike places | None | mid | Standing; fair prices |
| J03 | Ore and gas contracts | Trader | HAUL+FETCH | P7 / P9 | Mining, platforms | Mining? | mid | Union and Foundry standing |
| J04 | **Emergency medicine delivery** [N] | Transporter | CURE | Medibay or hold | Refugee, farm, hub | None | mid | Standing with Guild and charity |
| J05 | Evacuation and refugee transport | Transporter | HAUL | Berths | Border, war places | None | mid | Exposure risk |
| J06 | Lifepod pickup | Transporter | FETCH | Medibay | Lanes, crash sites | Rescue | low | Renown |
| J07 | **Venting-wreck rescue** [N] | Transporter | FETCH | Medibay, Vass | Crash sites, derelicts | Rescue (M3) | mid | Crew decision (oxygen pipe snags) |
| J08 | **Free the slaves** [N] | Transporter | STRIKE+HAUL | Brig or berths, Okoye | Penal colonies | Boarding (M6) | none | Renown only (9.5) |
| J09 | Defector or witness extraction | Transporter | HAUL | Berths | Cities, forts | None | high | Exposure |
| J10 | **Tomb survey** (photographs of hieroglyphs, retrieve tech) [N] | Explorer | FETCH | Antenna, lab | Relic sites | Survey | mid | Choir standing; Combine anger |
| J11 | **Derelict raid** (tech at a crash site) [N] | Explorer | FETCH | Hold, Teller | Derelicts | Raid (M3) | mid | Rival salvage crews |
| J12 | **Biosample collection** (lab days, sell biochemicals) [N] | Explorer | FETCH | P3 lab, Vass | Garden worlds | Hazard events | high | Rare finds; samples can hurt |
| J13 | Lane and heat survey | Explorer | WATCH | Antenna | Any | None | low | Data cores |
| J14 | **Capture a message drone** [N] | Spy/Hacker | FETCH | P5, Lindqvist | Lanes | Tracking (M1) | mid | Legal risk |
| J15 | **Data retrieval and decryption** [N] | Spy/Hacker | WATCH | P5+P6 | Relays, ship worlds | Decryption (M7) | high | Power draw; the Ship Mind |
| J16 | **Track a ship while under** [N] | Spy/Hacker | FIND+WATCH | Kovac | Ports | Tracking (M1) | high | Report to Haldmark control |
| J17 | **Plant or remove satellites** (take out satellites) [N] | Spy/Hacker | STRIKE | P5, Teller | Listening posts | Sabotage | high | Legal; Haldmark job |
| J18 | **Search and board** [N] | Spy/Hacker or Merc | FIND+STRIKE | P5, Rauth | Lanes | Tracking then Boarding | high | Witnesses |
| J19 | **Search and sabotage** [N] | Spy/Hacker | FIND+STRIKE | P5 | Lanes | Tracking | high | Heat, hunters |
| J20 | Ledger copy, plant, intercept | Spy/Hacker | WATCH | Cover | Cities, ports | Dialogue | mid | Faction standing (existing) |
| J21 | **Handler job** (satellites, weapons or tech for the war) [N] | Spy/Hacker | Mixed | Varies | Cafes | Decision | mid to high | Handler trust |
| J22 | Smuggling past customs | Smuggler | HIDE | Void | Any | Inspection | high | Contraband risk (existing) |
| J23 | **Blockade run and dangerous planetfall** [N] | Smuggler | HIDE+HAUL | Void, Kovac | Border, war places | Planetfall (M4) | very high | Heat; loss of the ship in failure |
| J24 | Contraband pickup | Smuggler | FETCH | Void | Pirate holds | None | mid | Syndicate standing |
| J25 | **Assassin job** (follow a person, then the mark) [N] | Mercenary | FIND+STRIKE | Reck | Cities, stations | Shadowing (M2) | very high | Witnesses, rumours, crew refuse |
| J26 | **Bounty hunter** | Mercenary | FIND+STRIKE | P4 Brig, Okoye | Anywhere | Boarding or fight (M6) | high | Prisoners aboard |
| J27 | **Piracy**: lie in wait, Snare, board, take the ship, sell it [N] | Mercenary | STRIKE | Rauth, Reck | Lanes | Intercept (M1) then Boarding (M6) | very high | Standing falls if caught; **sell at a pirate or Free Ports ship market** |
| J28 | Lie in wait for a ship and steal a **VIP, vital cargo, information or weapon** [N] | Mercenary | STRIKE+FETCH | Same | Lanes | Same | high | Moral weight |
| J29 | Escort and decoy | Mercenary | HAUL | Kovac | Any | None | mid | Hunters follow you |
| J30 | Guard against assassins | Mercenary | HIDE | Okoye | City, station | Fight (M6) | mid | Debt-driven (existing) |
| J31 | Choir pilgrimage and relic offering | Explorer | HAUL | None | Monasteries | None | mid | Choir standing |
| J32 | Moon trials | Plot | FETCH | Varies | Anchors | Special | n/a | Story |
| J33 | **Unlisted jobs from gossip** [N] | Any | Varies | Varies | Nightlife | Varies | high | Heard only after a night out (10.4) |
| J34 | Ambassador favours | Any | Varies | Varies | Embassies | Decision | mid | Standing |

> **[Accepted] R11, R12, R15:** write each decision moment as a template with named roles (R11), show one special option per crew member present (R12), and add a heat and fuel profile column to this catalogue (R15). See section 16.3.


### 10.4 Night on the town **[N, planned]**
When the crew take a night in a city or station, the game rolls on what they hear: **special jobs not on the board, rumours of trade routes, and a chance that an assassin has found you** (the earlier plan's rumours table already lists "crew spend a day in bars to learn of jobs", doc 03 §7). Each populated location has a **night venue** (nightclub, cafe, bar). The scenes need images: dancers, a cafe, a back room.
- Crew who come along change the odds (Marsh raises morale; Okoye lowers the ambush chance; Reck finds work faster).
- If an ambush comes, it becomes a **fight minigame (M6)**.

> **[Accepted] R7, R9:** a night out is also where the player finds a black-market contact (R7), and where the job director rolls its incidents (R9). See section 16.3. **R7 was declined.**


---

## 11. Minigames **[N, organised; designs PROPOSED]**
All of them follow the existing rule **[CANON]**: always skippable with a costly guaranteed result, odds shown as bands, and never a shooting screen.

| # | Name | What it is | Input | Success and failure | Needs |
|---|---|---|---|---|---|
| M1 | **Tracking and surfacing** | While under, follow a ship's signal; keep your marker on a moving point while ascending towards a moving radar blip; then surface in front of it | Mouse or keys to hold the marker | Hold it: the Snare lands. Drift: the target escapes or sees you; heat flares | Radar image, sound |
| M2 | **Shadowing** | Follow a person through a city or station: a series of images and choices, then the mark | Choices | A wrong choice alerts them or draws the law | Image set per route |
| M3 | **Wreck rescue and raid** | Position the ship at the wreck, go aboard, make choices (an oxygen pipe snags: go back or press on); collect survivors or tech | Choices, a positioning step | Cost: crew injury, oxygen, time | A wreck image, venting gas effect |
| M4 | **Planetfall under** | Hold the ship in the centre of the frame as it tries to move wildly; for blockade runs and dangerous landings | Hold-in-frame | Very high reward if it holds; lost cargo or ship if it fails | Planet-descent image and sound |
| M5 | **Inspection** | Hide, bluff or bribe (existing) | Choice | Existing | Existing |
| M6 | **Blade fight and boarding** | Each side has swords and personal shields. Given the terrain, the player sets crew positions and vectors; when close the fighters swing; points for holding high ground; good fighters swing faster; the other side loses points per swing | Placing crew, setting vectors | Win by points; a crew number below full still fights | Terrain images; **cost in bays**: a medibay uses the only bay (cheaper injury repair) |
| M7 | **Decryption** | Break a message; a stronger core shortens it | Puzzle or timing | Data gained; may alarm the sender | Core pod (P6) |

Notes: M6 doubles as ship boarding [N] (boarding is already in the game as decisions; the minigame makes it richer). M6 supports the canon: shields stop guns, so it is blades. **[Accepted] O9** (how many fight).

> **[Accepted] R16 to R19:** fold the minigames into the existing scene engine (R16); plan, preview and commit for M6 (R17); changing inspection rules for M5 (R18); elimination cards and a console puzzle for M2 and M7 (R19). See section 16.3.


---

## 12. What the main story needs from the world

The world has to serve the plot without forcing it **[PROPOSED]**. Needs:
1. **Haldmark-ward places** (S1, S2) for the liaison, Mandate jobs, upgrades and the blockade event that comes later.
2. **Arc Concord places** (S3, S4) for the Combine, hunters and the enemy leaders (observe habits, locations; track a ship into a station).
3. **A Cold Choir chain** (S11 and shrines) leading to the Moon relays; the liturgy is a protocol.
4. **Seven chord worlds** (**[CANON]**, accepted for now) for the Harmonic, each in a different region, so the player must cross factions.
5. **Parasite host evidence:** places where an assay can be done (research stations, labs) and hosts who can be found (cities, capitals).
6. **Moon anchors:** five places never re-rolled.

Once the systems and owners in section 8 are agreed, the main plot (the order of those needs) can be laid over them, as you planned.

> **[Accepted] Plot guard:** every suggestion in section 16 must be checked against these needs before it is adopted. Section 16.4 lists ideas from other games that were left out to protect them.


---

## 13. Zoom and the map **[N, planning only]**
- **Galaxy view:** colour by sovereign; show the front (contested systems), lane heads, and rumours. Zoom to a region.
- **Cluster view:** lanes with days, system icons coloured by sovereign, small marks for jobs, debts and handlers (the slice already draws these on its system map).
- **System view:** what exists now, with orbit bands drawn lightly so shapes (3.3) read; days between places; the sun and the sun passages.
- **Location view:** the pages the game already has (Dock, Market, and so on), plus night venue and special rooms.
- Cross-level rules: zooming keeps one selected item (a job, a debt); the ship marker shows its place at every level; lane travel appears as a day count between clusters. Pictures and music follow the zoom (the music wiring already reads the screen).
**[OPEN] O8:** whether the player can plan a multi-system route in one command.

> **[SUGGESTED] Evidence gap:** I found no authoritative source on the best number of zoom levels for a 2D strategy map, so this section has no outside support. See 16.7.


---

## 14. Open questions (everything that needs you)

| # | Question | My recommendation |
|---|---|---|
| O1 | ~~What is the slice system called?~~ | **Decided: Grenzstern** (Border Star) |
| O2 | Is 13 systems the right first step? | Yes, then grow **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O3 | One bay at the start and a second later, or two from the start? | One, then a second bay at Renown 3 (9.1) **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O4 | Can a pure Trader or Courier finish the game? | Yes, through Command-lent pods on Mandate jobs (9.4) **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O5 | Does geography stay fixed per game number, with politics re-rolling each Loop? | **Decided: yes.** There is no reason to change the map between Resets (4.5) |
| O6 | Which careers are added beyond the seven (a Prospector/Miner)? | Keep seven; mining sits under Trader/Explorer **[Decided 2026-12-17: the operator accepted this recommendation; superseded 2027-01-01 by `plan-g90-command-and-the-rigs.md`: mining and gas skimming are careers of their own]** |
| O7 | ~~Treat the one-bulk-body rule as hard or soft?~~ | **Decided: the rule is declined; real system data wins (4.3)** |
| O8 | Multi-system route planning in one command? | Later; not in the first expansion **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O9 | How many people fight in a boarding or sword fight? | **Decided: set by the size of the boarded ship** (all aboard for a freighter or transport; a limit for a pinnace or sloop) |
| O10 | Slave-rescue, assassination and piracy: what content line is acceptable? | Keep consequences visible; no graphic content (the tone is "16+") **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O11 | Does the Combine have non-enemy work? | Yes: commercial jobs on neutral systems, with inspection **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O12 | Does the war front move during play (blockade after a point)? | Yes, as in doc 04 §5.4 and your earlier notes **[Decided 2026-12-17: the operator accepted this recommendation]** |

> **[SUGGESTED]** Section 16.5 adds questions O13 to O20, raised by the suggestions. The original O1 to O12 above are unchanged.


---

## 15. What comes next, in order

1. **You review this document.** Mark anything you disagree with, and answer O1 to O12.
2. **Fix the rule table (4.4) and the faction relations (7.2)**; they are the base for everything else.
3. **Write the location catalogue as data:** one entry per type with makes, needs, venues and job atoms.
4. **Lay out the first 13 systems** (section 8): bodies, tags, lanes, owners, and a short story note per place (history, insurgency, speciality, rare chemicals, food, in line with your notes).
5. **Price the world:** build the supply check (6.5) and a small simulation of the trade loops (6.4) before any art.
6. **Fix the job list** per career and pod (10.3), then write each job's trigger, site and consequences.
7. **Only then plan images:** the plan, tiered as doc 04 §8 describes: hero art for anchors and key places, archetype pools for the rest, with overlays for faction and palette. A rough list of image needs *per location* (market, dock, night venue, planet from space, station exterior, jobs office, cafe) and *per job* (sections 10 and 11) can be counted once step 4 is done. Doc 04 already estimates about 1,300 images for thousands of systems; for 13 systems with 60 locations the need is a few hundred.
8. **Then the main plot** over the finished map (section 12), and only then the build plan, with one feature per plan document as now.

Nothing in this plan changes the built game. The slice stays as it is.

> **[SUGGESTED]** Section 16.6 shows which suggestions belong to which step of this list.

---

## 16. Suggestions from comparable games (from comparable games, 2026-12-17)

**Rules for using this section:**
1. **Nothing here is decided.** Every item is tagged **[SUGGESTED]**. The operator marks each one Adopt, Try or Drop; "Recommend" is only a recommendation. Sections 1 to 15 change only when that happens.
2. **Canon wins.** If a suggestion collides with a **[CANON]** point (no ship battles, shields stop guns, Resets re-roll politics but never anchors, the game owns the facts and the LLM owns the wording, every minigame is skippable, tone is 16+), the suggestion loses. Section 16.4 lists ideas from other games that were deliberately left out for that reason.
3. **Prefer the cheapest form of each idea.** The team is two part-time people (`design-draft-tech-and-budget.md`). Cost labels: **S** = hours of data or document work; **M** = days of design plus some code; **L** = weeks, mostly writing.
4. **Evidence rule.** A link means the point comes from that page. Anything without a link is my own design judgement. Numbers taken from another game are that game's numbers, not recommendations; where I propose a Test Depth number it is marked **placeholder**.
5. **Keep the unique parts unique.** Use the Test Depth filter (16.2) before adopting anything.

### 16.1 What the research covered

| Game or source | What it is | What it informs here |
|---|---|---|
| [Traveller SRD](https://www.traveller-srd.com/core-rules/world-creation/) | The classic tabletop space-trading ruleset | Building a world from a few linked numbers, trade codes, starport classes, supplier-finding |
| [Stars Without Number world tags](https://chartopia.d12dev.com/chart/46147/) | A sandbox sector generator built from tags | The format for system hooks (4.1) |
| [Elite Dangerous background simulation](https://edfieldmanual.com/wiki/Background_Simulation) | Factions, states and a daily update | Trade and security states, state timers (4.1, 6, 7) |
| [Starsector economy](https://fractalsoftworks.com/2017/09/19/economy-outposts/) and [reputation](https://starsector.fandom.com/wiki/Factions) | Abstract supply and demand; faction standing tiers | Supply check (6.5), standing and access (7.3, 9.5) |
| [Oolite economics](https://wiki.alioth.net/index.php/Economics) | A long-running Elite-style economy and its known flaws | Acceptance tests for the trade loops (6.5) |
| [Star Traders: Frontiers](https://www.rockpapershotgun.com/star-traders-frontiers-review) and [Space Rangers 2](https://rpgcodex.net/content.php?id=126) | Career-based space games with text events | Careers, crew-gated events, trade tips (9, 10) |
| [Sunless Skies](https://techraptor.net/gaming/reviews/sunless-skies-review-hello-again-delicious-friend) and [Fallen London storylets](https://emshort.blog/2016/04/12/beyond-branching-quality-based-and-salience-based-narrative-structures/) | Resource-pressure exploration; quality-based narrative | Job and gate design (9.4, 10), the cost of every trip |
| [FTL](https://gameindustrylibrary.com/documents/ftl-faster-than-light-postmortem-designing-without-a-pitch), [RimWorld](https://teemo.dev/game-design/rimworld/systems/the-ai-storyteller/) and [Wildermyth](https://www.wildermyth.com/wiki/Event_Types) | Event writing, event directors, cast-in-roles stories | Job director, writing budget (10) |
| [Fallout: New Vegas reputation](https://fallout.wiki/wiki/Fallout:_New_Vegas_Reputation) | Fame and infamy tracked separately per faction | Renown without pay (9.5) |
| [Papers, Please](https://www.gamestudies.org/1701/articles/morrissette/index.html), [Frozen Synapse](https://en.wikipedia.org/wiki/Frozen_Synapse), [Hacknet](https://store.steampowered.com/app/365450/Hacknet/) | Inspection, plan-then-resolve tactics, terminal hacking | Minigames M5, M6, M7 (11) |
| [Kate Compton on generators](https://www.galaxykate.com/buildagenerator-kcompton.pdf) | Why large procedural worlds feel samey | Generator guardrails (4.4, 15) |

### 16.2 The Test Depth filter

Before adopting any suggestion, score it against the five things that make this game itself (from the Design Bible pillars and the Cosmology doc).

| # | Question | Why it matters |
|---|---|---|
| F1 | **Heat:** does it touch the dive, surface and heat rhythm? | Heat is the clock. A job or system that ignores it is generic space-trader furniture. |
| F2 | **Crew:** does a named crew member change what you can do or see? | One ship, known intimately. |
| F3 | **Spy:** does it feed the spy case (opportunity sets, traces) or give the spy somewhere to hide? | A fresh, fair deduction every Loop. |
| F4 | **Words:** can the game own the facts and the LLM own only the wording? | Keeps the no-LLM path working. |
| F5 | **Loop:** does knowledge carry across a Reset while the content re-rolls? | Knowledge is the only progression that survives. |

Each suggestion below lists its score (for example F1, F2, F5). An idea that scores none is the kind of thing any space game has. The ones that score three or more are worth the most.

### 16.3 The suggestions

#### At a glance

| ID | Suggestion | Fits section | Cost | Filter | My recommendation |
|---|---|---|---|---|---|
| R1 | System hooks as world tags with five prompt lists | 4.1, 8.2 | S | F3, F4 | Adopt |
| R2 | Compute each location's type from a short numeric profile | 4.4, 5, 6.3 | M | F4 | Try |
| R3 | Port quality, hazard and zones as plain numbers | 4.1, 7.1 | S | F1 | Adopt (port, hazard); Try (zones) |
| R4 | Generator guardrails: signatures, deal-breakers, sameness check | 3.2, 4.4, 15 | S | F5 | Adopt |
| R5 | Supply and demand as small numbers with reach | 6.5 | M | F4 | Try |
| R6 | Trade and war states as timed state machines | 4.1, 6, 7 | M | F5 | Adopt |
| R7 | Finding suppliers, tips and a black-market contact | 6.4, 10.4 | S to M | F2, F3 | Adopt |
| R8 | Acceptance tests for the economy | 6.5 | S | F4 | Adopt |
| R9 | A job director that paces trouble | 10 | M | F1, F5 | Adopt |
| R10 | Jobs and gates as storylets with qualities, plus callbacks | 9.4, 10 | M | F5, F4 | Adopt |
| R11 | Cast crew into roles; budget the writing | 10.3 | L | F2, F4 | Adopt |
| R12 | Crew-gated options on every decision | 10.3 | S | F2, F3 | Adopt |
| R13 | Renown and Notoriety as separate counters; dark arrival; commission | 7.3, 9.5, 9.6 | M | F1, F5 | Adopt (counters, dark arrival); Try (commission) |
| R14 | Careers as soft specialisations | 9.3, 9.4 | S | F2 | Adopt |
| R15 | A heat and fuel profile for every job | 10.3 | S | F1, F2 | Adopt |
| R16 | Fold the minigames into the existing scene engine | 11 | saves M to L | F1, F2, F3 | Adopt |
| R17 | Plan, preview, commit for the blade fight | 11 (M6) | M | F2 | Try |
| R18 | Inspection with changing rules | 11 (M5) | M | F1, F3 | Try |
| R19 | Elimination-card and console shapes for M2 and M7 | 11 | S to M | F2, F3 | Try |

#### A. Building worlds (sections 3 to 5)

**R1. System hooks as world tags [SUGGESTED]**
- **The gap:** section 4.1 allows 0 to 3 story **Hooks** per system but gives them no format.
- **What other games do:** Stars Without Number gives each world one or two tags, and every tag carries lists of enemies, friends, complications, things and places ([Chartopia tag table](https://chartopia.d12dev.com/chart/46147/)). Typical tags include Cold War, Gold Rush, Heavy Industry (whose text notes "fragile production chains"), Pleasure World, Pirate Lair, Black Market and Criminal Meet ([tag list](https://lairoftheduskwitch.bearblog.dev/list-of-planet-tags-skwn/)).
- **Suggestion:** make a Test Depth tag one data record: name, which location types may carry it, which job atoms it adds or removes (10.1), which trade state it nudges (R6), and five short prompt lists (who profits, who objects, what goes wrong, what is here, where the scenes happen). The LLM receives the lists as context; the game still owns the facts.
- **Starter set**, placed on the working systems of 8.2. The first seven names are the Stars Without Number tag names; the last three are my own wording and may overlap other published tags.

| Tag | Where it could sit | What it changes |
|---|---|---|
| Cold War | S1 Halden Gate, S3 Vossen's Gap | Customs gate, tracking jobs, blockade runs |
| Heavy Industry | S2 Cairn, Kilnholm | Parts and alloys cheap; a strike or fault breaks the chain (B7) |
| Gold Rush | A fresh belt find at S7 Ashfall | Ore grades shift; claim-jump jobs; prospectors fill the bar |
| Pleasure World | S12 Lantern | Nightlife, gossip jobs, luxuries in demand (B8) |
| Pirate Lair | S10 The Scatter | Piracy contracts, ship sale (J27) |
| Black Market | S8 Brine | Contraband sellers and buyers (see R7 below) |
| Criminal Meet | Back rooms at S12 Lantern or Haven | Informants, handler meetings (9.6), the spy's contacts |
| Refugee Flood | S1 Halden Gate (L21) | Evacuation jobs, Exposure risk (J05) |
| Quarantine | S5 Terrace after a plague state | Medicine runs; closed ports; the lab matters (P3) |
| Pilgrim Traffic | S11 Choir's Vigil | Choir standing jobs; relic offerings (J31) |

- **Rule D3 stays:** at most one story-bearing hook per system. Tags that only add flavour do not count against D3.
- **Fit:** 4.1 Hooks, D3, 8.2. **Cost:** S. **Canon risk:** none. **Filter:** F3 (Criminal Meet is where informants live), F4. **Recommend:** Adopt.

**R2. Compute each location's type from a short profile [SUGGESTED]**
- **What other games do:** Traveller generates a world from a few linked numbers (size, atmosphere, hydrographics, population, government, law level, technology, starport) and then reads **trade codes** off the numbers. For example, Agricultural needs atmosphere 4 to 9, hydrographics 4 to 8 and population 5 to 7; Asteroid is size 0; Desert is hydrographics 0 ([Traveller SRD, world creation](https://www.traveller-srd.com/core-rules/world-creation/)). In its trade rules, trade goods are usually only found on a world with a matching trade code, and illegal goods only through a black-market supplier ([Traveller SRD, trade](https://www.traveller-srd.com/core-rules/trade/)).
- **Why it matters here:** rules B1 to B10 are the same idea written as prose. If each location carries a few small numbers, the type (L1 to L23), the tags (R1) and the "dear where" table (6.3) can be computed, and the 4.4 rules become checks the headless validator can run.
- **Suggestion:** a profile of about six small numbers per location (Size, Air, Water, Population, Tech, Law), plus port quality (R3). A rough crosswalk of your types to Traveller-style codes:

| Test Depth type | Traveller-style code it resembles |
|---|---|
| L3 Farm world | Agricultural |
| L2 City world | High Population, Rich |
| L5 Ocean world / habitats | Water World, Fluid Oceans |
| L6 Desert mining world | Desert (plus a mining tag) |
| L8 Foundry world | Industrial |
| L11 Ice moon station | Ice-Capped |
| L12 Asteroid belt | Asteroid |
| L7 Dark deep mine | Vacuum, Poor |
| L4 Garden world (empty) | Garden with population zero (no Traveller equivalent; keep it as your own category) |

- **Do not copy numbers.** The Traveller page I read did not include the price-modifier tables, so derive Test Depth's from your own section 6.3.
- **Gas giants:** in Traveller a system lacks a gas giant only on a 2d6 roll of 10 or more (about one in six), because giants are fuel sources ([Traveller SRD](https://www.traveller-srd.com/core-rules/world-creation/)). With rule G1 declined (4.3), Test Depth can follow the same pattern: giants are common and L10 (gas platform) keeps the fuel role.
- **Cost:** M. **Canon risk:** none (4.4 stays as the rules; the profile is how they are tested). **Filter:** F4. **Recommend:** Try, as part of step 3 of section 15.

**R3. Port quality, hazard and zones as plain numbers [Accepted]**
- **Port quality.** Traveller rates starports from A (best) to E, with X for none; the class changes supplier-finding odds (+6 for class A, +4 for B, +2 for C) ([Traveller SRD, trade](https://www.traveller-srd.com/core-rules/trade/)). Add **Port quality 0 to 5** to 4.1, separate from Security: it sets repair and upgrade availability (a bay swap needs 4 or more), fuel quality, mooring price and how quickly a contact can be found (R7).
- **Hazard.** In Starsector a planet's hazard rating directly multiplies monthly upkeep costs ([Starsector wiki](https://starsector.fandom.com/wiki/Colony)). One **Hazard multiplier** per location (hot and far bands high, temperate low) would scale mooring, repair and fuel costs, and fit your existing heat bands (4.2).
- **Bases and zones.** Traveller marks worlds with Naval, Scout, Research, Consulate and Pirate bases, and with Amber (be careful) or Red (travel forbidden) zones ([Traveller SRD](https://www.traveller-srd.com/core-rules/world-creation/)). Your types already cover most bases (L9, L22, L13, L17). The Consulate is a useful model for the ambassador favours (J34). Amber and Red could be a cheap way to flag quarantine, blockade and closed-relay systems on the map.
- **Cost:** S. **Canon risk:** none. **Filter:** F1 (hazard ties into heat). **Recommend:** Adopt port quality and hazard; Try zones.

**R4. Generator guardrails: signatures, deal-breakers and a sameness check [Accepted]**
- **The risk:** Kate Compton calls it the "10,000 bowls of oatmeal" problem: a generator can make huge numbers of mathematically different results that a player sees as the same. She separates content that merely feels unlike the last item from content that is memorable, notes that not everything needs to be memorable, advises listing desirable properties and **deal-breakers**, and points out that tile-based methods work because the tiles are pre-authored ([Compton](https://www.galaxykate.com/buildagenerator-kcompton.pdf)).
- **Why it matters here:** geography is fixed per game number (4.5), so players will learn the 13 systems. Each needs to be recognisable, and knowledge of them is progression (F5).
- **Suggestion:**
  1. Give each of the 13 systems one hand-authored **signature**: an image, a recurring person, a sound cue or a rumour that is only true there. The tiered image plan in step 7 already points this way.
  2. Make the **Hard rows of 4.4 plus the supply check (6.5)** the deal-breaker list for the headless validator.
  3. Add a **sameness check**: no two systems in a cluster share both a job set and a tag set; any three locations a player visits in a row include at least two different types. Both thresholds are **placeholders**.
- **Cost:** S. **Canon risk:** none. **Recommend:** Adopt.

#### B. Economy (section 6)

**R5. Supply and demand as small numbers with reach [Accepted]**
- **What Starsector does (2017 developer post):** supply and demand sit on an abstract scale topping out around 10; a source meets demand up to its supply value without being used up; shipping capacity limits each transaction; markets supply each other when the distance is within their combined reach; unmet demand means higher prices and surplus means lower; waystations extend reach; the calculation settles quickly ([Fractal Softworks](https://fractalsoftworks.com/2017/09/19/economy-outposts/)).
- **Suggestion:** give each location a supply and a demand number (0 to 10) per good, taken from the make-and-need tables in 5 and 6.2. Lane heads carry a reach in days. Price is the doc 03 formula plus a term for unmet demand or surplus. The supply check in 6.5 becomes the same calculation.
- **Benefits:** the player can be told why a price is high ("demand 6, local supply 1, nearest supplier two jumps away"); blockade and strike jobs have visible weak points to attack; L22 waystations map directly to Starsector's waystations; the headless simulation stays fast.
- **Caution:** the post dates from 2017 and the game has changed since; take the shape, not the numbers. **Cost:** M. **Canon risk:** none. **Recommend:** Try inside the 6.5 simulation before committing.

**R6. Trade and war states as timed state machines [Accepted]**
- **What Elite Dangerous does:** economic states (Boom, Bust, Investment, Famine, Outbreak, Drought, Infrastructure Failure) and security states (Civil Liberty, Civil Unrest, Lockdown, Pirate Attack and others) change the missions on offer and market behaviour. States can be pending, active or recovering, with their own triggers, durations, priorities and cooldowns, applied at a daily update ([Elite Dangerous Field Manual](https://edfieldmanual.com/wiki/Background_Simulation)).
- **Suggestion:** define every state in 4.1's Trade state list (peace, famine, strike, blockade, plague, war surge, harvest) as one record: trigger, duration in days, recovery period, cooldown, job set changes, price changes and a news headline. Run them at the game's day tick. Seed them per Loop so they re-roll with politics, as 4.5 already says.
- **War as a timed state.** In Starsector, wars last six months to a year, and a commissioned player's standing with the other side returns to its earlier value minus 20 afterwards ([Starsector wiki](https://starsector.fandom.com/wiki/Factions)). Treat the front (C7, O12) the same way: contested systems have a start and an end, and the canon blockade event overrides the timer.
- **Do not copy** Elite's shared, multiplayer scale: there the whole player community moves faction influence. Here the player is one ship, so a delivery should change one market's state a little, never a faction's fate.
- **Cost:** M. **Canon risk:** none. **Filter:** F5. **Recommend:** Adopt.

**R7. Finding suppliers, tips and a black-market contact [Declined]**
- **Declined by the operator, 2026-12-17.** No tips system and no black-market contact. Contraband is not gated behind a found contact; the nightlife and informant uses stay as in 10.4 without it. The early-cash question for pure Traders is handled by the handler's floor payment (9.6) alone. The evidence below is kept for the record.
- **What other games do:** in Traveller, finding an ordinary supplier takes 1 to 6 days and the starport class modifies the roll; a black-market supplier needs a different skill (Streetwise); repeated searches in a month are penalised ([Traveller SRD, trade](https://www.traveller-srd.com/core-rules/trade/)). Sunless Skies ports offer **Bargains** and **Prospects**, and the review notes that trading is how a new player affords the fuel and supplies for story quests, and that the game does not allow bargaining en masse ([TechRaptor](https://techraptor.net/gaming/reviews/sunless-skies-review-hello-again-delicious-friend)). In Space Rangers 2, news, trader tips and officials help find opportunities, and a profitable route can stop paying as supply and demand move ([RPG Codex](https://rpgcodex.net/content.php?id=126)).
- **Suggestion:**
  1. A **Tip** is a small card: good, from, to, expiry day, source (crew member, handler, bar, news) and reliability. A market lets the player act on only a few per visit.
  2. **Contraband** can only be bought through a **contact**, found by a night on the town (10.4) or at a pirate hold (L17). This gives nightlife an economic role and gives informants a place to be (F3).
  3. This supports the handler's **floor payment** (9.6): the economy simulation in `design-draft-economy-careers.md` found jobs-only players in debt in 16% of runs, and Sunless Skies shows the same early cash squeeze.
- **Cost:** S to M. **Canon risk:** none. **Filter:** F2 (the crew member who supplied the tip), F3. **Recommend:** Adopt.

**R8. Acceptance tests for the economy [Accepted]**
- **What went wrong in Oolite:** in the vanilla trade model a few goods dominate profits; community proposals try to vary both price and availability to cut "milk runs"; one proposed model let prices drift towards zero while quantities stayed fixed ([Elite Wiki: Economics](https://wiki.alioth.net/index.php/Economics)). The same page argues that basic food is mostly made locally, so traded food is really specialty or luxury food, which matches your split of staples and fresh produce (6.1).
- **Suggestion:** turn the "no good is always best" line in 6.5 into automatic tests for the headless simulation. All numbers are **placeholders**:
  - No good is the best pick on more than about 25% of days.
  - The best route changes at least every 10 days.
  - Prices mean-revert: none reaches zero or runs away over 365 simulated days.
  - Every good is the best choice somewhere.
  - Doc economy found technology goods were about half of all picks in two setups; make that the failing case.
- **Cost:** S. **Canon risk:** none. **Recommend:** Adopt.

#### C. Jobs, careers and pacing (sections 9 and 10)

**R9. A job director that paces trouble [Accepted]**
- **What RimWorld does:** an event director chooses incidents from a weighted pool and paces them. In one analysis of its code, three presets differ mainly in timing: a 10.6-day cycle with 1 or 2 major threats, a 16-day cycle with exactly one major threat in 8 "on" days followed by 8 quiet days, and a random roll with a mean gap of 1.35 days that forces a major threat after 13 quiet days. The threat budget comes from the colony's wealth and population, is eased by a starting factor (0.7 for the first 10 days, rising to 1.0 by day 40) and by an adaptation factor that falls after colonists are downed. The pool also contains positive incidents ([Game Design Lab analysis](https://teemo.dev/game-design/rimworld/systems/the-ai-storyteller/)). Numbers may differ by game version.
- **Suggestion for Test Depth:** the job board, the night-on-the-town rolls (10.4), debt collectors, assassins, inspections and ship faults are all the same kind of thing: incidents. Let one seeded director draw them.
  - **Budget** from ship wealth (cargo and pods), debt, crew condition and the Pursuit or Attention meter.
  - **Starting factor** for Loop 1 only: a gentle first stretch. Later Loops shorten it, matching the faster prologue in the Cosmology doc.
  - **Adaptation:** after a bad stretch, trouble eases; after a smooth one, it builds.
  - **Pool:** both trouble and windfalls (a tip, a friendly port, a find), so the director is a story generator and not only a difficulty ramp.
  - **Mandatory beats** from the plot stay outside the director (play-structure doc, section 6).
  - **Determinism:** output must stay a function of seed, Loop and day, as the tech doc requires.
- **Placeholder presets to playtest:** Steady (fixed cycle), Wild (random with a forced trouble after N quiet days). Offer a choice only if playtests show players want one.
- **Cost:** M. **Canon risk:** low. **Filter:** F1, F5. **Recommend:** Adopt. **Operator note:** there should be more ship events than the water recycler: a micro-meteoroid can strike the array, the warp engine can develop harmonics, and so on. They go in the director's pool as faults tied to the ship's parts (plan-g15 stage E5).

**R10. Jobs and gates as storylets with qualities, plus callbacks [Accepted]**
- **What Fallen London does:** a storylet is a short piece of text with choices and outcomes, unlocked when the player's **qualities** (numbers for skills, items and story progress) meet its requirements. An "accuse the murderer" storylet can stay locked until the player holds three clues in any order. Content can be added later with limited effect on the rest, and special **callback** branches appear when the player holds something from an earlier story. The pitfalls are an overwhelming list when too much is available, and manual bookkeeping for long arcs ([Emily Short](https://emshort.blog/2016/04/12/beyond-branching-quality-based-and-salience-based-narrative-structures/)).
- **Why it fits:** your gates G1 to G5 (9.4), career Renown, standing, installed pods, crew present and Ship Log entries are all qualities already. A job is a storylet.
- **Suggestion:**
  1. Define each job (10.3) and each gate as one record: requirements (qualities), choice, outcomes (quality changes), plus the standing warnings 3.6 asks for.
  2. **Callbacks across Loops:** if the Ship Log holds an entry, a job or conversation shows one extra option or line ("You have seen this ledger before"). This is the Outer Wilds idea of knowledge as progression, expressed as data.
  3. Keep the board small (the 60, 25 and 15 split already does this) and have the validator check that every arc sets and clears its qualities.
  4. Keep the list of core qualities short, about a dozen (my estimate), or the bookkeeping grows faster than the content.
- **Cost:** M. **Canon risk:** none. **Filter:** F5, F4. **Recommend:** Adopt.

**R11. Cast crew into roles, and budget the writing [Accepted]**
- **What Wildermyth does:** when a situation calls for a story, the game searches a database of hand-written events that fit, then picks one at random. Events have roles (Party, Hero, Foe, Volunteer, Hook and so on). Branching events are awkward, so most stories centre on one choice, and the wiki suggests counts per event type, for example 12 to 20 scouting events per game ([Wildermyth wiki](https://www.wildermyth.com/wiki/Event_Types)).
- **What FTL learned:** its early build had 7 events, and the developers found that even about 15,000 words was not enough text, so they hired a writer ([FTL postmortem](https://gameindustrylibrary.com/documents/ftl-faster-than-light-postmortem-designing-without-a-pitch)).
- **Suggestion:** write each career's decision moment (the table in `design-draft-economy-careers.md` section 3.3) as a template with named roles (Lead, Witness, Mark, Liaison, Rival), cast from whoever is aboard and wherever the ship is. Keep one choice per template and the three outcome tiers (Clean, Costly, Bad) of the scene engine. For scale: 7 careers with 4 moments each is 28 templates before variants (my example). Count the real total after step 6 of section 15 and check it against the writing budget in the tech doc.
- **Cost:** L. **Canon risk:** none. **Filter:** F2, F4. **Recommend:** Adopt.

**R12. Crew-gated options on every decision [Accepted]**
- **What other games do:** in Star Traders: Frontiers crew talents change how shipboard events resolve: a skilled doctor reduces losses from a virus, reliable engineers prevent fires ([Rock Paper Shotgun](https://www.rockpapershotgun.com/star-traders-frontiers-review)).
- **Suggestion:** each decision moment may show one special option per crew member present, as a chip carrying the crew member's name (for example Vass, Okoye). If that person is absent or injured, the option is hidden, or shown greyed with a hint ("Vass would know"). The crew then matter in play, not only on the roster.
- **Spy rule:** an option offered by the spy leaves a trace under the case rules (play-structure 9.2); it is never a scripted betrayal, which the Design Bible already warns against.
- **Cost:** S. **Canon risk:** none. **Filter:** F2, F3. **Recommend:** Adopt.

**R13. Renown and Notoriety, dark arrival, and an optional commission [Accepted]**
- **What New Vegas does:** each faction tracks **Fame** and **Infamy** separately; they combine into labels (for example a high-fame, high-infamy player is a "Wild Child" and not simply liked or hated). Actions are worth 1, 2, 4, 7 or 12 points, points cannot be removed but only offset, and thresholds differ by faction. Reputation changes access, prices, hostility and whether companions stay; a disguise can mask reputation with the major factions ([Fallout wiki](https://fallout.wiki/wiki/Fallout:_New_Vegas_Reputation)).
- **What Starsector does:** standing runs in tiers from Vengeful (-75) to Cooperative (75). At Inhospitable (-25) a faction's markets will not let you dock, but you can still reach the black market by sneaking in with the transponder off. A **commission** gives a stipend, access to military markets and a standing bounty, and makes the faction's enemies hostile up to a cap; resigning partly restores the damage ([Starsector wiki](https://starsector.fandom.com/wiki/Factions)).
- **Suggestions:**
  1. **Two counters** for the six trade factions: Standing (good deeds) and Notoriety (bad deeds), kept apart. Freeing slaves (J08) raises Renown with the Free Ports and the Choir without cancelling Syndicate Notoriety. The mixed label ("Respected Troublemaker") also gives the LLM a voice cue. Bloc standing in 7.3 stays at -5 to +5.
  2. **Dark arrival (unique to Test Depth):** at Hostile standing the markets are closed, but a ship that arrives on Silent Running can reach the black market for a heat and Search cost. It gives the heat system a reason to exist in a standing problem.
  3. **Cover cargo as a disguise** that masks standing with the Combine (the cover cargo is in 7.3), as disguises mask reputation in New Vegas.
  4. **Optional Haldmark commission** (a state, not a new system): a Mandate stipend and yard access in exchange for capped hostility with the Arc Concord, reverting when the front moves. It would supply the floor payment of 9.6 and part of the renown-without-pay answer to X5. Mandate jobs still ignore careers.
- **Cost:** M. **Canon risk:** low (the commission is optional). **Filter:** F1, F5. **Recommend:** Adopt 1 and 2; Try 3 and 4.

**R14. Careers as soft specialisations [Accepted]**
- **What other games do:** in Star Traders: Frontiers a captain's specialisation makes activities easier but does not prevent other careers ([Rock Paper Shotgun](https://www.rockpapershotgun.com/star-traders-frontiers-review)). Space Rangers 2 offers 5 starting classes (Fighter, Mercenary, Merchant, Corsair, Pirate) that shape starting ship, money and relations with other races; quest results can shift relations between races, sometimes unexpectedly ([RPG Codex](https://rpgcodex.net/content.php?id=126)).
- **Suggestion:** when answering O4 and O6, treat the seven careers as bonuses (board weighting, pay, access) and not as locks. Plot gating then comes only from pods, crew and knowledge (9.4), which is what the table already says. Let a job outcome ripple to a second faction not named in the brief, but only where the crew warning rule (3.6) can announce it first.
- **Cost:** S. **Canon risk:** none. **Filter:** F2. **Recommend:** Adopt.

**R15. A heat and fuel profile for every job [Accepted, original idea]**
- **The gap:** the job catalogue (10.3) lists career, atom, pod, minigame, pay and consequence, but not what each job costs in **heat**, the game's clock. Sunless Skies makes every trip spend Fuel, Supplies, Terror and Hull ([TechRaptor](https://techraptor.net/gaming/reviews/sunless-skies-review-hello-again-delicious-friend)); the Test Depth equivalent is heat, fuel and gas, morale and hull.
- **Suggestion:** add columns to 10.3: days under, surfacing needed (and the site quality required), flare risk, and what a hunter or the Ship Mind can read afterwards. For example, J16 (tracking a ship while under) is long under with low flare, J17 (satellite sabotage) is a short, loud flare, J15 (decryption) is a power draw. This makes a Trader's run feel different from a Spy's run even when both are "haul and fetch".
- **Lesson to carry over:** the same review notes that Terror is easy to manage at low levels but much harder to bring down once it is high. Check that no Test Depth meter (heat, morale, Pursuit) can spiral with no recovery route, which fits the soft-failure rule in the play-structure doc.
- **Cost:** S. **Canon risk:** none. **Filter:** F1, F2, F3. **Recommend:** Adopt.

#### D. Minigames (section 11)

**R16. Fold the minigames into the existing scene engine [Accepted, original idea]**
- **The overlap:** `design-draft-play-structure.md` sections 7 and 8 already define one scene engine (ticks, stations, meters, orders, outcome tiers, always pausable, odds as bands) with templates for Silent Running, the Strike, the Snare, the Jump Dance, the Fix and the Boarding. In this document M1 (tracking and surfacing) overlaps the Jump Dance and Snare; M3 (wreck rescue and raid) overlaps the Fix and the Boarding; M5 (inspection) overlaps the Stand-off; M6 (blade fight) overlaps the Boarding party ("fought by decisions, never by a shooting screen"). I count this as clash **X9**.
- **Suggestion:** build M1, M3, M5 and M6 as new presets of the existing templates. Only M2 (Shadowing), M4 (Planetfall) and M7 (Decryption) need new designs. Settle one question: M1 and M4 describe "holding a marker in a frame", which is real-time input, while the scene engine is turn-based and pausable. Either make them tick-based or mark them as the only real-time exceptions, each with a skip.
- **Cost:** saves M to L. **Canon risk:** none; it enforces the skippable rule. **Recommend:** Adopt.

**R17. M6: plan, preview, commit [Accepted]**
- **What Frozen Synapse does:** players plan orders for each unit (waypoints, facing, stance, speed) at their leisure, can simulate the projected outcome, then commit; all sides resolve together in about 5 simulated seconds, deterministically, and the player can review the result ([Wikipedia](https://en.wikipedia.org/wiki/Frozen_Synapse)).
- **Suggestion:** M6 already has crew placement and vectors. Add a **preview** against the opponent's current positions, then commit, then resolve into a short text log and a simple top-down diagram (no animation needed). The preview band is the odds band, which keeps the "odds shown as bands" rule honest and keeps results reproducible from the seed. Keep the headcount small, as the O9 recommendation of the Captain plus four does.
- **Cost:** M. **Canon risk:** none (shields stop guns, so it is blades). **Filter:** F2. **Recommend:** Try.

**R18. M5: inspection with changing rules [Accepted]**
- **What Papers, Please does:** the day loop is checking documents against the rules, stamping, and being paid per correct decision and fined for errors; the rules change as days pass (new entry tickets on Day 3, identity supplements on Day 13), so a routine task keeps demanding attention and carries moral weight ([Game Studies](https://www.gamestudies.org/1701/articles/morrissette/index.html)).
- **Suggestion:** each border or customs lane head posts one or two current rules, driven by its state (R6): for example "medicine needs a Verdant seal this week". The player checks the manifest and papers against them; a mistake costs a fine, and a mercy option (hide a refugee, let a minor fault pass) costs standing or Exposure. Skippable at a guaranteed cost, as the canon requires.
- **Cost:** M. **Canon risk:** none; keep it non-graphic (16+). **Filter:** F1, F3. **Recommend:** Try.

**R19. M2 and M7: elimination cards and console puzzles [Accepted]**
- **What Star Traders does:** spying and planetary exploration use a card minigame in which outcome cards are removed one by one until one remains, and crew talents improve the odds ([Rock Paper Shotgun](https://www.rockpapershotgun.com/star-traders-frontiers-review)). Hacknet is a terminal-based hacking game ([Steam](https://store.steampowered.com/app/365450/Hacknet/)).
- **Suggestion:** use an **elimination deck** as one cheap template for Shadowing (M2), decryption (M7) and tomb survey (J10). It works with a still image and text, takes seconds, uses crew talents, and shows odds as bands by counting good and bad cards. As a second option for M7, make decryption a console puzzle (find the pattern in an intercepted transmission), since the game already has a console on every page.
- **Cost:** S to M. **Canon risk:** none. **Filter:** F2, F3. **Recommend:** Try.

### 16.4 What not to borrow

These are common in the games above and would cut against what is unique about Test Depth.

| Idea in other games | Where | Why it stays out |
|---|---|---|
| Ship-versus-ship gunnery and fleet combat | Starsector, Space Rangers 2, FTL | **[CANON]** no ship battles; shields stop weapons. The Space Rangers 2 review calls its combat thin, little more than choosing direction and aiming ([RPG Codex](https://rpgcodex.net/content.php?id=126)). The Snare, the Jump Dance and boarding are your version. |
| Player-built colonies and outposts | Starsector | A Reset wipes pods and holdings (**[CANON]**), and the game is one ship. Waystations are fine as places to stop (L22), not as things to own. |
| A shared, persistent community simulation | Elite Dangerous | There the whole player base moves faction influence. Single-player Test Depth keeps the state machine and drops the scale (R6). |
| Mass trading of one good | Oolite, Sunless Skies | Oolite shows a few goods dominating profit, and Sunless Skies limits bargaining on purpose. Keep markets shallow and trade a side income (decision 1 in `design-draft-economy-careers.md`). |
| Bulk procedural content without anchors | Large generators | The oatmeal problem (R4). The anchors and the hand-authored signatures are the answer. |
| A new fear meter (Terror) | Sunless Skies | Heat and morale already do this job; a third pressure meter would blur the dive rhythm. Use only the lesson that no meter should spiral (R15). |
| Scripted betrayals | The Thing (2002) | Already rejected in the Design Bible: the spy is fixed at the start and every tell comes from a simulated action. R12 keeps to this. |

### 16.5 New questions raised by these suggestions

| # | Question | My recommendation |
|---|---|---|
| O13 | Profile numbers for every location (R2), or tags only (R1)? | Tags first; add the small profile when the location catalogue is written as data (step 3) **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O14 | One tag per location with D3 limiting story-bearing hooks to one per system? | Yes **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O15 | One fixed job-director pacing for Loop 1, or selectable presets (R9)? | One fixed pacing; add presets only if playtests ask for them **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O16 | Split Standing and Notoriety for all six trade factions (R13)? | Yes **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O17 | Haldmark commission as an optional state (R13)? | Decide after O4; try it as a playtest scenario **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O18 | ~~Contraband bought only through a found contact (R7)?~~ | **Declined with R7** |
| O19 | Merge M1, M3, M5, M6 into the scene engine, and settle the real-time question (R16)? | Yes; make the two "hold in frame" minigames tick-based or mark them as skippable exceptions **[Decided 2026-12-17: the operator accepted this recommendation]** |
| O20 | How many decision templates does the writing budget allow (R11)? | Count after step 6; do not decide before **[Decided 2026-12-17: the operator accepted this recommendation]** |

### 16.6 Where the suggestions slot into section 15

| Step in section 15 | Suggestions that belong there |
|---|---|
| 2. Fix the rule table and relations | R2, R3, R4 (the deal-breaker list), R6 |
| 3. Location catalogue as data | R1, R2, R3 |
| 4. Lay out the first 13 systems | R1 (tags), R4 (one signature per system) |
| 5. Price the world | R5, R6, R7, R8 |
| 6. Fix the job list | R9 to R15, then count templates for O20 |
| Minigame design (when scheduled) | R16 to R19 |
| 7. Image plan | R4 (signatures get hero art) |
| 8. The main plot | 16.4, and check every suggestion against canon again |

### 16.7 Limits of this research

- **RimWorld numbers** come from a third-party analysis of its code and may differ by version. The **Starsector economy post** is from 2017. The **Star Traders: Frontiers** points come from a review and may not match the current game.
- **Elite Dangerous** does not publish its exact influence formulas, so only the structure (states, timers, a daily update) is borrowed.
- **Traveller's** price-modifier tables were not in the pages I read, so no prices are taken from it.
- I found **no authoritative source on how many map zoom levels work best** for a 2D strategy map, so section 13 is unsupported by outside evidence. Treat the Godot spike in the tech doc (D7) as the test, and consider building three levels first (cluster, system, location) with the galaxy view added later.
- I did not play these games for this review; the findings are from design write-ups, wikis and reviews. Where a claim matters, check the linked page before relying on it.
- This section was written without changing the earlier sections apart from the short pointers. None of it has been playtested.


---

## Sources
- Snow (frost) line: [On the Location of the Snow Line in a Protoplanetary Disk, arXiv](https://arxiv.org/pdf/astro-ph/0602217).
- Belts, giants and migration: [Formation and evolution of asteroid belts, arXiv](https://arxiv.org/pdf/1211.0023); [Life on exoplanets in the habitable zone of M-dwarfs, arXiv](https://arxiv.org/pdf/2209.02860).
- Elite Dangerous economies, links and system states: [PC Gamer: Elite Dangerous's trading systems](https://www.pcgamer.com/elite-dangerouss-trading-systems-detailed-by-frontier/).
- Production chains and sector resources in another space game: [X4 Foundations, economy flow charts](https://wiki.egosoft.com:1337/X4%20Foundations%20Wiki/Manual%20and%20Guides/Objects%20in%20the%20Game%20Universe/Economy%20Flow%20Charts).
- The rest is from this repository (see the header).

### Added for section 16 (2026-12-17)
- World and trade rules: [Traveller SRD, world creation](https://www.traveller-srd.com/core-rules/world-creation/); [Traveller SRD, trade](https://www.traveller-srd.com/core-rules/trade/); [Stars Without Number world tags (table)](https://chartopia.d12dev.com/chart/46147/); [Stars Without Number planet tag list](https://lairoftheduskwitch.bearblog.dev/list-of-planet-tags-skwn/).
- Economy and states: [Elite Dangerous Field Manual, Background Simulation](https://edfieldmanual.com/wiki/Background_Simulation); [Starsector, Economy and Outposts (Fractal Softworks, 2017)](https://fractalsoftworks.com/2017/09/19/economy-outposts/); [Starsector wiki, Factions](https://starsector.fandom.com/wiki/Factions); [Starsector wiki, Colony (hazard rating)](https://starsector.fandom.com/wiki/Colony); [Elite Wiki, Economics (Oolite)](https://wiki.alioth.net/index.php/Economics).
- Careers, jobs and events: [Rock Paper Shotgun on Star Traders: Frontiers](https://www.rockpapershotgun.com/star-traders-frontiers-review); [RPG Codex on Space Rangers 2](https://rpgcodex.net/content.php?id=126); [TechRaptor on Sunless Skies](https://techraptor.net/gaming/reviews/sunless-skies-review-hello-again-delicious-friend); [Emily Short on quality-based narrative](https://emshort.blog/2016/04/12/beyond-branching-quality-based-and-salience-based-narrative-structures/); [Wildermyth wiki, Event Types](https://www.wildermyth.com/wiki/Event_Types); [FTL postmortem transcript](https://gameindustrylibrary.com/documents/ftl-faster-than-light-postmortem-designing-without-a-pitch); [Game Design Lab on RimWorld's storyteller](https://teemo.dev/game-design/rimworld/systems/the-ai-storyteller/); [Fallout: New Vegas reputations](https://fallout.wiki/wiki/Fallout:_New_Vegas_Reputation).
- Minigames and generators: [Game Studies on Papers, Please](https://www.gamestudies.org/1701/articles/morrissette/index.html); [Frozen Synapse, Wikipedia](https://en.wikipedia.org/wiki/Frozen_Synapse); [Hacknet on Steam](https://store.steampowered.com/app/365450/Hacknet/); [Kate Compton, So you want to build a generator](https://www.galaxykate.com/buildagenerator-kcompton.pdf).
