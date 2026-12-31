# G84: Hollow, out on the ice

**Librarian type:** plan (spoilers for chapter 5)
**Status:** built 2026-12-31, for the next version.

The operator: "i went to scree and listened, nothing happened except the ship said something noticed we listened. what's that about? If the player goes here after the parasite, surely something else should happen?" The talk had begun, but low down on the Dock page, after a card that read like an ending. Agreed: "full screen scene, keep the questions, captain goes alone with the ship in their ear."

- **A scene of its own** (`game/ui/hollow_page.gd`): the walk over the ice, then somebody who has been waiting, then the six questions, one to a screen. The words are in `game/data/moons.json` ("walk").
- **It follows from the parasite.** Hollow heard the hour that the person had, says so by name, and says there is a way to make every parasite let go. Each answer is tied back to that ("so" in each lesson).
- **Scree has a station with a bar**, so the relay is now an hour's walk away from it. The Captain goes alone.
- The Captain can walk back to the ship at any time; the Dock then has *Go back to Hollow*. A save from the middle of the talk opens the same way.
- Two pictures with slow camera moves: `events/hollow-walk`, `events/hollow-relay`.
- The rules of the talk (`game/core/moons.gd`) are untouched, so saves and old histories play on as before.
