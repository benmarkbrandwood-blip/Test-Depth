# G41: job variety and the mood of the game

**Librarian type:** plan
**Status:** begun 2026-12-24. Tick each item when it is built and the tests pass.
**Why:** the operator's play showed a thin job list (131 of 157 jobs are plain cargo, and the same ones come back under the same name) and asked for a mood in the line of a lonely, rain-wet, neon-lit noir: weary narration, small human details, low light, a slow ambient sound for each place. No film, person or work is to be named in the game, in a picture prompt or in a credit; the mood is described in our own words.

## A. Job variety (first)
- [x] A1. **Reworded jobs.** Each kind of job has several titles and several short client lines, chosen by a hash of the job, the place and the renewal period, so a job that comes back reads differently but is the same job underneath. The job in hand keeps its title until it is done.
- [x] A2. **New kinds of job**, each reusing an existing mechanic (a choice on arrival, pay, standing, morale) with a new name and tone: relief (food, water, medicine), medical runs against the clock, passage (people wanting a quiet lift), sealed couriers, salvage claims, witnesses to deliver, and small trade favours.
- [x] A3. **Humanitarian work** among them: pays less, raises standing with the people helped and the crew's morale, and sometimes opens a later job (see E).
- [ ] A4. **Recurring clients (E).** A client who remembers: a job finished well can bring a follow-up from the same client with a different name and a better offer; a job failed or forfeited makes that client cold for a time.

## B. Room music (second)
- [x] B1. In the Bar tab the music follows the kind of room: bars the liveliest of the existing tracks, cafes lighter, gardens and watch rooms the calmest. Existing tracks first; any new track is asked about before it is made (`docs/skill-music.md`), and goes in `credits.json`.

## C. The mood (third)
- [ ] C1. **Writing.** Weary, plain noir narration for job briefs, bar leads and the crew's remarks: lone workers, clients who give no name, a bartender who has seen too much. No jargon, no sea words, nothing about the making of the game.
- [ ] C2. **Ship voice.** The console's small talk and fallbacks lean a little more noir (the model only writes within the existing checks).
- [ ] C3. **Interface.** One Godot theme: darker panels with amber and teal accents, rounded chips that colour by consequence (red or amber for no going back or risk, green for money in), checked against the 10 px minimum in the UI tests.
- [ ] C4. **Pictures.** Night and rain variants of the dock, market and bar pictures, in the same recipe as the others (`docs/skill-images.md`), within the daily allowance and asking before going over it. No lettering, no real marks, nothing hinting at the spy.
- [ ] C5. **Tab badges** (a star) on Crew, Officers' Mess, Jobs and Signals when something new is waiting, as the Console already has.
- [ ] C6. **Short stings** (fold-in, a raider's alarm, a payment chime), only if the music tool can make them; asked about first.

## D. Checks
- [ ] D1. Tests: every new job passes the data tests; titles and briefs pass the banned-word test; no title is empty; the same job and period always give the same title.
- [ ] D2. A play-through checkpoint with the operator after A and B.

## E. Fixes from play, 2026-12-24
- [x] E1. Ship's console lines carry a time (`day N watch M`).
- [x] E2. A replacement's name shows on the Crew tab, in matter and fight buttons and in present-tense lines, not the name of the one who left (`Words.holder`, `Words.now`).
