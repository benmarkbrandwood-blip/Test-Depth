# G57: Stage 2, the Reopening and the War Syndicate: plan only

**Librarian type:** plan

**Status (2026-12-28, later):** the operator lifted the wait for player feedback, and Part 2 is **built**: `docs/plan-g64-part-two.md`, which wins where the two differ. What follows is the plan as it stood.

**Status before that:** plan, final for now (2026-12-28). Rewritten three times after the operator's direction and an advisor's review (the first draft used a day-60 timer and four fixed outcomes). Nothing here is built. **Work stops here until there is player feedback on stage 1** (§13). It follows `docs/plan-g49-after-the-wave.md` and `docs/plan-g46-demon-reel.md`. Council rounds (advice, devil's advocate, a check of the first draft) and a web search on what keeps players of sandbox and trading games going after the story shaped the first draft; what survives from them is marked **(council)** below.

## 0. The operator's rules for this plan

1. **Stage 2 sits on top of the game as it is.** The old game is not changed. Its Act I spy time limit and its loan due dates **stay** (operator, 2026-12-27: the spy time limit and the loan due dates are kept). Everything below is new code and data reached only from the wave, and a game that never carries on plays exactly as it does today.
2. **Nothing new ends or closes by a timer.** Stage 2's steps and its win are gated by progress, never by the calendar. A player busy clearing a debt may reach the wave much later than another; nothing in stage 2 may be gated, closed or lost by a day count. (Cooldowns between events, and the pace of news, may use days; a story step, a chapter, a clue or an ending may not.)
3. **Stage 2 begins only after the wave's ending.** After the wave and the whole Demon reel and the win scene ("YOU HAVE WON"), the player is asked a question first: *would you like to carry on in the new world?* Only a "yes" starts stage 2.
4. **The new story is the War Syndicate.** Peace is bad for business for some. Haldmark wants stable neighbours, not more borders. The player's work is to find out who is behind the false-flag attacks, and stage 2 is won by exposing the plot and a stable economy. Relics and aliens are left standing as the opening of a possible stage 3.
5. The tone stays warm and determined (market-stall mood). The attacks are trouble to be put right, shown through their aftermath; no gore.

## 1. After the ending: the question

Today the wave's news card leads into the whole Demon reel and its win scene, and the last button, Carry on, goes back to play; nothing is written to `game.ending` (a game with an ending set refuses every action, so a save could never carry on). That stays. Only the wave leads to stage 2; every other chord ending (the ship's consent and the others) stays an ending as it is.

Change only that last step. After the win scene, or after the player skips the reel, show one page:

> The wave has gone out. The war is ending. Would you like to carry on in the new world?

- **Carry on in the new world** → stage 2 begins (§2). It sets `game.matters.after.chosen`.
- **Not now** → back to play exactly as today (G49's ten days to peace, the sandbox as it is). The question is offered again from the Ship page whenever the game is freed and has not chosen. No ending is set.

On "yes", stage 2 may declare peace at once, instead of waiting out G49's ten days. G49's code is not changed: a game that has chosen simply has its peace day set to now.

## 2. Stage 2 in one paragraph

The world is at peace, but a few attacks begin that look like one faction's work against another: a freighter disabled in a Union lane that bears Haldmark's markings, a dock fire blamed on the Syndicates, a warship that "came out of Brokers' space". They are made by a hidden group, the **War Syndicate** (working name), who earn from war: arms, insurance, protection, loans to the frightened, and a secret system full of relics. Haldmark Command sees its neighbours pulled toward war again and asks the Captain, who has a ship that hides in subspace and a crew that can go where fleets cannot, to find out who is behind it, and offers pay for doing so, or the Captain may work for themselves. The Moons, meanwhile, ask the crew for small favours. The game is won by exposing the plot and bringing the economy to a stable footing.

## 3. The Reopening (the world's texture; always on once stage 2 starts)

These carry over from the first draft and are cheap. They are not story gates.

1. **Retooling.** Yards that built war goods turn to civilian work: new price states in `states.json` (`retool`: parts, alloys, electronics cheaper for a spell; `festival`: luxuries and staples dearer at a place; `reunion`: crowds and passages). Patrols are thinner. The area warship (G50) is no longer sent. Notoriety fades faster.
2. **The Freed.** Former hosts are home, pitied or shunned. Bars show a few looking for work or a lift home; passage and relief jobs carry them. (**council**)
3. **The Choir goes quiet.** Its singing stations have nothing to sing against; its places turn to carrying messages for the Moons. It is how the Moons' requests reach the player (§4).
4. **Peril in peacetime (operator, 2026-12-28).** Today `Peril.stage` stays at 5 once three worlds are released, so after the wave warp bombs and hunters keep coming at the highest rate (checked in `peril.gd`: nothing there looks at the wave being freed). **In a game that has carried on, whatever the player chooses in stage 2 (retainer, freelance, pirate, any career), the war's hunters, warships and warp bombs stop with the peace, unless they are the War Syndicate's, sent to eliminate the ship.** Syndicate hunters come only as the plot's progress brings them (§5.5, §5.8): the nearer the Captain gets to a handler, the more likely a hired hunter is sent, and its bombs are the same warp bombs and trouble aboard (G56) as now. Games that have not carried on are not touched. (Observation for the operator: in a freed game that said "not now", the war's hunters still come. That may be worth a small separate fix.)
5. **Neighbourhood needs.** A steady rhythm from the state director in civilian words: a short supply at a place, a strike that ends, a lane reopening contract. The ship stays useful as a mobile utility. (**council**)

## 4. The Moons ask for little things

Each of the five freed Moons sends a request through the Choir or a bar visitor to the **crew**, who bring it to the Captain: a spare part, a rare good, a message carried to another Moon, a drawing delivered. The reward is a small favour meter and a keepsake (a line, a picture, a lane chart, a free hold of something rare). No sovereignty, no colonies, no politics. Requests wait; none expires by the calendar. They give the player gentle goals while the plot is pursued, and they let crew speak in their own voices.

## 5. The War Syndicate: the plot, by stages (all progress-gated)

The shape reuses the spy case's ruleset (hidden truths from a seeded simulation, tells from the simulation, never scripted betrayals) and the chapter-2 file on four leaders (the dossier).

### 5.0 The choice at the start: who pays
Command's liaison offers a **retainer** (steady pay, fuel and docking help, access to Command's records) in return for undercover work and reports; or the Captain takes the **freelance** road (own pace, own money, no access; clues cost more to read). It can be changed later at the cost of some standing. This is the existing career offer (G25) turned into a choice for stage 2. (operator)

### 5.1 Incidents (false flags)
An **incident** is an event at a place: a disabled hull in a lane, a fire at a dock, a station seal cut, a market bombed in the night. It looks like the work of a given faction (its markings, its ordnance, a captured "witness"). Incidents are made by the world's seeded simulation, not drawn from the game's random streams. Each incident is a **site** the player may visit; **it stays open until visited, however long that takes, and no clue is ever lost by the calendar.** (If a player never visits a site, the clue it holds can also be had from a witness in a bar.) The next incident is not on a timer; it follows the player's progress: after a clue is filed or a prior site is cleared. A slow background rate may bring a *colour* incident (a rumour, a minor scrape) so a stalled player still sees the world move; colour incidents hold no clue and change nothing that counts.

What the player sees afterwards is mostly **aftermath**: relief jobs, repairs, rescued crews, people to console. The warm hand is the ship arriving to help, then to look.

### 5.2 Going to the site: clues
At a site the Captain and crew **collect clues** (going planetside or into the station: a room scene, then a small puzzle). The existing elimination deck (E9: ciphers, trails, shadow jobs) is the puzzle; crew talents each remove a bad card once; the ship's sensors do too. Clue kinds (each comes from the simulation and points toward a person or a place, never plainly at a name):
- **Marks and ordnance** (whose it really was: a forged mark, the wrong hull dock),
- **Money** (who paid, via which broker or loan),
- **Cipher** (a message that needs the ship; see §6),
- **A witness** (can be interrogated, §5.4),
- **Residue** (a lane trail that can be tracked, G26).

### 5.3 The suspects, and the rule that tells them apart
**The cast ("the remaining players").** Eight notables: the four surviving leaders of chapter 2 (Governor Orrey at Tollhouse, Minister Vant at the Citadel, Overseer Sennet at Anvil, Envoy Pry at the Envoy), freed hosts who now answer for what the parasites made them do, and four new faces: a Broker banker, a Union secretary, a Guild master and a Syndicates dockmaster. What a freed host did under the parasite is a natural lever for blackmail, and it ties the two stages together. Each notable is **clean**, **squeezed** (blackmailed) or **willing** (works for the War Syndicate), fixed from the seed at stage 2's start. **The leaders are suspects, not the end of the trail (operator, 2026-12-28):** they lead on to the true **handlers**, two more people not among the eight, whom the files reach only through the money: the **Paymaster** (who pays the willing, and is the syndicate's head) and the **Blackmailer** (who holds the levers on the squeezed). From the handlers the trail leads on to the relics (§5.5).

**The rule (the truth table).** Each clue is one of five kinds, and each shows something definite, never a name:

| Clue kind | What it shows | Who it points at |
|---|---|---|
| **Marks** (a forged mark, the wrong hull dock) | where the false markings were made | the notables with *access* to that yard (three or four of them) |
| **Money** | a payment trail with a **direction** and a far end | the notable at the near end: **inflow** means willing, **outflow** means squeezed; the far end is an account, not a name |
| **Cipher** (needs the ship) | a ledger line: "N received" or "N paid, and why" | the one it names, with the lever for a squeezed one; later it names a handler |
| **Witness** (interrogated in a bar) | an alias and who gave orders | the notable whose alias it is |
| **Residue** (a lane trail) | where a ship came from | a holding of one notable (and later the hidden system) |

A **file on a notable holds** when it has clues of **two different kinds** pointing at them and one of those is Money or Cipher (so its direction is known). Then: inflow means *willing*; outflow means *squeezed*; no file that holds means they are treated as clean. A notable who appears in an access list but never gets a second kind simply stays clean. A **file on a handler holds** when the far ends of the money from **two different notables** are the same account; the Cipher then names whose account it is. Nothing the player does can make a file hold on the wrong verdict: a verdict is read off the money's direction and the shared account, and the game owns both. A wrong **accusation** is still possible (accusing without a file that holds) and costs standing and mood, never a death.

**Every necessary clue exists and cannot be lost.** The deck (E9) settles a clue's *quality and cost*, never whether it exists: a good result gives the clue whole; a poor one gives it blurred (the kind but not the direction, or the direction but not the far end), a day or some money to firm up, or a second visit; never nothing. Every notable's second clue kind is available from two sources at least (a site and a bar witness).

**A worked seed on paper** (to be reproduced as a test before any build). Notables: Orrey (O), Vant (V), Sennet (S), Pry (Y), the banker (B), the Union secretary (U), the Guild master (G), the dockmaster (D). Truth, from the seed: **willing** O and D; **squeezed** V, Y and B; **clean** S, U and G. Handlers: the Paymaster (P) and the Blackmailer (K).
- **Incident 1** (a dock fire at the Tollhouse yard): *Marks* point at the access set {O, V, S}. *Money*: an inflow ends at O, from account P1; an outflow starts at V, to account K1. File on O holds (Marks + Money, inflow): willing. File on V holds (Marks + Money, outflow): squeezed. S has only Marks: stays clean.
- **Incident 2** (a disabled hull, the Envoy yard): access set {Y, B, U}. *Money*: an outflow from Y and one from B, both to account K1. Files on Y and B hold: squeezed. U stays clean.
- **Incident 3** (a station seal cut): access set {D, G, S}. *Money*: an inflow ends at D, from account P1. File on D holds: willing. G stays clean (S still has only Marks).
- **Handlers:** K1 is the far end of three outflows (V, Y, B): the file on the Blackmailer holds. P1 is the far end of two inflows (O, D): the file on the Paymaster holds. A *Cipher* found at Incident 3 reads "K1 pays P1 in relics, for the dock jobs": it names the two accounts as one pair and points at the hidden system. A *Residue* trail from Incident 2 leads along a lane that is not on the lane chart.
- No other reading of the clues is possible. S, U and G are never made to look guilty by any held file. The answer is exactly {O, D willing; V, Y, B squeezed} and the two handlers, and every verdict is read off a payment direction or a shared account. No guessing is needed and none can succeed by luck.

**What the player does with a verdict:**
- The **squeezed** can be turned: they confess in private, give a name, and become an informant if the Captain keeps their secret. Mercy is rewarded (Stability, the faction's mood).
- The **willing** are handed over (a bounty handover, an arrest, a kidnap, G24 and G27) or, if they run, tracked.

### 5.4 Interrogations, abductions, handovers, relics
Built from existing systems with new text: bar interrogation of a witness; a **kidnap** contract (G27) that lifts a mid-ranking agent for Command; **bounty handovers** at a Haldmark dock (G24); and **relics**, found at sites and in the syndicate's holdings, that the player may hand to Command, keep or sell (G27's relic hunting). Relics matter again in §7.

### 5.5 The hidden system
Until found it is **not in the map, the job boards, the prices or any count of known systems** (the thirteen-system checks stay as they are): it is added to the world only when the plot reveals it, and is kept out of the lane chart until then.

Following money, lane residue and what the informants say, the player works out that the syndicate has a **whole system nobody knew about** (a fourteenth, off every chart), reached by a lane that is not on the lane chart. It holds a great many relics, which drive the syndicate's new technology and its subspace-capable ships (other ships that can hide, the one thing the player's ship had alone; **one set piece at first**, not a fleet). It is discovered by progress: enough clues of the right kinds. Getting in is a raid (arrive running silent, fight the guard, as taking a host is today), with a crew party of the player's choice.

**What the relics are for (an open decision, kept open on purpose).** The handlers' trail leads to suspicion of what the syndicate does with the relics. The operator is not sure, and it should be decided only with feedback in hand. Three candidates, each stopped **before it becomes widespread**:
1. **Shield-breaking weapons.** The game's central rule is that force shields negate weapons and the only ship action is the Jump Dance and boarding; a weapon that goes through shields would break that rule and make war pay again. This is the sharpest threat to the peace.
2. **Hiding ships** (subspace-capable hulls): their ships would be able to do what only the player's ship could. It gives the syndicate hired hunters and a reason for stage 3's other ships.
3. **Mind control or brainwashing**, an echo of the parasites in a human hand. It is the darkest and the most like what the wave removed; it also ties to the freed hosts and the leaders' levers.

The recommended plan if no better is found: the player finds **both 1 and 2 under way** (the relics drive the hiding hulls and a shield-breaker prototype), with **3 as a rumour** that the squeezed whisper about and that is not proved; the game stops the syndicate before any of it spreads. The decision is in §14.

### 5.6 A stable footing first, then the finale: how stage 2 is won
So the story does not peak and then turn into a grind, the order is **mending, then the raid, then the closing scene**.

1. **The economy is stable.** The *Stability* measure is **steady** or better across the thirteen known systems. Stability is **counted in mended places and kept** (a ratchet): each incident answered, each relief job done at a place, each lane kept open counts once and is never taken back. Nothing in it falls by days. It is shown on the Notes tab and a dock board with the last three things that moved it. (**council**: it must be visible and legible.)
2. **The plot is exposed.** The files hold on the willing, the head's holding is known, and the player raids the hidden system (§5.5). The head is dealt with (arrested, turned, or driven out) and the relics are handed to Command or put under a joint charter, by the player's choice. A scene with Command and a public card.

Stage 2 ends when both are done. The raid may be reached before Stability is steady, but the final scene waits for it, with Command's plain request: "the lanes must hold before the lid comes off." The closing scene and card: the war is truly done; and a last glimpse of the relics and, far off, of something that is not a Demon and not a parasite (the stage 3 hook; no more is built).

### 5.7 Haldmark and the pirates (operator's "Haldmark vs piracy")
Piracy is part of the false flag. The fringe raiders (the Scatter, Ashfall) are partly **scapegoats** (blamed for incidents they did not make) and partly **hired hands** (raiders paid through fixers to make an incident look like piracy). Haldmark's letter of marque (G38), which let the Captain hunt ships of its old enemies, lapses with the peace: a Command that wants stable neighbours cannot license raiding. Pirate-hunt jobs change their text and now ask the Captain to *tell real raiders from hired ones* (a witness or a trail decides).
- **If the Captain was a pirate** (high notoriety, the piracy career): Command's retainer is not offered until a service is done (the **amnesty**: a stage 2 job that costs notoriety), so freelance is the first road; once the amnesty is done the retainer opens. The syndicate's fixers may offer "dark jobs" (a false-flag raid for pay); taking one pays well but puts the ship under scrutiny and costs standing with the faction it harms; refusing costs a berth for a day or two at a dock the fixers hold. Both cost something small. (**council**)
- **The retainer has a price:** if a Haldmark notable is compromised, what the Captain reports to Command can leak. The syndicate learns which site was inspected and the next incident's aftermath is harder (more relief needed, a notable moves and must be tracked), never a clue lost.

### 5.8 Under again: what the hiding ship is for in stage 2 (operator, 2026-12-28)
The ship still goes under, but not against the war's hunters. Silent running is kept for the work only a hiding ship can do:
- **Past monitoring buoys.** A buoy line (the syndicate's, or a faction's) sweeps a lane. It is the same silent running as now, with a buoy line in place of a hunter: search rises on sweeps, heat builds, orders are the same. Passing clean gets through unseen; being found sets off an alarm (standing lost, a berth closed, a site tipped off), not a jump duel. Trouble aboard (G56) comes only if bombs fall, which only the syndicate's hired hunters drop.
- **Listening and hacking jobs** (§6): parked under, listening to a quiet channel or tapping a line.
- **Infiltration and exfiltration:** carry a person in or out under cover; the job types are new texts on existing job and passage kinds with a silent-running leg.
- **Kidnapping and interrogation** (G27, the bar) of agents, as in §5.4.
- **Entering the new system** to collect clues about the new technologies (§5.5): the raid arrives running silent and may meet a hired hunter there.
- **Hired hunters and pirates:** pirates are **mostly the syndicate's hired hands**, sometimes **turncoats**. A pirate crew caught in a handover or a fight may turn and give a clue (a witness for free) in exchange for amnesty; a turncoat is a source, not a threat. Hunters sent to eliminate the ship use the existing jump duel and warp bombs and are the only hunters left in the world.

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

## 10. Existing timers: decided
The Act I spy limit and the loan due dates stay as they are (operator, 2026-12-27). Stage 2 adds none and is not affected by them beyond the old game's own rules: a stage 2 captain can still run into debt (the bank and the lenders still follow), which is part of the sandbox.

## 11. Build order (when started)
0. **Paper first.** The truth table and the worked seed in §5.3 become a small test (a pure function: seed to notables, incident to clues, clues to verdicts) before any screen exists. It must reproduce the paper seed and show every notable's verdict is unique.
1. The question page after the win scene; `game.matters.after`; peace on "yes"; peril in peacetime. Tests; no change to games that have not chosen.
2. **One incident end to end** (site, deck clue, two suspects, a handover) so the loop is proved before the world is dressed.
3. The Reopening's data (new states, thinner patrols, the Freed in bars, the Choir turned message-carrier).
4. The Moons' small requests through the crew; the favour meter; keepsakes.
5. The retainer, freelance and amnesty choices; Stability (the measure and its board).
6. All incidents and sites; the files on each notable; interrogation, kidnap and handover; relics; blackmailed versus willing.
7. The ship's hack jobs.
8. The hidden system, the raid, the exposure and the closing cards (mending first).
9. Later and optional: crew futures, retirement, the Ledger, Projects.
10. A bot pass: the plot bot's end state with a forced "freed and chosen" flag; each style for 120 days; check money, deaths, and that no stage closes by days.

## 12. Risks
- **Scope.** This is a stage of its own, bigger than G55 or G56 together. Steps 1 to 3 stand alone and already change the world; steps 4 to 7 are the plot.
- **Fair deduction.** Notables must be findable without guessing: every clue kind must point somewhere, and a wrong accusation must cost standing and mood but never end the game.
- **Tone.** Incidents are shown by aftermath and relief; the war syndicate's villainy is greed, not cruelty for its own sake.
- **Stability must be legible** (council): the board shows its movers; the closing condition is counted deeds, never a hidden tally.
- **Few testers will reach the wave.** To test interest in stage 2 a prepared late save (a freed game at the question page) is needed; see §13.
- **Content.** About 30 news lines, 40 bar lines, ten incident and ten site texts, eight notables' files, and a handful of pictures. Pictures can wait.

## 13. Player feedback from stage 1 (what to read and what waits)
Testers are asked eight questions in `docs/beta/FEEDBACK.txt`. Each one feeds a stage 2 decision, and some decisions should wait for the answers:

| Question | What it decides |
|---|---|
| 2. How far did you get, and how long? | Whether anyone reaches the wave at all. If almost nobody does, stage 2 is a gift to a few players and the first steps (§11, 1 to 3) are worth more than the plot. |
| 3. Where did you not know what to do? | How much hand-holding the clue and file screens need; the case file page is the model to learn from. |
| 4. Where were you bored or annoyed? | Whether fights, jobs or the deduction were tiring. If fights tire players, the raid (§5.5) should offer a way through that asks no fighting, as the Moon trials do. |
| 5. Did the game end on you unfairly? | Which endings feel cheap (the spy limit, loans, wounds). Stage 2 must not add any ending of that kind; it has none. |
| 8. What would you change, add or remove? | The list of optional items (§8): crew futures, retirement, Ledger, Projects. |

Also to ask in the next round of notes: how rich were players by day 100 (is there a money sink problem, hence Projects), and which careers were played (the careers' own clue costs and the amnesty depend on it).

**Testing stage 2 without waiting for testers to finish stage 1:** a prepared save (a freed game at the question page, with money, crew and the careers set) made from the plot bot's end state, kept in `tools/` and loaded from a "Load" button on a test build only.

## 14. Open decisions (wait for player feedback; none blocks the plan)
1. **What the relics do** (§5.5): shield-breaking weapons, hiding ships, mind control, or the recommended mix. Decide with feedback in hand.
2. **How long stage 2 should be**, and whether anyone reaches it (§13). If few reach the wave, build steps 0 to 3 of §11 only.
3. **Whether the fights tire testers** (the raid's shape).
4. **Whether crew futures, retirement, the Ledger and Projects are wanted** (§8).
5. **The name** of the War Syndicate (working name).
6. Whether the spy limit and loan due dates should ever change: decided no for now (§10).

**Decided by the operator on 2026-12-28:** in stage 2, whatever the player chooses, the war's hunters and warp bombs stop unless the War Syndicate hires them to eliminate the ship; the ship still goes under for sneaking, listening and hacking, infiltration and exfiltration, kidnapping and interrogation, and entering the new system; pirates are mostly hired by the syndicate and may be turncoats; the chapter 2 leaders are suspects who lead to the true handlers and then to the relics; the syndicate is stopped before its plan becomes widespread. **Planning stops here until there is player feedback.**
