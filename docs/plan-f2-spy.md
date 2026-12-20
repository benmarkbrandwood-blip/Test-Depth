# F2: spy case

**Audit 2026-12-20:** built and merged; the status line below is as first written.

**Librarian type:** plan
**Status:** building, 2026-12-13. Branch `slice/f2-spy`.

## Goal
From a game number, produce a case (who the spy is, where everyone was each watch, four incidents and their traces) and the questions a player can put to it.

## In
- Spy drawn at random from the four crew. Schedules follow a routine 80% of the time.
- Four incidents, one a day, each in a different room, reported as a two-watch window.
- What can be observed: door logs, mess dispenser, bunk monitor, record-integrity check, room inspection, locker search, "where were you", "who did you see", a person's habit, confronting with something found.
- The spy alters two early door records after the fourth incident; the change is detectable.
- A checker that uses only those observations.

## Out
Evidence board and screens (F5); case strength, accusation, trust and refusals (F6); the extra ship records of play-structure §9.9 (power, heat, intercom, Control watch log), to be added before F6.

## Fairness rules checked (play-structure §9.4, §9.8)
1. The spy could have been at every incident.
2. Every innocent can be shown to be elsewhere for at least one.
3. The first two incidents do not identify the spy.
4. The third and fourth together do, and so does any three of the four.
5. Nothing observable disproves the spy's story about the first two; something does for the last two.
6. Each incident leaves a log trace and a physical one; every innocent's suspicious item has an explanation.
7. Before the third incident is reported, everything that can be asked, put together, still leaves at least two suspects.

## Done when
10,000 game numbers pass rules 1-6, and the checker is shown to fail on deliberately broken cases.

## Stages
Stages 1-3 are the tests on the branch; 4 is the branch; 5 is the merge after review.

## Result (2026-12-13)
10,000 cases pass all seven rules; 932 checks in total. Damaged cases are each caught.

**Fault found in review and fixed:** confronting and searching ignored the day, so on day 1 either one named the spy in 1,000 of 1,000 games, and all checks still passed. Rule 7 was added to cover it. Also the clue's other owner is now never cleared by the first two incidents, and the spy's recent use of the item shows only from the third incident.

A kept case for game 2026 flags any change that would alter existing games. Each crew member is the spy about a quarter of the time.

## Departures from the design drafts
- **Incidents come from one shared pool of 12**, not a list per spy (`design-draft-spy-cases.md` §3). With lists per spy, a returning player could name the spy from the first report.
- **Each clue item has two owners**, and each person has two items, for the same reason. The test confirms any first report can go with any of the four, and any clue with two.
- A case is rebuilt from the game number, so it is not stored in the save. Editing `spy_case.json` changes existing saves' cases.

## Limits
- The check proves a solution exists from what can be observed. It does not show a person finds it, or how many questions that takes. No automated detective yet.
- Watches are chosen within days 1-4; fitting the case to the travel clock is F3's job.
- A confrontation answer differs for the spy, so it is a clue by design.

`tests/show_case.gd -- <number>` prints one case (spoiler).
