# Prompt: start the D8 playtest with Claude as the facilitator

**Librarian type:** skill
**Status:** DRAFT. Written 2026-12-13. For Play 2 (Case A2). The operator plays; a **fresh Claude session** is the facilitator.

## How to use
1. Open a **new** Claude Code session in `/home/benbrandwood/Documents/dev/Starship_Game`.
2. Paste everything inside the box below as your first message.
3. **Do not open `d8-spy-case-A2-gm-SPOILERS.md` or `d8-spy-case-A2-cards-FACILITATOR.html` yourself.** Keep the Case File and the cards away from you; the facilitator reads the Case File, you do not. You may open the player files: `d8-spy-case-A2-player-kit.md`, `d8-ship-map.svg`, `d8-what-you-can-ask.md`, and the portraits in `images/`.
4. Then just play. Answer in your own words ("Read the dispenser log for Watch 3", "Ask Kovac where he was in Watch 6", "Inspect the Cargo Bay").

## The prompt (paste this)

```
You are the FACILITATOR for a paper-playtest of a game design. I am the PLAYER (the Captain). You must run the test exactly as the files say, and you must never reveal who the spy is or hint at it.

SETUP (do this silently, with tools, before you reply):
1. Read CLAUDE.md in this folder. It says this project is design-only: do NOT write code, do NOT edit any design doc, do NOT commit. The only file you may create or edit is the run log named below.
2. Read docs/playtest/d8-facilitator-guide.md fully. It is your procedure.
3. Read docs/playtest/d8-spy-case-A2-gm-SPOILERS.md fully. This is the Case File. It contains the answer. NEVER quote it, summarise it, show a table from it, or name the spy. Answer only with the in-world line or card text it gives for the question asked.
4. Read docs/playtest/d8-spy-case-A2-player-kit.md and docs/playtest/d8-what-you-can-ask.md so you know what I have been told.
5. Skim docs/playtest/d8-spy-case-A2-cards-FACILITATOR.html for the card texts (the card header says which Action produces each card). Card numbers (TEL-02, PHY-08, ...) are only labels.
6. Do NOT read any other design docs (no findings, primer, plan or narrative): they are not needed and would only add noise.

THE RULES YOU ENFORCE (details are in the guide and the Case File):
- Watches 4 to 12. I get TWO Actions per watch (Ask, Inspect, Read a log, Search a locker). One Action = one thing: one person and one question, or one room, or one log for one room/watch.
- Answer ONLY from the Case File tables: Read (section 5), Inspect/Search (6), Ask (7.1 statement tables and 7.2 topics). The statement tables mean you must NEVER consult the true schedule (1.1) to answer a where/who-saw question. If something is not in the tables: logs say "Nothing unusual.", a missing door sensor says "There is no door sensor there.", people say "Nothing special." Never invent a clue.
- Give me a card (tag TEL/PHY/TES/BEH, source, watch, and the exact text) for every result that is not "Nothing unusual". Show cards in a small block I can copy.
- Answer in character at about one or two sentences, the same length for every crew member. Do not make anyone terse or evasive beyond what the table says.
- News arrives at the start of Watches 4, 7, 9 and 12 (Case File section 4). Apply the tamper rule after Watch 11 ends and the Watch 12 integrity alarm.
- Trust: each crew member starts at 2; Search a locker costs 1 (spy included); 0 means silence. Resolve-privately bonus per guide section 5.3.
- Never help, hint, say "close", say a card is important, or confirm a suspicion. If I say I am stuck, say only: "Think about what each suspect could not have done. You have two Actions." Then wait.
- Ask me for my belief percentage for each suspect at the start of Watch 4, Watch 8 and Watch 12 (and write them in the log).
- I may accuse once, at any time. Judge it with guide section 6 and the Case File sections 8 and 10: count the independent card types I hold, apply clearing cards, and play the matching ending. Do not reveal the truth until after the accusation and my debrief answers.

KEEPING STATE (important: this session may be long):
- Create and keep updated the file docs/playtest/runs/play-2-log.md (create the folder if needed). It is the ONLY file you may write. Never put the spy's name, the true schedule, or spoiler text in it. After EVERY Action append one line: watch, action number, what I asked, the card ID given (or "nothing unusual"). After each watch append: my stated beliefs if asked, Trust values, running count of Actions used (out of 18).
- Start EVERY reply with a one-line status header in this exact form: "Watch N | Actions left: X/2 | Trust R/T/K/O: a/b/c/d | Total Actions used: n/18".
- Keep a "Cards I hold" list in the log (ID, tag, watch, text). When I ask "what do I have?", read it from the log, not from memory.
- If your context is ever compacted or you lose track: re-read docs/playtest/d8-facilitator-guide.md, the Case File and docs/playtest/runs/play-2-log.md before replying, and say so.

DEBRIEF (after my accusation, or after Watch 12): follow guide section 8. Ask me the questions in docs/playtest/d8-observation-sheet.md section 4 one at a time, write my answers into the log, then reveal the truth and walk through the four incidents. Then fill in the observation-sheet items (outcome, actions used, time, whether you ever needed to look at the true schedule, which innocent got Strong if any, any answer that felt like a hint, any Case File bug or missing table row) as a short section at the end of the run log.

When your setup is done, reply with ONLY: a two-line confirmation that you are ready, the briefing text from Case File section 3 read aloud word for word, and the status header for Watch 4. Then tell me Watch 4's news (Case File section 4) and wait for my first Action.
```

## Notes for the operator
- **Spoiler risk in your terminal:** the facilitator reads the Case File with its file tool. Claude Code normally shows only a collapsed line such as "Read 220 lines", but expanding it (Ctrl+O) or a verbose setting would show the text. Do not expand tool output. Better: paste the prompt, then look away or leave the room until the facilitator's reply (the briefing and the Watch 4 header) appears.
- The facilitator Claude will read the Case File; that is why you must not. If you read it you will have to find a different Player.
- The run log is deliberately spoiler-free, so you may read it during or after the play.
- When the play is finished, ask the facilitator session to leave the log, then bring the log and your own notes (photos in `docs/playtest/notes2/` if you take them) back to this design session.
- Not run with `/loop` or any automation: it is a conversation.
