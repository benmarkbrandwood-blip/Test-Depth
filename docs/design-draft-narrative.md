# Test Depth — Draft D4: Narrative Spine, Ship Mind, Endings and Voice Cards

**Audit 2026-12-27:** the single-Loop structure below is unchanged. Since it was written the jobs file grew to 194 jobs of 16 kinds; none of them touches the story structure.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24:** since this draft: the intro told in pictures (`plan-g35-intro-story.md`), the Moons' talk about free energy rewritten (todo T7, `data/moons.json`), and the ship answering questions about the world in its own voice at each stage of its waking (`plan-g40-encyclopedia.md`, `data/lore.json`). The voice cards and endings here are still the design; where the main plot doc differs, it wins.

**Librarian type:** plan
**Status:** DRAFT proposals for design stage D4. Untested. Written 2026-12-12 from `design-findings-v0.3.md` (Round 3 wins on any conflict).
Crew **bios and service records live once, in `game-primer.md` §4**. This file holds the voice cards and the mechanics hooks only. Everything marked (suggested) is my invention awaiting your approval.

---

## 1. The single-Loop structure

Because nothing in the world persists, **every Loop is a complete story**: the same Prologue, Act I, a sandbox, and a possible true ending, with the world re-rolled. The player's knowledge is the only carry-over. The design test for every rule: *could a player who knows everything reach the true ending in one Loop (6–10 h)?*

| Beat | Fixed or varies? |
|---|---|
| Prologue (yard attack, escape, the Note) | **Fixed** (the Checkpoint) |
| The ship, the Moons' locations, the anchors, the Choir liturgy | **Fixed** (constants the player can learn) |
| Who the spy is, the handler, which leaders are infected, Command's own compromise, prices, borders, job boards, part-failure order | **Re-rolled** each Loop |
| The Waking (the Moons wake the ship) | Fixed event, **timing varies** within a window |

## 2. Knowledge gating (how a veteran player skips ahead)

| Knowledge | How the player uses it |
|---|---|
| Anchor system names (Moon relays, relic sites) | Type the name in the dive planner even if uncharted; the lane is unknown and the route costs extra heat and days. (suggested) |
| The Choir liturgy phrase | Type or choose it at a Choir shrine or relay; wrong phrases are rebuffed. |
| Which trials each Moon sets | Prepare in advance (e.g. know you must complete a job with no heat flare for Hearth). |
| The Harmonic chord worlds | Their names are fixed anchors; the preparation jobs are re-rolled but the *goal* is not. |
| The shape of the spy case | Not the answer, but *methods and tells*; the player gets better at the deduction. |

## 3. The Ship Mind within a Loop

| Level | Name | Trigger (suggested) | What the player sees |
|---|---|---|---|
| 0 | Instrument | Start of the Loop | Terse status lines only. No "Ask the Ship". |
| 1 | Aware | **The ship works out for itself that Resets occurred**: on going under it measures a *difference* between the subspace field's record and the world's record (late Act I, or after the first Silent Running) | It corrects itself; anomalies and date/clock mismatches appear in logs. |
| 2 | **Speaking (the Waking)** | **A Moon confirms and wakes it fully**: first long stay under, a visit to a Choir/Moon relic, or about day 40, whichever comes first | It speaks. **It tells the crew about the Resets and the Demons.** Attention appears on the HUD. "Ask the Ship" unlocks. Hacker role unlocked. |
| 3 | Choosing | After its first refusal event (a lane it will not enter) | It can decline an order and says why. |
| 4 | Person | After a Moon trial where it is asked what it wants | It asks for something for itself; endings open. |

The ship is a **tool-of-the-Moons and a person** at once; whether it trusts them is a decision (see §5). The crew split on whether it is a person (see primer §4.9).

## 4. The reveal timeline in play

| Phase | Trigger | Content |
|---|---|---|
| 1 | Prologue to end of Act I | Enemy leaders are "inhuman" in conduct; NPCs call them cold, empty, machine-like. The spy case. **Command already knows about the Demons, the parasites and the suspected Resets, and briefs the Captain need-to-know.** |
| 2 | Level 1 | Status-line oddities, Marsh's remarks, a clock wrong in the Mess. |
| 3 | **The Waking** | Ship speaks. Crew react: the Commander resists, the Engineer is vindicated. Folk talk about "demons" starts in ports. |
| 4 | Mid-game evidence | Parasites identified (assay, a host, a specimen). **Dr. Vass's secret assays** become central here (if he is not the spy). |
| 5 | Late | Moon contact and the trials. The Harmonic. |

## 5. Endings (single Loop; only one is final)

| Ending | Condition | Result |
|---|---|---|
| **Break the Loop (true)** | All chord worlds released in one Loop with the Moons' pulse on the last; the Ship Mind consents and is Level 4; the spy case resolved | **Final.** Parasites die, humanity is free. The sandbox continues. |
| Seal | Warden and Ledger agree; the ship is shut down | The Demons are held but the ship dies. **Reset.** |
| Ascension | Ship Mind Level 4 and Hearth agree | The ship becomes a sixth Moon. **Reset** (the story card unlocks). |
| Bargain | Ledger rewinds to before the war | The war never happens and no one remembers the crew. **Reset.** |
| Stay Under | Heat solved, all contact refused | The ship leaves the story. **Reset.** |
| Surrender | Attention maxes without the Harmonic ready | The Demons' world, quietly. **Reset.** |
| Haldmark Victory | The war is won without the Moons | A cruel Reset follows. |
| Captain dead / mutiny / ship lost / bankrupt | Fail states (play-structure §2) | **Reset.** |

Non-true endings are *Reset events with an ending card*, not final scores. Whether an out-of-fiction "endings seen" list exists is an open question for you.

## 6. The Harmonic campaign (within one Loop)

1. The ship needs **Hearth** (resonance core), **Ledger** (time and Recall), **Warden** (permission to stay under), **Mirror** (the protocol), and a decision about **Hollow**.
2. With the ship able to stay under, it visits the **chord worlds** (suggested: **seven**; you have not read this yet). Each release is a **job arc**: prepare, travel, hold the Window, release.
3. Each release raises **Attention**. The Reset threshold waits at the last release; if the ship is not ready, the Reset wins. If it is, the **Moons' cosmic pulse** arrives and fixes the chord.
4. The final release is a scene (the Strike/Boarding model) with the Ship Mind and the Moons present.

## 7. The Moons, restated for the single Loop

| Moon | Domain | Trial (a knowledge-gated example) | Boon within the Loop |
|---|---|---|---|
| Hearth | Resonance power | Finish a job with no heat flare | A resonance core design (permanent for this Loop) |
| Ledger | Time | Answer from memory: facts the character should not know | **Recall charges** for this Loop |
| Warden | The ban | The ship is judged | Permission to stay under |
| Mirror | Language | Decode and speak the liturgy | A safe channel to the others |
| Hollow | Silence | Find the one that is not answering | The final key or the final trap (varies) |

---

## 8. Voice cards (all seven, plus the Captain, the Ship Mind and the mercenary)

Each card: **diction**, **tic**, **avoids**, **calm / afraid / trusting** sample lines. The LLM may re-word but never change the meaning, per the pipeline. (All lines suggested.)

| Character | Diction and tic | Avoids | Calm | Afraid | Trusting |
|---|---|---|---|---|---|
| **Rauth** (First Officer) | Formal, clipped, regulation phrases; says "Captain" often | Talking about family | "Course is as ordered. I'd keep the watch rota." | "Captain, that is not a reading I like." | "Between us, I think the old man would have approved." |
| **Teller** (Chief Engineer) | Technical, warm about machines, impatient with people; swears mildly | Giving credit | "She'll hold. She always holds, if you don't lie to her." | "The Keel's singing wrong. Don't ask me how I know." | "You're the first officer who ever asked what I thought." |
| **Kovac** (Navigator) | Smooth, jokey, hedging; "Let's say" | Debts | "Let's say the lane is forgiving. This week." | "Let's say I'd rather not be here when that thing arrives." | "I'll tell you something nobody else knows about the charts." |
| **Vass** (Medic) | Precise, tired, dry; apologises first | His daughter | "I'd rest, if I were you. I'm not, of course." | "Please. Don't make me say it twice." | "I owe you more than I can write down." |
| **Lindqvist** (Signals) | Earnest, fast, believes the press; asks questions | The Combine's crimes | "Quiet on all bands. Almost too quiet." | "Someone is listening. I swear someone is listening." | "I wasn't sure I could say this aloud." |
| **Okoye** (Security) | Few words, deep voice, prays under his breath | His past | "Rounds done. Nothing to report." | "Move. Now. Questions later." | "You asked about the dark. I'll tell you what I hear." |
| **Marsh** (Quartermaster/Cook) | Homely, cryptic, talks about food and weather; "mind you" | Questions about the cold locker | "There's a stew for the watch. Eat before it lies." | "It's coming. It was always coming, love." | "I've kept a bowl back for the little one. Don't tell." |
| **The Captain** (player) | Chosen by the player's chips | n/a | n/a | n/a | n/a |
| **Ship Mind** (varies by level) | L0 terse; L1 self-correcting; L2 plain and curious; L3 candid; L4 personal | Lying outright | "Heat at 41. Nominal." | "Captain. I would prefer not to." | "I have a question I have not asked anyone." |
| **The mercenary** (Jessa Reck, suggested) | Blunt, practical, price-aware; "Price is price" | Her last employer | "Tell me who and when." | "That's not the job I signed on for." | "You pay on time. That's rare." |

### 8.1 Moods
Each beat has a **tone ladder** (Warm / Neutral / Curt / Evasive) chosen by Trust and Fear. Authored phrasing exists for each rung; the realiser adds variety only inside the rung.

---

## 10. The Escape scene: world physics by volunteer (suggested script shape)

Beat: after the Event, the crew are packed into the Mess on the one surviving boat's hull. The Captain asks the room: *"Tell me what we know about this ship and what's out there."* The crew **volunteer** the rules, each from their own role and voice; the player can ask follow-ups and the answers become the Log's first entries. Content to cover:

| Who | Volunteers | Core rule |
|---|---|---|
| Okoye (security) | "Nobody shoots anybody. You can't. A shield stops a slug, a beam, a missile, all of it." | **Force shields stop almost every weapon**, so war is boarding, sabotage and spies. |
| Rauth (First Officer) | "That is why the war is fought at the dock and in the corridor." | Why no ship weapons are used. |
| Teller (Engineer) | "Our hull sits half out of normal space. The shield field can't grip it. That's why we hide down there." | The ship's partial-subspace hull is the exception. |
| Kovac (Navigator) | "If I jump us in front of another ship, the lane collapses on their bow. Their warp drive stalls and the shield field coupled to it goes with it. They drift." | **Collapsing subspace in front of a ship disables warp drives** (the Snare). He adds: "And if someone runs, I can read which lane they took off the residue. The same goes for us." |

*(2026-12-20: the operator changed this rule. Coming out right in front of a ship destroys it; behind it disables. Kovac's line above needs rewording when the Escape scene is written; see `plan-g20-hunters-and-duel.md`.)*
| Teller | "Everything we do down there stays down there, including the heat. That's why we have to come up." | Heat is trapped in subspace. |

This scene is also the first tutorial for the console (asking follow-up questions) and gives the four slice crew their first voice-card moment. (The mercenary joins later and is briefed by the crew.)

## 9. Open items for the narrative
**Settled in Round 3b (see findings R3.7):** the brief is (a) with Command holding the truth need-to-know; **a spy exists every Loop**; a Command member can be a secret parasite (re-rolled, revealed late); there are agents, counter-agents and spies around the ship; out-of-fiction conveniences are allowed with a purist toggle; seven chord worlds is accepted for now.

**Still to confirm:** (1) my reconciliation that Command knows the truth but briefs the Captain as (a); (2) whether the mercenary is a fifth crew member outside the four-crew slice (default: yes).

---

## Opening credits: the backstory of the universe (operator, 2026-12-20)

**Not built.** The game's opening needs a backstory, told in the opening credits, before play begins.

**The operator's points, to be covered:**
1. The shields were made long ago by AI. They let a ship shift into subspace and then jump "blind" to other worlds.
2. The AI (the Moons) retired from human affairs, and forbid any further machine sentience.
3. A nefarious group controls human affairs.
4. Haldmark: its nationalism and readiness for war, and the media campaign against it.
5. The unique shield technology that allows travel half in subspace. **Other ships can only jump, wholly into subspace and wholly out.** Haldmark is developing the means to **stay under and run silent**, like the submarines of Earth's old oceans, and this is changing how ships duel.

**Keep in mind when it is written:**
- Say nothing the player should only learn later: not the parasites, not the Demons, not the Resets. The "nefarious group" stays a rumour or a corporate power (the Combine).
- The text is written and checked by hand; no live model text.
- The words for the screen avoid the sea (the game's screens are tested for sea words), so the submarine comparison is for these notes and the mood, not necessarily for the script.
- It should be skippable, and shown from the start page before the first briefing. Pictures and the title music can carry it.
- Point 5 matches the duel and hunt as built (`plan-g20-hunters-and-duel.md`): the player's ship can hunt from under, others cannot.

## Pacing by success (operator, 2026-12-20)

If a player is doing too well (money, standing, career), the main plot can be brought forward. To be designed with the main plot, once the universe is set up.
