# G45: fuel range, stops on long journeys, and the yard in passing

**Librarian type:** plan

Written 2026-12-26 from the operator's to-do items 4 and 6 (`docs/todo-ideas-2026-12-26.md`). Part A (yard pause) built 2026-12-26 (`ui/main.gd` `yard_wanted`, `carry_on`; Dock button `CarryRoute`; test `yard_pause` in `tests/ui.gd`). Part B not yet.

## What the code does today (read before designing)
- A journey over several legs already exists: `Routes.plan` finds the stops, `main.gd` `follow()` sails the first leg, and `_continue_route()` sails each next leg as soon as a stop is reached. Every stop is a true arrival at a port (docking fee, arrival jobs, patrols).
- So the ship does call at Kilnholm on the way. The route simply carries on at once, so the Captain never gets to use the yard. The fix for the yard is to pause the route, not to add a new kind of stop.
- Fuel is paid per day of a leg at the port the ship leaves (`Money.fuel`). There is no tank and no range: any leg of 1 to 7 days can be sailed from any port.
- Legs inside a system are 1 to 5 days; lanes between systems are 3 to 7 days.

## Part A: the route pauses where it helps (small; build first)
The route stops at a port on the way, and says why, when any of these holds:
1. **Yard:** the stop has a yard and something on the ship is broken or patched. The notice names the yard and the repair cost.
2. **Fuel:** (Part B) the next leg is longer than the tank allows.
3. **Cheap fuel:** optional, later: the stop sells reactant much cheaper than the next place; offered, never forced.
The route stays planned. The Captain does what they want there, then presses "Carry on" (the rest of the route). The existing pause message in `_continue_route` is the model ("The route is paused: this needs the Captain.").
Also on the Map's route summary: a line "Passes Kilnholm (yard)" for each stop on the way that has a yard, so the Captain knows before setting out.

## Part B: tank range (a real change; design carefully)
- Add a **range**: the longest leg, in days, the ship can sail on one fill. Start value 4 days (inside a system this never bites; a lane of 5 to 7 days does). A lane longer than the range cannot be sailed from a port that is the end of the leg; it needs the extended tank.
- Hold on: lanes are 3 to 7 days and the lane from a system's gate port to the next is one leg, so with range 4 some lanes would be impossible from the start. Two ways out; choose one with the operator:
  1. Range is only a limit on **chains of legs without a port**; today every leg ends at a port, so nothing changes until a leg with no port exists. Then fuel pods only matter if the world gets empty lanes. (Safest; little gameplay.)
  2. Range is **cumulative since the last fill** and the ship must fill at ports (a cost and a time). Fill is automatic and free of time when docked; the new rule is only that a long route with several short legs needs a refuel at some stop, which the route pause (Part A) announces. Extended pods raise the range so fewer pauses are needed. (More gameplay, more bookkeeping, and the pause is only a pause because refuelling is a click.)
- **Extended fuel pod:** a new pod type in `data/pods.json`; costs a bay; adds N days to range (suggest +3 per pod, at most 2 pods). Bought at a yard like other pods. Needs: price, picture, a credits-free text line, and the Ship map slot.

## Open questions for the operator
1. Option 1 or 2 above for the range rule.
2. Should running out of fuel mid-lane be possible (drift, call for help) or never allowed (the route simply refuses)? Recommend never allowed: refuse the departure and say why.
3. Should the pause for a yard apply only to the Captain's own planned routes, or also to a job's single leg? Recommend routes only.

## Order of work
1. Part A (yard and notice on the Map summary). Tests: a route through a yard port with a broken fault pauses there with the notice; with nothing broken it does not; "Carry on" resumes. No save change (the route is not saved).
2. Decide Part B with the operator; then `data/rules.json` range, a `Fuel.range(game)` helper in `core/money.gd` or a new `core/range.gd`, the legal-move check in `Game.can_sail`, the extended pod, the route pause, text in `Words`, tests, save version bump only if the pod count needs it.
3. Update `docs/todo-ideas-2026-12-26.md` items 4 and 6.


## Built 2026-12-26: Part B as decided (operator: pictures, videos, the tank as an extra pod)
The open question was settled this way: **range is per leg**. `rules.fuel.reach` is 4 days; a lane between systems longer than the reach (the six lanes of 5, 6 and 7 days) adds `stop_days` (1) at a depot for reactant, paid at the usual day cost (`game/core/fuel.gd`, used by `Jobs.travel`, `Routes.summary`, the Map and Dock text). Nothing is ever refused: the stop only costs a day. The **Extended fuel tank** pod (`tank`, 800 cr, 2 days to fit at Kilnholm) adds 3 to the reach, so every lane goes straight through. It takes **no bay** (strapped to the hull), so it fits as a third pod beyond the two the story needs; one only. Pictures: `pods/tank`, `voyage/depot`, `voyage/depot-docked` (shown side by side on the Dock page on the middle day of such a leg, `Fuel.at_depot`), clips `loop_depot` and `depot_docked`. Tests: `test_fuel` in `tests/run.gd`.
