# Vertical slice plan

**Librarian type:** plan
**Status:** DRAFT, 2026-12-13. Scope as proposed to and accepted by the operator. I read "the simpler template" as this short form, not the 5-stage form in `staged_implementation.md`.

## Goal
A small complete game: take jobs, keep the ship running and unmask the spy, in one sitting or a few.

## In

| Area | Contents |
|---|---|
| Map | One cluster of 6 ports, as in the money test |
| Ship | 8 rooms: Control, Chart, Keel, Mess, Bunks, Cargo Hold, Rec Room, Captain's Cabin |
| Crew | Rauth, Teller, Kovac, Okoye. Mercenary not included |
| Spy case | One. The spy is drawn at random each game; all tells come from simulation (play-structure §9) |
| Jobs | 10, about half with a decision |
| Trade | 10 goods, 16-crate hold |
| Factions | Standing changes prices and job offers |
| Money trouble | Loan sharks with rollover; morale; assassins |
| Ship | Heat clock; one fault (water recycler) |
| Danger | One dive: the Silent Running scene |
| Ending | The spy is named and put off the ship, a replacement joins, then an Act I end card. If the spy gets away, the ship is found and the crew arrested |
| Play | Chips for every action; save and load |
| Language model | Added last: free text behind a validator. The game is complete without it |

Money values start from the Medium preset (`playtest/trade/trade-balance.md`).

## Out (parked)
Difficulty settings, rumours and shortage runs, upgrades, Ship Mind awakening, the Moons, Resets, careers, galaxy generation, mercenary, boarding, Snare and Jump Dance, voice, music, dives chosen on smuggling and espionage jobs (asked for by the operator 2026-12-14, `plan-f7-dive.md`).

This is smaller than findings §6 (about 40 systems and 12 anchors) and **replaces it for the slice**. The hour estimate in the tech draft §5 assumed the larger size.

Money balance is not tested for the slice (operator, 2026-12-13): the values will change again, and further in the full game. They stay in data files so they are easy to change.

## Done when

| # | Check |
|---|---|
| 1 | Over 10,000 seeds the spy generator passes the fairness rules (play-structure §9.4 and §9.8) |
| 2 | The same seed and choices give byte-identical state |
| 3 | Automated players always reach an ending; none gets stuck with no legal action |
| 4 | A whole game can be finished with the language model off |
| 5 | No invented fact reaches the screen in 200 test prompts |
| 6 | Game and model run together on the 8 GB card |
| 7 | A new player finishes in 60-90 minutes and can solve the case |

## Features, in order
Each gets its own short plan and is finished before the next starts.

| # | Feature | Check |
|---|---|---|
| F0 | Godot trial (throwaway) | **Passed** 2026-12-13: `design-tech-spike.md` |
| F1 | Headless core: data files, seeded clock, save | 2 |
| F2 | Crew schedules, spy simulation, evidence, validator | 1 |
| F3 | Ports, travel, jobs, decisions, standing | 2, 3 |
| F4 | Trade, sharks, morale, fault | 3 |
| F5 | Investigation actions; screens: frame, map, chips, evidence board | 4 |
| F6 | Accusation and ending | 3, 4 |
| F7 | Silent Running; heat matters only during dives (operator, 2026-12-14) | 3 |
| F8 | Typed orders: the model picks the action, code finds the target (`plan-f8-llm.md`); no rewording | 5, 6 |
| F9 | Playtest and polish | 7 |
