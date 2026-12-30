# G76: the shipyards

**Librarian type:** plan
**Status:** built 2026-12-30. From the operator: the market was shut at Kilnholm while the laboratory was being fitted; other shipyards offered nothing but taking pods back; could yards offer anything else?

## What changed
1. **The place stays open while the yard works.** The work used to be stored as a journey to the place the ship was already at, so every page thought the ship was travelling. It is now the watch the work ends, in the visit (`visit.yard`), with the pod (`visit.yard_pod`) or the kind of job (`visit.yard_job`: "bay", "off"). Travel, other yard work and shadowing are refused until then; all else is open. A pod does nothing until the yard has finished with it (`Pods.ready`), and the pages say "being fitted" until then. The yard's days are paid for with the work, so waiting them out costs no wages. `save.gd` turns an older save held in a yard into the new form.
2. **Which yard does what** (`core/yards.gd`, `data/rules.json` "full_yards" and "small_yards", `data/pods.json` "yards"). Full: Kilnholm, and Hulk in the Scatter, 12 days away. Small: Bulwark (brig, vests, hatches), Slipway (cargo, tank, hatches, fins, dampers), Kettle (listening rig, array, scanner), Tinker (tank, lean drive, dispenser, recycler), Crossing (cargo, medical bay, bunks, vests). All mend faults. The laboratory and the second bay are only at the full yards. The console and the story hints name the nearer full yard. The Map says what a place's yard does.
3. **New parts** (`rules.upgrades`): lean drive (reactant 20% cheaper), harmonic dampers (no harmonics fault, and bombs don't set the drive shaking), sprung radiator fins (no stuck fin), proper bunks (three days longer between nights on the town). Only the first six parts count toward fewer stops on the way (`chances.gd`), so buying all ten is no stronger there than before.
4. **Pictures and clips:** `images/events/yard-*.webp`, one for each pod, one for the bay, one for taking a pod off, one for the parts. The clips are made from the stills by `tools/video/yard_work.py` (flicker, sparks, smoke), without the graphics card.

## Rejected
- Closing the pages with a better reason: tried first; the operator wanted them open.
- The video model for the welding: the ship and the people would be redrawn, and only light and sparks need to move.
