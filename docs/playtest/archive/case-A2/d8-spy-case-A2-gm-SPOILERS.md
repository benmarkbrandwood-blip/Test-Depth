# D8 Paper Playtest: Spy Case A2: Facilitator File (SPOILERS: the player must not read this)

**Librarian type:** plan
**Status:** DRAFT. Untested. Written 2026-12-13. Case A2 is Case A (archived in `archive/case-A-v1/`) made harder after Play 1 (see `archive/case-A-v1/RESULTS-play-1.md`). The spy is still **Okoye**. Door-log counts and the opportunity sets were generated and checked by a throwaway script; the paper play is the real test.

**The spy is Sgt. Bram Okoye.** Handler: Combine (retainer). Compression: a real case spaces actions 6-10 watches apart; this one has four incidents in 12 watches so it fits in about 45 minutes.

> **New to this? Read `d8-facilitator-guide.md` first.** It says how to run the test. This file is the Case File it refers to.

**What changed from Case A:** 2 Actions per watch (was 3); two new rooms (OFF Officers' Cabin, CGO Cargo Bay); three suspects open at every incident (was two); CHT door sensor offline W1-W4; a second hex-and-star tool (Keel toolboard) and a power-draw look-alike for Teller; a full "who did you see" table (§7.1); answers of similar length for everyone.

---

## 1. The truth (never show this)

### 1.1 True schedule (room per watch)
Rooms: CTL Control, CHT Chart Room, MESS Mess, BNK Bunks, KEEL Drive core, **OFF Officers' Cabin, CGO Cargo Bay**. `*` = Okoye's posted roster differs from the truth.

| Watch | Rauth | Teller | Kovac | Okoye (true) | Okoye (posted roster) |
|---|---|---|---|---|---|
| 1 | CTL | KEEL | CHT | MESS | MESS |
| 2 | CTL | KEEL | CHT | BNK | BNK |
| 3 | MESS | KEEL | CHT | **KEEL** | BNK * |
| 4 | CTL | BNK | CHT | CTL | CTL |
| 5 | OFF | KEEL | MESS | BNK | BNK |
| 6 | CTL | MESS | CHT | **CHT** | MESS * |
| 7 | CTL | KEEL | BNK | MESS | MESS |
| 8 | CTL | KEEL | CHT | **KEEL** | BNK * |
| 9 | OFF | KEEL | CHT | CGO | BNK * |
| 10 | MESS | MESS | CGO | CTL | CTL |
| 11 | CTL | KEEL | MESS | **CTL** | BNK * |
| 12 | BNK | BNK | BNK | CTL | CTL |

### 1.2 Okoye's posted security roster (what he claims)
Posted on the Mess wall (PHY-09). It matches the truth except at W3, W6, W8, W9 and W11. He deviates five times and every deviation is a cover.

### 1.3 The four incidents
| # | Watch | Room | Act | Discovered at |
|---|---|---|---|---|
| I1 | 3 | KEEL | Heat sensor miscalibrated (reads 4% low) | **W4** (Teller flags it) |
| I2 | 6 | CHT | Route log altered (Lane 14 -> Lane 17), no user ID | **W7** (Kovac notices) |
| I3 | 8 | KEEL | Drive-log cartridge **L-07** stolen (hidden in Cargo Bay at W9) | **W9** (Teller finds the slot empty) |
| I4 | 11 | CTL | Telemetry tampered: Keel door logs for W3 and W8 rewritten to zero | **W12** (integrity alarm) |

### 1.4 Opportunity sets (who could have been there, given the logs)
"Open" means no card in the case clears that person for that incident.
| Incident | Open (3 each) | Cleared by |
|---|---|---|
| I1 (KEEL W3) | Teller (in the Keel), Kovac, Okoye | **Rauth**: dispenser W3 (TEL-03). Kovac cannot be cleared here (CHT door sensor offline). |
| I2 (CHT W6) | Kovac (in CHT), Rauth, Okoye | **Teller**: dispenser W6 (TEL-07). Rauth: door CTL W6 shows one arrival (TEL-19) and the Control log shows he signed on and stayed (TEL-08): a two-card inference. |
| I3 (KEEL W8) | Teller (in the Keel), Kovac, Okoye | **Rauth**: intercom W8 (TEL-11). Kovac: door CHT W8 one arrival and no exit (TEL-15) plus session logged in (TEL-12): a two-card inference. |
| I4 (CTL W11) | Rauth (in CTL), Teller, Okoye | **Kovac**: dispenser W11 (TEL-16). Teller: override keys held only by Rauth and Okoye (TEL-13B), available only from W12. |
Intersection of all four: **Okoye only.** Rauth is cleared at I1 and I3, Teller at I2 and (from W12) I4, Kovac at I4 and by inference at I3. After I1+I2 alone the set is {Kovac, Okoye}: the player cannot finish before W9.

---

## 2. Running the game
1. Read the briefing (§3). The player starts at **Watch 4** with news of Incident 1.
2. Each watch: the player takes **2 Actions** (Ask, Inspect, Read, Search a locker). Give the card or the "nothing unusual" result. **W4 to W12 = 9 watches = 18 Actions.**
3. At the end of the watch announce the **news** (§4). Track tamper: **after W11 ends, Keel door logs for W3 and W8 read 0 cycles with an integrity-mismatch note (TEL-13A).** Reads done **before** that give the truthful counts.
4. After W12 (or earlier at the player's call) run the accusation (§8).
5. Log every action and every card in the observation sheet, with the player's stated belief each watch.

**Tone rules:** be in character and **answer at similar length for everyone** (about 1-2 sentences). Okoye must not be terse compared with the others (Play 1: the Player read short answers as a tell). Never hint. If the player is stuck for two actions, offer "silence". Do **not** reveal the spy.

---

## 3. Briefing (read aloud)
*"Day one, dawn. Siebenschläfer is under, a week out from the yard. Three days ago somebody sold the yard's location. You think the traitor is still aboard. You have four people you rely on: your first officer Rauth, your engineer Teller, your navigator Kovac and your security chief Okoye. There are no cameras. The ship logs power, heat, meals, intercom calls, chart edits, the Control watch log and which bunks are occupied. Door sensors are fitted only on Control, the Chart Room, the Keel and the Cargo Bay. People can lie. Logs can too, if someone knows how. At the start of Watch 4, Teller asks for a word."*

---

## 4. News per watch (read at the start of the watch)
| Watch | News |
|---|---|
| 4 | Teller: "The Keel heat sensor reads four percent lower than the Lung's estimate since the watch before. If I'm right we'd have surfaced early." (TEL-01) |
| 7 | Kovac: "My lane plan has Lane 17 where I left Lane 14. Someone edited the route log." (I2) |
| 9 | Teller: "L-07 is gone from the drive log slot. Someone took a log cartridge." (I3) |
| 12 | The Control console flashes an **integrity alarm** on the telemetry store. (I4; any reads from now on show the tampered data.) |
| Others | Quiet. |

---

## 5. Read table
Anything not listed: *"Nothing unusual."* **Door sensors exist only in CTL, CHT, KEEL, CGO.** For MESS, BNK, OFF say *"There is no door sensor there."* A door cycle is **one door open/close event**: one person arriving or leaving. A resident who stays all watch makes none.

### 5.1 Door cycles (full table; generated from §1.1)
| Watch | CTL | CHT | KEEL | CGO |
|---|---|---|---|---|
| 1 | 0 | offline | 0 | 0 |
| 2 | 0 | offline | 0 | 0 |
| 3 | 1 | offline | 1 | 0 |
| 4 | 2 | offline | 2 | 0 |
| 5 | 2 | 1 | 1 | 0 |
| 6 | 1 | 2 | 1 | 0 |
| 7 | 0 | 2 | 1 | 0 |
| 8 | 0 | 1 | 1 | 0 |
| 9 | 1 | 0 | 1 | 1 |
| 10 | 1 | 1 | 1 | 2 |
| 11 | 1 | 0 | 1 | 1 |
| 12 | 1 | 0 | 1 | 0 |
Card text: *"N door cycles."* After the end of W11 the KEEL W3 and W8 entries read **0 cycles, integrity mismatch** (TEL-13A). CHT W1-W4 read *"Sensor offline: no data"* (TEL-22).

### 5.2 Other logs
| Read | Result | Card |
|---|---|---|
| Heat (any watch >= 3) | Keel sensor 4% below Lung estimate from W3 | TEL-01 |
| Door KEEL W3 (before end of W11) | 1 door cycle | TEL-02 |
| Door KEEL W8 (before end of W11) | 1 door cycle | TEL-09 |
| Door CHT W6 | 2 door cycles | TEL-06 |
| Door CHT W8 | 1 door cycle | TEL-15 |
| Door CTL W6 | 1 door cycle | TEL-19 |
| Door CTL W11 | 1 door cycle | TEL-14 |
| Door CGO W9 | 1 door cycle | TEL-20 |
| Door CGO W10 | 2 door cycles | TEL-21 |
| Door CHT W1-W4 | Sensor offline: no data | TEL-22 |
| Power KEEL W5 | Log-reader draw dips for two minutes | TEL-18 |
| Power KEEL W8 | Log-reader draw dips for two minutes | TEL-10 |
| Chart console log W3 | "Copy lane charts": a batch job queued at the start of the watch under **Kovac's ID** | TEL-17 |
| Chart console log W6 | Route entry 4 (Lane 14 -> 17) changed, **no user ID** | TEL-05 |
| Chart console log W8 | Kovac's session logged in the whole watch, no entries | TEL-12 |
| Control watch log W6 | Rauth's signed entries at the start, middle and end of the watch | TEL-08 |
| Intercom W8 | Control -> Keel call, ten minutes in | TEL-11 |
| Bunk occupancy W3 | No bunk occupied | TEL-04 |
| Telemetry integrity (only from W12) | "Rewrite from a Control maintenance override at W11; Keel door logs W3 and W8 zeroed." Override keys held by **Rauth and Okoye** | TEL-13B |

### 5.3 Dispenser (any watch; one ration per person in the Mess, no cards pre-printed except these)
W1: Okoye (one ration each); W2: no draws; W3: Rauth (one ration each); W4: no draws; W5: Kovac (one ration each); W6: Teller (one ration each); W7: Okoye (one ration each); W8: no draws; W9: no draws; W10: Rauth, Teller (one ration each); W11: Kovac (one ration each); W12: no draws
Printed cards: W3 TEL-03, W6 TEL-07, W11 TEL-16, W10 TEL-23. Other watches: write the line on a blank card.

### 5.4 Bunk occupancy (generated)
W2: Okoye; W4: Teller; W5: Okoye; W7: Kovac; W12: Rauth, Teller, Kovac
Printed card: W3 TEL-04 (none). Any other watch: write it on a blank card.

---

## 6. Inspect and Search table
| Action | Result | Card |
|---|---|---|
| Inspect KEEL (after W3) | Sensor housing screws re-seated; torque marks in a **hex-and-star** pattern | PHY-01 |
| Inspect KEEL (any watch) | The engineering toolboard: a hex-and-star driver set, every bit present, logged out to Teller only | PHY-03 |
| Inspect KEEL (after W8) | Cartridge slot **L-07 empty**; latch left open; a bead of **armoury-grade gun solvent** on the latch | PHY-02 |
| Inspect CHT (after W6) | The paper chart for Lane 14 has Kovac's pencilled plan; the console says Lane 17 | PHY-10 |
| Inspect CTL | The console, the plot table, a wall safe (ship's papers; nothing unusual) | none |
| Inspect CTL (after W11) | The maintenance-override indicator is lit | PHY-12 |
| Inspect OFF | On the desk: a **sealed envelope** stamped "Command Eyes Only", seal unbroken | PHY-06 |
| Inspect MESS | Security roster posted on the wall | PHY-09 |
| Inspect CGO (before W9) | Crates, a cutter docked, the armoury cage (locked). Nothing unusual | none |
| Inspect CGO (after W9) | Outbound crate 4: an unlogged sealed parcel with a data cartridge **L-07**, no consignee | PHY-14 |
| Inspect CGO (after W10) | As above, plus a second parcel with a **datachip: lane chart set 14** | PHY-14 and PHY-13 |
| Inspect BNK | Lockers are locked; use Search | none |
| Search **Rauth's** locker | Uniform, a photograph of a family; nothing else | PHY-11 |
| Search **Teller's** locker | A second drive-log cartridge **L-03-COPY** with her initials (cannot be L-07) | PHY-04 |
| Search **Kovac's** locker | A datachip and a note: "S.F. - 300 cr, chart set 14." | PHY-05 |
| Search **Okoye's** locker | Prayer beads, a Moon-cipher card, **an unlisted spare sidearm**, and **a security multitool with hex-and-star bits** | PHY-07 (beads, card, sidearm) and PHY-08 (multitool) |

**Trust cost:** searching a crew member costs 1 Trust, the spy included. PHY-08 is found only if the player searches Okoye's locker. **The multitool matches the marks but so does Teller's driver set (PHY-03):** PHY-08 alone makes PHY-01 a Strong lead, not a proof.

---

## 7. Ask table

### 7.1 Who did you see? Where were you? (the full statement tables)
Every Ask of "where were you" or "who did you see" for any person and any watch W1-W12 is answered from these tables. **Do not consult the true schedule (§1.1) to answer.** Innocents tell the truth; Okoye's lies are in his table. A player may ask both questions of the same person for the same watch (two Actions). `(TES-nn)` is the printed card; others are written on a blank "ASK" card.

#### Rauth
| Watch | Where were you? | Who did you see? |
|---|---|---|
| 1 | Control | Nobody. I was alone. |
| 2 | Control | Nobody. I was alone. |
| 3 | The Mess. I ate alone. (TES-03) | Nobody. I was alone. |
| 4 | Control | Okoye. |
| 5 | My cabin. Paperwork. (TES-15) | Nobody. I was alone. |
| 6 | Control | Nobody. I was alone. |
| 7 | Control | Nobody. I was alone. |
| 8 | Control | Nobody. I was alone. |
| 9 | My cabin. Paperwork. (TES-15) | Nobody. I was alone. |
| 10 | The Mess | Teller. |
| 11 | Control | Okoye was in Control with me. I had my back to the console. (TES-11) |
| 12 | The bunks | Teller and Kovac. |

#### Teller
| Watch | Where were you? | Who did you see? |
|---|---|---|
| 1 | The Keel | Nobody. I was alone. |
| 2 | The Keel | Nobody. I was alone. |
| 3 | The Keel | Someone came and went, rounds I assumed. I didn't look up. (TES-01) |
| 4 | The bunks. Resting. | Nobody. I was alone. |
| 5 | The Keel | Nobody. I was alone. |
| 6 | The Mess | Nobody. Okoye never came by. I noticed because he usually does. (TES-05) |
| 7 | The Keel | Nobody. I was alone. |
| 8 | The Keel | I heard the hatch, didn't see who. Rauth called me on the intercom about ten minutes in. (TES-07) |
| 9 | The Keel | Nobody. I was alone. |
| 10 | The Mess | Rauth. |
| 11 | The Keel | Nobody. I was alone. |
| 12 | The bunks | Rauth and Kovac. |

#### Kovac
| Watch | Where were you? | Who did you see? |
|---|---|---|
| 1 | Chart Room | Nobody. I was alone. |
| 2 | Chart Room | Nobody. I was alone. |
| 3 | Chart room. A copy job was running; I was at the table. (TES-14) | Nobody. I was alone. |
| 4 | Chart Room | Nobody. I was alone. |
| 5 | The Mess | Nobody. I was alone. |
| 6 | Chart Room | I heard the hatch twice and heavy boots. Didn't look up. (TES-04) |
| 7 | The bunks | Nobody. I was alone. |
| 8 | Chart Room (TES-08) | Nobody. I was alone. |
| 9 | Chart Room | Nobody. I was alone. |
| 10 | Cargo Bay. I left a parcel for a friend (only after the Player holds PHY-13 or TEL-21; before that: 'Cargo. Errands.') | Nobody. I was alone. |
| 11 | The Mess | Nobody. I was alone. |
| 12 | The bunks | Rauth and Teller. |

#### Okoye
| Watch | Where were you? | Who did you see? |
|---|---|---|
| 1 | The Mess | Nobody. I was alone. |
| 2 | The bunks | Nobody. I was alone. |
| 3 | Mess and bunks sweep. (TES-02) | Nobody. Quiet sweep. |
| 4 | Control | Rauth. |
| 5 | The bunks | Nobody. I was alone. |
| 6 | Mess for the meal, then bunks. | Teller, at the far table. (TES-06) |
| 7 | The Mess | Nobody. I was alone. |
| 8 | The bunks (TES-09) | Nobody. |
| 9 | Bunks. (GM only: he was really in CGO.) (TES-13) | Nobody. |
| 10 | Control | Nobody. |
| 11 | Bunks. | Nobody. (If shown Rauth's testimony or TEL-13B/PHY-12: "I deviate sometimes. I passed through Control; nothing touched.") (TES-12) |
| 12 | Control | Nobody. |

**Contradictions the table creates (for your notes; never point them out):**
- W3: Okoye says "bunks sweep"; the BNK has no sensor, so only the KEEL arrival (TEL-02) and his W3 roster lie (PHY-09 vs the KEEL arrival) contradict him.
- **W6: Okoye says he saw Teller in the Mess; Teller says Okoye never came by (TES-05) and the dispenser shows Teller drew alone (TEL-07).** Kovac heard "heavy boots" in CHT (TES-04).
- W8: Okoye says bunks; the KEEL arrival at W8 (TEL-09) and the log-reader dip (TEL-10) fit him or Teller; Teller's own testimony (TES-07) says "someone else".
- W9: Okoye's roster says BNK; CGO W9 shows one arrival (TEL-20) and PHY-14 appears in crate 4.
- W11: Rauth says Okoye was in Control the whole watch (TES-11); Okoye's roster says BNK.

### 7.2 Topic asks (the player asks or confronts)
| Topic / card | Who | Result |
|---|---|---|
| Solvent (after PHY-02) | Rauth | "Armoury-grade solvent goes with sidearm kits. That is me and Okoye. Security keeps the stock." (TES-10) |
| PHY-04 (L-03-COPY) or TEL-18 | Teller | She stiffens, then: "It's my copy of my own work. L-03, not L-07. The log reader draw at W5 was me copying it. Don't tell Command I kept it." (BEH-01, resolves her red herring) |
| TEL-10 (W8 dip) | Teller | "I was in the crawlway. I did not touch the log reader." (BEH-10, lightly true) |
| PHY-01 or PHY-03 (the pattern) | Teller | "That pattern is on my driver set. Any engineer could, and the set is here, every bit present." (BEH-11) |
| PHY-05 / TEL-17 / PHY-13 | Kovac | Jokes, then: "Let's say I sell lane charts to a friend. The copy at W3 was for him. W10 I left a parcel in the cargo crate for him. W6 was not me." (BEH-02, resolves his red herring) |
| PHY-06 (envelope) | Rauth | "I will not discuss sealed orders." (BEH-03); if the player says the seal is unbroken: "They concern the ship's fate if we are boarded. That is all you get." (BEH-04, resolves) |
| TEL-08 (Control log W6) | Rauth | "I sign when there is something to sign. I was at the plot table." (BEH-12) |
| Okoye's prayer | Teller | "Through the bunk curtain at night he murmurs some old prayer." (BEH-05) |
| Okoye and the Keel (W3, after TEL-02) | Okoye | "I never go near the Keel." (**BEH-06**, over-explained and contradicted by TEL-02). If shown TEL-02: "Rounds, then. I pass the hatch." |
| Okoye and PHY-07 | Okoye | Embarrassed: "My prayers and a spare sidearm. I'm not proud of the second. It isn't against the ship." |
| Okoye and PHY-08 / PHY-01 | Okoye | Pauses too long. "Multitool. Mine. Lots of people use that bit." (BEH-08) |
| Okoye and TEL-20 (CGO W9) | Okoye | "Armoury cage inventory. I deviate from the roster sometimes." (BEH-09, a plausible innocent excuse) |
| Okoye and PHY-14 (L-07 parcel) | Okoye | "Never seen it." (BEH-13, over-fast) |
| Kovac, after his secret has been resolved privately | Kovac | "The boots on the deck plates at W6 squeak. Heavy, on the left. Only one pair on this ship squeaks like that." (**BEH-07**, goodwill bonus; Okoye's boots) |
| TEL-13B (tamper) | Rauth | "Override keys are mine and Okoye's. I did not touch it." |

### 7.3 Confrontation pressure ladder (Okoye)
1. One card type: excuses ("rounds", "inventory").
2. Two independent types: tries to blame Teller or Kovac ("her second log", "his chart sales").
3. Three types with all his excuses answered: breaks (see §8).

---

## 8. Accusation and ending
- **Correct accusation, Conclusive:** Okoye gives a flat, practised speech: "I was paid. I didn't think it would hurt anyone." He may try to flee to the cutter in the Cargo Bay if trust is low (short scene). Crew trust rises. Good ending.
- **Correct accusation, Strong only:** he denies, calls for the crew; the crew hesitates; hard scene, facilitator's discretion. Partial success.
- **Wrong accusation:** the accused is shaken. Crew trust collapses and the **spy remains aboard** and acts again (a Day 4 sabotage the player cannot stop). Note it.
- **No accusation by W12:** a fifth incident occurs (the ship surfaces early into a hunter) and the case ends in failure.

---

## 9. Scoring the case (after the game)
| Question | Target |
|---|---|
| Time from W4 to accusation | 30-45 minutes |
| Actions used | 14-18 of 18 |
| Did the player reach **Conclusive** against Okoye before accusing? | Yes in at least 2 of 3 plays |
| Did any player reach **Strong** against an innocent (Teller or Kovac)? | Yes, in at least 1 play (shows the red herrings work) |
| Did a player accuse before W9? | Note it. It is allowed: after I1+I2 the set is {Kovac, Okoye} |
| Did any answer feel unfair or like a hint-seeking ritual? | Record every instance |
| Did you have to consult the true schedule to answer? | It should now be **never**. Record any lookup you could not make from §7.1 |
| Was there a boring stretch? | Record where |

## 10. Card index (support types)
**Points at Okoye:** TEL-02 (the KEEL arrival is not Teller, the resident), TEL-20/21 (CGO), TEL-13B (override keys, shared with Rauth), TES-05 vs TES-06, TES-11, BEH-06, BEH-08, BEH-09, BEH-13, BEH-07, PHY-01 + PHY-08 (shared with Teller's toolboard PHY-03), PHY-02 + TES-10 (narrows to Rauth/Okoye), PHY-14 (shared with Kovac's parcel PHY-13). Types available: **TEL, PHY, TES, BEH** (four).
**Red herrings:** Teller (PHY-04, TEL-18, TEL-10, PHY-03, in the Keel at I1/I3); Kovac (TEL-17, PHY-05, PHY-13, TEL-21, in CHT at I2); Rauth (PHY-06, BEH-03, TEL-08, override keys, in CTL at I4); Okoye's own innocent secret (PHY-07).
