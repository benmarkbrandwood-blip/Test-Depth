# PLAN: Test Depth — Design Completion Plan (no code until Stage 8 sign-off)

**Audit 2026-12-27:** design stages D0 to D8 are signed off; the question of what makes the game buildable was answered by the vertical slice. The jobs file now holds 194 jobs of 16 kinds. Read this as history.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (later):** the staged design D0 to D8 stands. The game has since grown well beyond the slice it describes; CLAUDE.md section 2 lists what is built.

**Librarian type:** plan
**Status:** Stage D0/D1 drafted in `design-findings-v0.3.md`; D2/D3/D5 drafted in `design-draft-play-structure.md`; D6/D7 drafted in `design-draft-tech-and-budget.md`. Awaiting your sign-off on D0–D1, then answers to the new questions (findings §7, tech §6).
**Started:** 2026-12-12
**Last updated:** 2026-12-12 (round 3: persistence reversed; narrative draft and primer added)

> **Round 2 (2026-12-12):** the Question Bank answers were given as "defaults except 4.1, 8.2, 10.1" plus extra direction. Where the user's reply overrides a default, `design-findings-v0.3.md` §1 is authoritative. In particular: 1.1/1.2 (player is the Captain, not a correspondent), 5.2 (complete Reset, no Strongbox), 5.1 (the *player* discovers the Loop, not the character), 8.2 (grow from a small slice), 3.x (dive investigation optional), and the correction that Demons are drawn to suffering, not warmth. Defaults in §5 that conflict (e.g. 1.2 Rauth dead, 1.6 no skills, 2.5/2.6 campaign length) are superseded by the findings doc.

> This is a **design** plan. `staged_implementation.md` is a code-safety ladder (prototype, dry run, test, copy, main) and applies *after* Stage D8 below. No code is written until D8 is signed off.

---

> **Round 3 (2026-12-12):** the user reversed persistence: nothing in-world carries over a Reset. Defaults **5.4, 5.8 and 5.10** and the Archive/Recall/Moon-Trust carry-overs are superseded by `design-findings-v0.3.md` Round 3. Draft D4 is in `design-draft-narrative.md`; the human-readable overview is `game-primer.md`.

## 1. What was asked for

"Have the whole game described first, before attempting to write any code; create a staged plan for good game creation, building on the docs already present. Ask me heaps of questions about the game, gameplay, menu structure, etc."

## 2. What decides whether this is buildable at all

1. **Scope.** The docs describe four games stacked together: a trade and job sim (03), a social-deduction mystery (Bible §9), a roguelite time-loop (02), and an LLM-driven conversation game (Bible §6, 05). Each is a full project. Only one of them can be the spine; the others must serve it. Until that is decided, nothing else can be sized.
2. **The Loop erases the economy.** A Reset wipes credits, cargo, parts and upgrades (02 §3.2), so the player re-grinds the trade and job systems every Loop. If the trade loop is not fun for hours, the loop structure is fatal. If it is fun, the loop structure is a gift. This must be decided by a paper test, not by argument.
3. **Writing and art volume.** Beats x phrasings x 7 voices, plus ~150 anchors and ~1,300 images, is far beyond one person unless the slice is small and the content is template-driven. D6 produces the actual counts.

## 3. My assessment

### 3.1 What is strong
- **The central image is excellent**: a ship that must surface to vent heat, with a traitor aboard. Heat as clock, theme and Demon-bait is the best idea in the docs, and it ties mechanics to cosmology.
- **"The game owns the facts, the model owns the words"** is the right LLM architecture, and the no-LLM fallback as test baseline is exactly right.
- **The irony of the Ship Mind** (the only mind that can survive Resets is the kind the Moons banned) is a real narrative engine.
- **Constants vs. variables** is a clever way to justify procedural content and to give the player a deduction puzzle at the meta level.
- **The tone note (Bible §12)** shows good judgement; the cosmology re-framing (demons, not a people) resolves most of it.

### 3.2 What does not mesh (contradictions between the docs)

| # | Problem | Where | Suggested resolution (pending your answer) |
|---|---|---|---|
| C1 | Cross-references point to `00_README.md`, `01_`–`05_` names; real files are named `Test Depth ... (v0.2).md`. The Bible has two Status lines (v0.1 and v0.2) stacked at the top. | All docs | Add a glossary and a rename or alias table in Stage D0. |
| C2 | **Truths vs. Demons.** Bible §5.1 draws T1–T6 per run and computes 7 x 5 x 6 = 210 seeds. Cosmology §2 says Demons always exist, and §3.3 re-rolls only T1–T3. T2 ("no demons") then contradicts rule 1. The Bible's v0.2 note says T4 and T6 were merged (T6 default) but never mentions T5 (the ship is a Moon fragment), which 02 handles separately as the Ship Mind. | Bible §5, 02 §3.3 | Decide what a Truth is now. Recompute the seed count. |
| C3 | **Who is the player?** Suggested: war correspondent. But the screens have the player choosing routes, trading, hiring, accepting jobs and judging the spy, while Rauth is the Commander (and can be the spy). Mutiny, accusation and "kill the spy" assume authority the correspondent does not have. | Bible §9, §14; 05 | Q1.1–Q1.4. |
| C4 | **Loop vs. economy** (see §2.2). Credits, cargo, parts and upgrades reset every Loop; the 03 economy is therefore replayed from zero each time. | 02 §3.2, 03 | Paper-test, then consider a partial carry-over (Strongbox) or a compressed Loop-2+ opening. |
| C5 | **Loop vs. the spy pillar.** The spy and handler re-roll every Loop, so deduction knowledge cannot carry over; only meta knowledge does. What happens to a half-finished investigation when a Reset hits? Is Loop 2's spy hunt a replay of the same puzzle? | 02 §3.2, §8 | Q3.x. Possibly: the Ship Log records *methods and tells*, not identities. |
| C6 | **Marsh's tell.** "Knows things before they happen" is her spy tell (Bible §9) and, after v0.2, a constant time-effect on her (02 §2 rule 8). A constant cannot be a tell. | Bible §9, 02 §8 | Give her a different spy tell; keep the time-effect as lore. |
| C7 | **Staying under kills pillar 3.** At Stage 3 heat no longer limits dives, so the dive/surface rhythm ("the heartbeat") disappears in the late game. What replaces it? | 02 §4, Bible §0 | Q2.x: late game needs a different clock (Attention, time skipped outside, Warden's demand). |
| C8 | **Passengers.** Bible bans passengers and quest seeds 25, 53 and 65 depend on that ban; 03 §5.5 reverses it via an unapproved Exposure meter. | Bible §2.3, 03 §5.5 | Q4.x. |
| C9 | **Factions differ.** Bible §4.1 lists 10 factions; 04 §5.1 lists 12 powers (Arc Concord, Meridian Reaches, Dustborn, Deepfolk are new; Combine and Syndicates become overlays). Anchor counts: "a few hundred" (02) vs. ~150 (04). | Bible §4, 02 §3.3, 04 §5–6 | Single canonical faction table in D0. |
| C10 | **Sister ships.** "Lost" is a constant (02 §3.3) but feature 19 says "in some Loops one survives" (a variable). | 02 §3.3, §10 | Decide; cheap fix. |
| C11 | **Meter overload.** Heat, Pursuit, Leak, Neglect, Attention, Exposure, Hull, Gas, Power, Air, Rations, Noise, plus per-crew Trust, Fear, Loyalty, Morale, Suspicion matrix, Secret exposure. Some are redundant (Leak -> Pursuit; Neglect is a director input, not a player meter). | Bible §11, 02 §7, 03 | D3 consolidation: which does the player see, which are hidden director variables. |
| C12 | **Time granularity.** Crew ledger is hourly; economy and jobs are daily; dives are "days"; shifts of shipboard time are never defined. | Bible §9.2, 03 | D3: pick one clock and define sub-steps. |
| C13 | **"Never leave the ship in combat" vs. boarding, relic sections and shore leave.** Boat trips, relic sections and world surfaces are used as locations. Which crew can go; is the player ever off-ship? | Bible §2.3, §3.3 | Q1.x. |
| C14 | **Moons banned AI; the Navigator's/others' chart and the console "Ask the Ship" mode assume an AI helper from the start.** Level 0 "Instrument" must not read as an AI. | 02 §5, Bible §6.5 | Check in D4 voice rules. |
| C15 | **Combine as spy handler "infected" vs. T2 "no infection".** Handler list (Bible §5.2) has an "infected" option that conflicts with the new cosmology if the Combine are only Demon instruments. | Bible §5.2 | Align with C2. |
| C16 | **Steam disclosure** says "Steam" in places; no decision on platform/store. | Bible §6.8, 05 | Q9.x. |

### 3.3 What is missing (not yet specified anywhere)
- **Minute-to-minute play.** What the player *does* in 30 minutes, especially during a dive (Das Boot boredom needs actual gameplay, not a wait).
- **Session length, campaign length, number of Loops** (a Loop of 20+ hours would make a 5-Loop game 100 hours).
- **Fail states**: ship loss, crew death (permanent?), mutiny, running out of money. What does "game over" look like inside a Loop game?
- **Save/load rules** with Loops, Recall and a deterministic seed.
- **Menu structure and new-game flow**: main menu, new game options, loop-aware Continue, settings.
- **Tutorial and onboarding** (prologue as tutorial is stated; not specified).
- **Silent Running, Strike, Stand-off, the Fix** (Bible §7): named but not designed. These are the only "action" gameplay and carry the whole tension.
- **Spy deduction rules in detail**: how many events, how fair are clues, how can a player be *certain*, what makes an accusation correct. A spreadsheet test is needed.
- **Combat or no combat** in the economy: hunters, pirates, interdiction.
- **Audio, music, sound design**, art direction, UI style.
- **Engine, language, platform, input, performance targets.**
- **Localisation** (the LLM and validator are probably English-only).
- **Content rating and audience.** Violence, drugs (hard narcotics are on the goods list), cults.
- **Writing budget** (beats x phrasings x 7 voices x moods).
- **Business questions**: solo or team, release target, commercial or hobby, Early Access.
- **Mod support, seed sharing, difficulty settings, accessibility beyond 05 §5.**

### 3.4 Biggest risks (ordered)
1. Scope (§2.1). 2. The Loop erasing the economy (§2.2). 3. The spy puzzle not being fair or fun: a deduction game lives or dies on clue design, and only a paper playtest can test it. 4. LLM latency, quality and VRAM on an 8 GB card with a 4B model, which is unmeasured. 5. Art and writing volume.

---

## 4. Staged plan

Each stage ends with something you can *observe*. The next stage does not begin until you sign off the previous one.

| Stage | Name | Output (a document or spreadsheet) | Acceptance test (observable) |
|---|---|---|---|
| **D0** | Canonicalise | `docs/glossary.md`; fixed cross-references; decision log updated; C1–C16 resolved or consciously deferred | A new reader can answer "what is a Run, a Loop, a Campaign, a Truth, a Handler?" from the glossary alone, and no doc contradicts another on any item in §3.2 |
| **D1** | Core identity | `docs/design-identity.md`: one-page pitch v2, pillars ranked, the *spine* (which of the four games leads), player role and authority, tone and rating, audience, session and campaign length, win/fail states | You can state the game in two sentences; every pillar maps to a feature; every feature that maps to no pillar is cut or parked |
| **D2** | Minute-to-minute loop | `docs/design-gameplay-loop.md`: a full worked 30-minute session (port -> job -> dive -> surface -> crisis -> port) as a timestamped script; detailed designs of Dive, Surface, Silent Running, Strike, Fix | You can read the script and say "that is fun" or "that is boring" at each timestamp; every wait has something to do |
| **D3** | Systems specs | `docs/design-systems.md`: consolidated meter list (player-visible vs. director-hidden), clock definition, heat and gas model, hold, crew state, spy simulation rules, trust/mutiny rules, fail-state rules; each system as inputs -> rules -> outputs | Every number the HUD shows has a formula; no meter is unexplained; the spy simulation fits on a spreadsheet |
| **D4** | Narrative spine | `docs/design-narrative.md`: the story across Loops (what the player learns in each), the endings matrix with exact conditions, the Act structure per Loop, the 7 crew bibles and voice cards, ship-mind voices, the prologue script | Every ending has a reachable, testable condition; each Loop has a stated "new thing learned"; each crew member has a distinct voice sample |
| **D5** | Menus and screens | `docs/design-ui-flow.md`: main menu, new game, continue, settings, pause; every screen's wireframe with every control, state transitions between screens (a flow diagram), keyboard map, accessibility; the first-hour tutorial flow | You can click through a paper (or Figma/HTML) mock-up of the first hour with nothing undefined |
| **D6** | Content volume and writing budget | `docs/design-content-budget.md`: counts of beats, phrasings, quest atoms, hooks, anchors, images, sound, per tier (slice, release); who or what produces each; hours per item | A table with totals and total hours; the slice fits your available hours |
| **D7** | Tech design | `docs/design-tech.md`: engine/language/platform decision (with a one-day spike if needed), data formats, save format, LLM runtime (Ollama vs. embedded), benchmark plan, validator spec, determinism rules, test strategy | The architecture diagram has no "TBD"; the benchmark that decides the 4B model has a pass/fail threshold |
| **D8** | Paper playtest and slice definition | A spreadsheet or card-game version of one spy case and one trade loop played with a friend (or alone); `docs/plan-vertical-slice.md` with acceptance criteria | The paper spy case can be solved fairly in 30–45 minutes; the paper economy shows non-trivial choices; the slice plan lists exactly what is in and out |
| **Then** | Code via `staged_implementation.md` | Each slice feature gets its own plan doc (stages 1–5) | n/a |

### 4.1 Rules for this plan
- Prefer *cutting* to *adding*. Anything that is not on the slice list goes to a "Parked" section in the relevant doc.
- The vertical slice must be a **complete small game on its own** (one system cluster, a few ship rooms, 3–4 crew, one spy case, ten jobs, one dive, one ending), not a tech demo.
- Everything stays "v0.x brainstorm" until D8; only D0–D8 documents are authoritative. The v0.2 docs become the idea quarry.
- Superseding, not rewriting: corrections go at the top of the affected doc as "Findings (supersedes ...)" per `project-guide.md` §3. A sibling `docs/rejected-ideas.md` records anything cut and the reason.

---

## 5. Question Bank

Numbered so you can reply "defaults except 1.3, 4.2, 7.1". **Recommended default in bold.** Questions already open in the old docs are folded in and marked (old).

### 1. The player: role, authority, viewpoint
1.1 Who is the player? **War correspondent embedded aboard** / the Commander / a new officer / the ship itself / other. (old)
1.2 If correspondent: why do the crew obey your route and trade choices? Is the Commander a "co-pilot" who executes your plans, or are *you* effectively captain by a battlefield appointment after the prologue? **Rauth is dead/incapacitated in the prologue or is an advisor you can overrule at a trust cost** (or: remove the "Rauth can be the spy" case).
1.3 Does the player have a name, face and background, or are they a blank? Voiced or silent protagonist? **A name and short bio, no portrait.**
1.4 Can the player be injured or killed on board? **Yes (limited), see 1.7.**
1.5 Does the player ever leave the ship personally (relic sections, station rooms)? Bible §3.3 shows locations the player examines. **Yes, via the boat, scene by scene, never as free-roam.**
1.6 Does the player have skills or a character build (e.g. Navigator-trained, Medic-trained)? **No build, only relationships and knowledge.**
1.7 What does failure look like? Ship destroyed, crew dead, mutiny, bankrupt, Attention maxed = Reset. (old: can the player die?) **Failure bends into a Reset (the Loop makes it free), with a Log entry; only the true ending is a "win".**
1.8 Is there a way to *lose permanently* (a game-over screen), or is the game always one more Loop? **Always one more Loop until the true ending.**
1.9 Can crew die? Permanently within a Loop? **Yes within the Loop; they return at the next Reset; their deaths are logged.**

### 2. Core experience and spine
2.1 Which of the four games is the *spine*: trade sim, spy hunt, loop mystery, or conversation? **Spy hunt + loop mystery; trade is the engine that feeds them.**
2.2 In one sentence, what should the player feel at the end of a session? (Tense? Clever? Cosy? Haunted?) **Clever and uneasy.**
2.3 How long is a typical session? **45–90 minutes, with a safe save point at each Port.**
2.4 How long is a Loop (real hours)? **3–5 hours for Loop 1, 1–2 for later Loops.**
2.5 How many Loops in a full campaign? **4–6 (plus true ending).**
2.6 Total campaign length target? **15–25 hours.**
2.7 Is there a real-time element anywhere, or is it all turns and days? (05 says turns.) **Turn-based, no real-time pressure except optional timers in Silent Running.**
2.8 Which Bible pillar would you sacrifice first if forced to? **Pillar 1 "every room has a story" (cut rooms to 8).**
2.9 What are your three favourite moments from the reference works (Das Boot, Passage at Arms, etc.) that this game *must* contain? (free answer)
2.10 Which games should this *feel* like in play, and which should it *not* feel like? (Starcom, Elite, Disco Elysium, Papers Please, Return of the Obra Dinn, FTL, Outer Wilds, Suzerain, Pentiment, Subnautica Below...) (free answer)

### 3. The Dive, Surface and the spy puzzle
3.1 What does the player *do* during a Dive? Choices per day? Events only? **A daily "watch" scene: 1–3 ship events requiring a decision or a conversation, with crew schedule changes; dives of 3–10 days.**
3.2 Can the player skip or compress the Dive? **Yes, with a "skip to next event" option; the ledger still records.**
3.3 What happens when heat hits max? Forced surface, damage, crew casualties? **Forced surface at the worst nearby site, plus damage.**
3.4 How many spy actions per Loop? **8–12 detectable events.**
3.5 How is the spy *proven*? A single decisive clue, a chain, a vote, a confession? **A chain of 3+ independent clue types (telemetry, testimony, physical) before "formal accusation" is offered.**
3.6 Can the player *always* solve it fairly, i.e. does the generator guarantee enough clues? **Yes, the generator is validated: the spy is uniquely identifiable by clue chain by day X.**
3.7 What does a wrong accusation cost, exactly? (Bible: trust collapse, mutiny.) **Trust -; mutiny risk; the accused may leave the ship for the Loop.**
3.8 Can the player confront without proof? **Yes, with an "interrogation" scene and risk.**
3.9 What happens if the spy is never found within a Loop? **A late-Loop catastrophe the spy enables (ship lost = soft Reset).**
3.10 Do you want a "second traitor"/sleeper variant (Bible §5.6) in the base game? **No in the slice; yes as a Loop 3+ twist.**
3.11 Should the player see the crew's schedules (a timeline) or deduce them? **A timeline of what the player has *observed or been told*, never the truth.**
3.12 How reliable are NPC witnesses? Can innocent crew lie (for their own secret)? **Yes, innocent secrets cause false alibis; this is the core fairness test.**
3.13 What are Silent Running, the Strike, the Stand-off, the Boarding Party and the Fix as *mechanics* (cards, assignments, dice, timers, choices)? These need designs. **Assignments + a hidden roll weighted by crew skill; each scene 5–10 minutes.**
3.14 Do you want any physical/graphical puzzle in the rooms (the Fix is "the room is the puzzle")? **A light schematic puzzle: reroute flow on a diagram.**
3.15 Is there any *combat* at all (hunters opening fire, damaging the hull)? **Only as consequences of Silent Running, not an interactive combat screen.**

### 3b. The crew
3b.1 Are the seven crew fixed characters in every Loop (only roles, secrets and the spy re-roll)? **Yes: fixed people, re-rolled secrets and spy.**
3b.2 Can crew be hired or replaced after a death or departure (wages are a money sink, so presumably yes)? **Yes, from ports, as unknowns with a thin dossier, which makes them natural spy-plant candidates.**
3b.3 Are seven suspects too many for a fair 30-45 minute deduction? **Slice uses 4 crew; full game 7.**
3b.4 Bible §3.4 lists 13 rooms but says "about 12". Which is canonical? **13 canonical, slice uses 5.**

### 4. Passengers, Exposure and the hidden void
4.1 Is the Exposure mechanic approved? (old) **Yes, passengers allowed for rescue, defector and witness jobs only.**
4.2 Where do passengers sleep? **Cold berth in the void or the Boat Bay.**
4.3 Does the ship's Smuggler's Void make hiding contraband a *puzzle* or a simple capacity? **A capacity with inspection rolls.**
4.4 Does the crew know about the hidden void? **Yes; the spy can leak it.**

### 5. Loops, persistence and Recall
5.1 Does the player know about the Loop from the start or discover at the first Reset? (old) **Discover it at the first Reset; the Bible, the loading text and the store page can still allude to it.**
5.2 Strongbox: credit carry-over? (old) **No in the slice; test after D8.**
5.3 What is the very *first* Reset trigger the player will meet? **Attention max at the end of Act II.**
5.4 Does the player always lose items and ship upgrades? Is there any physical persistence at all (the ship's Mind only)? **Mind, Log, Moon Trust, Recall only.**
5.5 Does the prologue replay every Loop? **Short, skippable after Loop 1.**
5.6 What is the player's *reason* to keep playing Loop 2? What new thing does Loop 2 offer that Loop 1 did not? **New actions unlocked by knowledge (e.g. contact a Moon relay), and a changed spy.**
5.7 Can the player *voluntarily* trigger a Reset? **After Loop 1, yes, with a Recall cost.**
5.8 How many Recall charges at the start and per Loop? **1 per Loop, +1 per Moon Trust level.**
5.9 What does Recall rewind exactly: a conversation, a day, a decision? **The last scene/turn only.**
5.10 Does the Notebook affect play (Demons read it) or is it flavour? **Mechanical in Loop 3+, flavour before.**
5.11 Is the spy ever the same person across Loops (02 §8 twist)? **Rarely, as a designed clue.**
5.12 How does the opening of Loop 2 get *shorter* without being dull (skip prologue, start with anchors)? **A "Fast Opening" with a known cast and a starting loan.**

### 6. Truths, handlers and the cosmology
6.1 What is a Truth now (see C2)? **A hidden "flavour of the lie" about the Combine (T1 infected, T2 mundane corporate, T3 compromised Haldmark), re-rolled each Loop; the Demons themselves are constant.**
6.2 What does Haldmark's war *want*? What does each side believe? **A one-page "what everyone believes" table (D4).**
6.3 Does the player ever *meet* a Demon-touched character? **Only as tells (Attention 4–5) and the recurring nemesis.**
6.4 Is the Hollow Moon's twist fixed or varied per Truth? **Varied per Truth; limit to 3 variants.**
6.5 How many Moons does the player visit in a normal run? **2–3 per full campaign, all 5 for the true ending.**
6.6 How strongly does the Moons' secret appear in a normal playthrough? (old) **Obvious by the end of Loop 1; contact is Loop 2+.**
6.7 Are non-human species allowed? (old) **No; humanity only with variants.**
6.8 Are there any *good* Demon contracts (feature 18) and what happens if the player accepts? **One, as a late Loop moral test.**
6.9 Does the Combine remain a human organisation with some hosts? **Yes.**
6.10 The Ship Mind: does it have a name from the start? **Siebenschläfer is the designation; it picks a name by Level 3.**
6.11 Is the Ship Mind *ever* wrong or deceptive? **Occasionally, and the player can learn when.**

### 7. Economy and jobs (from 03)
7.1 Is trading a *main* activity or a side income? **Side income; jobs are the main income.**
7.2 Is the commodity list (40 goods) too many for a slice? **Cut to ~15 for the slice, with all groups represented.**
7.3 Does "gas" mean reaction/coolant gas? (old) **Yes.**
7.4 How many job categories in the slice? **4: cargo, rescue, smuggling, espionage.**
7.5 Do you want the Dispatches mechanic (the correspondent files stories for money and influence)? **Yes, as a late addition only.**
7.6 Are wages and morale mechanics needed in the slice or can the cost be a fixed burn? **Fixed burn in the slice; morale from 3 needs only.**
7.7 Does the player pay for things in different currencies per nation? **No: one currency.**
7.8 Do reputation and tariffs need to be per-nation (12) or per-bloc (4)? **Per-bloc in the slice.**
7.9 Can the player *lose* their ship's ownership or be arrested? **Yes: detention scene as a soft fail.**
7.10 Is there any player-facing economy simulation (price graphs) or only a "trend arrow"? **Trend arrow + last-seen price.**
7.11 What is the scale of money? Should numbers be five-digit (credits in the thousands)? **Keep as is; simplify later.**
7.12 Should trading make the *spy* hunt harder or easier? **Jobs feed canary traps; trade is the cover for time.**

### 8. Galaxy, nations and scale
8.1 Prototype size: 300–400 systems vs. full? (old) **300–400 for the generator test; slice uses ~40 systems.**
8.2 You asked for thousands of systems. Given the player visits ~100–200 per Loop, are you happy to keep 2,000–3,000 as the *release* target and build the generator for it, while the slice uses ~40? **Yes, keep thousands. (Reopening option: 600–1,000 would cut art and testing cost sharply.)**
8.3 Is the web map a *puzzle* (hidden lanes, rumours) or a plain graph? **Hidden lanes discovered via rumours and the Log.**
8.4 Does the system ray have meaningful in-system travel (normal engines, days)? **Yes, short in-system hops cost days and gas.**
8.5 What do "normal engines" do vs. the warp drive? (03 mentions upgrades) **Normal: in-system speed; warp: lane travel.**
8.6 Is the war front visible to the player and affected by their actions? **Visible on the map as shaded regions; shifts every 15 days.**
8.7 Do you want player-visible factions (12) or fewer (6) in the slice? **4 in the slice: Haldmark, Free Ports, Combine overlay, Cold Choir.**
8.8 Does time-skipped-while-under (02 §4) mean real in-game days pass for everyone else? **Yes: it is the cost of staying under.**
8.9 Seeds: can players enter or share galaxy seeds? **Yes (a menu option), with a per-Loop re-roll.**

### 9. Menus, screens, UX
9.1 Main menu: New Campaign, Continue, Settings, Log (meta), Quit — anything else (Gallery, Credits, Seed Explorer)? **As listed, plus Credits.**
9.2 New Campaign options: seed, difficulty, storyteller preset (Steady/Pressure/Chaos), LLM tier, ironman? **Seed, storyteller, LLM on/off (auto-detected), ironman off.**
9.3 How many save slots? Autosave at Port? **Autosave at every Port and before every Reset; 3 manual slots.**
9.4 Does Continue after a Reset show the Log first? **Yes, a Reset Summary page.**
9.5 Is the console *required* or fully optional with chips? (05: optional) **Optional, chips cover everything critical.**
9.6 What are the consoles' typing rules (history, tab completion, undo)? **History, tab-complete of names, an `undo` verb tied to Recall.**
9.7 Is there a tutorial overlay or purely diegetic tutorial in the prologue? **Diegetic (prologue) plus an optional hint line.**
9.8 Controller support? **No.**
9.9 Resolution, windowed/fullscreen, UI scaling targets. **1080p baseline, scalable UI, windowed or fullscreen.**
9.10 Is there a pause in Silent Running? **Always, turn-based.**
9.11 Screen reader support? **Text-first design makes this achievable: yes, planned.**
9.12 Language: English only at release? **Yes; the localisation question stays open until D7.**
9.13 Does the game show *any* animated art (heat glow, static) or only stills and UI effects? **Stills + UI effects.**
9.14 Audio: music, ambience, voice? **Ambient + stingers; no voice.**
9.15 Is a Journal/Log the *save system* (Bible §9) too? **No: separate; Log is knowledge, saves are state.**

### 10. LLM and technical
10.1 You have decided the game *requires* an 8 GB GPU. Should the LLM therefore be required for free-text play, with the no-LLM mode kept only as test harness and safety net (Bible §6.4)? **Yes: LLM required for free text; chips + authored text always work underneath.** (Alternative reopens your decision: ship no-LLM as a supported mode.)
10.2 Model class and distribution: Ollama, embedded llama.cpp, or both? (05) **Embedded llama.cpp in the shipped build; Ollama endpoint for dev.**
10.3 Is free-text input required for the slice? **Chips only in the slice; free text in the LLM milestone.**
10.4 Max acceptable latency per line on 8 GB? **Under 3 s per line, under 1 s per intent.**
10.5 Engine and language: Godot, Unity, Unreal, Python + pygame/Qt, web (TypeScript), other? **Godot 4 (GDScript/C#), because UI-heavy, 2D, cross-platform, no licensing; decided after a 1–2 day spike.**
10.6 Target platforms: Linux, Windows, Mac, Steam Deck? **Windows + Linux first.**
10.7 What is the data format for content (JSON, YAML, SQLite, a custom DSL)? **YAML/JSON authoring -> compiled to SQLite at build.**
10.8 Determinism and testing: headless simulation runs of the whole game for balance? **Yes, the sim core must be headless and engine-independent.**
10.9 Do you want the *same code* to run the simulators (03 §9) and the game? **Yes: a pure core library plus a thin UI.**
10.10 Source control/hosting: git? **Yes (the repo is not under git yet; add .gitignore and first commit per guide).**
10.11 Free Workers: should the local models draft *content* (phrasings, quests) or only code tasks? **Content drafting, always human-reviewed.**
10.12 Generative-AI art: used or not? If yes, which tool and licence? (Bible §10, Steam disclosure) **Decision needed; defaults to "hand-curated stock pool with generative variants disclosed".**

### 11. Art, audio, tone
11.1 Art direction: painterly, pixel, flat vector, photo-collage, graphic noir? **Graphic noir stills with a limited palette per faction.**
11.2 Where does the art come from: you, generated, commissioned? **Mixed; hero art commissioned if budget allows.**
11.3 Content rating: violence, hard drugs, torture/interrogation, suicide-adjacent scenes (host begs to be killed)? **A mature but non-graphic 16+ tone.**
11.4 Humour: Leisure Suit Larry-style console wit, or sober Das Boot? **Dry, with crew banter; sober in crises.**
11.5 Title: Test Depth, Heat Sink, Seven Sleepers, Surface Interval? **Test Depth.**

### 12. Production and ambition
12.1 Solo or team? Hours per week? **Needed to size D6.**
12.2 Commercial release, free release or personal project? **Needed (affects disclosure, rating, polish).**
12.3 Target date for slice, alpha, release? **Slice in ~4 months part-time; the rest open.**
12.4 Early Access intended? **No decision yet.**
12.5 Budget for assets (art, music, tools)? **Needed.**
12.6 How do you want to playtest: friends, a Discord, none? **Friends + paper first (D8).**
12.7 Is modding or user content a goal? **No for v1.**

### 13. Doc housekeeping
13.1 May I rename or alias the v0.2 files to match their internal references (`01_design_bible.md` ... `05_...`)? **Add a mapping table in the glossary rather than renaming.**
13.2 May I merge the Bible's duplicated Status lines and annotate stale parts (as "supersedes" notes)? **Yes.**
13.3 Should `CLAUDE.md` be filled in now (it is still the blank template) with the project overview and the "no code until D8" rule? **Yes.**
13.4 Initialise git and commit the docs as the baseline? **Yes, on your instruction only.**

---

## 6. What cannot be built yet, and what not to fake

- **No VRAM or latency figures are real** until a benchmark runs on an 8 GB card (05 §6 is estimates). Do not size the LLM tier from the docs.
- **Do not claim the spy puzzle is fair** until the D8 paper playtest has been solved by someone who did not design it.
- **Do not put economy numbers in a game** until the headless simulator in 03 §9 passes its three bot tests. All prices, rates and percentages in 03 are placeholders.
- **Do not promise "thousands of images"** until D6 gives a count, a source and a review-hours figure (04 §8 estimates ~1,300 reviewed images, unverified).
- **Do not fake scripted betrayals.** Every spy tell must come from the simulation (Bible §1.7).
- **Do not fake LLM quality** in demos by hand-picking outputs; show validator-rejection rates.

## 7. Results log
_(Append dated results per stage here. A failed stage stays in the record.)_

| Stage | Result | Date | Notes |
|---|---|---|---|
| D0 | DRAFTED, awaiting sign-off (`design-findings-v0.3.md`) | 2026-12-12 | C1–C16 resolved or proposed |
| D1 | DRAFTED, awaiting sign-off | 2026-12-12 | Spine, role, length in findings §1, §3 |
| D2/D3/D5 | DRAFT (`design-draft-play-structure.md`) | 2026-12-12 | Scene engine, deduction ruleset, menus; untested |
| D6/D7 | DRAFT (`design-draft-tech-and-budget.md`) | 2026-12-12 | Godot spike proposed; budget estimates |
| D4 | DRAFT (`design-draft-narrative.md`) | 2026-12-12 | Single-Loop endings, Ship Mind levels, reveal timeline, voice cards |
| Primer | DRAFT (`game-primer.md`) | 2026-12-12 | Reader document from canon |
| Round 3b | RECORDED (findings R3.7) | 2026-12-12 | Command's knowledge, spy every Loop, ship notices Resets |
| Round 3c | RECORDED (findings R3.8) | 2026-12-12 | Mercenary fifth crew; physics in Escape scene; Jump Dance; Moons' knock-out tests |
| D8 | Spy case A kit WRITTEN, not yet played (`docs/playtest/`) | 2026-12-12 | Fairness invariants checked by script; paper plays pending; trade-loop paper test not started |
| D8 Play 1 | DONE (`playtest/archive/case-A-v1/RESULTS-play-1.md`) | 2026-12-13 | Correct accusation at W8, before I3/I4 known. Findings: 3 Actions per watch is too much information; "who did you see" needed a full table; the evidence against Okoye was too clear; short answers read as a manner tell |
| D8 Case A2 | WRITTEN, not yet played | 2026-12-13 | 2 Actions per watch, 7 rooms (OFF, CGO added), size-3 opportunity sets, full statement tables, Claude-as-facilitator prompt (`playtest/d8-claude-facilitator-prompt.md`) |
| D8 Play 2 | DONE (`playtest/archive/case-A2/RESULTS-play-2.md`) | 2026-12-13 | Fairness not testable (Player knew the answer). Three days too fast; wants quiet days, more spacing, free distracting clues, evidence board each turn |
| D8 Case B | WRITTEN, not yet played | 2026-12-13 | Spy picked at random by script and not read; 6 days, 5 Actions a day, quiet first day |
| D8 Play 3 | DONE (`playtest/RESULTS-play-3.md`); spy case accepted by operator | 2026-12-13 | Correct at Strong, 29/30 Actions, ratings 5/5. One experienced player. D8 NOT signed off: trade-loop paper test and slice definition outstanding |
| D8 trade loop, run 1 | ACCEPTED by operator (reached the end): fun 5/5, goal not met, trade barely pays (`playtest/RESULTS-trade-1.md`) | 2026-12-13 | One player; retune trade and re-run before sign-off |
| D8 money rules v2 | BOT-TESTED (`playtest/trade/trade-balance.md`), not played | 2026-12-13 | Easy/medium/hard meet goal 69/52/32%. D8 NOT signed off: slice definition outstanding |
| D8 trade loop | **PASS** (operator; `playtest/RESULTS-trade-jobs.md`) | 2026-12-13 | Run 1 played; v2 rules bot-tested. Only `plan-vertical-slice.md` is outstanding for D8 |
| Exception | Money simulator kept in `tools/money-sim/` | 2026-12-13 | Operator approved: a design tool, not game code |
| D0-D8 | **SIGNED OFF** by the operator, including [PROPOSED] defaults | 2026-12-13 | D5-D7 exist as the play-structure and tech drafts, not the separate files named in section 4. Slice scope: `plan-vertical-slice.md` |
| Godot trial | PASS, with the model picking only the action (`design-tech-spike.md`) | 2026-12-13 | Godot 4.8. Next: slice feature F1 |

## Status note (2026-12-23)
Design stages D0 to D8 were signed off on 2026-12-13 and the slice is built: see CLAUDE.md §2 for what exists. The scope risk in §2 was met by making the spy case the spine and the main plot chapters follow it (chapters 2 to 6 built, `design-draft-main-plot.md`, `plan-g34-harmonic.md`); Resets are complete, so the economy is re-earned each Loop by design.
