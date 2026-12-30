# G31: chapter 4, the Passenger

**Librarian type:** plan
**Status:** built, 2026-12-21 (save version 35). Design: `design-draft-main-plot.md` §2.

## What happens
- **Brief:** at the next dock after the Waking, Brandt asks for one of them alive.
- **A second bay** at the Kilnholm yard (3000 cr, 3 days), offered only after the Waking, so career tuning is untouched. The brig and the laboratory must both be fitted; neither comes off while someone is aboard.
- **Taking them,** at the leader's own place, needs a file that holds, the brig, and no other prisoner: by night (notoriety and morale), through the household (4000 cr), or with a false message (3 days, needs a message in the file). No die is thrown.
- **The assay,** a day, docked: Brandt's surgeon, Renn (no medic exists aboard; the medical pod and injuries of G21 M1 are still not built). The host wakes for an hour. The hint of a host inside Command.
- **Their fate:** given to Brandt, or set down to hide. The chapter closes; the console says Attention has noticed.
- **Code:** `core/passenger.gd`, `data/passenger.json`, saved fields `passenger` and `extra_bay`.

## Since
- A tracker's rig, still owed on, took a bay chapter 4 needs. While Brandt is asking, the yard will take it off (nothing paid back, the debt stands) and refit it for the yard's time only.
- No test player reaches this chapter: they never open a bay or change pods. The fixed tests stand in.
- The assay no longer speaks of the player's own contracts, which were private quarrels.

## Choices to check (made overnight)
- All four leaders are hosts. Rolling which leaders are hosts, different each game, is not built: everything gathered so far shows the same conduct in all four.
- Taking someone has a cost and no risk. A fight like the bar fights could replace it.
- Attention is words only; nothing rises or ends yet (chapter 5 and 6).
- **The text is a draft the operator has not read.**

## The steps are listed in order (2026-12-30)

Operator: "it is unclear; it says go to tollgate, I have the extra pod fitted, do I need the medical bay before tollhouse or does it get done there?" The Dock and Jobs pages now give five numbered steps with what is done, where the rest is done and what it costs; say that the laboratory is not the medibay and can be fitted before or after; and say so when the ship has docked openly at a leader's place (`host_steps`, `host_next` in `game/ui/pages.gd`). The rules are unchanged.
