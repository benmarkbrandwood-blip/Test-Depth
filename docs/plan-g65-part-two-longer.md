# G65: Part 2 at half the length of the main game

**Librarian type:** plan
**CONTAINS SPOILERS.** Don't show it to playtest players.
**Status:** built 2026-12-28 (results at the end); started the same day at the operator's request ("I wanted part 2 to take 50% of the time of the first game at least"). Goes on from `plan-g64-part-two.md`, which still holds except where this one differs.

## How long it is now

| | Actions (median) | Hours at the operator's pace | Game days |
|---|---|---|---|
| Main game, four whole games by the story bot | 2,299 | 15.2 | 575 to 1,067 |
| Part 2 in 0.1.5, 47 finished bot games | about 270 | 2.7 | about 180 |

The pace is measured from the operator's own play log: seconds for each kind of action (30 on average). **Target: at least 1,150 actions and 7.6 hours, as the median of 20 bot games on Normal.** Part 2 isn't short of days. It's short of things to do in them, because peace took away hunters, duels and boarding, and nothing replaced them. So this adds things to do, close together, and not journeys.

## What is added

Nothing in the mystery changes: four incidents, eight suspects, two handlers, one supper. The proof depends on that. The new work goes **around** it, from what G57 planned and G64 left out.

1. **Putting it right** (G57 §5.6). When an incident is settled, the place is still broken. A strand of eight steps mends it, and finds the people who were hired to break it. The next incident opens when it's done.
2. **Eleven orders** (G57 §5.5, §6). The blackmailer's hatbox has a list in its lid: eleven people have ordered the thing that puts out lamps. Before the yard is shut, nobody must be left waiting for one. This comes between the supper and Hulk.

**Ways to play a step** (a strand never has two alike in a row):

| Kind | What the player does |
|---|---|
| talk | Ask somebody five or six questions, then say which answer can't be true. What they've said is enough to tell. A wrong guess costs a day |
| lock | The ship opens a lock with the Captain: four lamps out of six, in order. It says how many are right, and how many are right but in the wrong place. Every fifth wrong try costs a day. The ship can be asked for one lamp |
| shadow | Lie close to a ship and listen, on the subspace scope (tracking's game) |
| under | Silent running past people who listen |
| fight | The blade fight. There's always another way |
| bring | Carry goods there |
| choose | A decision, with days, money or feelings in it |

## Rules

- G57 §9 still holds: no timers, nothing lost, always a way that needs no fighting and no money.
- Each step pays a little, so that the work supports the ship.
- State: `game.matters.after.work`, a new key. A save from 0.1.5 has none, and goes on exactly as it was: what it has settled stays mended, and if both handlers are known it goes straight to Hulk.
- `game/core/work.gd` (rules), `game/data/work.json` (words). A game that hasn't carried on is not touched.

## Pictures and clips

Every Part 2 picture gets a clip made by the video model beside its slow zoom, half and half: the first showing is the model's for half the pictures and the zoom for the other half, and after that they take turns.

## Done means

Target met on the 20-game median; no worse than 0.1.5 on each setting (20, 18 and 9 of 20 finished); 0.1.5 saves load and finish; the four recorded main games replay the same; all tests pass.

## Results (2026-12-28, 20 bot games on each setting)

| | Finished | Actions (median) | Hours | Game days |
|---|---|---|---|---|
| Easy | 20 of 20 | 812 | 7.8 | 421 |
| Normal | 19 of 20 | 819 | 7.9 | 423 |
| Hard | 11 of 20 | 934 | 8.5 | 468 |

**The time target is met (52% of the main game). The action target (1,150) is not:** Part 2 has about 36% as many actions, but they're slower ones, because more of them are travel, talks and scenes and fewer are quick orders in a dive. The new kinds of action have no timings from the operator's log yet, so they're counted at the average of 30 seconds; reading about 14,000 more words comes on top of what that allows for. A person playing will tell us better.

What was built: `mend0` to `mend3` (Haven 12 steps, Farside 9, Antiphon 9, the lanes 8), `orders` (17) and `yard` (5) and `shift` (1), which were not in the first plan: the people at Nowhere, met once the gap is passed, and told the truth once the thing is dealt with. The first version of one strand paid 500 cr a step, and only 12 of 20 games finished on Normal, mostly ruined by debt. Now the first two strands pay 1,500 a step and the others 1,000, and the hired hunters come at 6% a day, not 12%, over twice as many days.
