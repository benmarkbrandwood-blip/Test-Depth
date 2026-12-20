# F6: accusation and ending

**Audit 2026-12-20:** built. The other confrontation scenes (bolting, hostage, attack, plea) are still not built; no chapter needs them.

**Librarian type:** plan
**Status:** building, 2026-12-13. Branch `slice/f6-accuse`.

## Goal
A game can be finished: the player names the spy, or the spy gets away.

## Leak rule
Nothing the player can see may depend on who the spy is unless they have found evidence for it. Before the third incident is reported, the spy and the other owner of the clue item must show the same support.

## Stage 1: trust, records, case strength
- **Trust** 0-3 per crew member, starting at 3, same rules for everyone. A search costs 2, a confrontation 1. At 0 they answer no questions. A treat restores 1 to all.
- **Ship records** (play-structure §9.9): power draw, heat sensor, intercom, Control watch log. They show what happened, never who was where.
- **Case strength** comes from the notes alone. Kinds of support: no alibi for an incident; an item matching a clue; a claim a record contradicts; an overheard habit matched; a slip under confrontation. None, Weak, Strong, Conclusive for 0, 1, 2, 3 or more.

## Stage 2: accusation and ending
- Accusing needs Strong, and opens on day 6: the case is written days ahead, so earlier charges let a confined or departed person go on being reported as acting.
- The other owner of the clue can reach Strong too, so a wrong accusation is possible.
- The accused is put off at once in port, otherwise on the next arrival.
- **Right:** "exposed" if the case was Conclusive, "removed" if only Strong.
- **Wrong:** morale and everyone's trust fall; half the time they leave anyway and are replaced. The case goes on.
- **Deadline:** after day 20 the spy gets away.
- **Replacement:** two candidates for each of the four posts (spy-cases §4).
- **End card** from state saved at the end; the screens never read the case.

## Out
Silent Running (F7), the model (F8), parts for the replacements after they join.

## Done when
1. Exhaustive investigation shows no early difference between spy and twin.
2. A bot using only the 5 looks a day and its notes solves nearly every game before the deadline.
3. Random games all reach an ending.

## Result (2026-12-13)
All three met; 22 rules broken in copies each fail a check. Before day 4 the spy and the clue's other owner show identical support in 150 games. The bot solved 300 of 300 with no wrong accusation, all by day 9 of 20. All 1,200 random games reached an ending.

**Choices made where no document settled it (operator to confirm):**
- The five kinds of support, and accusing at Strong.
- Trust costs: search 2, confront 1, out of 3.
- Deadline day 20, after which the spy gets away.
- No charges before day 6 (found in review: the earlier build allowed day 2 and then reported sabotage by the prisoner).
- A wrong accusation does not end the case.
- The 5-a-day limit, the sell cap and the alibi button (F5) stand as built.

**Not built:** the bolting, hostage, attack and plea scenes of play-structure §9.6; a risk in confronting without proof; anything the replacement does after joining. Saved games are version 5.

## Operator decisions (2026-12-14)
- **If the spy gets away, the ship is found and the crew arrested.** The story ends there; no replacement. Supersedes "the spy gets away" above.
- Confirmed: 5 questions a day; a port never pays more than it asks (prices differ between ports); the confront button; accusing needs a Strong case; search and confrontation cost trust.
