# G87: hear it coming (a scan for hunters)

**Librarian type:** plan
**Status:** built 2026-12-31, after 0.1.9. For the next version.

Operator, 2026-12-31: "if a player needs to go under in subspace and run silent, can they perhaps do a long range scan first to reduce the odds (a little) of being found by a hunter or warship?"

**Rule** (`Scanner.can_scan_hunters`, `hunters_result`; numbers and words in `scanner.json` "hunters"; action `{"type": "scan", "for": "hunters"}`)
- On a silent run, after setting off and before the hunter comes. The button is beside *Continue the journey* and in the Signals tab. It counts toward the three scans of a trip.
- It takes **one watch** and 15 cr. An ordinary scan takes two, but on a one-day trip the hunter comes after two, so there would never have been time.
- 65 in 100: the hunter is heard, and the crew say if it's a hunter, a raider or a warship. The dive starts one step further off (`dive.away` 1). With the better long-range scanner, 80 in 100.
- 10 in 100: the hunter hears the scan, and starts one step closer (`dive.away` -1).
- Otherwise nothing, and it can be tried again while there is time. Once it has told something it isn't offered again, so scans can't be piled up.
- A silent run still always brings its hunter. If none is due (after going back under), the scan only says that it heard nothing, so it gives nothing away.
- It breaks nothing. The first build wore the equipment as an ordinary scan does, and measured no gain at all on required runs: one time in ten something broke, and a ship with a fault stands two fewer warp bombs.
- The navigator speaks of it once, on the first silent run (`matters.scan_tip`). It is in the guide, under "Evading a hunter".
- Save format unchanged: `voyage.warned`, `voyage.past`.

**Measured** (400 dives for each figure, one scan, morale 4, nothing broken; percent that stay hidden, without a scan / with one). *Good* and *careless* captains are much as in `plan-g78-back-under.md`.

| | Before the bombs | After the Waking | After the Passenger | After the first Moon |
|---|---|---|---|---|
| Easy, required: good | 100 / 100 | 98 / 98 | 93 / 93 | 84 / 87 |
| Normal, required: good | 100 / 100 | 97 / 97 | 90 / 90 | 79 / 83 |
| Hard, required: good | 100 / 100 | 96 / 95 | 86 / 89 | 74 / 80 |
| Easy, other runs: good | 100 / 100 | 91 / 92 | 73 / 82 | 50 / 64 |
| Normal, other runs: good | 100 / 100 | 86 / 90 | 68 / 77 | 41 / 58 |
| Hard, other runs: good | 100 / 100 | 81 / 86 | 62 / 73 | 35 / 52 |

A careless captain gains 0 to 3 in every case. Differences of 2 or 3 are within the noise.
