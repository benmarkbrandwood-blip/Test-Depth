# G71: blockades told plainly, and routes that last (2026-12-30)

From the operator's saves: Cairn was under blockade, and the Map only said "You can't get to Anvil from here." "It needs to say in the game why, and prompt a silent run", "maybe show a blockade on the map", "red writing would help". Also: "having to select many shorter journeys".

## Built

- **A silent ship gets through a blockade.** A blockade by war state (`data/states.json`) used to shut a system's lanes to everyone. Now only a ship running silent can use them, in or out, as with Haldmark's warships from the Waking on (`World.sealed`, `World.picketed`). A plain course is still refused. The navigator says why the ship has gone under (`blockade_slipped`).
- **The Map says why**, in red: who holds the lane, about how long for, and that the Captain can wait or run silent. Before the spy is found it says the lanes are closed until then.
- **One button to a far place**: "Go to Haven, on the way to Anvil", or "Run silent to Kettle, on the way to Anvil". The ship goes on from each stop by itself and goes under by itself where it must.
- **A route isn't lost when something needs the Captain.** It waits, and Carry on (Dock page) finishes it. If the ship has been taken elsewhere, the way is found again. Loading or starting a game clears it.
- **On the maps**: a blockaded lane is red and says so; on the lane chart a blockaded system has a red ring and the word.

The save format is unchanged. The route is still not saved: pick the place again after loading.

## Work for blockade runners

Operator: "there should be special jobs for blockaded systems in the game". Twenty-four jobs in `data/jobs.json` marked `"blockade": true` (j231 to j254): for each lane, one going in (food, medicine, papers) and one coming out (people, letters, the harvest). They are offered only while a blockade is across that lane, the story's one included, and are always on the board then. They pay about 450 cr a day of lane going in and 400 coming out, against about 280 for plain cargo, because the ship has to run silent. Plain cargo isn't offered across a blockade any more, as was already so for Haldmark's. The red news line on the Map says where the work is.

## What can find the ship on the way

Operator: "the risk of a ship duel or warship finding the player ship when it's under; then warp bombs etc". On a leg across a blockade (`voyage.blockade`) a hunter always comes, as on any silent run, and 35 times in 100 it is one of the blockade's own warships: quicker to find the ship, better in the duel, and shielded. Warp bombs come only once the story has them, after the Waking, and at its usual rate (operator: "only when the warp bombs are already in the story. dont do it sooner"). Before that, a blockade warship always waits the ship out, because without bombs a ship that only keeps quiet is never found. If the ship is found, the jump duel follows. The Map says so before the Captain sets out, and doesn't mention bombs early.

Tried and dropped: more bombs across a blockade than elsewhere. With a waiting warship, a careful captain was found nine times in ten, on lanes the story makes the Captain cross.

## Pictures

A warp bomb is shown when it falls (operator's idea: a circular disc of white): `events/warp-bomb` for a hunter, `events/warp-bombs` for a warship letting go of several, each with a five-second clip that ends on the picture. Made by `tools/video/warp_bombs.py` from the game's own ship pictures, with no picture model, so the ships keep their design. A first try with a rim and a groove on the disc looked like a dinner plate. A blockade's warship is shown as the big warship, not the small patrol ship.

## Clearing a message about the story

Operator: "we also need to add a clear message button for when the player gets a message prompting them to continue with the storyline eg from brandt or choir". The message buoy (Dock and bar) and Brandt's reminder on the Dock have "Clear this message". It takes no time, is kept in the save (`matters.put_away`), and nobody asks again for twelve days (`comms.json`, overdue_days). Nothing about the story itself changes, and the file on the Jobs page and the marks on the Map stay.
