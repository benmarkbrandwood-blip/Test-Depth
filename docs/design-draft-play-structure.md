# Test Depth — Draft: Play Structure, Scenes, Menus and the Deduction Ruleset

**Librarian type:** plan
**Status:** DRAFT proposals for design stages D2, D3 and D5. Nothing here is tested. All numbers are placeholders until the D8 paper playtest. Written 2026-12-12.
Precedence: `design-findings-v0.3.md` wins on any conflict.

> **[Round 3 supersede notes]** The findings doc Round 3 (R3.1) removes all in-world persistence. In this file the following are superseded: the Recall rule and Player-knowledge row in §2, the Meta-save row in §3 (the Archive), the "Archive" menu item in §4.1, "Reset Summary -> Fast Opening" in §4.4, "Loop 2+ skips the Prologue" in §5, and the first-Reset and whole-game lengths in §1. Each is marked inline.

---

## 1. Session and campaign length

| Item | Proposal | Why |
|---|---|---|
| Session | **45–90 minutes**, ending naturally at a Port (an obvious save point) | Part-time makers and players; text-heavy turn-based play |
| Day | **4 watches**; a Port visit is 1–6 scene pages | Fixes C12 |
| A dive | 3–10 days; each day offers 0–3 *optional* ship scenes (see §6) | Dives must never be dead waiting |
| Act I (spy) | 4–6 hours (about 4–6 sessions) | The starter task |
| First Reset | ~~around 12–20 hours~~ **[Round 3: around 8–14 hours]** | A wipe is now total |
| Whole game | 40–80 h typical to the true ending (several Resets); a knowledgeable route is 6–10 h; the sandbox is open-ended | Nearly endless, as you want |

## 2. Fail states (a Loop game fails softly)

Failure never dumps the player on a "game over" screen. It ends the Loop.

**Escalation ladder (each rung is recoverable before the next):**
1. **Setback**: damage, a fine, a lost job, a crew injury.
2. **Crisis**: detention, impounded ship, a debt-collector scene, a mutiny warning, a hunter standoff. Always has at least two ways out.
3. **Loss**: ship lost, Captain captured or killed, mutiny succeeds, bankrupt with the crew walking off, Attention at max.
4. **Soft Reset**: the Loop ends with an ending card explaining *why* **[Round 3: nothing in-world persists, so there is no "what persisted" list and no Fast Opening; the world returns to the yard attack]**.

| Rule | Detail |
|---|---|
| Crew death | Permanent *within* the Loop; the person returns next Loop. The death is logged. |
| Recall | **[Round 3: no carry-over. A within-Loop boon from the Ledger Moon only, a few charges, gone at Reset.]** Undoes the **last scene only**, once. Cannot undo a Reset. |
| Ironman | Optional at New Game: one save slot, no manual saves, Recall disabled. |
| Player knowledge | **[Round 3]** The only thing that carries over is the player's own memory. The in-game Log is a within-Loop record and is wiped at Reset. |

---

## 3. Save and load

| Rule | Detail |
|---|---|
| What a save holds | `generator_version + galaxy_seed + loop_number + day/watch + RNG state + deltas (what the player changed) + crew/ledger state + Ship Mind state` |
| Autosave | On arriving at any Port, before every dive, before every scene engine scene, before every Reset. Last 5 autosaves rotate. |
| Manual save | 3 slots, available at rest (map, ship, port screens), not mid-scene |
| Meta-save | **[SUPERSEDED by Round 3]** was: the Archive. Now only out-of-world data (settings, endings seen, loop counter) is kept, and only if you approve those conveniences. |
| Determinism | Boards, markets and the spy's actions regenerate from `(seed, loop, day)` so a reload shows the same world. Hidden dice are seeded per scene, so reload-scumming a scene gives the same roll (Recall is the only legitimate retry). |
| Versioning | Saves carry `generator_version`; incompatible saves get a clear message, never a silent break. |

---

## 4. Menu flow and screen map

### 4.1 Main menu
`Continue` · `New Campaign` · `Load` · ~~`Archive`~~ *(only an "endings seen" list if approved)* · `Settings` · `Credits` · `Quit`

### 4.2 New Campaign
1. Name the Captain (a default exists; written per findings F4).
2. Options: **Galaxy seed** (random or entered), **Storyteller preset** (Steady / Pressure / Chaos), **Difficulty** (Cautious / Standard / Hard: affects pay, hunter strength and Recall), **LLM** (auto-detected GPU; "Authored text only" fallback toggle), **Ironman**, **Accessibility** (text size, contrast, typing speed, dyslexia font).
3. Confirm -> Prologue.

### 4.3 In-game frame (from 05, plus Careers)
Top bar: Day, Cr, Heat, Hull, Supplies, Crew, Pursuit, Loop. Content area: image + page text + action chips. Bottom: tabs `MAP · SHIP · CREW · CARGO · LEDGER · CAREER · LOG`, then the console.

**Pause (Esc):** Resume · Save · Load · Settings · Archive · Main menu.

### 4.4 Screen flow (core path)
```
Main menu -> New Campaign -> Prologue (tutorial) -> Ship (Control Room)
Ship -> Map -> System ray -> Location -> {Market | Job board | Talk | Repair | Leave}
Location -> Dive planner -> DIVE (daily watch scenes, optional) -> Surface site -> Location
Any screen -> Crew / Evidence board / Ledger / Career / Log
Scene (Silent Running / Strike / Fix / Stand-off) interrupts Dive or Surface, returns to the screen it came from
Reset -> ending card -> Prologue again (skip option only if approved as an out-of-fiction convenience)
```

### 4.5 Console behaviour
Phrase chips are always present and cover every critical action; free text (LLM required, per your decision) is an extra layer; `undo` is tied to Recall; the `Do/Examine` verb parser stays fully authored; history up-arrow; tab-complete for names and goods. Text input never blocks progress; a stuck player can always click.

---

## 5. Tutorial (diegetic first, hints second)

| Beat | Teaches |
|---|---|
| Yard Night (talk to 2 crew in rooms) | Console, chips, Do/Examine |
| The Event | Heat gauge, a forced first dive |
| The Escape | First heat spike, first **Surface** (cold body), the Lung room |
| The Note | Ship overview, crew screen, Command's Mandate (first job from a liaison) |
| First Port | Market, Job board, the hold, mooring costs |
| First small sabotage (ambiguous) | The Log, the Evidence board, the Spy case begins |
| First hunter | **Silent Running** (a tutorial scene with generous settings) |

An optional **hint line** shows context tips; it can be switched off in Settings. ~~Loop 2+ skips the Prologue~~ **[Round 3: only if the skip is approved as an out-of-fiction convenience]**.

---

## 6. Dive play: optional, never enforced

Per your instruction, on a dive the player *may* talk to crew, fix faults, search the Ship Mind's logs and so on, and nothing forces it unless the story calls for it.

- Each day posts 0–3 **watch cards** (chips): `Talk to X in Mess`, `Inspect the Keel`, `Read the telemetry`, `Sleep` etc. Taking none is legal; the day passes and the ledger still records what happened.
- **Skip to next event** compresses quiet days.
- **Story-mandated scenes** (a sabotage, a crisis, a plot beat) interrupt only when the director has flagged them as `mandatory`, and that flag is rare and visible in the design docs.
- Investigations use the Evidence board (§9); fixes use the Fix scene (§8.3); logs use the Ask-the-Ship / telemetry pages.

---

## 7. One scene engine for all the tension [PROPOSED]

To keep the project buildable by two part-time people, build **one reusable scene engine** and make five templates from it.

**Engine model:** a scene is a short sequence of **ticks** (about 6–12). It has:
- **Stations**: rooms or tasks the Captain assigns crew to (Control, Keel, Lung, Signals, Boat Bay, Bunks...).
- **Scene meters**: a few numbers (e.g. Search, Noise, Window, Progress).
- **Orders**: per-station chips (Shut down / Quiet / Normal / Push).
- **Events**: seeded draws from an authored list; crew skills and morale nudge the odds; the **spy can act** during scenes if the case is active.
- **Outcome tiers**: Clean / Costly / Bad, each with authored consequences.
- Everything turn-based. **Pause is always available.** Odds are shown as bands (Safe / Risky / Dangerous), not hidden dice.

## 8. The scene templates

### 8.1 Silent Running (a hunter overhead)
*Das Boot's depth-charge hunt, no firing.*
- **Meters:** **Search** (hunter's grip, 0–10; at 10 you are found), **Noise**, **Heat headroom**, **Power**.
- **Each tick** the Captain gives orders to up to 4 stations. Examples: Keel `Quiet` lowers Noise and Heat gain but cuts Power; Lung `Vent` cools but raises Noise; Bunks `Hold position` keeps crew calm; Signals `Listen` reveals the hunter's pattern (lowers risk next tick).
- **Hunter pattern:** a seeded sweep (e.g. 3-tick cycle). Orders that match the pattern (go quiet when the sweep passes) reduce Search.
- **Events:** a crew member panics (Fear), a valve groans (skill check), **spy opportunity** (a sabotage that costs one extra Search; a trace is left in the ledger).
- **End:** survive N ticks (6–10). Outcomes: *Undetected* (Pursuit unchanged), *Pinged* (damage + Pursuit +1), *Found* (forced surface in a bad place, Pursuit +2, a chase scene).
- **Fairness:** every tick shows a risk band; the player can always quiet everything and take a guaranteed Costly outcome (no hidden death traps).

### 8.2 The Strike (piracy and interception)
*Three phases, five to ten minutes.*
1. **Approach:** choose your surfacing position (behind a gas giant, in a comet tail): trades heat and visibility against target awareness. Choose the goal: *disable comms*, *take named cargo*, *retrieve data*, *take hostages*.
2. **Action:** the **Window** meter counts ticks before reinforcements or a distress call lands. Assign crew: who rides the boat (skills matter), who stays at Signals jamming, who holds the Keel. Events: resistance, a hidden guard, a booby-trapped hold.
3. **Aftermath (moral beat):** survivors, lifeboats, witnesses. Choices: leave them, tow them, silence them (assassin/mercenary route). Consequences: Reputation per bloc, Pursuit, crew Morale and Trust, rumours on boards. **Das Boot's rule: every strike has a visible human cost.**
- Same engine as 8.1 with different stations and a Window instead of a Search meter.

### 8.2b The Wormhole Snare (the only "ship battle") — decision 2026-12-12
**Answer to "do we need a ship battle mode?": no separate mode.** Ships fight with shields, and **force shields make almost every weapon useless** (a world rule). So there is no gunnery. The only ship-versus-ship action is the Strike scene with a signature move:

1. **Approach:** choose a surfacing position and a target. Your ship's partial-subspace hull is the one thing shields do not stop.
2. **The Snare:** the ship opens a **wormhole directly in front of the target**; the target's drive and shield field are thrown out of true and it is **disabled** (adrift, shields down, not destroyed). The Snare costs a large burst of **Power and Heat** (a visible flare), so every Snare raises Pursuit and risks a hunter response. Stronger shields or an alert target lower the odds; Signals jamming and a good approach raise them. Bands shown (Safe / Risky / Dangerous).
3. **Boarding:** the crew and the mercenary go over by boat (the Boarding scene in 8.4: stations, skills, decisions, no shooting screen) inside a **Window** of ticks before help arrives.
4. **Aftermath (moral beat):** survivors, witnesses, cargo, data. Das Boot's rule applies.

Rules that follow from this: hunters cannot kill you by gunfire either (shields), so the threat from hunters stays **Silent Running, pursuit and boarding**, not damage races. Snares are **optional and rare**, a strong tool for the Mercenary/Assassin and Spy tracks, and morally weighty. No torpedo option (Bible §7 is superseded). *Unverified: balance numbers; tune in the D8 paper test.*

### 8.2c The Jump Dance (ship-versus-ship, decision 2026-12-12)
Ships do not shoot (shields stop weapons). They **jump**. The **Navigator** is the key station.
- **Scene meters:** **Position** (who has the advantage of angle and range), **Heat** (every jump costs), **Residue** (how readable your last jump is).
- **Navigator orders each tick:** `Jump in front` (the Snare: collapses subspace ahead of the target and disables its drive if Position is good), `Feint` (jump to bait a counter-jump), `Close`, `Hold`, `Fade` (jump away), `Scatter` (burn extra heat to blur your Residue).
- **A ship that jumps away leaves a readable Residue.** The pursuer can read the subspace or quantum effects to learn **which lane** the runner took. Hide a jump by using **busy lanes** (traffic masks Residue), **old noisy lanes**, or by paying heat to Scatter; a clean jump on a quiet new lane is easy to follow. This reuses the lane properties from 04 (traffic, age).
- **The enemy has Navigators too:** they can Snare you. Your Navigator's skill and trust matter; if the Navigator is the spy (Kovac in the slice), the Dance is where it hurts.
- **Outcomes:** *Escaped clean*, *Escaped but tracked* (the pursuer follows your lane; Pursuit +1), *Snared* (you are disabled and boarded), *You snared them* (boarding scene follows, see 8.2b).
- **Design rule:** being followed is not a leak. A leak is an enemy waiting at the destination **before** you jump (see findings R3.8 item 6).

### 8.3 The Fix (the room is the puzzle)
- **Presentation:** a schematic of the failed room: a small grid of nodes and pipes (coolant, power, data) with some tiles broken.
- **Goal:** restore flow from source to sink within a move/tick budget, using the part you hold (a missing part forces a lower-quality workaround).
- **Crew help:** a crew member with the right skill adds moves or reveals a tile; a distracted one subtracts them.
- **Outcome:** Clean (full fix), Costly (works but a penalty stays, like a hum or extra heat), Bad (partial; worsens a meter).
- **Accessibility:** every Fix has an **Auto-resolve** that picks the Costly result, so the puzzle is a skill bonus, never a gate. Optional, as with dive play.
- Different failures give different schematics (see the 03 §8.4 failure table), so each room feels distinct.

### 8.4 The Stand-off and the Boarding
- **Stand-off:** a negotiation with a patrol, inspector or pirate through the console. Tools: bribes, forged papers, truth, bluff. Your Reputation and Renown matter. Built on the same tick model: **Tension** meter, two or three exchanges.
- **Boarding party:** a relic or station room scene with stations (door, cover, lookout, hack); crew skills as modifiers; fought by decisions, never by a shooting screen.

---

## 9. A deduction ruleset you can test (the spy case)

This is the Act I starter. It is fully simulated and fair by construction. The aim is a ruleset you can prototype on paper in D8 before any code.

### 9.1 Cast and clock
- The slice has **4 crew**: one is the spy (fixed at Loop start); all four have a **cover secret** that looks guilty and is innocent (Bible §9).
- The ledger is per **watch** (4 per day). Each crew member has a schedule: a room per watch, with some random variance (e.g. 80% on schedule).
- The **spy** follows the same schedule *except when performing an action*, which requires being in the target room that watch and having a cover story (an authored lie) for where they "were".

### 9.2 Spy actions and the traces they leave
The spy acts about every 6–10 watches, chosen by the director from the sabotage menu (Bible §8.6). **Every action must leave at least two trace types** from these four:

| Trace type | Source | Example |
|---|---|---|
| **Telemetry** | Ship Mind / Control logs (power, door cycles, heat) | Door 7 cycled at watch 12; a power spike in the Chart Room |
| **Physical** | Inspecting a room, locker or part | A swapped gasket; a locker moved; an unlisted crate |
| **Testimony** | Talking to crew about who was where | "I saw Okoye heading aft after the second bell" |
| **Behavioural** | Observing crew reactions and slips | Flinches at a topic; knows a detail they shouldn't |

Telemetry can be **tampered** (by the spy, from Act I's second half). A tampered log contradicts a physical or testimonial trace, and finding that contradiction *is* a clue.

### 9.3 Innocents' secrets (the red herrings)
Each innocent has a secret (Teller's second drive log, Vass's assays, Kovac's chart-selling, Okoye's prayer). It creates one or two **false-looking traces** (a person in the wrong room, a log edit). Every false trace has a **discoverable explanation chain** of 2 steps (find the secret, confirm the innocent reason). An innocent *can lie* to protect their secret, which creates conflicting testimony the player must untangle.

### 9.4 Opportunity sets (the core fairness mechanism)
For each spy action E at watch W in room R: the **opportunity set** O(E) is the set of crew who could have been in R at W under the true schedule. The generator guarantees:
1. The spy is in O(E) for every E.
2. For every innocent X, there is **at least one action E where X is not in O(E)** and the player can verify this through an independent source (another person, a door log, a physical clue).
3. By the **k-th action** (design target k <= 6, tune in D8) the intersection of the opportunity sets that the player can *discover* uniquely identifies the spy.
4. No innocent ever appears in *all* opportunity sets unless there is a discoverable alibi.

### 9.5 The Evidence board and what "proof" is
- The board shows **cards**: each observed fact (a trace, a testimony, a contradiction), linked to the action it relates to. It records only what the player has *actually* observed or been told, never the truth.
- **Case strength per suspect** = a count of independent support, shown qualitatively (None / Weak / Strong / Conclusive): support must come from at least **3 independent trace types or sources**.
- **Formal accusation** unlocks at *Strong* (two trace types). **Conclusive** needs three, with no unresolved contradictions. A *Conclusive* accusation of the true spy gives the clean expose; any accusation of an innocent triggers the wrong-accusation costs.
- You can **confront without proof** (an interrogation scene) at a risk: Trust falls if wrong; a nervous spy may bolt or strike.

### 9.6 After the accusation
Per Bible §9.3 (flee in the boat, hostage, attack, plead, last sabotage), chosen by the spy's reason and the crew's Trust. Outcomes feed Trust, Morale and career flavour.

### 9.7 How we test it (D8 and the generator validator)
- **Generator validator** (code, later): for N random seeds, assert rules 9.4(1–4), that every action has >= 2 trace types, and that every innocent's false trace has an explanation chain.
- **Detective-bot**: a script that picks the best question each watch; measure the watch at which it can prove the spy (target: median by action 5 or 6; 95th percentile by action 8).
- **Paper playtest (D8):** a friend plays the case from a deck of cards (cards = traces) with you as game master. Success: solvable in 30–45 minutes, with at least one wrong-accusation temptation and no "unfair" moments.
- *Unverified:* every number above (k, trace counts, watches) is a starting guess.

### 9.8 Players who skip early incidents (2026-12-13, adds to 9.4)
Running the ship will take the Captain's actions, so a player may miss or ignore the first incidents while learning the ship. The generator must therefore guarantee: (1) the **later** incidents alone identify the spy; (2) dropping **any one** incident still identifies the spy; (3) the first two incidents alone do **not**; (4) early evidence stays readable later. Note how paper Case B meets this only after Play 3. The validator and detective-bot in 9.7 should assert these and measure the path for a player who starts at incident 3.

### 9.9 Settled by the D8 paper plays (2026-12-13)
- **All ship records exist in the game**, including power draw, heat sensor, intercom and Control watch logs, which paper Case B left out (operator decision). A player **may waste attempts** reading records that show nothing useful. The ship may record these all the time; to be decided later.
- The generator must give those records real entries, so that a wasted read is a plausible one.
- Evidence board: its own screen, reachable from the menu, later reused for other plot threads. Confronting with a card must be a visible action.
- Refusal to speak should be a reachable outcome of searching.
- Some incidents are discovered by the Captain, not reported by crew.
- Full list and limits of the evidence: `playtest/RESULTS-play-3.md`.
- **Added 2026-12-13:** the spy always leaves the ship and the post is refilled at or soon after the first station. Rooms and all seven cases: `design-draft-spy-cases.md`.

---

## 10. Failure modes I am watching
1. Too many scene types for two part-timers. Mitigation: the single scene engine (§7).
2. The Evidence board becoming homework. Mitigation: board auto-files cards and offers a summary; the player decides, not the UI.
3. Dive optionality making dives empty. Mitigation: watch cards always have at least one interesting option; the director keeps a "something is wrong" counter that raises the chance of a card.
4. A hidden-roll feeling unfair. Mitigation: bands shown; guaranteed Costly outcome always available.
