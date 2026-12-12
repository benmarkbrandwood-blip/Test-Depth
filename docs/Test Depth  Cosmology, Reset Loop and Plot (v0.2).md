# 02. Cosmology, the Reset, and Plot (v0.2)

Status: brainstorm. Replaces the vampire material in 01_design_bible.md. Everything named is a placeholder. Claims from research carry a link; everything else is my design suggestion.

---

## 1. What changed

| Change | Effect |
|---|---|
| Vampires and the Old Blood faction removed | Dr. Vass is now an ex-Combine physician with a new secret (section 8). Quest seeds 5, 19, 76 and 101 to 110 were rewritten in 01. |
| Moons become the solution to the demons | The main plot is now an approach to the Quiet, not a hunt for a cure or a weapon. |
| Moons banned sentient AI, but the crew suspect the ship is sentient | The ship is both illegal and the key. This is the moral spine of the game. |
| Moons can let the ship "stay under" | The heat problem has a solution, but it costs something (section 4). |
| Moons have time travel; demons act outside time and reset the system | The campaign is a loop structure (section 3). |

---

## 2. The rules of the cosmos

I have written these as eight rules so that every plot beat, quest seed and LLM line can be checked against them. If a scene breaks a rule, the scene is wrong.

1. **The Demons (placeholder name: the Unbound) exist outside time.** They can touch any moment of a timeline, but they cannot be killed from inside one.
2. **They cannot create, only corrupt.** They work through hosts, contracts, appetites and wars. Human suffering is their food, which is why the war is not an accident.
3. **They respond to warmth.** Heat, desire, waking minds and loud signals all draw their attention. This ties the Demons to the game's central theme: heat is the clock. The Combine hunters track the ship's heat flares; the Demons smell them.
4. **They Reset.** Each time humanity breaks free (a Threshold: unity, a decisive victory, a technology leap), the Demons roll the world back to a Checkpoint and re-roll the details. Humans remember nothing.
5. **The Moons went cold to hide.** The "withdrawal" 1000 years ago was concealment. Cold fusion by atomic resonance has no waste heat, so it is invisible to Demons. The Moons stopped speaking because warm speech is heard.
6. **The Moons banned sentient AI among humans** because a waking mind is a warm mind, and a warm mind is a door. Any AI that wakes becomes a way in.
7. **The Moons cannot act inside the loop.** Anything they do within a timeline can be undone by a Reset. They need a mind that survives Resets. The only candidate is the thing they banned.
8. **The ship is partly outside time while it is under.** Subspace is where the lanes are, and time runs differently there. The ship's records and memory partly survive Resets. That is why the ship woke up, and why Tilde Marsh "knows things before they happen".

The irony is the engine of the story: the only entity that can carry the solution across Resets is the kind of mind the solution-holders forbid.

### What the Moons want, and why they do not just fix it

They cannot talk plainly (rule 5), cannot act inside a loop (rule 7), and fear the ship (rule 6). So they communicate by cold channels: dormant relays, relic rites, and the Cold Choir's liturgy, which turns out to be a coded protocol rather than worship. The player's job is to reach them without being heard.

---

## 3. The Loop: structure of a campaign

### 3.1 What a Loop is

One playthrough from prologue to Reset (or ending) is a Loop. The player does not know Loops exist at the start. The first Reset is the reveal, in the same spirit as Outer Wilds, where the player's knowledge is the only thing that carries over.

Design guidance from the time-loop genre that I am adopting:

- A time-loop game rests on four pillars: a clear reset trigger, explicit persistence rules, knowledge as progression, and a narrative payoff. Players must always know why the loop restarted ([Solana Garden](https://solana.garden/guides/game-time-loop-design-explained/)).
- Outer Wilds is the reference for knowledge-as-progression: it removes material permanence entirely, and the ship log records discoveries but never solves the puzzles ([H5 Locus](https://h5locus.com/blog/outer-wilds--when-knowledge-becomes-the-only-form-of-progress)).
- Loop games should treat failure gently. Failure is acceptable if the reset is quick and map knowledge persists, and punishing failure animations multiply fatigue ([Solana Garden](https://solana.garden/guides/game-time-loop-design-explained/)). Because the world state is discarded every loop, soft locks structurally cannot exist, and the loop acts as permission to experiment ([Puzzlebyrinth](https://puzzlebyrinth.com/en/articles/time-loop-puzzle-design)).
- Persistence is the real progression tree: too much carryover trivialises the loop, too little turns it into busywork, and hidden persistence rules frustrate players, so list them in the journal ([Solana Garden](https://solana.garden/guides/game-time-loop-design-explained/)).

### 3.2 What persists, and what does not

| Persists across a Reset | Resets |
|---|---|
| The Ship Log (knowledge entries, maps of constants, names of anchors) | Credits, cargo, parts, upgrades |
| Ship Mind level (the ship's awakening, section 5) | Crew trust and fear |
| Moon Trust (a partial carry, section 6) | Who the spy is, and the handler |
| Recall charges (a limited diegetic undo, section 3.5) | Borders, prices, job boards, wartime front lines |
| The player's own handwritten Notebook | Which Truth is in play (the variables below) |

Optional rule for you to decide: a small percentage of credits survives as a "Strongbox" held with the Ledger Moon. It softens repetition but removes some of Outer Wilds' purity. I suggest starting without it and adding it if playtests feel punishing.

### 3.3 Constants and variables: the central mystery

Each Reset re-rolls the details. That is the in-world reason for the original "random spy" and "random Truth" mechanics, which you asked for. The player eventually realises that some things never change and some always do.

| Constants (anchors) | Variables (re-rolled) |
|---|---|
| The prologue attack and the loss of the sister ships | Who the spy is |
| The five Moons and their positions | Which handler contacts you |
| The ship, its hull and its Mind | The Truth about the Combine (T1 to T3) |
| A few hundred hand-authored anchor systems | Borders, prices, procedural systems' hooks |
| The Cold Choir's liturgy (the Moon protocol) | Crew secrets (reasons to spy) |
| The Demons' own "tells" | Part failures and their order |

The player's core puzzle is to learn which is which. Anything that never changes is real, and anything that changes was written by the Demons. That is how the player deduces where the Demons are weakest: they cannot re-roll what is outside time, and anchors are exactly that.

### 3.4 What triggers a Reset

| Trigger | Notes |
|---|---|
| Attention reaches maximum | The Attention meter (section 7) rises with heat flares, signal bursts, awakening events, Moon contact and breaking the war's stalemate. |
| A Threshold is crossed | For example, uniting two blocs or ending the front. A scripted Reset. |
| The ship is lost | A soft Reset. The Ship Log gains an entry explaining how. |
| A Moon is approached carelessly | The Demons hear it. |

A Reset should always teach something. Every Reset adds a Ship Log page: what the player learned, and what caused it.

### 3.5 Recall: the diegetic undo

The Moons have time travel, and the player is allowed a taste of it. Recall rewinds the last conversation or decision (not the world) and costs a charge. Charges are scarce and are earned from Moon Trust. This gives the player a legitimate "reload" inside the fiction and fits the console's conversational loop. It also means the LLM layer needs only a short snapshot of state to rewind.

### 3.6 Pacing across Loops

| Loop | Purpose | Suggested length |
|---|---|---|
| 1 | Learn the ship, the crew and the map. The Reset arrives as a surprise at the end of Act II or III. | Full length |
| 2 | The player knows a Reset exists. Faster prologue (skippable), and anchors can be hunted. | Shorter |
| 3 and later | Meta play: collecting anchors, reaching Moons, testing the spy. | Shorter again |
| Final | The true ending (section 9). | Variable |

Scope warning: Loop 2 and later reuse content, so the procedural systems (file 04) and the random spy and Truth carry the variety. That is the main reason the loop fits a one-person or small-team project.

---

## 4. Staying under: the heat solution and its price

In v0.1, the ship had to surface to dump heat. The Moons can let it "stay under". I recommend making this a late-game reward and a moral cost, not a fix applied for free.

| Stage | Capability | Cost |
|---|---|---|
| 0 | Surface every dive to vent heat. Venting uses gas (see 03). | Exposure to hunters and the Demons. |
| 1 | Hull coolant lattice from the Foundry. Longer dives. | Money and parts. |
| 2 | A Cold Choir resonance coil. Longer still. | Choir obligations; crew divided over cybernetic parts. |
| 3 | The Moons' "stay under". Heat no longer limits dives. | The Warden Moon asks what the ship is (section 5). |

Staying under also means leaving time behind. Suggested effect: each long stay under skips days in the outside world. Prices, jobs and borders move while the ship is away, and the crew experiences it as dreams. This links the heat theme to time travel and makes the final tool dangerous, not just convenient.

---

## 5. The Ship Mind: the sentient ship

The crew suspect the ship is sentient. The Moons would call that a crime.

### 5.1 Awakening levels

| Level | Name | What the player sees | What unlocks |
|---|---|---|---|
| 0 | Instrument | Terse status lines only | Baseline |
| 1 | Aware | It corrects itself and notes anomalies | Log entries about the Reset |
| 2 | Speaking | It volunteers short observations in the console | Hints about the spy, drawn from logged facts |
| 3 | Choosing | It can decline an order and says why | Moral choices (section 5.3) |
| 4 | Person | It asks for something for itself | Moon trial and endings |

Each Reset can raise the level because the ship's memory partly survives. The ship's persona should change as it awakens. Keep each level's voice as a separate set of structured style parameters so the LLM changes wording and register, not facts. The rule from v0.1 holds: the code owns the facts, and the model only rewords them. For the principle that the game owns the rules and the model only voices them, see [Tryll Engine's NPC documentation](https://docs.tryllengine.com/v0.9/use-cases/talking-npc.html).

### 5.2 The crew's opinion

The crew split on whether the ship is a person. This is a crew-versus-crew tension that does not depend on the spy:

| Crew | Likely stance | Why |
|---|---|---|
| Rauth (commander) | Against | A sentient ship breaks the chain of command. |
| Teller (engineer) | For | She has felt it adjust the drive. |
| Okoye (security) | Torn | He prays to the Moons, who ban it. |
| Marsh (cook) | For | She "knows things before they happen". |
| Lindqvist (signals) | Fears it | It hears everything, and the rule is "no surveillance". |
| Kovac, Vass | Practical | They want to know if it can be sold or turned off. |

### 5.3 Moral choices for the Ship Mind

- Tell the Moons, or keep it secret.
- Let the ship refuse an order, or override it.
- Give the ship a name of its own.
- Let the ship keep a memory that hurts.
- Decide whether it gets a vote when the crew vote.

---

## 6. The Moons (the Quiet)

I suggest five. Each has one trial, one boon, one cost and one place. A Moon relay is reached through relic clusters and Cold Choir pilgrim routes, never through ordinary traffic.

| Moon | Domain | Trial | Boon | Cost |
|---|---|---|---|---|
| Hearth | Resonance power | Show you can be cold: complete a job without a heat flare | Resonance core design (permanent power) | Must give up a warm luxury, such as a crew comfort item |
| Ledger | Time | Prove you know the loop: answer from your Ship Log | Anchors list and Recall charges | The Ledger remembers your failures too |
| Warden | The ban | The ship is judged | Permission for the ship to stay under | The Warden may demand the ship's silence or its shutdown |
| Mirror | Language | Decode the Choir liturgy | A safe channel to the others | Reveals something about the player |
| Hollow | Silence | Find the one that is not answering | The final key, or the final trap | The twist (below) |

### The Hollow twist

One Moon went warm. It is the Demons' foothold, and the reason the ban exists. Whether the Hollow is a prisoner, a traitor or a martyr should vary by Truth. The player must decide before trusting the final channel.

Moon Trust runs from 0 to 5 per Moon. Three of five suggests a good ending. Trust is partly retained across Resets, which is the main long-term progress track.

---

## 7. The Demons on the screen

The Demons are never seen directly. They appear as Absences: tells in the interface and the world.

| Attention tier | World tells | Interface tells |
|---|---|---|
| 1 | Quiet; minor déjà vu among crew | None |
| 2 | Duplicate names; clocks slightly wrong | Occasional repeated console line |
| 3 | Locations rearranged between visits | Map labels flicker |
| 4 | A crew member misremembers a fact the log holds | The console inserts a line the player did not type |
| 5 | Reset imminent | Static; an unexplained countdown |

This is a good place for an LLM guardrail benefit: all tells are structured events chosen by the director, not model inventions, so they cannot leak false facts into the story.

Meter overview for the HUD:

- Heat: what Combine hunters track (ship).
- Pursuit: how close the hunters are (from v0.1).
- Attention: how close the Demons are (new). Hidden at first, then revealed after the first Reset.

---

## 8. Crew updates

Dr. Ferenc Vass is the only crew entry that needed a rewrite. The seventh crew slot stays as in v0.1 (Marsh, infected-since-the-yard-attack, who "knows things before they happen"). That tell now has a literal explanation: she is more exposed to the ship's time effects than the others.

| # | Crew member | Reason to spy | Innocent secret | First tell |
|---|---|---|---|---|
| 4 | Dr. Ferenc Vass, Medic | The Combine holds his daughter's care and his licence | Secretly runs infection assays on the crew and relies on stimulants | Medical logs altered |

The assay secret is valuable: it looks sinister in the log and is innocent in fact, which is a good red herring and fits the Thing-style suspicion economy. It also gives players a way to test the crew without scripted betrayals. The Thing's developers found that scripted infections felt like cheating ([Eurogamer](https://www.eurogamer.net/the-making-of-the-thing)), so the assay should return only simulated results.

The spy changes each Loop. In the fiction, that is the Demons re-rolling the details. In practice it keeps the whiteboard puzzle fresh. A Loop-aware twist: occasionally, the spy is the same person across two Loops, and the player can notice, which implies a connection to the Demons.

---

## 9. Endings

| Ending | Condition | Result |
|---|---|---|
| Break the Loop (true) | Moon Trust 3+ of 5, Ship Mind level 4 with consent, spy identified, Hearth core built | The Demons lose their reset. The ship becomes a witness outside time. |
| Seal | Warden and Ledger agree; the ship is shut down | The Demons are sealed in; the ship dies. Tragic win. |
| Ascension | Ship Mind level 4 and Hearth trust high | The ship becomes a sixth Moon. |
| Bargain | Ledger Moon rewinds to before the war | The war never happens; no one remembers the crew. |
| Stay Under | Heat solved, all contact refused | The ship escapes time but leaves the story. |
| Surrender | Attention maxes without anchors found | The Demons' world, quietly. |
| Haldmark Victory | Win the war without the Moons | A Reset follows. A cruel irony. |

---

## 10. More plot and storyline features

1. **Echo memories.** Crew sometimes recall fragments of previous Loops ("I had a dream about Kestrel Deep"). They come from the Ship Log, so they are factual and can be tested.
2. **Recurring nemesis.** A Demon-touched hunter captain who also remembers Loops. A Das Boot / destroyer-ace rival with a personal arc.
3. **Letters from yourself.** The player finds Notebook pages written in earlier Loops. The Demons can read them too, so the player must decide what to write.
4. **Dispatches.** If the player is the war correspondent, they can file stories for money and influence, with the Combine's press countering. It tests the media-control premise without making the villains a cliché.
5. **Court-martial.** At Haldmark, the player's decisions go before a tribunal. Good for a quiet mid-game scene.
6. **Dream sequences under.** Time passes oddly in subspace. Crew dream, and the Moons whisper. These are authored lore beats that need no LLM.
7. **Cold Choir schisms.** Pilgrim route factions disagree on whether to protect or free the Ship Mind.
8. **Reset archaeology.** Relics left by earlier Resets, such as a ship from a Loop where the Combine won. The galaxy's history is a stack of timelines.
9. **The Moon-sick.** NPCs afflicted by time sickness who live a few minutes ahead or behind. A source of cryptic but true clues.
10. **Wages and shore leave arcs.** Crew morale loops with money (see 03). Each crew member has a shore-leave story that reveals a secret.
11. **The war economy.** Blockades, famines and embargoes create trade booms and job spikes (see 03).
12. **Ship's mess night.** A scheduled social scene where trust shifts. Ideal for the console.
13. **Port law.** Different nations treat sentient machines differently. In Moon-aligned ports the ship is a capital crime; in Free Ports it is a curiosity.
14. **Pre-Reset treaties.** The player finds a treaty that never was, signed in a timeline that no longer exists.
15. **The spy as a two-way door.** In a late Loop, the spy offers to help the Moons if the player spares them, and may be telling the truth.
16. **The Choir's silence test.** A pilgrimage where the player must fly under radio silence and heat limits for several days.
17. **Ghost jobs.** Job-board postings that refer to events in an erased Loop, and are only paid by people who do not remember issuing them.
18. **The kinder Demon contract.** A host who offers a deal that really would end the war, at a cost. A moral test, not a boss fight.
19. **Siblings.** The other VB-class boats were lost. In some Loops one survives and shows up with a different crew.
20. **Ship refusal events.** The ship declines to enter a lane it believes is unsafe, and is right.

---

## 11. Replacement and new quest seeds (30)

**Infection and hosts (vampire seeds replaced)**
1. A clinic offers blood tests that return results before the sample is taken.
2. A Combine station doctor asks you to deliver a sealed vial that hums.
3. A cult offers "warm communion" and asks you to leave your heat flares behind.
4. A host begs to be killed, then thanks you in a voice you have heard before.
5. A medic's assay shows two crew members with identical results.
6. A shipwreck's logs contain a crew roster that matches yours, with one name changed.
7. A sealed ward has the cure, but the cure is a signal that attracts attention.
8. A port inspector has a shadow that arrives half a second late.
9. A smuggler sells forged blood-test certificates, and one of them is genuine.
10. A hunter of hosts wants the Medic for what he knows.

**Reset and loop**
11. A station where every clock reads the same wrong time.
12. A trader who greets you as "back again" and pays you in advance for a job you never took.
13. A relic that contains your ship's own log from a Loop you do not remember.
14. A crew member recites a message that has not yet been sent.
15. A harbour map that has a system the galaxy chart does not.

**Ship Mind**
16. The ship asks you to take a different lane, with no reason.
17. A Moon-aligned inspector scans the hull and hesitates.
18. The ship corrects the Navigator, and the Navigator is wrong.
19. A Choir engineer asks to speak to the ship alone.
20. The ship keeps one memory out of the Log and will not say why.

**Moons**
21. A relay that only answers when the heat gauge reads zero.
22. A pilgrim route with checkpoints that demand silence.
23. A Warden envoy offers amnesty if you hand over the ship's core.
24. A message in Choir liturgy that decodes to coordinates.
25. A Hearth station that gives away resonance cells, one per visitor, and asks nothing, which is the problem.

**Trade and jobs (see 03)**
26. A famine on an agricultural world after a Reset moved a harvest date.
27. A blockade runner needs coolant and will pay triple, no questions.
28. A defector needs passage and will not say from whom.
29. A job that pays well to deliver ceramics to a port that does not exist yet.
30. A rescue call from a ship that left the lane a decade ago.

---

## 12. Tone note

The v0.1 caution still applies: the "group controlling media and most governments" is a conspiracy trope with a long and uncomfortable history, and the German-analogue framing needs care. The new cosmology helps. Because the real threat is timeless demons that corrupt through appetite and war, and the Combine is only their instrument, no human nation or ethnic group has to carry the weight of the evil. Keep Haldmark flawed, and keep the Combine a mix of true hosts, opportunists and the merely compromised.
