# G28: fixes from the operator's play-through of 2026-12-20

**Librarian type:** plan
**Status:** 2026-12-20 batches A to D built (save version 32).

## A. Screens and faults (no save change)

- Laid up hurt after a fight: the Dock page hid the crew's patch buttons behind "until the ship has docked". Now it says the ship is held, offers to wait it out, and keeps the patches.
- Ship tab points to repairs on the Dock page.
- Map: the chosen destination's orders (set course, run silent) sit under the map, above the other places.
- Jobs tab lists warrants, contracts, prisoners and traces in hand.
- Hunt: creep buttons as a compass, and a Surface button where the ship lies.
- No makers' wording in the game (the brig said "nothing in the slice needs one").

## B. Subspace and market (save version 32)

- Heat carries into the hunt and keeps rising; a graph of heat by turn, in silent running and the hunt.
- Market: "was X at Y", the best selling price seen elsewhere.

## C. Maps

- A lane overview map; clicking a system opens its map; zoom out returns. Lane directions on system maps agree with it.
- "Show on map" for a job, with the destinations already held.

## D. Command's liaison

- A named liaison, in uniform and later in undercover clothes (portraits), who puts Command's offer and reminds the Captain: urgency, watch for the enemy while undercover, Command's jobs first.

## Asked of the operator

- Full repairs are only at Kilnholm. Should any shipyard do them?
- The note on the hunt ended "We can": what was to follow?

## Answered

- Messenger-drone intercept jobs exist (j20 Haven to Rafe, j21 Kilnholm to Saltmere), both in Grenzstern.

## As built (C and D)

- Each system has a place on the lane chart (`systems.json`, `chart`); a system map's lane stub points that way. Kilnholm, Rafe and Sanctum moved on the Grenzstern map to make room. "Show on map" is on each job offered, the job in hand and bar work.
- Orla Brandt (`data/liaison.json`; game-primer 4.5): in uniform with Command's offer, then in ordinary clothes now and then, and wherever a Haldmark place has a job. Command's jobs are labelled and listed first. Nothing says whether Brandt can be trusted. Only front and face views are made so far.

## Audit of earlier plans, 2026-12-20

Asked by the operator before the next chapters. The plans F1 to G28 were read for open items.

**Needed before a later chapter**
| Item | Needed by |
|---|---|
| Second pod bay, fitted at a yard (E5, O3; the Renown route no longer exists). Open it with chapter 4, so career tuning does not shift before then | Chapter 4: brig and laboratory at once |
| Someone able to assay a host: the medical pod and injuries (G21 M1), or the medic as a crew member | Chapter 4 |
| Relics unlawful near Moon-aligned ports (G27) | Chapter 5 |
| Follow-on jobs tied to the main plot (G27) | This is chapter 2 onward |

**Nothing blocks chapter 2's first step.**

**Parked: no chapter needs them**
Real-time duel and several hunters (G20); the bounty chase and the Writ Hall (G24 B2, B3); other confrontation scenes (F6); crew refusing jobs, survivors as scenes (G27); storylet rewrite and minigames (E8, E9); volume slider (G12); pictures of finds, the Snare and the remaining crew; the opening backstory and playable prologue (narrative).

**The operator's own**
The new-player test (F9 check 7), Stability AI registration, the developer name in `credits.json`, auditioning the music.
