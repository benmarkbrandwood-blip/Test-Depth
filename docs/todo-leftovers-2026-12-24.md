# Leftovers after the mood plan, 2026-12-24

**Librarian type:** plan

What is still open, gathered from `CLAUDE.md`, `todo-next-session.md`, `plan-g41-mood-and-variety.md` and the reviews. Tick items as they are done.

## From the mood plan (G41)
- [x] Tab stars: Console, Crew, Officers' Mess, Jobs (work waiting at a dock, or a job nearly due), Signals.
- [ ] D2. A play-through checkpoint with the operator after A and B (jobs and music): the operator to play.
- [ ] More night pictures: faction markets and docks have only one night picture each (`dock-night`, `market-night`, `bar-night`). Gardens, watch rooms and cafes have none.
- [ ] More of the new ships need prizes tuned (tanker, ferry, tug) once played.
- [ ] Listen to the four room tracks and the four short sounds; remake any that are wrong.

## Numbers to tune after play (all in `game/data/`)
| Number | Now | File |
|---|---|---|
| Raiders on a first fringe run | 85% | `scanner.json first_run_percent` |
| Raiders after that / on a hunt job / for a known ship | 30% / 60% / 4% | `ambush_percent`, `hunt_percent`, `ambush_known_percent` |
| A winning raider boards | 90%, 8 less per fight survived, floor 40 | `raiders_board_*` |
| Letter of marque prize bonus / bounty | 133% / 300 cr | `marque_percent`, `marque_bounty` |
| Distress call real / reward | 60% / 350 cr | `distress_real_percent`, `distress_reward` |
| Scanner contact kinds (freighter 60, courier 25, liner 15, tanker 18, ferry 10, tug 8, distress 14) | see file | `scanner.json kinds` |
| Crew bring their own troubles | 30% a day | `matters.json come_percent` |
| Traders at stalls | 60% of market visits | `bar.json traveller_percent` |
| Client memory: warm / cold | +10% for 20 days / -15% for 12 days | `rules.json client_*` |
| Rich ship: line / lure per offer / thief per arrival / thief takes | 15,000 cr / 12% / 15% / 10% | `rules.json rich_cash, lure_percent, thief_*` |
| Lure pay | 250% | `rules.json lure_pay_percent` |
| Ship parts: recycler 900, array 800, scanner rig 1200, dispenser 600 | see file | `rules.json upgrades` |
| Hint chance in the shift report | 45% | `shifts.json hint_percent` |

## From the older not-yet-built lists
- [ ] A Choir chain beyond the errand to Cantor.
- [ ] Attention effects beyond chapter 6.
- [ ] Pictures for the seven worlds.
- [ ] The ship's consent and the other endings (`design-draft-endgame.md`, `plan-g32-five.md`).
- [ ] E8 and E9 (`plan-g15-expansion.md`).
- [ ] Botanicals: B4 (a botanist bot and a balance run, 600 games against 600), B5 (about 8 pictures: five plants, a bench, the survey, the landing site; redo the Verge picture).
- [ ] Brine's picture reads a little like a seascape: redo as an orbital view.
- [ ] Event pictures still missing: a long crossing.
- [ ] Biochemicals as a restricted good; the buyers list may need more place kinds.
- [ ] The operator's own items: Stability AI registration, the developer name in `credits.json`, auditioning the music, `game/legal/` in the export filter, and playing the real game once.
- [ ] Open review notes: travellers' tips are exact and free; Hulk and some other places may need more content.
