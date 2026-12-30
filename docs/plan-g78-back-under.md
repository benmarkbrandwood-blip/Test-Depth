# G78: going back under after dealing with a hunter

**Status:** built 2026-12-30, after 0.1.8 (not in its packs).

Operator, 2026-12-30: "When a hunter comes and the player doesn't stay under, but comes to the surface to fight the hunter, can we have an option to go back under before arriving at the destination?"

**Before:** turning on a hunter, or being found by one, ended the silent run (`voyage.dark` erased) for the rest of the leg, even if the hunter was beaten halfway there. A raid, a blockade run or a black market was lost with it.

**Now** (`core/jobs.gd` `can_go_under`, `go_under`; action `go_under`):
- **Offered** once the hunter is dealt with, whether it was destroyed, boarded, left or got away, and only if there is still a reason to arrive unseen (`dark_reason`). It works on a leg begun openly too, if there is such a reason.
- **Not offered** after losing or declining the duel: the ship has been thrown off course.
- **Price:** half a day (`rules.json` `go_under.watches`), with its wages and fuel, and 2 chances in 6 (`another_in_6`) of another hunter halfway along what is left. So coming up to fight is still a real choice, and not a free way past a hunter.
- **Where:** a line and a button above "Continue the journey" (Dock, Ship, Helm and any page that says the ship is travelling), and typed ("take us back under").
- The save format is unchanged: one more key in the journey (`surfaced`). A game saved after the hunt in an older version is not offered it on that leg.
