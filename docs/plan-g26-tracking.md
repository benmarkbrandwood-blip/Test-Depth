# G26: tracking and message intercepts

**Audit 2026-12-27:** built. The open work listed below is unchanged by the later job kinds (194 jobs of 16 kinds now); tracking jobs are still the 'shadow' kind.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** Command's career list now also offers piracy and a freelance choice with no loan (`plan-g40-playtest-fixes.md`); tracking itself is unchanged.

**Audit 2026-12-24:** tracking and listening stand as built. Newer: the long-range scanner finds ships ahead or behind in subspace and lets the Captain stalk a wake (`plan-g36-scanner.md`); tracking a lane residue is still the fallback when a contact is missed.

**Librarian type:** plan
**Status:** 2026-12-20 the open work is built (`core/tracking.gd`, `data/tracking.json`, save version 31); and the listening game (the subspace scope: stay within 2 squares for 3 turns), the listening rig, Command's offer and a test player. Tuned: 85 / 51 / 33 on Easy / Normal / Hard. Follows `guide-careers.md`. First of the other careers (then kidnapping, assassination, relics as a career of its own).

## Why this one first

The ship can already follow a lane residue and hunt in subspace (`core/hunt.gd`), and the operator asked for message intercepts from the same thing. It is also the quietest career: no blades unless it goes wrong.

## Open work (anyone)

A client in a bar wants to know where a ship goes, or what it says.

- **Follow:** the ship left this port. Ask after it (as with a warrant), go where it was talked of, and be there within the days given.
- **Listen:** on finding it, shadow it for one journey and take down its messages: one round of the subspace hunt. Seen is failure and costs standing with its owner.
- **Report:** back to the client, or to Haldmark Command instead (as with the Command warrant). Some intercepts are worth more to the other side.

## Career extras

Three jobs done: a listening rig (the unused antenna pod) on payments, which shows where a ship is without asking and pays better work. Command's offer gains "tracking", with funds on Easy and an advance otherwise.

## Across systems

Clients and ships in every system from the start (`guide-careers.md`): the check in `tests/run.gd` that counts systems takes this career too.

## Build order

1. Follow jobs as data, reusing the warrant's trail logic (`core/bounty.gd`: place, ask, move on).
2. Listening: the hunt minigame with a quiet target.
3. Choice of who to tell, and standing.
4. The rig, Command's offer, a test player, tune to 80/50/30.
