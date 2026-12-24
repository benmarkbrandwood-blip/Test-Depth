# G40: fixes from the operator's play-through, 2026-12-24

**Librarian type:** plan
**Status:** first batch built 2026-12-24 (below); the pirate hunts, piracy career and shift reports follow in the second part.

## First batch (built)
- **Signals tab.** The long-range scanner has its own tab, shown only while the ship is under way (`Pages.signals_on`). The Dock page keeps one line pointing to it.
- **Console hint.** The line now reads "You may ask me about the powers, places and people we have met, and what we have found: ...", and leaves out the Demons, parasites and Resets (`"hinted": false` in `data/lore.json`; asking about them still works).
- **Silent running arrival.** A silent leg shows a flashing red notice on every page saying the ship is hidden until it arrives, and to use "Wait until arrival"; the Dock page says the same instead of "not possible". The subspace banner (UNDER) now flashes red too.
- **Dispenser and bar mending.** The crew's repair advice adds, for the scanner, array and dispenser, that a mechanic in a bar will often do it for less.
- **After the spy.** The "lanes are open" card says the Captain now manages the ship and crew while investigating for Command.
- **Freelance.** Command's offer gains a seventh choice: no money, no loan, nothing owed. A pod bought later still opens any line of work (`Career.KINDS` "freelance").
- **Night out in the bar.** The existing night on the town (`treat`) is also a chip on the Bar page.
- **Raiders.** The first run into the Scatter or Ashfall always meets a raider (recorded in `matters.runs`, no save change); after that 30% (was 18%). A ship the raiders know (kidnapping or killing for hire as a career, Syndicates notoriety 2, or notoriety 3 with any faction) meets one 4% of the time.
