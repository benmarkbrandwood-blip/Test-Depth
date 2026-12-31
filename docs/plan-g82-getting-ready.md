# G82: getting ready for a fight

**Librarian type:** plan
**Status:** built 2026-12-31, for the next version.

The operator: "the 'Go in after governor Orrey by night' button needs a preparation stage to select the number of crew ... let's formalise it with a preparation screen when the player initiates a crew / in person battle."

The fault behind it: the choice of who goes could be made only in the bar or alongside a ship, and taking a leader threw it away (`Bar.muster`), so it was always the Captain, the security officer and one other.

- **Get ready** (`game/ui/ready_page.gd`) opens before every fight the Captain starts: taking a leader, a warrant, boarding a ship whose drive is out, the first step of a boarding job, and Part 2's fights. It says how many will be waiting (and whether a fight is certain), shows each person with their face, skill, way of fighting and what they can take today, and says in words how the two sides stand. *Go in with ...* starts it; *Not yet* goes back, and no time has passed.
- Fights that come to the ship (a raid, lenders, an ambush in a bar) have no such page.
- **More people, more guards** (operator): up to four can go after a leader, and each one past two brings out one more guard (`quiet_party`, `Passenger.guards_for`), eight at most.
- **In the rules** (`game/core/ready.gd`): the move itself says who goes, `{"type": "take_host", "way": "night", "with": ["okoye", "kovac"]}`. Without `with`, everything is as it was, so older histories and the bots play on.
- The names to press beside the duel and on the boarding page are gone; the ones in the bar are for company at the bar.

Checked by `test_ready`, and `get_ready` in `tests/ui.gd`.
