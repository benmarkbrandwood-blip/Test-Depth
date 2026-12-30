# G73: what is wrong aboard is on the Ship page

Operator, 2026-12-30: "when the ship drops out during a journey, the option to fix it is in the dock tab. Players won't look at it there. Maybe we should copy in-ship problems to the ship screen tab, along with ship problems like the mess unit or water recycler, so crew can find it while travelling. we can add a note in the dock tab to look at the ship screen for faults or problems while in transit."

- **Ship page, at the top:** what has stopped the ship on its way, with its picture and both choices; everything broken or patched, with its picture and the button to patch it; and Continue the journey. It used to send the player to the Dock page.
- **The Ship page opens by itself** when the ship drops out of warp, and its tab has a star while anything is broken or unanswered.
- **Dock page:** still has the stop and its choices. On a journey, a red line names what is broken, with a button to the Ship page.
- **Rule changed:** the crew can patch a fault on a journey, at the same price and chance as when docked. Before, they could only do it docked, so a button on the way would have been no use. Proper repairs still need a yard, or a mechanic in a bar.

## A ship held in a yard isn't travelling (2026-12-30)

Operator: "i'm in kinholm, the lab is being fitted but the market says You can't do that until you've docked ... You're still travelling". Days spent held in port are stored as a journey to the same place, so any page that asks only `voyage.is_empty()` takes them for travel. The Market, Shipyard, Money, Jobs and other pages now say that the yard is still working on the ship, and until when, with "Wait it out" (`Plot.held`); the console knows it too. A test looks at every tab.
