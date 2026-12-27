# To-do: harder endings, warp bombs, debts and fights (operator, 2026-12-27)

Source: the operator's message of 2026-12-27 after the bot audit (`docs/audit-bots-2026-12-27.md`). Every item below is
the operator's wording turned into a step. The plan for the build is `docs/plan-g51-peril.md`. Tick a box only when
the step is built, tested and committed.

Resuming from a saved game stays possible, so none of this is permanent loss.

## Housekeeping
- [x] Stability AI registration: the operator did it; date recorded in `music/LICENSES.md` and `docs/final_todo.md`.
- [x] Clips: the seven release clips and the warship clip were already rendered and mapped in `game/data/videos.json`. No rerun needed.

## A. Lost in warp (neglect)
- [x] A1. A neglect count: grows when the ship is left broken or morale is low, falls when it is mended and the crew are well.
- [x] A2. Ending "vanished": leaving on a warp trip with gross neglect, the ship never comes out. Nobody knows whether the crew stopped existing or are in warp for ever. Picture, clip, notice.
- [x] A3. Ending "trapped": the ship comes out beside a random star with the drive broken, held in its gravity well. Picture, clip, notice.
- [x] A4. Chance rises with the neglect count and with low morale; none before the spy case is closed.

## B. Attacking in a poorly kept ship
- [x] B1. Hunting or fighting a hunter in a neglected ship can end as A2 or A3.
- [x] B2. A hunter that wins the jump duel can come out in front of the ship: "swallowed by space" ending (picture, clip, notice).

## C. Warp bombs
- [x] C1. Hunters and warships drop warp bombs on a ship running silent, trying to close its open subspace hole. Sporadic at first, routine by the end of the game (rises by story stage).
- [x] C2. Explained the first time it happens (after the Waking).
- [x] C3. Maintenance and morale change how badly a bomb hurts.
- [x] C4. Some hunters wait about (hunts up to twice as long) so a ship that cannot vent heat in time is forced up into a duel.

## D. Brawl injuries
- [x] D1. Crew badly hurt or beaten in a brawl, and another brawl within a few days: the crew tire early, the Captain is surrounded and dies. The game ends.

## E. Debts and the bank
- [x] E1. Bank reclaiming the ship: the Captain is then killed in a random fight with no crew, straight after. The game ends.
- [x] E2. Shark debts of 20,000 cr or more: the shark demands payment, then "oh well, shame. I'll have your ship then. I hear it's special." Then either assassins waylay the Captain (cannot win or flee) or the ship is tracked, knocked out of subspace, boarded and everyone killed.
- [x] E3. Sharks can be paid anywhere after the first late meeting; they come to collect and give several warnings when the Captain cannot pay.

## F. Wealth
- [x] F1. A rich player is found and robbed more often; if it keeps happening the Captain dies of the injuries in the cabin or the medical pod.

## G. Fights take time
- [x] G1. A fight takes a shift or two, so time passes (wages, deadlines, wounds).

## H. Afterwards
- [x] H1. Pictures (about five) and clips for the new endings, mapped in the game.
- [x] H2. Tests for each new rule; full logic and screen tests green.
- [x] H3. A bot that tries two careers (for example kidnapping then bounty work, or trading then botany).
- [ ] H4. Re-run the bots and update `docs/audit-bots-2026-12-27.md` (or a new audit).
