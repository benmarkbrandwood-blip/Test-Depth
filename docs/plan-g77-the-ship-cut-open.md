# G77: the ship cut open

**Librarian type:** plan
**Status:** built 2026-12-30. From the operator: the Ship map should show what has been bought, with cut-outs of the ordinary and the improved versions, and be a real picture with the rooms in it.

## What it shows
- The ship from the side, cut open, with the game's own nine room pictures in it. Room names, "door sensor" and "logs who" are as before.
- The ten parts at their places on the ship. Each is drawn twice: as the ship was built, and the better one (`rules.upgrades`). One that was bought is edged in gold.
- The two bays in the belly: a pod, a pod being fitted, empty, or not opened yet.
- Below, a card for each part, "as built" or "bought". Picking a part, on the ship or its card, says what it does, or what could replace it, the price and the yards that do it.

## How it is made
- `tools/pictures/deck_plan.py`: one drawn side view (`images/ship/deck-hull.webp`). The bow is squeezed and the rows of the opening are stretched, so that the rooms are large enough to read; the room pictures are laid in at the places given by `PLACES` in `game/ui/deck_view.gd`. After moving a room, run it, then `to_game.py`.
- Parts are drawn on a plain green ground with the same seed for both versions (`images/parts/`), and keyed out by the same script. Shiny metal reflects the green: only green that reaches the edge of the picture is taken away.
- A new part needs a line in `PARTS` in `deck_view.gd` and its two pictures; a test checks both.

## Longer, the same day
The first version was about twice as long as it was high, and the operator found it much shorter and fatter than the real ship. On this tab the messages now go under the ship ("Latest") instead of in the right-hand column, and the ship has the whole width: nearly four times as long as high (the real one is about five). The page says it is not to scale.

## Rejected
- The true shape: the rooms would be too low for their names and the parts in them.
- Using the model's own compartments: their number and shape can't be steered.
- Only small cut-outs in the rooms: at that size the two versions can't be told apart, hence the cards.
