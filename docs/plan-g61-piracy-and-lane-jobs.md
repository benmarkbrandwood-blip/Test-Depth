# Plan G61: piracy that pays, jobs between systems, and jobs that vary

**Librarian type:** plan
*2026-12-28. Asked for by the operator after `audit-piracy-2026-12-28.md`.*

## 1. Faults put right

- **Boarding party:** catching a stalked ship now picks the usual two to go across (`Hunt.surface` calls `Bar.muster`), as a duel does. The Captain can still change them.
- **The 300 cr for destroying a ship** under the letter is now paid for a stalked ship too. Morale still falls: there were people aboard.
- **The warship:** robbing a stalked ship with no letter to cover it now counts toward the area warship (`prey_boarded` with `deed`). A lawful prize, a raider or a call for help doesn't count.

## 2. Prize orders (`core/orders.gd`, `data/orders.json`)

- With the letter of marque, two orders are offered at any dock: a named ship, the stretch it travels, about three weeks, and 1,200 to 1,800 cr on top of the prize. One at a time, four days between orders, 45 days before the same ship again. Which two changes with the game and every six days.
- On that stretch each scan finds the ship 60 times in 100. If it slips away it can be tried again. Destroying it closes the order with only the 300 cr.
- Kept in `game.matters` (`order`, `orders_done`) and on the voyage (`contact_named`, `named`): no new save version.
- Shown on the Dock and Jobs pages, on the Map, and in the Signals Room when the ship is on the right stretch.

## 3. The letter in the lands it covers (`scanner.json`, `marque`)

A scan finds a ship 35 times in 100 (12 for everyone else), and loses it at once 15 times in 100 (33). Freighters and tankers give 6 to 10 crates, couriers 500 cr, and others a third more than usual.

## 4. Jobs between systems

Twelve more (j219 to j230), going two to four legs: nine with a choice on arrival, three plain. They pay about 330 cr a day of travel, about a fifth more than local work. `j176` (Kilnholm to Slipway) allowed exactly the days the trip takes; it now allows two more.

## 5. Jobs that vary (`rules.json` `job_turns`, `Jobs.turn_of`)

A job is sometimes in a hurry, in no hurry, harder, easier or better paid than usual, and says so. It depends on the game, the job and the week, so another game is different. Harder and hurried turn up more on Hard, easier and unhurried more on Easy. The days and the difficulty are fixed when the job is taken, so an older save keeps its terms. The dice stream isn't touched.

## 6. Tests

`test_prize_orders`, `test_turns`, `test_lane_jobs`. The other tests switch `job_turns` off so that the listed numbers can be checked.
