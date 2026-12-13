# How to Run the D8 Spy-Case Playtest (Facilitator Guide)

**Librarian type:** skill
**Status:** DRAFT. Untested. Updated 2026-12-13 for Case A2 (two Actions per watch, seven rooms, full statement tables). Start here. This guide tells you *what to do, in order*. The facts and the answers live in `d8-spy-case-A2-gm-SPOILERS.md`, which this guide calls **"the Case File"**.

**You are the facilitator.** You play the game's world: you answer for every crew member, read out news, and hand over evidence. The other person is **the Player** and plays the Captain. You must **never reveal who the spy is** or hint at it.

**Total time: about 60 minutes** (5 prepare, 5 brief, 35 play, 5 accusation, 10 debrief).

---

## 1. What you need before you start

| Item | For | Notes |
|---|---|---|
| This guide | You | |
| The Case File (`d8-spy-case-A2-gm-SPOILERS.md`) | You only | Keep it hidden from the Player. Open it on a laptop or print it. |
| The Player Kit (`d8-spy-case-A2-player-kit.md`) | The Player | Print or send it. It has no spoilers. |
| Deck plan `d8-ship-map.svg`, handout `d8-what-you-can-ask.md`, crew portraits `../../images/crew-*.svg` (Rauth, Teller, Kovac, Okoye) | The Player | Hand over with the kit. No spoilers. |
| Evidence cards `d8-spy-case-A2-cards-FACILITATOR.html` | You only | Print at 100% on A4, cut out (4 across, 16 per page, 6 pages; each card 47.5 x 66 mm). Hand over the card whose header matches the Player's Action. Replaces writing cards by hand; fill-in templates (ASK, DOOR, DISP), "Nothing unusual" and blank cards are included. Card numbers are labels only. TEL-13 is split into 13A/13B. |
| The Observation Sheet (`d8-observation-sheet.md`) | You | Print one copy, or fill it in on screen. |
| Paper and pen | The Player | For their Evidence board. |
| A pen | You | To fill in the template cards (ASK, DOOR, DISP) from the Case File tables (see 4.2). |
| A timer or watch | You | Optional but useful. |

**Choose a Player who has not read the Case File or this guide.** If you can, play with someone who has never seen the design.

---

## 2. Five minutes of preparation (do this alone)

1. Read **Case File §1** (the truth) so you know the answer. The spy is Okoye. Do not say it aloud. Note what is new in Case A2: 7 rooms, 2 Actions per watch, and a **full statement table (§7.1)** so you never need the true schedule (§1.1) to answer.
2. Skim **§3 (briefing)**, **§4 (news)** and the tables in **§5, §6 and §7** so you know where to look things up. You do not need to memorise them.
3. Open the Observation Sheet and write the date, the case (A) and "played before?".
4. Set up a clear table: the Player's side has their paper; your side has the Case File and your cards.

---

## 3. Briefing the Player (five minutes)

1. Give them the **Player Kit** and let them read it (about 3 minutes).
2. Check they understand five things. Ask them to say them back:
   - They are the **Captain**; there is one spy among four crew.
   - A day is **four watches**; they get **two Actions per watch**; the case runs **Watch 4 to Watch 12** (18 Actions in all).
   - The four Actions: **Ask, Inspect, Read, Search a locker**.
   - **Cards** come from their Actions; they tag each card TEL / PHY / TES / BEH on their own board.
   - They may **accuse once**, at the end of Watch 12 or earlier.
3. Tell them: **think aloud** while you play, say what you believe and why. You will write it down.
4. Read them the **Briefing** from Case File §3, word for word.

---

## 4. The play loop (this is the whole game)

Repeat this for **Watch 4, 5, 6 ... 12**.

### 4.1 Start of each watch
1. Say: *"Watch N."* Read the **news** for the start of that watch from Case File §4 (only Watches 4, 7, 9 and 12 have news; other watches say nothing).
2. The Player now has **2 Actions**. Keep a tally on your sheet (draw two ticks).
3. At the start of the first Watch, ask: *"What do you believe now, as a percentage for each suspect?"* Write it in the sheet's per-watch log. Ask again at **Watch 8** and **Watch 12**. (These are the "belief" checks.)

### 4.2 Each Action
The Player says what they want. Look it up, give the result, and **write a card**.

| If the Player says | Look in the Case File | What you do |
|---|---|---|
| "I **Ask** [person] where they were in Watch N" or "who they saw" | **§7.1** (the person's table, row N) | Read the answer in the person's voice, about 1-2 sentences, **the same length for everyone**. Never look at the true schedule (§1.1): every answer is in the table. If a card is printed (TES-nn), hand it over; otherwise write the answer on an ASK template card. |
| "I **Ask** [person] about [a card they hold]" | **§7.2** | Read the matching result. If the Player has not got the card yet, say the person does not know what they mean. |
| "I **Read** [a log] for [a room] in Watch N" | **§5** (door cycles §5.1, other logs §5.2, dispenser §5.3, bunks §5.4) | Give the result. Door sensors exist only in CTL, CHT, KEEL, CGO; for other rooms say "There is no door sensor there." **If the log is not listed, say "Nothing unusual."** |
| "I **Inspect** [a room]" | **§6** | Give the result for the current watch. |
| "I **Search [person]'s locker**" | **§6** | Give the result. Then apply the Trust cost (see 5.1). |

**Handing over the card.** For every result that is not "Nothing unusual", hand over the printed card whose header matches the Action (or fill in a DOOR / DISP / ASK template with the text read aloud). The card number is only a label for the Player's board.

The Player may keep the card and file it on their board. When they ask "what did I learn?", they read their cards.

### 4.3 End of each watch
When the Player has used two Actions (or says "I'm done"):
1. Say: *"The watch ends."*
2. **Apply the tamper rule** (see 5.2).
3. Move to the next watch.

### 4.4 A worked example (Watch 4)
- **You:** "Watch four. Teller says: *'The Keel heat sensor reads four percent lower than the Lung's estimate since the watch before. If I'm right we'd have surfaced early.'*" (Case File §4.) You write a card: TEL, W3, "Keel heat sensor reads 4% low." You give it to the Player.
- **Player:** "Action one: Inspect the Keel."
  - You check Case File §6: "Inspect KEEL (after W3)" gives PHY-01 and also PHY-03 (the toolboard). You read both and hand over both cards.
- **Player:** "Action two: Read the door log for the Keel, Watch 3."
  - Case File §5.1/5.2: KEEL W3 = 1 door cycle (TEL-02). You read: *"One door cycle."* You hand over TEL-02.
- That is two Actions already (Inspect and one Read), so the watch ends. *"The watch ends."* Watch 5. (In Case A2 a Player cannot do three things in a watch.)

---

## 5. Rules you must apply

### 5.1 Trust (simple)
- Each crew member starts with **2 Trust** (write the four numbers on your sheet).
- **Search a locker:** that crew member loses 1 Trust (the spy included). At **0 Trust** they answer every question with *"I've nothing to say to you, Captain."* and give no new cards until Trust is raised.
- **Raise Trust by 1:** the Player resolves one of that person's secrets **privately** (see 5.3).
- A **wrong accusation** sets every other crew member's Trust to 0 (see 7).

### 5.2 The tamper rule (the one tricky thing)
- **Until the end of Watch 11,** reading the Keel door logs for Watch 3 or Watch 8 gives the **true** answer (1 cycle each, TEL-02 and TEL-09).
- **After Watch 11 ends,** reading those same logs gives **"0 cycles, with an integrity-mismatch note"**. At the start of **Watch 12** read the Control console integrity alarm (Case File §4) and mark the change on your sheet.
- If the Player read a log **before** the end of Watch 11 and then reads it again **after**, the two results conflict. That conflict is a clue (someone altered the log). Do **not** point it out: let them notice.
- **Every other log** is never tampered with.

### 5.3 Secrets: "resolve privately" (Kovac's bonus)
When the Player confronts someone about a red-herring card (Teller's second log, Kovac's chart chip, Rauth's envelope), the person explains. Then say to the Player: *"Do you keep this between you and [name], or do you log it as a finding against them?"*
- If the Player keeps it **private**, that person gains +1 Trust and (for Kovac only) you may now give the extra card about the squeaky boots (Case File §7.2, last Kovac row).
- If they log it, it is fine; nothing happens, but you do **not** give the bonus.
Write the choice on your sheet.

### 5.4 Things you must never do
- Never say who the spy is, or "you're close", or "that's the key card".
- Never give a card the Player did not earn with an Action.
- Never invent a fact that contradicts the Case File. If the Player asks something the Case File does not cover (an off-table question), answer in character with the **truthful default** (use the person's statement table in §7.1; if the question is not covered, say "Nothing special" and never read from §1.1) and write the question on the sheet under "Off-table question". If it would need an invented clue, say "Nothing unusual."
- Never help a Player who is stuck. If they say they are stuck, say: *"Think about what each suspect could not have done. You have two Actions."* Then wait. Record the stuck moment.

---

## 6. When the Player is ready to accuse

They can accuse at any time (usually after Watch 12). Do the following:

1. Say: *"State your accusation and the cards that support it."* They name a suspect and read out cards.
2. **Count the types** (TEL, PHY, TES, BEH) of **their cards that really support** that suspect (use Case File §10 as a guide). Decide the strength:
   - **Weak:** one type.
   - **Strong:** two types.
   - **Conclusive:** three or more types **and** there is no alibi card for that suspect they have failed to explain.
3. **Check for a clearing card.** If the Player holds a card that clears the accused (an alibi, Case File §1.4) and they have not explained it away, the strength is at most Strong.
4. Say the result aloud in-world and run the matching ending from **Case File §8**:
   - Okoye + Conclusive: the full good ending.
   - Okoye + Strong: the hard scene.
   - Anyone else: the wrong-accusation ending (see 7).
5. Record: who, when, strength, whether correct, which cards they used.

---

## 7. A wrong accusation
Play the ending in Case File §8, then say: *"Trust collapses. Every other crew member's Trust is now 0. The accused will not speak to you again. The spy is still aboard."* Ask the Player what they think they got wrong. Write it down. This is useful data: it shows which red herring worked.

---

## 8. After the game: debrief (about 10 minutes)
1. **Do not reveal the answer yet.** Ask the questions in **Observation Sheet §4**, one at a time, and write the answers.
2. Then reveal the truth: Okoye, and walk through the four incidents using Case File §1.3 and §1.4. Ask: *"Did anything feel unfair or like a hint?"*
3. Fill in Observation Sheet §3 (outcome) and §5 (your own notes).
4. After **three plays** (with different players), fill in Observation Sheet §6 (the verdict).

---

## 9. What to look for (the point of the test)
You are testing the **design**, not the Player. Watch for:
- **Time:** did it take 30–45 minutes? (If they finish much faster or slower, note it.)
- **Fairness:** was there any answer or card that they could not reasonably have reached? Any card that pointed the wrong way? Any alibi that was not independent?
- **Doubt:** did a red herring (Teller, Kovac, Rauth) reach *Strong* in their head? (That is good.)
- **Boredom:** any stretch where they had nothing useful to do?
- **Rules:** which rules confused them? Which did you have to explain?
Write each observation in the sheet as it happens, in the "Confusion or frustration" column.

---

## 10. One-page cheat sheet (keep this beside the Case File)
1. Brief the Player (Section 3) and read the Briefing.
2. For each Watch 4 to 12: say "Watch N", read the news, give 2 Actions.
3. For each Action: look up the result (Ask §7.1 statement tables, Read §5, Inspect/Search §6) and hand over the matching card.
4. After Watch 11: Keel door logs W3 and W8 read 0 cycles with an integrity mismatch.
5. Trust starts at 2; Search a locker costs 1; 0 means silence.
6. Never hint; unknown logs read "Nothing unusual".
7. Ask belief percentages at W4, W8 and W12.
8. Accusation: count types; apply clearing cards; run Case File §8.
9. Debrief with the Observation Sheet; reveal the answer last.
10. After three plays, fill in the verdict.
