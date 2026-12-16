# Systems, jobs and the wider world: the expansion plan

**Librarian type:** plan
**Status:** DRAFT for the operator, 2026-12-17. **Planning only: no code, no art, nothing built.** Contains plot spoilers (it uses the faction and Moon secrets).
**Sources:** the operator's `random thoughts.txt` (quoted as [N] = notes), `game-primer.md`, `design-factions.md`, `design-draft-economy-careers.md`, `design-draft-spy-cases.md` (rooms), `Test Depth  Galaxy Generation and Nations (v0.2).md` ("doc 04"), `Test Depth  Economy, Jobs and Money (v0.2).md` ("doc 03"), `design-findings-v0.3.md` (wins on any conflict), `playtest/d8-ship-map.svg`, and the game's own data in `game/data/`.
**Markers:** **[N]** the operator's own idea, from the notes. **[CANON]** already decided in an earlier doc. **[PROPOSED]** my suggestion, for you to accept, change or drop. **[OPEN]** a question only you can settle (all collected in section 14).

**Credits, since you asked:** the game has **no credits screen yet**. Nothing in `game/ui/` shows credits. The licence wording is stored for later in `music/CREDITS.md` and in the CLAUDE.md issues table.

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
| X1 | A gas giant means no asteroid belt | Real planetary systems usually pair a giant with a belt (see section 4.3) | Keep your rule as a game rule and give it an in-story reason: the giant migrated and scattered the belt. Sources in 4.3 |
| X2 | "Only one ship upgrade allowed at a time", and "two potential pod installations" (medical plus cargo) | One rule or the other | One bay at the start, a second bay later (section 9.1). [OPEN] O3 |
| X3 | Piracy: "destroy their warp drive, board and take ship" | **[CANON]** no ship battles; force shields stop weapons; you disable a drive by collapsing subspace in front of the ship (the Snare), then board | Same result, canon method. Nothing is "destroyed": the drive is disabled. The game already does this (`game/core/boarding.gd`) |
| X4 | Sword fights with personal shields | **[CANON]** shields make guns useless | These fit well: shields stop projectiles, so people fight with blades. Say so in the fiction (section 10, M6) |
| X5 | "Save slaves, no money, just renown" | Pay is the usual reward | Needs a renown or standing track that pays in access, not money (section 9.5) |
| X6 | The ship has 7, 9, 13 or 22 rooms depending on the doc | See section 2.3 | One canonical list, section 2.3 |
| X7 | The slice has four crew; the full game has seven | **[CANON]** | Section 2.2 gives all seven |
| X8 | "Haldmark at the edge" | The six slice ports are all non-Haldmark | Consistent: the slice system is a neutral crossroads on Haldmark's border (section 8.1) |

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
**[OPEN] O9:** fights and boardings need a headcount. Seven crew plus Reck plus the Captain is nine. How many can fight in the sword minigame?

### 2.3 The ship's rooms: one list
Three docs give three counts. They are all true at different stages; the plan is to keep them as stages of one ship.

| Source | Count | Rooms |
|---|---|---|
| **`playtest/d8-ship-map.svg`** (the paper deck plan you pointed to) | **7 rooms** around a central passage | Control Room (CTL), Chart Room (CHT), Mess and galley, Bunks, Officers' Cabin, Cargo Bay (with the cutter dock and the armoury cage), Keel (drive core) |
| The game today (`game/data/rooms.json`) | 9 | Control, Chart, Keel, Mess, Bunks, Cargo Hold, Rec Room, Captain's Cabin, Signals Room (the EAR) |
| `design-draft-spy-cases.md` §1 | 22 | The 13 of the Design Bible plus Rec Room, Captain's Cabin, Head, Brig, Sensor Room, Hygiene, Water Recycling, Life Support, Fuel Pods |

**[PROPOSED] canonical plan.** The seven rooms on your deck plan are the **core ship** (the ship you start with, and the setting for the spy case). The game's extra two (Rec Room, Signals Room) are in. The 22-room list is the **full ship**: the rest of the rooms arrive as **pods** (section 9), because most of them are exactly the rooms a career needs.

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

### 3.2 First growth step **[PROPOSED]**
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

**Rule for days [PROPOSED]:** days between two places = 1 + the number of orbit bands between them (horizontal) + 1 if a sun lies between (heat cost as now) + a faction-control delay (a checkpoint adds a day for inspection). Places on the same body or moon group are 1 day apart. The slice's 2 to 4 days fits this.

### 3.4 Lanes between systems **[N, extended]**
"Solar systems will link from inner planet / station." **[PROPOSED]:** each system has one to four **lane heads**: places that carry a gate or a lane dock. A lane runs from a head in one system to a head in the next, and takes 3 to 10 days (doc 04 §4.4 gives lane properties: length, heat per day, stability, age). Which place is the head decides where traffic, customs and the faction presence concentrate. Leaving the slice system, the head is probably **Haven** (the Free Ports hub), plus a Haldmark-ward head at the border.

---

## 4. Rules for building a system

**The method [PROPOSED]:** a system is built from **tags**. Each location has a type (section 5). Types carry tags. Rules say which tags may share a system, which require another, and which push each other up. Rules come with a *reason*, so a rule can be audited and, if the reason fails, dropped.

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

### 4.2 Bands, as common sense
Planetary scientists use two lines. The **habitable zone** is where liquid water can sit on a surface. The **frost (snow) line** is where water turns to ice, and giants form beyond it ([Snow line, arXiv](https://arxiv.org/pdf/astro-ph/0602217)). We borrow them for placing bodies:

| Band | Bodies that fit | Never here |
|---|---|---|
| Hot (near the sun) | Molten and desert worlds, sun-skimming platforms, scorched ruins | Ice, oceans, farms |
| Temperate | Garden and ocean worlds, farm worlds, cities, hubs | Ice moons, gas giants |
| Cold (the frost line and beyond) | Ice moons, gas giants, belts, cold stations | Farms, open oceans |
| Far (outer dark) | Comets, derelicts, monasteries, listening posts, relic tombs | Dense cities |

### 4.3 The gas-giant and belt rule (clash X1)
**Your rule [N]:** "if there's a gas giant, there won't be an asteroid."
**What the science says:** in our own system the belt sits near the frost line and is usually explained as what is left when a giant (Jupiter) stops a planet forming just inside its orbit ([belts and life, arXiv](https://arxiv.org/pdf/1211.0023)). So real systems tend to *have both*. But the same work says a giant that moves inwards **scatters** its belt, and a 2022 study found systems with a habitable planet often lack a giant near the frost line, so lack a stable belt ([M-dwarf belts, arXiv](https://arxiv.org/pdf/2209.02860)). That gives an honest in-story reason for your rule:

> **Rule G1 [PROPOSED]: a system has at most one "bulk extraction" body: gas giant, or main belt, or ice-moon field.** If a giant exists, it migrated and scattered the belt; if a belt exists, any giant is too far out to be on the lane map. A system with both is a **flagged anomaly** (a story anchor, such as a destroyed planet whose wreckage ringed a giant), at most one in a cluster.

### 4.4 The full rule table **[PROPOSED]**
"Reason" is the in-story or common-sense cause. "Strength" is **Hard** (never broken) or **Soft** (break it for flavour, but rarely, and mark it).

**A. Physical and layout rules**
| # | Rule | Reason | Strength |
|---|---|---|---|
| A1 | Bodies sit in the band that fits them (4.2) | Heat and ice | Hard |
| A2 | One bulk-extraction body per system (G1 above) | Migration scatters belts | Hard (anomaly allowed) |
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

### 4.5 Seeds and resets **[PROPOSED]**
**[CANON]** a Reset returns the world to the yard attack, with details re-rolled and anchors fixed. For this expansion: **geography** (which systems, lanes, bodies) is fixed per game number; **politics, events, prices, who the spy is, who the liaison is and where parasite hosts sit** re-roll each Loop. That keeps a place recognisable from one Loop to the next, which the player's knowledge needs, while the war and the cast still change. **[OPEN] O5.**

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

### 6.4 The chain, with the four loops you described **[N]**
Prices follow doc 03's formula (archetype modifier, scarcity, tech gap, tariff, risk premium, seeded drift). The point of the expansion is that **a careful player can chain systems**:

| Loop | Buy | Sell | Why it works |
|---|---|---|---|
| Food-ore-tech-city | Food at a farm world | Ore at a desert mine (they pay for food) | Then ore to a foundry; then tech to a city; the city pays for tech and sells luxuries |
| Bio chain | Biosamples from a garden world (lab needed) | Biochemicals to a research or high-tech world | A science-lab career |
| Gas and ice | Reaction gas from a platform | Foundry and frontier | A career with a skimmer or hold pod |
| Dark run | Contraband from a pirate hold | A blockaded border | Smuggler's high-risk loop |

Each loop crosses at least two sovereigns so tariffs and standing matter, as the factions doc says.

### 6.5 The supply check **[PROPOSED]**
Every build checks that every good has a producer within about six lane hops of every market (doc 04 §9), and that no good is always best (the Oolite lesson noted in doc 03). A *bulk* good stays cheap and low-margin; a *valuable* good needs capital and carries risk.

---

## 7. Who controls what

### 7.1 Three layers **[PROPOSED]**
1. **Sovereign:** the power that owns the system (law, tariffs, fleet).
2. **Operator:** the faction that runs a location's market or yard (Agriculture Guild, Miners' Union, Foundry Consortium, brokers). It can differ from the sovereign.
3. **Presence:** overlays inside it (the Combine, Syndicates, Cold Choir shrines, Salvage Fleets). A system lists which are present and how strong (0 to 3).
Plus a **security** number (0 to 5) and a **contested** flag (two powers claim it; war events and blockade jobs).

### 7.2 Relations between the powers (settles a gap in `design-factions.md` §7) **[PROPOSED]**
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

---

## 8. Where the slice sits, and the first thirteen systems

### 8.1 The slice system, in the world **[PROPOSED]**
- It is a **neutral crossroads on Haldmark's border**, a treaty system the Free Ports League keeps open, where six peoples trade and none rules: a Free Ports hub, a Verdant farm world, a Foundry world, a Dustborn-style mining station, a Tidal habitat, a Choir waystation. That is why six factions are in one system.
- Its asteroid field is where the secret yard hid (the wreck on the map). The yard was Haldmark's, in a belt near a border treaty system: a good place to hide a yard.
- Haldmark has **no port** in it, and so the Command liaison reaches the Captain through Mandate jobs, not a base.
- It follows the rule G1: it has a belt (Rafe) and no giant on the map.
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

### 9.1 Bays **[PROPOSED]**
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

**No single pod clears every gate, so every career must change pods or take help.** Three ways to help **[PROPOSED]**: (a) swap the bay at a yard; (b) the second bay; (c) **Command lends a pod** for a Mandate job (Mandate jobs "ignore careers", **[CANON]**), so a pure trader can still finish, at the cost of Command's strings. Whether pure Trader or Courier should be able to finish **[OPEN] O4**.

### 9.5 Renown without pay **[N]**
"Save lives of slaves from slave trader. No money, just renown." **[PROPOSED]** a *Renown job* pays in standing and access: the Free-the-slaves job raises Transporter Renown and standing with the Free Ports, Verdant and the Choir and lowers it with the Syndicates and the Combine. It costs fuel and risks the ship, so the game must make sure the player is not forced into losing money on it.

### 9.6 The Haldmark handler **[N]**
Your cafe scene: the Captain and a Haldmark officer, conspiratorial, an envelope pushed across a table. **[PROPOSED]**
- A **handler relationship** with one liaison (the game's Liaison Orla Brandt, **[CANON suggested]**) develops through chat; each meeting can open a paid job (take out satellites, smuggle weapons or tech for the war effort).
- Handler jobs run in a **cafe on a Free Port or Haldmark station** (S1, S2, S12) and always carry a decision.
- Money from the handler is a safety net for control work: "need to earn enough money not to go broke doing control jobs" [N]. Give handler jobs a floor payment that covers fuel.
- A liaison may be a parasite host in some Loops (**[CANON]**): the handler meetings are also where that risk lives.

---

## 10. Job families

### 10.1 The atoms and the fractal **[PROPOSED]**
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

### 10.4 Night on the town **[N, planned]**
When the crew take a night in a city or station, the game rolls on what they hear: **special jobs not on the board, rumours of trade routes, and a chance that an assassin has found you** (the earlier plan's rumours table already lists "crew spend a day in bars to learn of jobs", doc 03 §7). Each populated location has a **night venue** (nightclub, cafe, bar). The scenes need images: dancers, a cafe, a back room.
- Crew who come along change the odds (Marsh raises morale; Okoye lowers the ambush chance; Reck finds work faster).
- If an ambush comes, it becomes a **fight minigame (M6)**.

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

Notes: M6 doubles as ship boarding [N] (boarding is already in the game as decisions; the minigame makes it richer). M6 supports the canon: shields stop guns, so it is blades. **[OPEN] O9** (how many fight).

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

---

## 13. Zoom and the map **[N, planning only]**
- **Galaxy view:** colour by sovereign; show the front (contested systems), lane heads, and rumours. Zoom to a region.
- **Cluster view:** lanes with days, system icons coloured by sovereign, small marks for jobs, debts and handlers (the slice already draws these on its system map).
- **System view:** what exists now, with orbit bands drawn lightly so shapes (3.3) read; days between places; the sun and the sun passages.
- **Location view:** the pages the game already has (Dock, Market, and so on), plus night venue and special rooms.
- Cross-level rules: zooming keeps one selected item (a job, a debt); the ship marker shows its place at every level; lane travel appears as a day count between clusters. Pictures and music follow the zoom (the music wiring already reads the screen).
**[OPEN] O8:** whether the player can plan a multi-system route in one command.

---

## 14. Open questions (everything that needs you)

| # | Question | My recommendation |
|---|---|---|
| O1 | ~~What is the slice system called?~~ | **Decided: Grenzstern** (Border Star) |
| O2 | Is 13 systems the right first step? | Yes, then grow |
| O3 | One bay at the start and a second later, or two from the start? | One, then a second bay at Renown 3 (9.1) |
| O4 | Can a pure Trader or Courier finish the game? | Yes, through Command-lent pods on Mandate jobs (9.4) |
| O5 | Does geography stay fixed per game number, with politics re-rolling each Loop? | Yes (4.5) |
| O6 | Which careers are added beyond the seven (a Prospector/Miner)? | Keep seven; mining sits under Trader/Explorer |
| O7 | Do you want G1 treated as a hard rule or a soft one? | Hard, with one flagged anomaly per cluster |
| O8 | Multi-system route planning in one command? | Later; not in the first expansion |
| O9 | How many people fight in a boarding or sword fight? | Up to the Captain and four, chosen before |
| O10 | Slave-rescue, assassination and piracy: what content line is acceptable? | Keep consequences visible; no graphic content (the tone is "16+") |
| O11 | Does the Combine have non-enemy work? | Yes: commercial jobs on neutral systems, with inspection |
| O12 | Does the war front move during play (blockade after a point)? | Yes, as in doc 04 §5.4 and your earlier notes |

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

---

## Sources
- Snow (frost) line: [On the Location of the Snow Line in a Protoplanetary Disk, arXiv](https://arxiv.org/pdf/astro-ph/0602217).
- Belts, giants and migration: [Formation and evolution of asteroid belts, arXiv](https://arxiv.org/pdf/1211.0023); [Life on exoplanets in the habitable zone of M-dwarfs, arXiv](https://arxiv.org/pdf/2209.02860).
- Elite Dangerous economies, links and system states: [PC Gamer: Elite Dangerous's trading systems](https://www.pcgamer.com/elite-dangerouss-trading-systems-detailed-by-frontier/).
- Production chains and sector resources in another space game: [X4 Foundations, economy flow charts](https://wiki.egosoft.com:1337/X4%20Foundations%20Wiki/Manual%20and%20Guides/Objects%20in%20the%20Game%20Universe/Economy%20Flow%20Charts).
- The rest is from this repository (see the header).
