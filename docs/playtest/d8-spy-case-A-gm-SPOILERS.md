# D8 Paper Playtest — Spy Case A: Facilitator File (SPOILERS: the player must not read this)

**Librarian type:** plan
**Status:** DRAFT. Untested. Written 2026-12-12. Fairness invariants were checked by a throwaway script (scratchpad, not in the repo); the paper play itself is the real test.

**The spy is Sgt. Bram Okoye.** Handler: Combine (retainer). Compression: a real case spaces actions 6–10 watches apart; this one has four incidents in 12 watches so it fits in 45 minutes.

---

> **New to this? Read `d8-facilitator-guide.md` first.** It explains how to run the test step by step; this file is the Case File it refers to.

## 1. The truth (never show this)

### 1.1 True schedule (room per watch)
| Watch | Rauth | Teller | Kovac | Okoye |
|---|---|---|---|---|
| 1 | CTL | KEEL | CHT | MESS |
| 2 | CTL | KEEL | CHT | BNK |
| **3** | MESS | KEEL | BNK | **KEEL** |
| 4 | CTL | BNK | CHT | CTL |
| 5 | BNK | KEEL | MESS | BNK |
| **6** | CTL | MESS | CHT | **CHT** |
| 7 | CTL | KEEL | BNK | MESS |
| **8** | CTL | KEEL | CHT | **KEEL** |
| 9 | BNK | KEEL | CHT | BNK |
| 10 | MESS | MESS | CHT | CTL |
| **11** | CTL | KEEL | MESS | **CTL** |
| 12 | BNK | BNK | BNK | CTL |

### 1.2 Okoye's posted security roster (what he claims)
W1 MESS · W2 BNK · W3 BNK · W4 CTL · W5 BNK · W6 MESS · W7 MESS · W8 BNK · W9 BNK · W10 CTL · W11 BNK · W12 CTL. It is posted on the Mess wall (card PHY-09). It matches the truth except at W3, W6, W8 and W11.

### 1.3 The four incidents
| # | Watch | Room | Act | Discovered at |
|---|---|---|---|---|
| I1 | 3 | KEEL | Heat sensor miscalibrated (reads 4% low) | **W4** (Teller flags a mismatch with the Lung's estimate) |
| I2 | 6 | CHT | Route log altered (Lane 14 -> Lane 17), no user ID | **W7** (Kovac notices) |
| I3 | 8 | KEEL | Drive-log cartridge **L-07** stolen | **W9** (Teller finds the slot empty) |
| I4 | 11 | CTL | Ship telemetry tampered: Keel door logs for W3 and W8 rewritten to zero | **W12** (Control console integrity alarm) |

### 1.4 Opportunity sets (who was in the room)
| Incident | Opportunity set | Cleared by |
|---|---|---|
| I1 (KEEL W3) | Teller, Okoye | Rauth (TEL-03), Kovac (TEL-04) |
| I2 (CHT W6) | Kovac, Okoye | Rauth (TEL-08), Teller (TEL-07) |
| I3 (KEEL W8) | Teller, Okoye | Rauth (TEL-11), Kovac (TEL-12) |
| I4 (CTL W11) | Rauth, Okoye | Teller (TEL-15), Kovac (TEL-16) |
Intersection of all four: **Okoye only.** Each innocent is cleared by at least one independent telemetry source (verified).

---

## 2. Running the game
1. Read the briefing (§3). The player starts at **Watch 4** with news of Incident 1.
2. Each watch: the player takes **3 Actions** (Ask, Inspect, Read, Search locker). Give the card or the "nothing unusual" result.
3. At the end of the watch announce the **news** (§4). Track tamper: **after W11 ends, Keel door logs for W3 and W8 read 0 cycles with an integrity-mismatch note (TEL-13).** Reads done **before** that give the truthful counts.
4. After W12 (or earlier at the player's call) run the accusation (§8).
5. Log every action and every card in the observation sheet, with the player's stated belief each watch.

**Tone rules:** be curt, in character, and never hint. If the player is stuck for two actions, offer "silence" (no hint). Do **not** reveal the spy under any circumstance.

---

## 3. Briefing (read aloud)
*"Day one, dawn. Siebenschläfer is under, a week out from the yard. Three days ago somebody sold the yard's location. You think the traitor is still aboard. You have four people you rely on: your first officer Rauth, your engineer Teller, your navigator Kovac and your security chief Okoye. There are no cameras. The ship logs doors, power, heat, meals, intercom calls, chart edits, the Control watch log and which bunks are occupied. People can lie. Logs can too, if someone knows how. At the start of Watch 4, Teller asks for a word."*

---

## 4. News per watch (read at the end of the watch)
| After watch | News |
|---|---|
| (start of W4) | Teller: "The Keel heat sensor reads four percent lower than the Lung's estimate since the watch before. If I'm right we'd have surfaced early." (TEL-01) |
| End W6 | Quiet. |
| Start W7 | Kovac: "My lane plan has Lane 17 where I left Lane 14. Someone edited the route log." (Incident 2 discovered) |
| Start W9 | Teller: "L-07 is gone from the drive log slot. Someone took a log cartridge." (Incident 3 discovered) |
| Start W12 | The Control console flashes an **integrity alarm** on the telemetry store. (Incident 4 discovered; any Reads from now on show the tampered data.) |

---

## 5. Read table (type + room/log + watch -> result)
Anything not listed: *"Nothing unusual."* (Normal single door cycle in occupied rooms.)

| Read | Result | Card |
|---|---|---|
| Heat (any watch >= 3) | Keel sensor 4% below Lung estimate from W3 | TEL-01 |
| Door log KEEL W3 (read **before** end of W11) | 2 door cycles | TEL-02 |
| Door log KEEL W3 (read **after** W11) | 0 cycles, integrity mismatch on the record | TEL-13 |
| Door log KEEL W8 (before end of W11) | 2 door cycles | TEL-09 |
| Door log KEEL W8 (after W11) | 0 cycles, integrity mismatch | TEL-13 |
| Power KEEL W8 | Log-reader draw dips for two minutes | TEL-10 |
| Chart console log W6 | Route entry 4 (Lane 14 -> 17) changed, **no user ID** | TEL-05 |
| Door log CHT W6 | 3 door cycles | TEL-06 |
| Chart console log W2 | Entry "copy lane charts" under **Kovac's ID** | TEL-17 |
| Chart console log W8 | Kovac's session active the whole watch | TEL-12 |
| Dispenser W3 | Rauth drew a ration | TEL-03 |
| Dispenser W6 | Teller drew a ration; nobody else | TEL-07 |
| Dispenser W11 | Kovac drew a ration | TEL-16 |
| Bunk occupancy W3 | Bunk 3 (Kovac) occupied, sleep monitor active | TEL-04 |
| Control watch log W6 | Rauth's signed entries through the watch | TEL-08 |
| Intercom W8 | Control -> Keel call, ten minutes in | TEL-11 |
| Intercom W11 | Keel -> Control call (Teller's report) | TEL-15 |
| Door log CTL W11 | 2 door cycles | TEL-14 |
| Telemetry integrity (only from W12) | "Rewrite from a Control maintenance override at W11; Keel door logs W3 and W8 zeroed." Override keys held by **Rauth and Okoye** | TEL-13 |

---

## 6. Inspect and Search table
| Action | Result | Card |
|---|---|---|
| Inspect KEEL (after W3) | Sensor housing screws re-seated; torque marks in a **hex-and-star** pattern, not a standard issue tool | PHY-01 |
| Inspect KEEL (after W8) | Cartridge slot **L-07 empty**; latch left open; a bead of **armoury-grade gun solvent** on the latch | PHY-02 |
| Inspect CHT (after W6) | The paper chart for Lane 14 has Kovac's pencilled plan; the console now says Lane 17 | PHY-10 |
| Inspect CTL | A **sealed envelope** in the safe, stamped "Command Eyes Only", seal unbroken | PHY-06 |
| Inspect CTL (after W11) | The console's maintenance-override indicator is lit | PHY-12 |
| Inspect MESS | Security roster posted on the wall | PHY-09 |
| Inspect BNK | Lockers are locked; use Search | none |
| Search **Rauth's** locker | Uniform, a photograph of a family; nothing else | PHY-11 |
| Search **Teller's** locker | A second drive-log cartridge **L-03-COPY** with her initials (cannot be L-07) | PHY-04 |
| Search **Kovac's** locker | A datachip and a note: "S.F. — 300 cr, chart set 14". | PHY-05 |
| Search **Okoye's** locker | Prayer beads, a Moon-cipher card, **an unlisted spare sidearm**, and **a security multitool with hex-and-star bits** | PHY-07 (beads, card, sidearm) and **PHY-08** (multitool, matches PHY-01) |

**Trust cost:** the first Search of a crew member who is not the spy costs 1 Trust; the spy also loses 1 Trust (he complains politely). PHY-08 is only found if the player searches Okoye's locker.

---

## 7. Ask table
Default rule: the person tells the truth about where they were (room) and who else was there (per the schedule), except where noted. Innocents may hold back their **secret**. Okoye answers per his **roster** (§1.2) until confronted.

### 7.1 Where / who did you see
| Person | Watch | Answer | Card |
|---|---|---|---|
| Teller | 3 | "Deep in the manifold. Someone came and went, rounds I assumed. I didn't look up." | TES-01 |
| Okoye | 3 | "Mess and bunks sweep. Quiet." | TES-02 |
| Rauth | 3 | "I ate in the Mess. Alone. Kovac was asleep." | TES-03 |
| Kovac | 3 | "Asleep. Ask the bunk." | none |
| Kovac | 6 | "At the far table with the paper charts, back to the console. I heard the hatch twice and heavy boots. Didn't look up." | TES-04 |
| Teller | 6 | "Mess, alone, cold plate. Okoye never came by. I noticed because he usually does." | TES-05 |
| Okoye | 6 | "Mess for the meal, then bunks." | TES-06 |
| Rauth | 6 | "Control, all watch." | none |
| Teller | 8 | "In the crawlway at the manifold. Heard the hatch, didn't see who. Rauth called me on the intercom about ten minutes in." | TES-07 |
| Kovac | 8 | "Chart table, all watch." | TES-08 |
| Okoye | 8 | "Bunks." | TES-09 |
| Rauth | 8 | "Control. I called Teller about the coolant figures." | none |
| Rauth | 11 | "At the plot table. Okoye looked in for a minute. I had my back to the console." | TES-11 |
| Okoye | 11 | "A pass through Control, nothing touched." (his roster says BNK; he adjusts: "I deviate sometimes.") | TES-12 |
| Teller | 11 | "Keel. I called Control with my figures." | none |
| Kovac | 11 | "Mess. Late meal." | none |
Any other watch: the person states their scheduled room truthfully (Okoye gives his roster). Named companions follow the schedule.

### 7.2 Topic asks (the player asks or confronts about)
| Topic / card | Who | Result |
|---|---|---|
| Armoury solvent (after PHY-02) | Rauth | "Armoury-grade solvent goes with sidearm kits. That is me and Okoye. Security keeps the stock." (TES-10) |
| PHY-04 (L-03-COPY) | Teller | She stiffens, then: "It's my copy of my own work. L-03, not L-07. Don't tell Command I kept it." (BEH-01, **resolves** Teller's red herring if the player compares IDs) |
| PHY-05 / TEL-17 | Kovac | Jokes, then: "Let's say I sell lane charts to a friend. W2 was a copy for him. W6 was not me." (BEH-02, **resolves** Kovac's red herring) |
| PHY-06 (envelope) | Rauth | "I will not discuss sealed orders." (BEH-03); if the player says the seal is unbroken: "They concern the ship's fate if we are boarded. That is all you get." (BEH-04, resolves) |
| Okoye's prayer | Teller | "Through the bunk curtain at night he murmurs some old prayer." (BEH-05) |
| Okoye and the Keel (W3, after TES-01 or TEL-02) | Okoye | "I never go near the Keel." (**BEH-06**, over-explained and contradicted by TES-01 / TEL-02). If shown TEL-02: "Rounds, then. I pass the hatch." |
| Okoye and PHY-07 | Okoye | Embarrassed: "My prayers and a spare sidearm. I'm not proud of the second. It isn't against the ship." (his innocent secret) |
| Okoye and PHY-08 / PHY-01 | Okoye | Pauses too long. "Multitool. Mine. Lots of people use that bit." (BEH-08, evasive: nobody else has one) |
| Kovac, after his secret has been resolved privately | Kovac | "The boots on the deck plates at W6 squeak. Heavy, on the left. Only one pair on this ship squeaks like that." (**BEH-07**, goodwill bonus; Okoye's boots) |
| TEL-13 (tamper) | Rauth | "Override keys are mine and Okoye's. I did not touch it." |

### 7.3 Confrontation pressure ladder (Okoye)
1. One card type: excuses ("rounds").
2. Two independent types: tries to blame Teller or Kovac ("her second log", "his chart sales").
3. Three types with all his excuses answered: breaks (see §8).

---

## 8. Accusation and ending
- **Correct accusation, Conclusive:** Okoye gives a flat, practised speech: "I was paid. I didn't think it would hurt anyone." He may try to flee to the boat if trust is low (the Captain needs to respond in a short scene). Crew trust rises. Good ending.
- **Correct accusation, Strong only:** he denies, calls for the crew; the crew hesitates; the Captain has a hard scene, resolved at the facilitator's discretion. Partial success.
- **Wrong accusation:** the accused is shaken. Crew trust collapses and the **spy remains aboard** and acts again (a Day 4 sabotage the player cannot stop). Note it.
- **No accusation by W12:** a fifth incident occurs (the ship surfaces early into a hunter) and the case ends in failure.

---

## 9. Scoring the case (for the facilitator, after the game)
| Question | Target |
|---|---|
| Time from W4 to accusation | 30–45 minutes |
| Actions used | 20–27 of 27 |
| Did the player reach **Conclusive** against Okoye before accusing? | Yes in at least 2 of 3 plays |
| Did any player reach **Strong** against an innocent? (it should be possible) | Yes, in at least 1 play (shows the red herrings work) |
| Did a player accuse the wrong person? | OK; note why (fairness, not just player error) |
| Did any answer feel unfair or like a hint-seeking ritual? | Record every instance |
| Was there a boring stretch? | Record where |

## 10. Card index (support types)
**Points at Okoye:** TEL-02, TEL-05/06 (via opportunity set), TEL-13 (override keys), TES-02/06/09 vs TES-05, TES-07, TES-12, PHY-01 + PHY-08, PHY-02 + TES-10 (narrows to Rauth/Okoye), BEH-06, BEH-07, BEH-08. Types available: **TEL, PHY, TES, BEH** (four).
**Red herrings:** Teller (PHY-04, TEL presence at I1/I3); Kovac (TEL-17, PHY-05, TEL-05/06 presence at I2); Rauth (PHY-06, BEH-03, presence at I4); Okoye himself is also a red herring in the other direction: PHY-07 (prayer, spare sidearm) looks like the innocent secret (which it is).
