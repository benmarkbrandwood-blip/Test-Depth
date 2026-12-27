# Game slice test plan: after the first playthrough

**Audit 2026-12-27:** every point here was dealt with by G1 to G14 and later. The jobs file now holds 194 jobs of 16 kinds, and more than one plain delivery may be held at once (G55). Read the points as history.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24:** every row and step G1 to G7 is built, and a great deal after them (see CLAUDE.md section 2). The to-do items T1 to T8 each have a first pass (`todo-ideas-2026-12-23.md`); six looks a day on the case; last call to name the spy. The Next/Later column below is old. (Earlier audit: 2026-12-20:** steps G1 to G7 and the rows asked for later are built; the Next/Later column below is from before that.)

**Librarian type:** plan
**Status:** Steps G1 to G4 approved by the operator, 2026-12-14. Rows 1, 2, 24 and steps G1 to G7 are built, with simple drawn journey pictures (row 11). Rows 7 (boarding and loot, `plan-g8-boarding.md`) and 14 (the ship's console, `plan-g9-ship.md`) were then asked for and built. The drone discovery (`plan-g10-drones.md`) followed on 2026-12-15.

## What the first playthrough showed
The operator's run: about 62 minutes, accused on day 7, spy handed over on day 9, one dive. "On all other things the slice worked well." The case was **too easy**: comparing the mess and bunk records for two incidents was enough. The run was a practice run; check 7 still needs a player who has not seen the game.

## Every point
"Next" = proposed for the next playtest build.

| # | You asked for | How I read it | Where it lands | Risk | Test | Build |
|---|---|---|---|---|---|---|
| 1 | New goal line in Help | Your words exactly | `pages.gd` Help | Help no longer names day 20; the top bar still does | Screen test | **Done** |
| 2 | Wages and a night on the town | Your words, "morale" spelled so | Help | The button and messages still say "treat" (see 2b) | Screen test | **Done** |
| 2b | (follows from 2) | Rename "treat" to "night on the town" everywhere | `words.gd`, `pages.gd`, `narration.json` | Old wordings must be regenerated | Screen scan | Next |
| 3 | An indicator when under | "Under" = in subspace, as you described it earlier: dives now, deep jobs later. Ordinary travel is not under | `pages.gd`, `main.gd` | None much | Screen test: shown during dives only | Next |
| 4 | A periscope analog in a Signals room, manned while under | A new room with an array that someone on a rota watches during a dive or deep job; it shows ships and intercepts | `rooms.json`, spy case, `dive.gd` | A new room changes every spy case | Fairness re-proved | Later |
| 5 | Near a sun, active search that can give us away | Some routes pass a sun: passive listening is blinded; choosing active search learns more and raises the hunters' interest | `systems.json` (legs and sun routes; `travel.json` was folded into it), the meter in row 23 | Must not punish a player who cannot know | Odds shown are the odds used | Later |
| 6 | Start in space, no market; none at relics or wrecks | The game opens near the wrecked station; no trade or jobs until the first dock | `rules.json`, `ports.json`/a new "place" kind, `market.gd` | Money balance shifts; case incidents begin in flight | Random games still finish | Later |
| 7 | Steal goods from a boarded ship, if the hold has room | Boarding scene ending in loot | New scene | Boarding is parked; it must keep the moral aftermath | Hold limit holds | Later chapter |
| 8 | Day one: get to know the crew; later, their thoughts on the attack | "Where are you from?" from the start; attack memories after | `investigate.gd`, `spy_case.json` | Answers must not hint at the spy | Leak test | Next (thoughts later) |
| 9a | Map shows our progress | A marker between last place and destination | `map_view.gd`; the journey's start must be saved | Save version 7 | Marker position matches days gone | Next |
| 9b | Dots for jobs and loans | Job destinations; a loan's dot where it was borrowed, with days left | `map_view.gd`, `money.gd` | Lenders have no home port today | Dots match state | Next |
| 9c | Jobs forfeit; standing lost, more for a faction job | A job still pays less per day late, as now; after a last day it is gone, with no pay and standing lost. Countdown shown | `jobs.gd`, `jobs.json` | No job is marked as a faction job yet; money balance shifts (also row 6) | Forfeit cases; no dead ends; money simulator rerun against the 70/50/30 targets | Next |
| 10 | Average price in the Market | Average over all places, and "cheap" or "dear" | `pages.gd` | None | Figure matches data | Next |
| 11 | A picture for each journey | One of several views of the ship, on departure; click to go on | New art, `pages.gd` | Art source; must not use the game's dice | Screen test | Later |
| 12 | A list of what can be done in the spy chapter | A checklist on the chapter's tab | New page | Ticks must not reveal the spy | Leak test | Next |
| 13 | Officers' Mess with a tab per plot | The Board becomes the Officers' Mess; "The spy" tab first, others appear when that plot's job thread starts | `pages.gd` | "Mess" is also a room name | Tabs appear only when earned | Next (one tab) |
| 14 | Talk to the ship | The ship reports faults and systems, later philosophises | New | Must follow the canon order: the ship works out the Resets before the Moons wake it | | Later |
| 15 | Crew remarks over time; the Captain eats and sleeps | Short remarks as watches pass; Captain's routine as actions | New data, wordings by the skill | A remark or a meal that says who was where is evidence | Remarks carry no places or times; leak test | Later (with 8's thoughts) |
| 16 | A notes button | Free text, kept beside each save slot | `main.gd` | Must stay out of the replayed game state | Saves still replay identically | Next |
| 17 | Board open during silent running | Read the Officers' Mess and Crew pages; only dive orders act, no saving | `main.gd` | None | Chips disabled, `apply` refuses | Next |
| 18 | Habits come from *other* crew | "Teller, tell me about Kovac." Nobody volunteers their own | `spy_case.gd`, `strength.gd`, `reader.gd` | The spy may lie about another; a second opinion must expose it | Fairness, detective, leak tests | Next |
| 19 | Game goes on after the spy is found | Catching the spy closes the chapter, with a message from Command that more is coming; trade and jobs continue. **No new plot exists yet**, so none opens in the next build. If the spy gets away it still ends | `game.gd`, `verdict.gd` | Tests assume every game ends | Every game closes the chapter or ends | Next |
| 20 | A harder case | In some games the spy's bunk or mess record says they were there, and a crew member saw them in the passage at that time | `spy_case.gd`, `case_check.gd`, `strength.gd` | Can make cases unsolvable or unfair | See "The harder case" | Next |
| 21 | A finances page | Gold: goods aboard. Green: cash and job pay due. Red: loans and interest. Value at your destination from your last visit, or blue for the average. Every part also labelled in words | New page; remember prices seen | Save version 7 | Figures match state | Later |
| 22 | A ship map button | A deck plan you can click, showing what is in each room | New art drawn from the game's rooms | `d8-ship-map.svg` is for the paper game and is wrong for this one | Labels checked against the data | Next |
| 23 | Jobs that go deep and wait to intercept a ship or drone | Go under, hold, capture the report: a dive with a goal. Success pays; it raises hunter interest | `jobs.json`, `dive.gd` | Needs rows 4 and 5 | Completable and failable | Later |
| 24 | The skill document in docs | `skill-alternate-wording.md` | docs | | | **Done** |

## Build order
One feature at a time, each with its own short plan.

| Feature | Rows | Note |
|---|---|---|
| G1 Screens and notes | 2b, 3, 10, 16, 17, 22 | Small; no change to the case |
| G2 The map and forfeits | 9a, 9b, 9c | Save version 7 |
| G3 The harder case | 8, 18, 20 | Fairness proved once, for all three |
| G4 Officers' Mess and going on | 12, 13, 19 | **Playtest after this** |
| G5 Finances | 21 | |
| G6 Under way in subspace | 4, 5, 6, 11, 23 | The Signals room changes the case again: fairness re-proved |
| G7 Life aboard | 15, thoughts on the attack | |
| Later chapters | 7, 14 | |

If G6 is wanted sooner, add the Signals room in G3 so fairness is proved only once.

## The harder case
- The false record happens in some games, not all, so it cannot be assumed.
- Evidence against it: one crew member saw the spy in the central passage near that time.
- Proof it is harder and still fair, over 10,000 seeds: a player who only compares mess and bunk records solves **at most 6 in 10**; a careful one solves **at least 95 in 100** (both proposed; you set them); no innocent ever reaches a conclusive case.
- The golden case file is regenerated on purpose.

## Rules that stay
Nothing shown (small talk, answers about home or habits, the checklist) may depend on who the spy is unless the player has found evidence. Game text uses no sea words. Model-written wordings are read by a person first.

## Differences in the ship map
`d8-ship-map.svg` has an Officers' Cabin and no Rec Room or Captain's Cabin; it shows door sensors on four rooms where the game has six; it says "cutter (boat) dock" and "shipping". The game's map will be drawn from the game's own room data.

## Decisions (operator, 2026-12-14)
1. G1 to G4 are the next build.
2. The array watch **cycles among the crew** while the ship is under.
3. The periscope is the **EAR** (Emission Array Receiver), or just "the array". The hunters' interest stays "Pursuit" until the operator says otherwise (my suggestion, not answered).
4. Simple vector art for now.
5. Loans are **repaid in particular places**, different for each lender, with some places shared (row 9b, step G2).
