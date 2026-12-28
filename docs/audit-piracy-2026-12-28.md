# Audit: jobs between systems, and whether piracy pays, 2026-12-28

**Librarian type:** audit
**Status:** findings; the recommendations were built the same day (`plan-g61-piracy-and-lane-jobs.md`).

## Jobs between systems

- 26 of 194 jobs (13%) go to another system: 24 plain cargo, 2 smuggling. 17 of 54 places offer one.
- Each of the 12 lanes has one plain cargo job each way. A taken job comes back after 8 days.
- Pay per day of travel is level: about 280 cr between systems, 290 cr within one (middle values).
- No job goes further than one lane, and none of the more interesting kinds (rescue, boarding, storylets) crosses a lane.

## Piracy

It is the scanner plus the career "a letter of marque". By the numbers in `game/data/scanner.json`:

| | |
|---|---|
| Chance that a scan finds a ship and keeps it | 8% (12%, a third lost at once) |
| Ships worth robbing, at three scans a trip | one in 4.6 trips |
| Average prize | about 450 cr, or 600 cr with the letter |
| Most that a trip can bring on average, catching every ship | about 130 cr, less 45 cr for the scans |
| Cost of a two-day trip | about 200 cr in wages and fuel, before docking |

So it can't pay for itself however well it is played.

**Bot runs** (16 to 20 games a row, 120 days, Normal, after the spy, Command's letter taken):

| Player | Result |
|---|---|
| Piracy only | every game ended, middle day about 26 to 35; 0 to 0.1 ships robbed a game |
| Jobs, no scanning | 14,400 to 15,600 cr at day 120; 4 of 16 to 20 games ended |
| Jobs, one scan a trip, boarding fights off | 13,600 cr at day 120; 5 of 16 ended; 0.6 ships robbed a game |
| Scans finding ships 45% of the time, piracy only, prizes 70% bigger, fights off | still lost every game |

The bot hunts less well than a person and never lifts morale in a bar, so its losses are overstated. The table of chances above does not depend on the bot.

## Faults found

1. **No boarding party after a stalk.** When a stalked ship is caught (`Hunt.surface`), nobody is picked to go across by default. After a duel, the security officer and one other are (`Bar.muster`). A player who doesn't notice boards alone. In a test with more ships to rob, 12 of 16 captains died in fights; with the usual two along, none did.
2. **A promise not kept.** The letter says that destroying a ship earns 300 cr. That is paid only in a duel. Destroying a stalked ship pays nothing and lowers morale.
3. ~~The letter doesn't cover the warship.~~ **This was wrong, and is corrected here.** Robbing a stalked ship was never counted toward the warship at all: `Scanner.note_piracy` counted only `boarded` and `looted`, which boarding jobs give, not `prey_boarded`. So the real fault was the other way round: a pirate with no letter could rob one area for ever, which is what G50 was built to stop.

**Bot results above are too low.** The bot used here never dealt with crew troubles, so morale stayed at the bottom, the ship was neglected and it was lost. See `audit-balance-2026-12-28.md` for the repaired bot. The table of chances does not depend on the bot.

## Recommended, in this order

1. Fix the three faults.
2. **Prize orders** for the letter of marque: Command names a ship, a lane and some days, as bounty warrants do, paying about 1,200 to 1,800 cr. This makes the income steady, where a higher scan chance alone only makes it luckier.
3. With the letter, in the lands it covers, raise the chance of finding a ship from 12% to about 35%, and of losing it at once from 33% down to 15%. Leave it as it is for everyone else, so scanning stays a small extra.
4. Bigger prizes: freighters and tankers 6 to 10 crates, couriers 500 cr.
5. Ten to twelve more jobs between systems, some of them two lanes long and some of the more interesting kinds, paying about a fifth more a day than local work.
6. Then measure again with a pirate style in `game/tests/bot.gd`, aiming for the letter with some trade to come near the other careers.
