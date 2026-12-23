# G37: the last call to name the spy, choosing a lender, and how much evidence the case gives

**Librarian type:** plan
**Status:** built 2026-12-24, from the operator's playthrough.

## 1. The last call (`core/verdict.gd`)
When the deadline passes, the Captain is in port and the spy has not been named, the story no longer ends at once. The verdict reads `asked` and the Dock page shows THE TIME IS UP: every crew member aboard with what the notes hold against them, and a button to name each (no strong case needed), or to name no one. Naming a right person removes the spy as usual (chapter closes); a wrong name costs a wrong charge, then the spy goes and the story ends as before; naming no one ends it. At sea the question waits for the next port. No save change: the state is the existing `verdict` string (`asked`, then `told`).

## 2. Choosing a lender (`core/money.gd`)
In port, a cost the purse cannot meet no longer borrows by itself. Cash stays below zero and only covering it is legal: borrow from the bank (offered only if it would lend; the page says why when it will not) or from a shark not yet used this visit, sell cargo, or sell a pod back at a yard. Under way, at a station, in a scene or when nothing on the list is possible, the first lender covers it as before, and so does the end of the story. `Money.ask` turns the question off (tests). The page shows what each loan gives and what is owed by when.

## 3. How much evidence the case gives (`tests/evidence_sim.gd`)
A design check, run by hand. With unlimited looks every case (all four spies) reaches the top level against the spy alone. With the daily limit and a systematic Captain who does not know who the spy is, the right accusation opened between day 15 and 18 for every spy, equally (Okoye no worse than the others), and an innocent never stood level first. That left two days to spare at the normal deadline (day 20) and none on Hard (day 16). So the daily looks go from 5 to 6; the same simulation then shows the right accusation open by day 15 at the latest (mean 13 to 14), five days to spare at the normal deadline and one on Hard.

## Not done
Choosing among sharks "in the system" only: sharks are global in the data, so all are listed. A shipyard sale of stock beyond cargo is not separate from pods.
