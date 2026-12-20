# G24: bounty hunting and the Writ Hall

**Librarian type:** plan
**Status:** accepted by the operator 2026-12-20; B1 built (`core/bounty.gd`, `data/bounty.json`, save version 28), B2 and B3 not yet. Follows `guide-careers.md`.

## The career

Hear of a warrant, find the person, take them alive, deliver them before the date. The **Writ Hall** is a guild that helps but is never required.

| | Petty | Serious | Dangerous |
|---|---|---|---|
| Pay (first guess) | 1,000 | 2,500 | 6,000 |
| Holding them | bunk room, may get loose, morale cost | brig | brig |
| With them | 1 or 2 | 3 | 4 or more |

A brig costs 700 cr and takes the ship's **one pod bay**, so it is a brig or a laboratory; the yard can swap them.

## Steps

**B1 Ashore.** Petty warrants talked about in bars. Clues at two or three places; the target moves if you are slow. Confront: the brawl, with a chosen party. Deliver to the issuer.

**B2 The chase.** A target can run: follow in subspace, jump behind to disable the drive, board (the duel and deck maps already built).

**B3 The Hall.** Invitation after three deliveries; 15% of each bounty; hand prisoners in at any Hall office; licence (no bad name for taking someone in port); serious and dangerous warrants; a brig on payments; rival hunters.

**Later:** the same ship-following used to intercept messages (operator). Assassin, kidnapping and tracking jobs as variations.

## Rules for building it

- A **`prisoner`** field of its own, never `game.held` (that is the spy accusation). Save version 28, default for old saves, validation.
- The fight needs a **mark**: won when the mark is down; the mark escapes by reaching a door. Today a fight is won on half the foes and strangers cannot leave.
- Where the target goes and what clues turn up use their own named random stream; saved tables hold only whole numbers.
- Lanes are closed until the spy case ends, so the first petty warrants are in Grenzstern.
- Every new action needs a case in the guards in `game.gd` (at sea, in a fight, post empty).
- Before tuning pay, re-measure job, botanist and random bots, including how often games end killed or impounded.

## B1 measured, 2026-12-20

A test player that only hunts bounties, 100 games of 90 days:

| Petty pay | Day 30 | Day 90 | Died | Delivered |
|---|---|---|---|---|
| 1,000 | -5,600 | -66,600 | 65 | 2.1 |
| 2,000 | -4,600 | -58,500 | 66 | 1.9 |
| 3,500 | -4,000 | -38,200 | 52 | 2.3 |

Pay is not the main lever. About two deliveries in three months, medical bills (about 1,900 cr a game) roughly equal to earnings, escapes without a brig, and compounding loans from the first fortnight. The test player takes no ordinary jobs, which a real one would. **Open:** whether petty bounty is meant to be a living on its own or a sideline until the Hall (operator).

## Since B1 (2026-12-20)

Petty warrants are a sideline (operator). Built: serious (10,000), pirate (24,000, from planets by pirate space) and Command (36,000; serve it or tell them) warrants, all needing a brig. Command's advance and odds: `plan-g25-career-start.md`. B2 (the chase) and B3 (the Hall) not built.
