# G64: Part 2, the new world

**Librarian type:** plan
**CONTAINS SPOILERS** for the end of the game and for how Part 2's mystery is built. Don't show it to playtest players.
**Status:** see "As built" at the end. Started 2026-12-28 at the operator's request.

This puts the first steps of `plan-g57-the-reopening.md` into work. G57 is still the picture of the whole of Part 2. Where the two differ, this one wins. G57's rules of the build (§9) all stand: no timers, nothing lost, the current game unchanged.

## What the operator agreed (2026-12-28)

1. Rework the mystery on paper and prove it by test.
2. Build the "carry on?" page, the peace, and a "Start Part 2" choice on the start page.
3. Build one incident from beginning to end. (Widened the same evening to the whole of Part 2: see below.)
4. The threat behind the plot is **shield-breaking weapons**. A ship that can hide may appear once, in the finale. Mind control is dropped.

## The mystery (replaces G57 §5.3's truth table)

G57's Money clue named the suspect and showed their guilt, so nothing was left to work out.

**Eight suspects**: the chapter 2 leaders, now free, and five new faces, less one. The leader the player took in chapter 4 is never a suspect. If nobody was taken, one of the nine is left out by the seed.

**Four facts about each, open to everyone from the start:**

| Fact | One way | The other |
|---|---|---|
| `yard`: where their ships are painted | Kilnholm | Slipway |
| `bank`: who keeps their money | Quillon Bank | the Brokers' Bench |
| `orders`: how they send orders | by hand | by drone |
| `lanes`: where their ships run | the inner lanes | the outer lanes |

**The rule that makes it work:** the eight sets of answers are the eight with an even number of "the other" in them. Any two suspects then differ in at least two facts. So one clue leaves four people, two clues leave two, and **any three leave exactly one**. The fourth is there to make sure, and no single clue can be missed so badly that the case can't be solved.

The seed deals the eight sets among the suspects, so a second game is a new puzzle.

**The roles**, from the seed: two *willing* (paid to do it), two *squeezed* (blackmailed into it), four clean. Each guilty suspect is behind one incident. The Money clue gives the bank and a **direction**: money going out to them means willing, money coming from them means squeezed. It never gives a name.

**The two handlers** (the one who pays, the one who squeezes) are two of four people from the Mending Fund, who help the player gather the clues. Each has three small habits, dealt by the same rule: any two habits point to exactly one person. A guilty suspect, once named, remembers one habit of the handler they dealt with. Two confessions of the same sort therefore name that handler.

**In code:** `game/core/mystery.gd`, no game state and no dice: `make(data, seed, taken)` gives the truth, `fits(...)` says who is still possible from what the player knows, and nothing else. The case is kept in the save, so a later change to how cases are made doesn't alter one in progress.

## The first incident

A relief ship, the *Small Mercies*, is found drifting outside Haven with a dead drive. The ship that did it was painted Haldmark grey, and Haldmark says it wasn't theirs.

| Clue | Where | How |
|---|---|---|
| `yard` | Haven, first | Look after the crew first (a day; it's remembered), or go straight over the hull. Both find the paint |
| `orders` | A bar at Rafe | The raider's cook. Sit with them (a day), pay, or, if you looked after the crew, just say so |
| `bank` and direction | Saltmere | Pick the right payment out of a ledger by reasoning. A wrong line costs a day and is crossed out |
| `lanes` | Sanctum | Come in by silent running and watch at once, or come in openly and wait four days |

**Naming someone** is done face to face, at their own place, once the ledger is read and two clues are known. With two clues it's an even bet between two people, and that's the player's risk to take. A wrong name costs standing with that person's side and a step of morale, and the case stays open.

**Then a choice.** Squeezed: keep their secret, or tell Command. Willing: hand them to Command, or make them put it right at Haven. Either way Haven is mended, the Fund pays, and one habit is written down.

## Joining on

- State: `game.matters.after`. No save version change. A game that hasn't carried on has no such key and no new action in its list of actions.
- The question comes after the win scene, and stays on the Dock page until it's answered yes. Peace comes that day if it hasn't already. War states end.
- The war's hunters, warships and warp bombs stop. Raiders stay. A chosen silent run still has someone overhead.
- **Start Part 2** makes a ready captain in code (`game/core/part_two.gd`), marks the save (`matters.part2`), and the replay tool rebuilds from the same place.

## The whole of Part 2 (added 2026-12-28)

The operator then lifted the wait for player feedback ("let's build part 2 tonight"), and left the choice of a separate game or one on top of this one to Claude. **It's built on top**: it needs the captain, crew, money and chapter 4's choice of the current game, and "Start Part 2" serves anyone who wants to go straight there.

- **Four incidents**, one after the other, each opening when the one before is settled: the *Small Mercies* (Haven), the fire at Farside, the empty archive (Antiphon), the *Long Weekend* (Beacon). Each has four scenes, one for each fact, and its own money puzzle (a ledger, insurance policies, a cipher, a set of accounts). One line of five fits all the rules, and each of the others breaks exactly one.
- **The supper at Haven**: the payer and the squeezer are named from the habits that the four guilty people described. A wrong name can be put right.
- **The end, past Hulk**: a hiding ship, the yard called Nowhere, the thing that puts out shields, and the payer. The way in can be stealth, waiting, a fight, or help from those whose secrets were kept. Play goes on after the closing card. The yard isn't a place on the map: it's reached from Hulk.
- **Working for**: Command (more money, an awkward report) or oneself (better standing).
- **The Moons' five small favours**, wanted at any time, and never needed.
- **Peacetime news** at the ports (retooling, festivals, reunions) and, from the second incident, **hired hunters** (12 in 100 trips).
- **The Captain's diary** has 21 entries of its own for Part 2.

## As built

| Part | Where |
|---|---|
| The truth, the puzzles | `game/core/mystery.gd` |
| Everything the player can do | `game/core/after.gd` (actions `carry_on`, `after_*`; state `game.matters.after`) |
| The words | `game/data/after.json` |
| A captain made ready | `game/core/part_two.gd` |
| Screens and wording | `game/ui/after_pages.gd`, `game/ui/after_words.gd` (the New World tab, cards, the Dock page) |
| Pictures | `images/after/`, `images/people/after/` |
| Tests | `test_mystery`, `test_after`, `test_after_story`, `test_after_lanes`, `test_part_two`, and `part_two_screens` in `tests/ui.gd` |
| A bot that plays it all | `game/tests/after_bot.gd` |

**Money.** An incident costs about 4,000 cr in travel, wages and repairs. With 3,000 cr for each, the bot went broke in most games. The Fund now puts in 3,000 cr at the start and 500 cr for each fact found, and pays 4,000 cr for each incident.

**Measured** (the bot, no reloading, 20 games each, before the opening 3,000 cr was split out for a ready-made captain, who has the same total): finished on Easy 20, Normal 18, Hard 6, in about 140 to 220 days of the game. Three of four real finished games also reached the end; the fourth began 4,260 cr in debt and was lost to its lenders. Losing the ship to debt or neglect works as it does in the rest of the game; nothing in Part 2 itself can be failed for good. A fight in Part 2 is as dangerous as any other, but there is always another way in, and losing one while the crew are worn out is not fatal by itself.

**The current game is unchanged:** four whole games recorded on 0.1.4 replay with no action refused and the same offers at every step.

## Left out

The amnesty chain, a separate kind of hacking job, a stability board, and a fourteenth system on the map. The moving pictures are slow zooms on the stills, not model-made film. Each can be added without touching the rest.
