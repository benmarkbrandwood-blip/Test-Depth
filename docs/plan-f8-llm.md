# F8: typed orders

**Librarian type:** plan
**Status:** done, 2026-12-14.

## Goal
The Captain types an order; the local model says which kind it is; code does the rest.

## How it works
- The model (`qwen3:4b-instruct`) is sent the typed line and a fixed list of order words. It answers with one word. Nothing else it says is used or shown.
- Code finds the person, room, port, good, number and watch in the typed line. A crew member or room being looked at fills a gap. Anything still open is offered as buttons: code never picks.
- Nothing happens until the order's button is pressed (Enter presses it when there is only one). An accusation must be clicked.
- A reply that arrives after the game has moved on is thrown away.
- Saves and replays hold only the actions taken, never the words. No save version change.
- No model, or a slow one: the game says so and the buttons still do everything.
- The prompt never includes anything from the spy case.

## Not built: rewording
The model could reword narration. A check on names, numbers and "not" cannot catch an added detail ("Under way to Kilnholm, with a storm ahead"), so it cannot keep the rule that no invented fact reaches the screen. Open for the operator.

## Done when
1. A table of typed lines gives the expected actions (no model needed).
2. Random lines and random replies never change the game.
3. Late replies are dropped; an accusation needs a click; typed play replays the same.
4. All tests pass with no model running.
5. Live: 200 typed lines, with hit rate and time; game and model together on the 8 GB card.

## Result (2026-12-14)
All five met.

| Measure | Result |
|---|---|
| The model picks the right order word (live) | 183 of 202 (ship 162 of 181, under a hunter 21 of 21) |
| Targets found by code, given the right word | read by eye over the same 202: people, ports, rooms, goods and numbers matched; one extra button ("we'll part with the medicine" also offers Parts) |
| Time limit per order | 5 s (planned 1.5: a cold first order passed it, and nothing waits on the reply) |
| Lines that offered a wrong button (the rest of the misses offered nothing) | 17 |
| Time per order, warm, no screen | median 256 ms, 95th 456, worst 614 |
| First order of a game, screen drawn on the NVIDIA card, 12 s after starting | 0.45 to 0.6 s, later ones about 0.23 s (three runs) |
| First order typed 2 s after starting (practice still running) | 0.8 to 2.8 s, none timed out; practice stops once a real order waits |
| Model text shown to the player | none, by construction |
| Card memory, game and model together | 3,061 MiB of 8,188 |

**Prompt.** A bare list of words got 146 of 187: the model answered in its own words ("sail"). One worked example per word and the list repeated before the order got 168. Those 187 lines were used for tuning; the 202 above were written afterwards.

**Warm-up (operator's suggestion, 2026-12-14).** Without it the first orders took 3 to 8 s. Three practice orders are sent unseen when a game starts or loads, and again when the model may have been unloaded.

**Seen on this machine:** FX Dashboard uses its own 5 GB model. The two do not fit together on 8 GB, so each swap costs 5 to 7 s and an order can time out.

**Choices to confirm:** every typed order waits for a press (Enter will do, except for an accusation); narration is not reworded.
