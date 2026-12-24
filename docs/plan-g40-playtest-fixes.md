# G40: fixes from the operator's play-through, 2026-12-24

**Librarian type:** plan
**Status:** built 2026-12-24 in two parts (below).

## First batch (built)
- **Signals tab.** The long-range scanner has its own tab, shown only while the ship is under way (`Pages.signals_on`). The Dock page keeps one line pointing to it.
- **Console hint.** The line now reads "You may ask me about the powers, places and people we have met, and what we have found: ...", and leaves out the Demons, parasites and Resets (`"hinted": false` in `data/lore.json`; asking about them still works).
- **Silent running arrival.** A silent leg shows a flashing red notice on every page saying the ship is hidden until it arrives, and to use "Wait until arrival"; the Dock page says the same instead of "not possible". The subspace banner (UNDER) now flashes red too.
- **Dispenser and bar mending.** The crew's repair advice adds, for the scanner, array and dispenser, that a mechanic in a bar will often do it for less.
- **After the spy.** The "lanes are open" card says the Captain now manages the ship and crew while investigating for Command.
- **Freelance.** Command's offer gains a seventh choice: no money, no loan, nothing owed. A pod bought later still opens any line of work (`Career.KINDS` "freelance").
- **Night out in the bar.** The existing night on the town (`treat`) is also a chip on the Bar page.
- **Raiders.** The first run into the Scatter or Ashfall always meets a raider (recorded in `matters.runs`, no save change); after that 30% (was 18%). A ship the raiders know (kidnapping or killing for hire as a career, Syndicates notoriety 2, or notoriety 3 with any faction) meets one 4% of the time.

## Second part (built): pirate hunts, a piracy career, shift reports
- **Pirate-hunt jobs** (`"hunt": "raider"` in `data/jobs.json`, type "hunt", j177 to j181): a short job inside the Scatter or Ashfall (j179 is told only in a bar). While one is in hand and not done, `Scanner.hunting` is true: a raider ambush is 60% on every fringe leg whoever you are (`hunt_percent`), and raiders weigh 120 on the scanner (`hunt_weight`). Boarding a raider (`Scanner.prize`) marks the job `got` and says so; delivering the job then pays it, on top of the raider's own bounty. Arriving with no raider boarded closes the job with nothing paid (event `hunt_empty`).
- **Piracy career** (`Career.KINDS` "piracy"): Command's list gains it, with 3000 cr at Easy or an advance of 2500 cr at the other settings. While it is the career, prizes from boarded ships are worth a third more (`piracy_percent` 133), and raiders let the ship pass (it counts as known to them). Robbing merchants is still a deed against the lane's owner.
- **Shift reports** (`core/shifts.gd`, `data/shifts.json`): the Crew tab opens with the report of whoever has the watch now (it changes every watch, chosen by seed and watch). It lists broken equipment and any omen, a hint of a crew trouble not yet reported (45% on a given day, a pure function of seed and day), the mood, and a thin strongbox. It only reads; nothing is stored.
- Tests: `test_hunts_and_reports`.

## Still not built
A raider that boards the ship; crew bringing troubles unprompted; bar pictures by place.

## Third part (built 2026-12-24, from the review): see `review-2026-12-24.md` and `todo-review-2026-12-24.md`
- **Rooms to sit in** (`Bar.venue`, `data/bar.json` "venues", "venue_of"): every place has one. Bars stay where they were; monasteries have a **garden**, research stations a **watch room** with a great window, every other place a **cafe**. They share the bar's mechanics (rounds or gifts for rumours, jobs told only there, hiring, tracking and warrants, mending) with their own words, pictures and four extra leads each. The tab is still the Bar tab in the same place; only its label changes.
- **Letter of marque** replaces the piracy career (`Scanner.lawful`). **Night out brawl** (`Bar.trouble`). **Raiders**: first run 85%, boarding 90% less 8 a fight survived.
- Liaison reminders, mood lines and crew remarks widened and picked by hash.
