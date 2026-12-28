# Plan G60: what places are like, and which jobs go your way

Who is in charge of each place is also listed, with every other name in the game, in `names.md` (run `tools/names/list.py` after changing one).

*2026-12-28. Asked for by the operator during the language work (G59).*

## 1. Which jobs are in your direction

**Fault (found on the operator's save, slot 1).** Docked at Citadel, with Anvil and Envoy still to be watched, no job was marked.
`direction_targets` in `game/ui/pages.gd` counted held jobs, the listed plot work and the one leader named in a brief. When no
single leader is named, the leaders still to be watched were flagged on the Map but were not directions for the job hints.

**Now:** everything the Map flags as the Captain's business (`MapView.wanted`) is a direction, except places where a debt can be
paid. A job is marked if it ends at such a place or at a stop on the shortest way there. Hints are still off on the hard setting,
or by the switch in Settings.

**On the Map:** pale yellow dots show how many of the jobs on offer here go to each place, on the system map (jobs in other
systems are counted at the lane that leads there) and on the lane chart. Under the map, "Where the jobs on offer here go" has a
button for each place, those in the Captain's direction first. Picking a place lists its jobs, with Take it. Only jobs on offer
where the ship is docked are known; jobs offered at other places are not shown.

## 2. What places are like

- `game/data/places.json`: for each of the 54 places the world, the people, the work and who is in charge; one line for each of
  the 13 systems. Written by hand.
- `game/core/places.gd`: adds which faction runs the place, and what is plentiful or scarce. The trade part is worked out from
  the prices (15% under or over the middle price of all places), so it can't disagree with the market.
- Shown on the Map for the place picked, or for the place the ship is at.
- The ship answers from the same text on the Console: "tell me about Rafe", "what is Gloam like", "who is the governor",
  "where can I buy alloys", "where can I sell medicine". Before the lanes open it speaks only of the system the ship is in.

**Story:** Orrey, Vant, Sennet and Pry are in charge where the main plot says, and are described only as they look from outside.
Scree is described as quiet and nothing more. The other people in charge are new names with no part in the plot.

## 3. Tests

`test_places`, `test_directions` in `game/tests/run.gd`; the Map checks beside `MapTake_tz1` in `game/tests/ui.gd`.
