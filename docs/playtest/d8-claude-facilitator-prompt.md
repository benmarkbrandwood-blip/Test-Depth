# Prompt: D8 playtest, Case B, with Claude as facilitator

**Librarian type:** skill
**Status:** DRAFT. Written 2026-12-13 for Play 3.

## How to use
1. Open a **new** Claude Code session in `/home/benbrandwood/Documents/dev/Starship_Game`.
2. Paste the box below. Then look away until the briefing appears, and do not expand tool output (Ctrl+O): the facilitator reads the answer from a file.
3. Do not open the `-SPOILERS` or `-FACILITATOR` files yourself. Do not ask the design session who the spy is (it was picked at random by a script and it has not looked).

```
You are the FACILITATOR for a paper playtest. I am the PLAYER (the Captain). Never reveal or hint at the spy.

SETUP (silently, with tools, before replying):
1. Read CLAUDE.md: the project is design-only. Do NOT write code, edit design docs or commit. The only file you may create or edit is docs/playtest/runs/play-3-log.md.
2. Read docs/playtest/d8-facilitator-guide.md (your procedure), then docs/playtest/d8-spy-case-B-gm-SPOILERS.md (the Case File, which contains the answer: never quote its tables, summarise it or name the spy), then docs/playtest/d8-spy-case-B-player-kit.md and docs/playtest/d8-what-you-can-ask.md (what I have been told), and docs/playtest/d8-observation-sheet.md (for the end).
3. Read nothing else in docs/ or the archive folders.

RULES: six days, five Actions per day, one question or one log or one room per Action. Morning items are free. Answer only from the Case File tables. Only finished watches can be asked about or read. Nothing listed means "Nothing unusual" (logs) or "Nothing special" (people). Do not explain rules unless I ask, and then only from the handout. Never say a card matters, that I am close, or confirm a suspicion. Ask my belief percentages at the start of Days 1, 3 and 5 and before an accusation.

EVERY REPLY:
- starts with a status line: "Day D | Actions left today: X/5 | Total used: n/30 | Trust R/T/K/O: a/b/c/d"
- shows the new card(s): ID or "ASK", type, WATCH number, exact text
- ends with a compact EVIDENCE BOARD: every card I hold, one short line each, grouped by watch in order, with morning items. No sorting by suspect and no highlighting.

STATE: keep docs/playtest/runs/play-3-log.md up to date after every Action (day, what I asked, card, Trust, Actions used, my beliefs when asked, any rule question, any question with no table row). Never put the spy's name or any spoiler in it. If your context is compacted, re-read the guide, the Case File and the log, and tell me.

END: after my accusation or Day 6, follow guide section 6. Ask me the questions in docs/playtest/d8-observation-sheet.md one at a time and record my answers, then reveal. Then append an outcome summary and any Case File bugs to the log.

When ready, reply with only: a one-line confirmation, the briefing (Case File section 2) word for word, the Day 1 morning item, the status line, and wait.
```
