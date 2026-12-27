# G57: Stage 2, the Reopening and the War Syndicate: plan only

**Librarian type:** plan

**Status:** plan, rewritten 2026-12-27 after the operator's direction (it replaces the first draft of the same day, which used a day-60 timer and four fixed outcomes). Nothing here is built. It follows `docs/plan-g49-after-the-wave.md` and `docs/plan-g46-demon-reel.md`. Council rounds (advice, devil's advocate, a check of the first draft) and a web search on what keeps players of sandbox and trading games going after the story shaped the first draft; what survives from them is marked **(council)** below.

## 0. The operator's rules for this plan

1. **No ending by a timer.** The game reaches an end state by progress, never by the calendar. A player busy clearing a debt may reach the wave much later than another; nothing in stage 2 may be gated or closed by a day count either. (Cooldowns between events, and the pace of news, may use days; a story step, a chapter or an ending may not.)
2. **Stage 2 begins only after the ending.** After the wave and the whole Demon reel and the win scene ("YOU HAVE WON"), the player is asked a question first: *would you like to carry on in the new world?* Only a "yes" starts stage 2.
3. **The new story is the War Syndicate.** Peace is bad for business for some. Haldmark wants stable neighbours, not more borders. The player's work is to find out who is behind the false-flag attacks, and stage 2 is won by exposing the plot and a stable economy. Relics and aliens are left standing as the opening of a possible stage 3.
4. The tone stays warm and determined (market-stall mood). The attacks are trouble to be put right, shown through their aftermath; no gore.

## 1. After the ending: the question

Today the last button of the win scene goes back to play and the game just goes on (G46). Change it to a page:

> The wave has gone out. The war is ending. Would you like to carry on in the new world?

- **Carry on in the new world** → stage 2 begins (§2).
- **Finish here** → the ending page, credits and Main menu as now, with the game kept as it was (the player may load it and choose "carry on" later; the question is offered again on a loaded freed game that has not chosen).

The choice is stored (`game.matters.after.chosen`). Peace itself (G49: war states end, none begin) starts **on "carry on"**, not ten days after the wave: no timer. A freed game that has not chosen keeps playing as the sandbox does today.

## 2. Stage 2 in one paragraph

The world is at peace, but a few attacks begin that look like one faction's work against another: a freighter disabled in a Union lane that bears Haldmark's markings, a dock fire blamed on the Syndicates, a warship that "came out of Brokers' space". They are made by a hidden group, the **War Syndicate** (working name), who earn from war: arms, insurance, protection, loans to the frightened, and a secret system full of relics. Haldmark Command sees its neighbours pulled toward war again and asks the Captain, who has a ship that hides in subspace and a crew that can go where fleets cannot, to find out who is behind it, and offers pay for doing so, or the Captain may work for themselves. The Moons, meanwhile, ask the crew for small favours. The game is won by exposing the plot and bringing the economy to a stable footing.

## 3. The Reopening (the world's texture; always on once stage 2 starts)

These carry over from the first draft and are cheap. They are not story gates.

1. **Retooling.** Yards that built war goods turn to civilian work: new price states in `states.json` (`retool`: parts, alloys, electronics cheaper for a spell; `festival`: luxuries and staples dearer at a place; `reunion`: crowds and passages). Patrols are thinner. The area warship (G50) is no longer sent. Notoriety fades faster.
2. **The Freed.** Former hosts are home, pitied or shunned. Bars show a few looking for work or a lift home; passage and relief jobs carry them. (**council**)
3. **The Choir goes quiet.** Its singing stations have nothing to sing against; its places turn to carrying messages for the Moons. It is how the Moons' requests reach the player (§4).
4. **Neighbourhood needs.** A steady rhythm from the state director in civilian words: a short supply at a place, a strike that ends, a lane reopening contract. The ship stays useful as a mobile utility. (**council**)

## 4. The Moons ask for little things

Each of the five freed Moons sends a request through the Choir or a bar visitor to the **crew**, who bring it to the Captain: a spare part, a rare good, a message carried to another Moon, a drawing delivered. The reward is a small favour meter and a keepsake (a line, a picture, a lane chart, a free hold of something rare). No sovereignty, no colonies, no politics. Requests wait; none expires by the calendar. They give the player gentle goals while the plot is pursued, and they let crew speak in their own voices.

## 5. The War Syndicate: the plot, by stages (all progress-gated)

The shape reuses the spy case's ruleset (hidden truths from a seeded simulation, tells from the simulation, never scripted betrayals) and the chapter-2 file on four leaders (the dossier).

### 5.0 The choice at the start: who pays
Command's liaison offers a **retainer** (steady pay, fuel and docking help, access to Command's records) in return for undercover work and reports; or the Captain takes the **freelance** road (own pace, own money, no access; clues cost more to read). It can be changed later at the cost of some standing. This is the existing career offer (G25) turned into a choice for stage 2. (operator)

### 5.1 Incidents (false flags)
An **incident** is an event at a place: a disabled hull in a lane, a fire at a dock, a station seal cut, a market bombed in the night. It looks like the work of a given faction (its markings, its ordnance, a captured "witness"). Incidents are made by the world's seeded simulation, not drawn from the game's random streams. Each incident is a **site** the player may visit; it stays open until visited or until later incidents bury it. The next incident is not on a timer; it follows the player's progress: after a clue is filed or a prior site is cleared (and at a slow background rate so a stalled player still sees the world move; the background rate may raise unrest but never closes a chapter).

What the player sees afterwards is mostly **aftermath**: relief jobs, repairs, rescued crews, people to console. The warm hand is the ship arriving to help, then to look.

### 5.2 Going to the site: clues
At a site the Captain and crew **collect clues** (going planetside or into the station: a room scene, then a small puzzle). The existing elimination deck (E9: ciphers, trails, shadow jobs) is the puzzle; crew talents each remove a bad card once; the ship's sensors do too. Clue kinds (each comes from the simulation and points toward a person or a place, never plainly at a name):
- **Marks and ordnance** (whose it really was: a forged mark, the wrong hull dock),
- **Money** (who paid, via which broker or loan),
- **Cipher** (a message that needs the ship; see §6),
- **A witness** (can be interrogated, §5.4),
- **Residue** (a lane trail that can be tracked, G26).

### 5.3 The suspects: who is working for them, and who is being squeezed
A set of **notables** (about eight) each tied to a faction: a Broker banker, a Union leader, a Guild master, a Consortium director, a Syndicates boss, a Choir cantor, two Haldmark officers, and a few from places in between. Each notable is **clean**, **blackmailed** or **working for the War Syndicate**, fixed by the game's seed at the start of stage 2. A file on each (like the dossier) holds clues of several kinds; when it holds enough, Command's liaison will act on it. The human heart of the stage is the difference between the last two:

- The **blackmailed** can be turned: they confess in private, give a name, and become an informant if the Captain keeps their secret. (Mercy is rewarded: stability, the faction's mood.)
- The **willing** are handed over (a bounty handover, an arrest, a hauled-in kidnap, G24 and G27) or, if they run, tracked.
- A wrong accusation costs standing and may push a faction toward war. That is the real risk: it keeps the player careful. The cost is mood and money, never a death.

### 5.4 Interrogations, abductions, handovers, relics
Built from existing systems with new text: bar interrogation of a witness; a **kidnap** contract (G27) that lifts a mid-ranking agent for Command; **bounty handovers** at a Haldmark dock (G24); and **relics**, found at sites and in the syndicate's holdings, that the player may hand to Command, keep or sell (G27's relic hunting). Relics matter again in §7.

### 5.5 The hidden system
Following money, lane residue and what the informants say, the player works out that the syndicate has a **whole system nobody knew about** (a fourteenth, off every chart), reached by a lane that is not on the lane chart. It holds a great many relics, which drive the syndicate's new technology and its subspace-capable ships (other ships that can hide, the one thing the player's ship had alone). It is discovered by progress: enough clues of the right kinds. Getting in is a raid (arrive running silent, fight the guard, as taking a host is today), with a crew party of the player's choice.

### 5.6 Exposure and a stable footing: how stage 2 is won
Stage 2 ends when **both** are true:
1. **The plot is exposed:** the file on the syndicate's head holds, the head is dealt with (arrested, turned, or driven out), and the hidden system's relics are handed to Command or put under a joint charter, by the player's choice. A scene with Command and a public card.
2. **The economy is stable:** the *Stability* measure (below) has held at "steady" or better across the thirteen known systems for a stretch of **the player's own dealings** (a number of jobs done and a number of lanes served, not days).

**Stability** is one visible measure per system and one overall: it falls with unanswered incidents, shortages and a faction's mood going restive; it rises with relief jobs done, lanes kept open and favours returned to the Moons. It is shown on the Notes tab and a dock board with the last three things that moved it. There is no day count anywhere in it. (**council**: the standing must be visible and legible.)

When both hold, a closing scene and a card: the war is truly done; and a final glimpse at the relics and, far off, at something that is not a Demon and not a parasite (the stage 3 hook; no more is built).

## 6. The ship's hacking jobs
The ship is a person by now. A new job kind, **hack**, is offered on the boards by Command or by a cautious faction: open a locked archive, read a cipher, listen in on a quiet channel, read a ledger. It is played with the existing deck puzzle where the **ship** is a crew member with its own talent: it removes one bad card, or studies without costing a day (once per job). Hack jobs pay in credits, favour or a clue of the cipher kind. The ship's console, which already talks, comments and sometimes asks to be taken to a place. The ship also reads aloud ciphers found at a site (§5.2).

## 7. Stage 3's door (not built)
Relics and the drive technology they carry, other subspace ships that can hide, and signals that are not human or Demon: the closing card and a last page of Command's brief leave them open. Nothing is promised in the game's text; the notes in `docs/` record the idea. (operator)

## 8. What the first draft's other parts become
- **The four fixed Settling outcomes** are dropped. The war syndicate and the Stability measure replace them. Which faction leads shows in moods, not in a fixed shape.
- **The sharp thread** (profiteers' bribes and sabotage) is now the plot. Its idea survives in the blackmailed and the willing, and in a few smaller jobs: a **bribe or a sabotage offer** may appear on the boards; both refusing and taking cost something small. (**council**)
- **Crew futures, retirement, the Ledger and Projects** are kept as later, optional items (not part of the first build): a crew member's own scene, a retirement page, a short list of deeds, and Projects as a repeatable money sink (a festival, a lane beacon). They answer the council's point that a veteran needs a repeating goal. (**council**)

## 9. Rules of the build (apply to every part)
- **No timer decides a chapter or an ending.** Anything gated is gated by a counted thing the player did: a clue filed, a site cleared, a file that holds, a job done. A background rate may bring events, never close or open a stage.
- **The game owns the facts.** Hidden roles (clean, blackmailed, willing), the places of incidents and the hidden system are fixed from the seed at stage 2's start; every tell comes from a simulation rule. Test that the same play gives the same result.
- **Existing seeds do not shift** before the wave: stage 2 touches nothing in a game that has not chosen to carry on.
- **No makers' wording** in game text (no "slice", "prototype", "placeholder"; banned words scanned by `test_wording`). **No spoilers** before the wave: the guide and the early console advice do not mention stage 2.
- **Save:** everything under `game.matters.after` (whole numbers and short text); no save version change expected. Older saves load with nothing.
- **Existing parts reused:** dossier, deck, kidnap, bounty, relics, tracking, boarding raid, bar rooms, news cards, state director, the career offer, the ship console.

## 10. Existing timers to review (not decided here)
The only timer that ends a story today is the Act I spy deadline ("name the spy by day N", a difficulty setting; after it the spy slips away and the chapter ends, `verdict.gd`). It belongs to the case that starts the game and was designed as its pressure. The operator's rule that endings be by progress may apply to it as well; **a decision is wanted** (keep it as the Act I pressure on every setting; make it a softer cost; or drop it). G49's ten days between the wave and peace is replaced by the "carry on" choice (§1).

## 11. Build order (when started)
1. The question page after the win scene; `game.matters.after`; peace on "carry on"; the Reopening's data (new states, thinner patrols, the Freed in bars, the Choir turned message-carrier). Tests; no change to un-freed games.
2. The Moons' small requests through the crew; the favour meter; keepsakes.
3. The retainer or freelance choice; Stability (the measure and its board).
4. Incidents and sites; clue collection with the deck; the file on each notable.
5. Interrogation, kidnap, handover and relics wired to the notables; blackmailed versus willing.
6. The ship's hack jobs.
7. The hidden system and the raid; exposure and the stable-footing win; the closing cards.
8. Later and optional: crew futures, retirement, the Ledger, Projects.
9. A bot pass: the plot bot's end state with a forced "freed and chosen" flag; run each style for 120 days and check money, deaths and that no stage closes by days.

## 12. Risks
- **Scope.** This is a stage of its own, bigger than G55 or G56 together. Steps 1 to 3 stand alone and already change the world; steps 4 to 7 are the plot.
- **Fair deduction.** Notables must be findable without guessing: every clue kind must point somewhere, and a wrong accusation must cost standing and mood but never end the game.
- **Tone.** Incidents are shown by aftermath and relief; the war syndicate's villainy is greed, not cruelty for its own sake.
- **Stability must be legible** (council): the board shows its movers; the closing condition is counted deeds, never a hidden tally.
- **Content.** About 30 news lines, 40 bar lines, ten incident and ten site texts, eight notables' files, and a handful of pictures. Pictures can wait.
