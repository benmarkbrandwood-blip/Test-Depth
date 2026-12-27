# G21: Life ashore: money trend, pods on the map, the bar, injuries and the medic, the botanist's start

**Audit 2026-12-27:** built. The jobs file has since grown to 194 jobs of 16 kinds (relief, medical, passage, courier, salvage, witness and more); the plan's account of what the operator asked is unchanged.

**Audit 2026-12-24 (night):** every place now has a room to sit in (bar, garden at a monastery, watch room at a research station, cafe elsewhere), with the bar's mechanics and its own leads.

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24:** A1 to A3, B1 and B2 stand as built; M1, injuries and the medic, is still not built. Newer: lenders are now chosen by the Captain when cash runs short, with sales of stock or a pod where there is a yard (`plan-g37-lenders-and-last-call.md`), and small crew troubles and the Captain's words with the crew are in `plan-g39-crew.md`. (Earlier audit: 2026-12-20:** A1 to A3 and B1 built; B2 (the brawl) built as G22; M2 (death and new crew) built in `core/losses.gd`. M1, injuries and the medic, is not built.)

**Audit 2026-12-24 (later):** rechecked: as the earlier audit line says. The bar now also mends the scanner, the array and the food dispenser for a price (`plan-g38-piracy.md`).

**Librarian type:** plan
**Status:** written 2026-12-20 from the operator's notes. A1 (money chart), A2 (pods on the Ship map), A3 (botanist start, results in `plan-g19-botanicals.md`) and B1 (the bar, with relic sites) are built; the rest is not. One stage at a time, each with tests, following `staged_implementation.md`.
**Related:** `plan-g19-botanicals.md` (botanist balance), `design-systems-expansion.md` (venues, pod P2 medibay), `plan-g8-boarding.md` (the fight this reuses).

## What the operator asked (2026-12-20)

1. **Botanist without a lab at first.** After the player has gone back to the same seller a number of times, the seller offers the lab pod on a payment plan that makes the career pay.
2. **A money trend** on the Money screen, so players can see whether their methods work.
3. **A pod section on the Ship map**, showing the pods fitted.
4. **A Bar** under the Dock: gossip and talk that reveals careers, trade routes and black-market jobs not offered elsewhere. It also lets loan sharks or Haldmark's opponents track the player down; sometimes a fight follows, like a boarding.
5. **Injuries cost money** to mend at a station medic. **A Medic tab**, usable only at a station or planetside unless the ship has the medical pod, which makes it much cheaper.
6. **The wounded may die** if not healed in time; a visit to a bar then lets the player take on new crew.

## Stages

| Stage | What | Needs |
|---|---|---|
| A1 | **Money chart:** cash and debt by day on the Money tab. The save keeps only actions, not figures, so a day-by-day `ledger` is added (new save version; older saves start their chart at loading). | Nothing else |
| A2 | **Pods on the Ship map:** a section listing fitted pods and lent ones, with pictures already in `game/art/pic/pods/`, and empty bays. | Nothing else |
| A3 | **Botanist start:** planetside collecting with no lab (raw finds only, raw prices). After N selling visits to one buyer (N about 3), that buyer offers the lab fitted now, paid back from each later sale (no interest, no due date, so it cannot sink a new captain). Changes rule "sold only through a lab". Balance it with the `botanist` bot before fixing the numbers. | B4 results in `plan-g19-botanicals.md` |
| B1 | **The bar:** a tab where the port has one. Buy a round and hear one of: a career lead, a trade tip (a real price difference, from the game's own figures), a black-market job, or nothing. The game picks what is true; no model text. Each visit raises a "noticed" figure; high enough, and collectors or agents find the ship there. | Venue per place type |
| B2 | **The brawl:** reuse the boarding roll (win, or take wounds and lose money). Who comes depends on overdue debts and on notoriety and standing. | B1 |
| M1 | **Injuries:** wounds become a state on a person (or the Captain) with a number of days to treat, replacing today's single charge (`wound_cost`). A **Medic** tab at stations and planetside; with the medical pod (`pods.json` `medibay`, to be offered at a yard) it works anywhere and costs much less. | B2 or boarding |
| M2 | **Death and new crew:** untreated past the limit, the person dies; their post is filled from the bar (the replacement candidates in `replacements` are the first pool). | M1, B1 |

Suggested order: A1, A2, A3 (small and seen at once), then B1, B2, M1, M2.

## Open questions for the operator (before M1)

1. **Can the Captain die?** If so, is it the end of the Loop (a Reset) or a game over?
2. **The spy case.** If the spy dies of wounds, is the case closed, lost, or does the evidence still decide it? And may a key suspect die while the case is open? The simplest rule: nobody dies until the spy chapter has closed.
3. **Who gets hurt** in a brawl or boarding: a random crew member, or those the Captain chose to take along?

**Decided by the operator, 2026-12-20:** the Captain can die (better in a fight than the others, but at risk). Nobody dies while the spy case is open. In a brawl or a boarding, the wound goes to the most hurt of those the Captain took along.

## Also asked (operator, 2026-12-20; the found laboratory is built, pod prices unchanged)

- **A laboratory found, not bought:** while gathering plants on an early job, the landing party may come on a crashed ship with the laboratory pod aboard. Sits well with the planned crash sites and relics.
- **Pod prices:** lower the laboratory's price, or other pods', where the career they open does not work. Check what a pod debt does to other careers.

**Measured 2026-12-20** (60 games each, sandbox, median net worth at day 90): job bot +11,900; trader +1,900; pod and station bot -30,400 (not investigated; may be the bot's play); botanist with the laboratory **free** -49,500, and -14,000 with late penalties also off. So the laboratory's price is not what sinks botany, and a found laboratory would not fix it either. The pod bot flies Command's lent cargo pod and never buys one, so it says nothing about pod prices. A laboratory on payments touches other careers only by holding the one bay until paid; payments come from plant sales only. No prices changed.

## B1 as built (2026-12-20)

A Bar tab at the kinds of place listed in `game/data/bar.json`. A round costs 60 cr, two a visit. It gives one of: a smuggling job that is on no board (five, in Grenzstern), a price tip (now and then across systems, once the lanes are open), a career lead, the whereabouts of a relic site, or nothing. All chosen and worded by the game. Talking while owing money, or with a bad name in Haldmark, can get the ship found (the existing collector attack). Save version 24.

**Relics** (operator, 2026-12-20) are a second kind of expedition: six remote places, five relics, tested in the laboratory and sold to research stations, capitals, industry and smugglers. **The bar is the only source of where they are.** No pictures yet.

**Careers with no gossip yet** because they are not built: bounty, assassin, kidnap, tracking. B2 (the brawl, and choosing who goes with the Captain) is not built.
