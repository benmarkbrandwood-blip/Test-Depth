# D8 Spy Case A (v1): Play 1 results

**Librarian type:** plan
**Status:** ARCHIVED 2026-12-13. Case A v1 files are in this folder. The successor is Case A2 in `docs/playtest/`.
**Played:** 2026-12-13. Facilitator: the operator. Player: a first-time player (the operator's playtester). Handwritten notes: `notes1/` (3 photos).

## Outcome
- The Player named **Okoye** and accused him at **Watch 8** (they said "look in locker... ok so he's a traitor"). **Correct.** They had not yet seen Incident 3 (discovered Watch 9) or Incident 4 (Watch 12).
- Suspicion path from the notes: W4 check Keel door log and heat card, "don't think it's Rauth"; W5 "suspecting Okoye or Teller", "how could Okoye be in Mess if Rauth alone"; W6 Kovac's boots testimony and Teller's "Okoye never came by" made "Okoye seems like the traitor"; W8 Okoye's "Bunks" against the Watch 6 dispenser log, "so Okoye is just lying", then a locker search.
- Total actions used by W8: about 15 (three per watch for five watches).

## Operator's conclusions
1. **Three Actions per watch is too much information** for this size of case. It may be right in the full game (more players, traitor events, rooms).
2. **The "who did you see" question was not covered.** The Player asked it for several suspects and watches, and the Facilitator had to say what the Ask table said, and twice consult the truth table (§1.1) to say where a suspect was. **Fix: a full table of what each suspect says they saw, every watch.**
3. **Other crew secrets never came up.** The evidence against Okoye was too clear, and the Player stayed on that lead. **Fix: widen the opportunity sets to three suspects per incident, so the Player cannot single out one person from the first two incidents.**
4. Okoye's answers were short and "not descriptive". The Player took this as a tell. That is a **manner tell, not an evidence tell**, and it should not be the reason a spy is found. Give every suspect a similar answer length.

## Design findings (mine, from the notes and the Case File)
- Two independent hard alibis per innocent per incident (the v1 design) made the opportunity sets size 2. After Incidents 1 and 2 the intersection was already {Okoye}. Size-3 sets mean Incidents 1 and 2 alone leave two suspects.
- Okoye's claimed alibi for Watch 6 ("Mess for the meal") was refuted by three sources (dispenser, Teller, Kovac's boots). One source is enough for a good case.
- The multitool (PHY-08) matched the torque marks (PHY-01) with no other tool that could also make them. A second, innocent tool owner is needed.
- The door-log counts in v1 (for example CTL W11 = 2) did not follow from the schedule. Case A2 computes them from the schedule with a script.

## What changed in Case A2
Two Actions per watch; two new rooms (Officers' Cabin and Cargo Bay); opportunity sets of three for every incident; the CHT door sensor offline for Watches 1-4; a second hex-and-star tool (the Keel toolboard); a power-draw look-alike for Teller; a full "who did you see" table for all four suspects and all twelve watches; consistent answer length. The spy is still Okoye.
