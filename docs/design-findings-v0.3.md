# Test Depth — Design Findings v0.3 (supersedes conflicting details in the v0.1/v0.2 docs)

**Librarian type:** rules
**Status:** DRAFT for sign-off (design Stage D0/D1). Not code. Written 2026-12-12.

> Precedence: where this file conflicts with the Design Bible or the v0.2 files, **this file wins**. The older files are left unedited as the idea quarry (per `project-guide.md` §3). Items marked **[PROPOSED]** are my suggestions awaiting your approval; everything else is your stated decision.

---

## ROUND 3 (2026-12-12) — supersedes the Moon motive in §2 and all persistence rules in §3

Your third answer reversed more than the Moon motive. **Read this section first; where it conflicts with §1–§7 below, this section wins.**

### R3.1 Nothing persists inside the world
After a Reset, a death or any non-true ending, **no in-world state carries over**. Time starts again at the attack on the yard, the crew take the ship, and the crew know nothing. The only thing that carries over is **what the player has learned**. This removes: the Ship Log as a carry-over, Ship Mind level carry-over, Moon Trust carry-over, Recall charges as a carry-over, the Notebook and letters-from-yourself, the Archive meta-save, "New Loop from Archive", the Fast Opening loan, echo memories drawn from the Log, and Recall earned from Moon Trust.

**Structural rules this creates (D4 must obey them):**
1. **The true ending must be reachable inside one Loop.** All progress between Loops is the player's knowledge.
2. **Moon access and the Harmonic are gated by knowledge a player can use early**, not by meters built over several Loops: relay locations are *anchors* (the same every Loop), the Choir liturgy is a fixed phrase the player can type, and the dive planner accepts a typed system name even if it is uncharted (the lane is then unknown and costly to find).
3. **Ship Mind levels rise within a Loop**, when the Moons wake the ship (see R3.3). This replaces cosmology rule 8 ("memory partly survives") and "each Reset can raise the level".
4. **Every non-true ending sends the player back to the yard attack.** Only the true ending is final; after it the sandbox continues (your answer).
5. **Recall** is now a *within-Loop* boon from the Ledger Moon (a few charges, gone at the next Reset), not a carry-over. Before the Ledger boon there is no Recall.
6. **Attention becomes visible within the Loop**, when the ship wakes and tells the crew, not after the first Reset.
7. **The Ledger trial** ("prove you know the loop") is answered by the player typing facts from their own memory; in fiction these arrive as déjà vu. (suggested)

### R3.2 Length targets
A Reset now wipes the whole run, so I propose (all unverified): first Reset around **8–14 hours** (down from 12–20, so the wipe costs less); a knowledgeable player's route to the true ending **6–10 hours**; a first-time player's whole journey, several Resets included, **40–80 hours**; the sandbox after the true ending is open-ended.

### R3.3 The cosmology, rewritten (replaces the F1 proposal)
1. **The Demons exist outside time**; they cannot be killed from inside a timeline. They feed on human suffering and cannot create, only corrupt.
2. **The parasites are the Demons' hands.** Per your wording they are **alien** parasites that infect leaders. This is the single non-human presence in the setting; **peoples remain human-only** (the earlier default). At first the **Captain, the crew and the public** think the infected leaders are simply **psychopathic, emotionless humans**; **Command already knows the truth (R3.7).**
3. **The Demons Reset the timeline whenever humanity threatens to break free.** The Checkpoint is always the attack on the yard.
4. **The Moons have time travel and, unlike humans, can notice the Resets**, because the Resets reach them too: each Reset erases the Moons' own continuity. **Their motive is to keep their sentience**, so they decide to interfere with the Demons' plans.
5. **The Moons' own ban on sentient AI among humans remains** (human law, enforced at Moon-aligned ports and by the Choir). **The Moons break their own ban in secret**: they wake the ship, every Loop, and the **ship tells the crew**. That irony is kept.
6. **Rule 7 rewritten.** Inside a Loop the Moons can act only in small, deniable ways (cold channels, waking the ship, relics), and anything they do is undone at the next Reset. The exception is the **cosmic pulse**, sent from outside time at the moment the Demons Reset in response to the Harmonic; it holds the chord in place. The Moons therefore **cannot win without the ship**, and the ship cannot win without the Moons.
7. **The Harmonic (true ending)** is unchanged in shape (§2.2) but must be completed **within one Loop**: all chord worlds released before the Reset, with the pulse arriving on the last.
8. **Attention drivers** are still **proposed** (reducing suffering at scale, ship-mind events, Moon contact, exposing parasites). Heat flares do not feed Attention.

### R3.4 The reveal timeline (what the characters know, and when)
| Phase | What the crew and the world know |
|---|---|
| 1. Prologue and Act I | War with the Arc Concord and Combine. Enemy leaders seem inhuman: calm, cruel, emotionless. The spy hunt is the only mystery the Captain knows of. **Command knows far more (R3.7).** |
| 2. Late Act I / early sandbox | The ship's status lines start correcting themselves (Mind Level 1). |
| 3. Mid-game, the Waking | The Moons wake the ship (Levels 2–3). **The ship tells the crew about the Resets and the Demons.** NPCs start using the word "demons" about the enemy leadership. Attention appears on the HUD. |
| 4. Mid to late | The leaders are identified as **infected by parasites** (a medical assay, a host's confession, a dissected specimen), not merely psychopaths. |
| 5. Late | Moon contact, trials, the Harmonic. |

### R3.5 One contradiction (SETTLED in R3.7: option (a), with Command holding the full truth need-to-know)
In Round 2 you said Command sent the Captain "to find out more about the demons". Now the crew don't know about Demons at first. Two ways to fit both:
- **(a) (recommended):** Command's brief is to investigate the enemy leaders' *inhuman conduct* and how to fight them. "Demons" is a folk or propaganda word that Command does not believe.
- **(b)** The Captain alone carries sealed orders that mention the Demons.

### R3.6 Other round-3 decisions
- **No ship battle mode.** Force shields invalidate most weapons. The only ship-versus-ship action is the **Wormhole Snare**: open a wormhole in front of a ship to disable it, then a boarding action. See `design-draft-play-structure.md` §8.2b.
- **Godot approved**, **AI-generated art**, **generated music**, **itch.io** approved. Keep the AI-asset spreadsheet; check itch.io's current AI-content disclosure rules at release (I have not verified them).
- **The mercenary** is a named out-of-work gun for hire met at the **first station visit** (suggested name in the primer). They were not at the yard, so they cannot be the Act I saboteur, but they are a good red herring and they count toward Exposure because they learn the ship's secret.
- **Every crew member has a bio and a service record**, including the Captain. They must explain how two ex-Combine crew (Vass, Okoye) were cleared for a secret yard (see primer).
- **Parasites revealed mid to late.**
- **Sandbox continues after the true ending.**
- **Still open:** the Harmonic's exact scale is accepted as seven chord worlds "for now"; whether the mercenary sits inside the four-crew slice (default taken: **no, she is a fifth, added after Act I begins**).

### R3.7 Round 3b (2026-12-12): what Haldmark Command knows, and who notices the Resets
Settled by your answers. **Wins over R3.3 item 2, R3.4 phase 1 and R3.5.**
1. **Haldmark Command knows about the Demons, suspects the time Resets, and knows about the parasites.** It is trying to **resist another Reset and challenge the parasites**. That is *why* the opposing star nations (led by parasite-held leaders) are being mobilised against Haldmark: Haldmark is the target because it resists.
2. **The Captain's brief is still option (a)**: investigate the enemy leaders' inhuman conduct and how to fight them, **framed in ordinary terms**. Command keeps the full truth on a **need-to-know** basis (the Captain must blend in, and Command cannot be sure it is uncontaminated). This is my reconciliation of your two statements (Command knows; the brief is "a"); **please confirm**.
3. **The ship itself works out that Resets occurred.** The ship is partly outside time while under, so its records start to disagree with the world (dates, clocks, traces of earlier timelines). This is **Mind Level 1** and is now the ship's *own* discovery. The **Moons then wake it fully (Level 2, the Waking)** and confirm what it suspects. Both happen within one Loop.
4. **A spy exists in every Loop** (re-rolled), and there is a wider layer of **agents, counter-agents and spies** around the ship: Command's agents, Combine counter-agents, Syndicate informants. Recruits can be plants.
5. **Someone in Haldmark Command can be a secret parasite host.** Which person (a liaison, an admiral, a clerk) is re-rolled each Loop and revealed late. The liaison may be clean or compromised.
6. **Tone risk to manage (from Bible §12):** with Haldmark as the one nation that "knows", the story can drift into "we alone see the truth". Mitigations: Command is secretive and manipulative and uses the Captain as expendable; some of its methods are wrong; the ordinary people of the Arc Concord and the Combine are victims of their leaders, not fools; the Captain's own crew include people Haldmark vetted badly.
7. **Settled:** conveniences (prologue skip, loop counter, endings-seen list) are allowed, with a purist toggle.

### R3.8 Round 3c (2026-12-12): physics, the Moons' tests, ship action
1. **The mercenary is a fifth crew member outside the four-crew slice**, joining after Act I begins (met at the first station visit).
2. **World physics are settled in the getaway (Escape) scene.** The Captain asks everyone together and the crew *volunteer* the rules, each in their own voice: force shields stop almost every weapon (which is why no ship uses weapons); the ship's partial-subspace hull is the exception; collapsing subspace in front of a ship disables its warp drive (and any shield field coupled to it); heat is trapped in subspace. See `design-draft-narrative.md` §10.
3. **How the ship notices the Resets (refines R3.7 item 3).** When the ship goes under into the subspace field it measures a *difference* (the field's record does not match the world's record). That difference is what makes it suspect that time has been rolled back. This is Mind Level 1.
4. **How the Moons confirm it (refines R3.3 and R3.7).** The Moons only *suspect* eternal Resets by the Demons. When the ship meets them (Level 3, at a relay), they **tell the crew their suspicion** and bring ship and crew into the **Harmonic plan**, but only **after tests**: **parasite knock-outs** (a small-scale harmonic that disables one host's parasite) to see (a) how the Demons react and (b) whether the crew is ready. **The Demons' reaction confirms to the Moons that Resets happen.** Proposed (suggested): the reaction is a **Pocket Reset**, a small local rewind where the last scene replays with the host restored, plus an Attention spike with the interface "tells". Parasites must already be identified before this (from Command or the player's evidence).
5. **Ship battle = the Jump Dance.** There is no gunnery. Ships fight by **the Navigator jumping the ship in front of other ships**; it can become "quite a dance" of jumps and counter-jumps. Jumping in front of a target collapses subspace and disables its drive (the Wormhole Snare). A ship may also simply **jump away**, but **the pursuer can read the subspace or quantum residue to tell which lane the fleeing ship took**. Detail in `design-draft-play-structure.md` §8.2c. *(Changed by the operator, 2026-12-20: coming out right in front of a ship **destroys** it; coming out right behind it disables its drive. See `plan-g20-hunters-and-duel.md`.)*
6. **Consequence for the spy puzzle:** because hunters can read your lane after you jump, "the enemy found us" is **not** by itself proof of a leak. A leak is when the enemy is **already waiting at the destination before the jump**; being **followed** is lane-reading. All leak clues must make this distinction.

---

## 1. Decision record (from the 2026-12-12 answers)

| # | Decision | Source |
|---|---|---|
| 1 | **Spine**: the spy hunt starts the game; trade, jobs and careers fund and shape the ship; the true goal is freeing humanity from manufactured war and misery. | User |
| 2 | **The game is nearly endless** (sandbox between Resets). The spy case is the *starter task*, not the whole game. | User |
| 3 | **Player is the Captain**, sent by Haldmark Command to learn about the Demons and how to fight them, told to blend in with ordinary spacefarers. Command liaisons and government intermediaries hand out "real" jobs. | User |
| 4 | **Complete Reset**: credits, cargo, parts, upgrades are all lost. No Strongbox. | User |
| 5 | **The player discovers the Loop at the first Reset; the player's character does not** (the character keeps no memory). *[Round 3: stands, and nothing in the world persists either.]* | User |
| 6 | **Exposure mechanic approved**: passengers for rescue, defection, witness and extraction jobs. Hired specialists are allowed (e.g. a mercenary for assassin work). **The Ship Mind, once discovered, can serve as the crew's hacker.** | User |
| 7 | **The LLM is required for free text** (8 GB GPU requirement stands); chips and authored text always work underneath. | User (10.1) |
| 8 | **Start small and grow**: scale ladder in §6. | User asks, I recommend |
| 9 | **Team**: you and me, part time. | User |
| 10 | **Static location images; interactive maps** at galaxy, system and location levels; every location has a main image, a text box, optionally a terminal and a menu system. | User |
| 11 | **Slice uses 4 crew.** | User |
| 12 | **Careers**: available jobs and the way the game develops follow the player's previous choices and demonstrated skills (§4). | User |
| 13 | **Demons are drawn to human suffering, not warmth.** | User correction |
| 14 | **Parasites** control world leaders under the Demons. The **harmonic pulse** is the true ending (§3). | User |
| 15 | On a dive the player *may* investigate (talk to crew, fix things, search the AI's logs) but **it is never enforced unless the storyline calls for it.** | User |
| 16 | The Demons stay central to the story. | User |

---

## 2. Cosmology corrections (the "warmth" rule is wrong)

> **[Round 3: the Moon-motive and ban rows below are superseded by R3.3. The "Demons are drawn to suffering" correction stands.]**

The v0.2 cosmology rule 3 ("They respond to warmth... Heat... draw their attention") and everything built on it is **superseded**.

| Old (v0.2) | New |
|---|---|
| Rule 3: Demons respond to heat, desire, waking minds and loud signals. | **Rule 3': Demons are drawn to human suffering.** They cultivate it: war, famine, debt, fear. Manufactured misery is their food and the reason for the endless wars. |
| Attention rises with heat flares, signal bursts, awakening, Moon contact. | **Attention [PROPOSED]** rises with (a) the player *reducing* suffering at scale (ending a siege, feeding a famine, breaking the war's stalemate): the Demons see a threat to the harvest; (b) Ship Mind awakening events; (c) Moon contact; (d) exposing parasites. Heat flares no longer feed Attention. |
| Combine hunters track heat flares; Demons smell them. | Hunters still track heat flares (a mechanical, human-scale threat). The Demons do not. **Heat and Attention are now separate clocks**, which also helps meter overload (C11). |
| Rule 5: Moons "went cold" because cold fusion hides from Demons. | **[SUPERSEDED by R3.3]** was: **[PROPOSED]** "Cold" is both literal (resonance power, no waste heat) and a *choice not to feel*. The Moons suppressed their own suffering to stop being a door for the Demons, and it cost them something they now regret. Resonance power's lack of waste heat is a safety measure against the human hunters, not the Demons. |
| Rule 6: the Moons banned sentient AI because a waking mind is a warm mind. | **[SUPERSEDED by R3.3]** was: **[PROPOSED]** The ban exists because *a mind that can suffer is food and a door*. A waking AI can suffer, so it can be farmed or hosted by the Demons' parasites. The Ship Mind is both the thing the Moons fear and the only mind that can carry memory across Resets. This keeps the irony and gives the Ship Mind a moral choice: to feel (and risk it) or stay cold. |
| Staying-under heat link to Demons. | The heat gauge keeps its job as the dive/surface clock and as the hunter clock. Its metaphor (warmth = feeling) is kept in the writing, not in the rules. |

**[Round 3: answered. The Moon motive is R3.3. Attention drivers remain proposed.]**

### 2.1 Parasites are constant; what varies is the infection map
Parasite-controlled leaders are now the *canonical* reality, not one Truth among six. Consequences:
- **T2 ("no demons, mundane corporate") is dropped**: it contradicts the Demons being constant. T4, T5 and T6 are absorbed: T4 (Moons engineered the war) is dropped; T5 (the ship is a Moon relic) becomes a Ship Mind origin variant; T6 is the default reality.
- **What re-rolls each Loop (the "Truth" variable):** *which* leaders are hosts, how deep the parasites are in Haldmark's own command (the old T3), and which handler contacts you.
- Constant: the parasites exist, they answer to the Demons, and the harmonic kills them.
- Old "210 seeds" arithmetic is void. New variability budget is computed in D3.

### 2.2 The true ending: the Harmonic [PROPOSED shape]
1. The ship reaches **Hearth** (resonance), **Ledger** (time), **Warden** (permission to stay under), and learns the harmonic from the **Mirror** (language/protocol). **Hollow** is the twist.
2. The ship, now able to stay under, travels the web and **releases the harmonic over each planet** (a chain of anchor/"chord" worlds, then the rest). The harmonic kills the parasites and frees the leaders.
3. The Demons detect the threat and **Reset** the timeline to stop it. **The Moons answer with a cosmic pulse** that intervenes across the Reset, so the harmonic survives it. The ship, partly outside time, is the witness.
4. Humanity is free. (Ending variants: Seal, Ascension, Bargain etc. from 02 §9 remain as lesser or alternative endings.)

Gameplay shape: a late-game **campaign of releases**, each chord world needing its own preparation (a job arc), with Attention rising with every release and the Reset threshold as the pressure. Design in D4.

---

## 3. Structure of play (how "nearly endless" works)

> **[Round 3: the persistence set, the Fast Opening, the spy-per-Loop proposal and the "first Reset around 12–20 h" figure below are SUPERSEDED by R3.1–R3.2.]**

| Phase | What it is | Rough length (design target, unverified) |
|---|---|---|
| **Prologue** | Yard Night, the Event, the Escape, the Note (Bible §5.3), now with the player as Captain on a Command mission. Doubles as the tutorial. | 20–30 min |
| **Act I: The Spy** | A closed starter case: someone aboard is selling the ship out. Funded by early jobs. Gives purpose while the player builds ship and reputation. | 4–6 h |
| **Sandbox (the Long Patrol)** | Jobs, careers, trade, exploration, Command missions, Moon rumours. The spy is solved or faded; new threats (plants among recruits, rival crews, hunters) keep the crew puzzle alive. | open-ended |
| **Reset** | Triggered by Attention max, a Threshold, or ship loss. Everything but the persistent set is lost. | first Reset around 12–20 h |
| **Later Loops** | Faster opening, knowledge as progression, Moon Trust carries. | 6–12 h each |
| **The Harmonic campaign** | The true ending (§2.2). | 8–15 h |

The old "Loop pacing" table in 02 §3.6 and the 4–6-Loop assumption are replaced by this. The game does not end until the player chooses an ending; after the true ending a free sandbox may continue.

**[SUPERSEDED by R3.1] Persistence set (was unchanged except Strongbox removed):** Ship Log, Ship Mind level, Moon Trust, Recall charges. **Resets:** everything else, including career Renown (the character forgets). **[PROPOSED]** Contacts' names and locations stay in the Log as *knowledge* so the player can find them again; the contacts themselves don't remember.

**[SUPERSEDED, see the open question on spies]** **Spy per Loop [PROPOSED]:** in Loop 1 there is always a spy. In later Loops the director rolls whether a traitor exists (about half the time), and recruits hired from ports can be plants. This keeps the investigation as an occasional return, not a mandatory chore every Loop.

---

## 4. Careers: jobs that follow what you are good at

You want the board to reflect previous choices and developing skills, the way a D&D warrior becomes a sell-sword or a thief becomes an assassin.

### 4.1 Seven tracks
Each track has **Renown 0–5**, raised by completing jobs of that kind (more for harder, cleaner or tighter-deadline jobs; reduced by failures and fallout).

| Track | Typical jobs | Early (R1) | Mid (R3) | Late (R5) |
|---|---|---|---|---|
| **Trader** | Buy/sell runs, price arbitrage | Spot trades | Standing contracts, market tips | Cartel offers, market-moving deals |
| **Courier** | Sealed packages, deadlines | Parcels | Diplomatic pouches | State secrets, Command couriers |
| **Transporter** | Rescue, defectors, witnesses (Exposure) | Rescues | Extractions | High-value defections |
| **Smuggler** | Contraband, blockade running | Small runs | Syndicate contacts | Blockade arcs |
| **Explorer** | Survey, relics, salvage | Surveys | Relic sites | Moon pilgrimage routes |
| **Spy / Hacker** | Plant, copy, intercept transmissions, note troop movements | Observation | Intercepts, ledger copies | Corporate and government secrets (needs the Ship Mind or a hacker aboard) |
| **Mercenary / Assassin** | Hits, boardings, strikes | Escorts, strikes | Targeted removals (needs a mercenary aboard) | Contract killings with major consequences (see §4.4) |

### 4.2 Branching
Combinations of Renown open **branch invitations**, e.g. Courier 3 + Smuggler 2 -> *Runner* offers; Spy 3 + Mercenary 2 -> *Black-bag* contracts; Explorer 3 + Transporter 2 -> *Pathfinder* work. A branch is a new job family and a new patron type, not a class lock.

### 4.3 How it plugs into the existing job director (03 §5.4)
- The storyteller weights job templates by the player's **Renown vector**: about 60% on-career, 25% adjacent, 15% wildcard (so the player is offered, but never trapped).
- Higher Renown unlocks *tiers* (pay, secrecy, risk, arc availability) and patrons who remember you.
- Command's **Mandate jobs** (from Haldmark liaisons) are always present, ignore careers, and push the storyline (learn about the Demons). Liaisons may be compromised by parasites (variable per Loop).

### 4.4 Crew development
- Each crew member has 3–5 skills that grow with use (the person who does the work improves). Crew also have **roles** that unlock jobs: a hacker enables hacking jobs, a mercenary enables assassin jobs.
- The **Ship Mind as hacker** unlocks at Level 2 (Speaking) or when discovered by the crew; it becomes the strongest Spy/Hacker asset and a point of crew tension.
- Moral weight (Bible §12) stays: assassin and piracy jobs have witnesses, rumours and reputation consequences; some patrons and crew refuse such work.

---

## 5. Inconsistencies resolved

| # | Item | Resolution |
|---|---|---|
| C1 | Broken cross-references; two Status lines | The v0.2 file names map as below. Doc references to `00_README`, `01_`–`05_` are read through this table. |
| C2 | Truths vs. Demons | §2.1. Parasites constant; infection map and Haldmark compromise vary. T2 dropped. |
| C3 | Player role vs. authority | Player is the **Captain** on a Command mission. Rauth becomes **First Officer** (still can be the spy). Mutiny, accusation and "kill the spy" now all make sense. |
| C4 | Loop erases the economy | Accepted by design. Mitigations: Loop 2+ opens with a "Fast Opening" (known cast, starting loan), knowledge shortcuts (Log) and faster early jobs. To be paper-tested in D8. |
| C5 | Loop vs. spy pillar | Spy hunt is the Act I starter; later Loops roll a traitor about half the time and plants arrive via recruits. The Log stores *methods and tells*, not identities. |
| C6 | Marsh's tell | Marsh's spy tell becomes **"keeps unlogged trips to the cold locker"** (a physical/telemetry tell). "Knows things before they happen" stays as her lore trait (time-exposure), not a tell. |
| C7 | Staying under kills the dive rhythm | Late-game clock becomes: (a) **outside time skipped** (prices and borders move), (b) Attention, (c) the Warden's conditions, (d) the Harmonic release schedule. Dive/surface remains the core until Stage 3. |
| C8 | Passengers | Exposure mechanic approved. Quest seeds 25, 53, 65 (Bible §8.5) are now legal: passengers pay Exposure. Standard fare passengers stay unavailable. |
| C9 | Factions and anchors | **Canonical powers = 04 §5.1 (12 powers) + overlays (Combine, Syndicates, Cold Choir shrines, Salvage Fleets).** Bible §4.1 maps: Haldmark -> Haldmark Union; Combine -> overlay; Free Ports -> Free Ports League; Tidal Reach, Verdant Compact, Foundry Houses unchanged; Syndicates -> overlay; Cold Choir -> enclaves and shrines; Quiet -> Moon anchors; Salvage Fleets -> overlay. **Anchors: about 5% of systems (about 150 at 3,000), hand-authored, never re-rolled.** The "few hundred" in 02 is replaced. |
| C10 | Sister ships | **Lost in every Loop (constant).** Feature 19 changes to: a *wreck* or log of a sister ship may be found (different dead crew each Loop), never a survivor. |
| C11 | Meter overload | See §5.1. |
| C12 | Time granularity | **One clock:** 1 day = 4 watches. Ship events and the crew ledger run per watch; economy, jobs and dives run per day. |
| C13 | Leaving the ship | The Captain leaves by the boat, scene by scene, never free-roam. Relic sections and station rooms are scene pages. |
| C14 | AI helper from the start | Level 0 "Instrument" is a terse status console, not a character. The "Ask the Ship" mode is hidden until Level 2. |
| C15 | Infected handler | Allowed: the Combine's top ranks are parasite hosts. Handler options remain. |
| C16 | Store/platform | Undecided; flagged in the tech doc. |
| (new) | Sentence "no surveillance cameras" and Ship Mind as witness | Retained; the Ship Mind's telemetry is the in-fiction evidence source. |

**File name map:** 00_README = `Test Depth  Index, Decision Log and Open Questions.md`; 01 = `Test Depth Design Bible.md`; 02 = `Test Depth  Cosmology, Reset Loop and Plot (v0.2).md`; 03 = `Test Depth  Economy, Jobs and Money (v0.2).md`; 04 = `Test Depth  Galaxy Generation and Nations (v0.2).md`; 05 = `Test Depth  Interface and 8 GB GPU Budget (v0.2).md`.

### 5.1 Meter consolidation [PROPOSED]
| Group | Player sees | Hidden director variables |
|---|---|---|
| Ship | Heat, Hull, Gas, Power, Rations, Air (combined "Supplies"), Hold | Noise (scene-only), Fuel/Charge |
| Threat | **Pursuit** (hunters), **Attention** (Demons; hidden until the first Reset) | Leak (feeds Pursuit, shown only as evidence), Neglect (director only), Exposure (shown only while a passenger is aboard) |
| Crew | Morale, Trust (per crew) | Fear, Loyalty, Suspicion matrix, Secret exposure |
| World | Reputation per bloc, Renown per career | Front control, market state |
| Plot | Moon Trust, Ship Mind level, Loop number | Truth map, handler, spy |

---

## 6. Scale ladder (answers 8.2)

I recommend keeping "thousands" as the long-term architecture and growing through tiers. Because the generator is seeded and deterministic, adding systems costs mainly art, writing and testing, not engineering.

| Tier | Systems | Anchors | Purpose |
|---|---|---|---|
| **Slice** | ~40 (one region, 3–4 powers) | ~12 | A complete small game: Act I plus a short sandbox |
| **Alpha** | ~150 | ~30 | Full careers, two Moons reachable |
| **Beta** | ~400 | ~60 | First full Loop cycle and Harmonic prototype |
| **Release** | ~1,000 | ~100 | Everything shipping |
| **Post-release / architecture limit** | 3,000+ | ~150 | Growth by updates, region packs |

---

## 7. New open questions arising from this round

| # | Question | Recommended |
|---|---|---|
| F1 | ~~Moon motive~~ answered in Round 3. Attention drivers remain proposed. | Yes |
| F2 | ~~Contacts carry over as Log knowledge~~ withdrawn: nothing persists in-world; the player's own memory is the only carry-over. | n/a |
| F3 | Spy exists in about half of later Loops, and recruits can be plants? | Yes |
| F4 | Does the Captain have a name, a record and a background, and did Command pick them for a reason? (a hook for the nemesis and the liaison) | Yes: named, a short service record |
| F5 | Is Haldmark Command itself partly parasite-held (the old T3), and does the Captain learn this in Loop 1? | Varies per Loop; revealed late |
| F6 | Do crew carry over *as people* in later Loops (same seven)? | Yes, fixed people |
| F7 | Mercenary: a named seventh or eighth crew member hired in Act I or Sandbox? | Hired in Sandbox; a recurring face |
| F8 | After the true ending, does a free sandbox continue? | Yes |
| F9 | The Harmonic needs how many "chord" worlds (a count to design the campaign)? | 7 |

## Operator notes (2026-12-14)
- **This is a star ship.** It has submarine likenesses (subspace, surfacing, silent running), but there is no shore: only planets, space stations, relics and other ships. Game text avoids sea words.
- **The full game opens at the station:** the experimental ship production station in an asteroid field is attacked and destroyed with every sister ship. Command sends the Captain to blend in and find out about the enemy controlling the other space nations, and says a spy may be aboard. The slice tells this as text on its opening screen; the playable opening (primer: Yard Night, the Event, the Escape, the Note) is not built.
- **Finding the spy is one section of the whole game**, its first stage.
- A wrong accusation does not end the game.
- Narration rewording by the model is to be tested, and put into the game if it passes (`plan-f10-rewording.md`).
- Typed orders wait for a press (or Enter), and the model may take up to 5 seconds.
- **Sea words still in the design docs**, to replace when that content is built: Boat Bay, "the one boat left", slips, Halden Straits, convoy, "yard" (say station). Kept in the game on purpose: dive, surface, silent running, watch, Keel, hold, the title Test Depth, and the faction names Free Ports and Tidal Reach.

## Messenger drones (operator, 2026-12-14)

- **Messenger drones are faster-than-light mail.** They drop out of subspace into normal space, send their messages, and drop back.
- **The ship can intercept them, and nobody else can.** Its hull sits half in subspace, and the EAR (Emission Array Receiver) listens to subspace as well as to real space.
- **The crew discover this while submerged:** one day they pick up a messenger drone and realise what they can do. Plot plan: a discovery scene early on, before mail can be intercepted on purpose.
- **Built 2026-12-15** (`plan-g10-drones.md`): the first time the ship is under, the array hears a drone, and only after that are the two intercept jobs offered.
