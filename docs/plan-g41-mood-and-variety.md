# G41: job variety and the mood of the game

**Librarian type:** plan
**Status:** begun 2026-12-24. Tick each item when it is built and the tests pass.
**Tone (operator, 2026-12-24):** determined humanity, not weariness. Think of a market of stalls and small shops where vendors call out and people offer to guide you; the fortunate beside the destitute; a rainbow after the storm; the silver lining; humanity's work and endurance celebrated. The dark noir look can be laid over it, but the people in it are warm, funny and stubborn.
**Why:** the operator's play showed a thin job list (131 of 157 jobs are plain cargo, and the same ones come back under the same name) and asked for a mood in the line of a lonely, rain-wet, neon-lit noir: weary narration, small human details, low light, a slow ambient sound for each place. No film, person or work is to be named in the game, in a picture prompt or in a credit; the mood is described in our own words.

## A. Job variety (first)
- [x] A1. **Reworded jobs.** Each kind of job has several titles and several short client lines, chosen by a hash of the job, the place and the renewal period, so a job that comes back reads differently but is the same job underneath. The job in hand keeps its title until it is done.
- [x] A2. **New kinds of job**, each reusing an existing mechanic (a choice on arrival, pay, standing, morale) with a new name and tone: relief (food, water, medicine), medical runs against the clock, passage (people wanting a quiet lift), sealed couriers, salvage claims, witnesses to deliver, and small trade favours.
- [x] A3. **Humanitarian work** among them: pays less, raises standing with the people helped and the crew's morale, and sometimes opens a later job (see E).
- [x] A4. **Recurring clients (E).** A client who remembers: a job finished well can bring a follow-up from the same client with a different name and a better offer; a job failed or forfeited makes that client cold for a time.

## B. Room music (second)
- [x] B1. (Own tracks made 2026-12-24: room_bar, room_cafe, room_garden, room_watch, about two minutes each, same Stable Audio Open model, so the credits are unchanged. The operator should listen to each before release.) In the Bar tab the music follows the kind of room: bars the liveliest of the existing tracks, cafes lighter, gardens and watch rooms the calmest. Existing tracks first; any new track is asked about before it is made (`docs/skill-music.md`), and goes in `credits.json`.

## C. The mood (third)
- [x] C1. **Writing.** Warm, determined narration for job briefs, bar leads and the crew's remarks: vendors calling out, guides offering their services, small kindnesses, stubborn good humour, with the rich and the poor side by side. A little noir at the edges. No jargon, no sea words, nothing about the making of the game.
- [x] C2. **Ship voice.** The console's small talk and fallbacks lean a little more noir (the model only writes within the existing checks).
- [x] C3. **Interface.** One Godot theme: darker panels with amber and teal accents, rounded chips that colour by consequence (red or amber for no going back or risk, green for money in), checked against the 10 px minimum in the UI tests.
- [x] C4. **Pictures.** Night and rain variants of the dock, market and bar pictures, in the same recipe as the others (`docs/skill-images.md`), within the daily allowance and asking before going over it. No lettering, no real marks, nothing hinting at the spy.
- [x] C5. **Tab badges** (a star) on Crew, Officers' Mess, Jobs and Signals when something new is waiting, as the Console already has.
- [x] C6. (payment chime, fold-in, distress call and trap sprung made 2026-12-24, trimmed to 5 to 9 seconds so the music is not muted long) **Short stings** (fold-in, a raider's alarm, a payment chime), only if the music tool can make them; asked about first.

## D. Checks
- [x] D1. Tests: every new job passes the data tests; titles and briefs pass the banned-word test; no title is empty; the same job and period always give the same title.
- [ ] D2. A play-through checkpoint with the operator after A and B.

## E. Fixes from play, 2026-12-24
- [x] E1. Ship's console lines carry a time (`day N watch M`).
- [x] E2. A replacement's name shows on the Crew tab, in matter and fight buttons and in present-tense lines, not the name of the one who left (`Words.holder`, `Words.now`).

## F. More from the operator, 2026-12-24
- [x] F1. **Loose tongues.** A Captain carrying more than 15,000 cr is talked about in bars by crew who drink; sometimes a fake job is offered to lure the ship, and sometimes the ship is boarded and robbed. Numbers in data; a warning when wealth first passes the line; crew morale or a quiet hold lowers the chance.
- [x] F2. **Better equipment to buy:** a water recycler that does not break, a better scanner array, and other upgrades at the shipyard. Each replaces a fault-prone part.
- [x] F3. **Distress signals** met while scanning the lanes: sometimes a real call for help that pays or rewards (standing, morale, a gift); sometimes a trick, and the ship is boarded and robbed.
- [x] F4. Vendor cries on the Market page and guides offering their services at docks (part of C1).

## G. More pictures, from the operator, 2026-12-24
- [x] G1. Prisoner and bounty handovers (the hand-over at the dock, the cell, the reward).
- [x] G2. Kidnapping scenes (the taking, the safe house, the delivery).
- [x] G3. Freighter, liner, raider, distress ship, tanker, ferry (a shuttle-bus), salvage tug, patrol cutter and relief ship, shown on the Signals page, in dives and on relief jobs; tanker, ferry and tug are new ships on the scope with their own prizes.
- [x] G4. Night and rain variants of dock, market and bars (see C4); a market of stalls and lanterns; guides and vendors.
Each is made with the recipe in `docs/skill-images.md`, filed with `tools/pictures/record.py`, within about 200 runs a day.
