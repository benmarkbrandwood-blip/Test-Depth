# G55: more than one job at a time, and jobs on the Map

**Librarian type:** plan

Written 2026-12-27 from the operator's requests: "should be able to take on two jobs at a time if they can be completed in time;
currently taking one job closes all jobs, but sometimes two are doable, for instance deliveries to the same place. Also the jobs
are not showing when they are in the same direction as an ongoing job"; "taking two jobs or more should depend on cargo space
required, as well as travel time"; "when pressing the map, jobs from the job screen that are available and go to that location
should show up there"; "dock jobs as well" (the Dock page too). Plan first; build in the order below.

**Status 2026-12-27: built (steps 1, 2 and 4; save version unchanged, the extra jobs live in `game.matters.jobs`).** Bots still take one job at a time (step 3 left: a bot that takes a second when it fits). Checks: `test_two_jobs`, `two_jobs_page`; bot spot-check (20 games each, random, jobber, trader) shows no new anomalies.

## What the code does today
- `game.job` is one dictionary. `Jobs.offers` returns nothing while it is set, so the Dock says "Finish the job in hand first".
- `Market.used` already counts the held job's crates, so the hold limit is real. `Jobs.arrive` pays the job when the ship docks at
  its place; a job more than a few days late is lost (and standing with it).
- About 60 places in `core/` read `game.job` (special jobs: boarding, raider hunt, drone intercept, a choice on arrival, the elimination
  deck, a lent pod, the lure, bounty and smuggling rules). Rewriting all of them to lists is a large, risky change.

## Design: keep `game.job`, add a short list beside it
- `game.job` stays as the **first** job held. A new saved list `game.jobs_more` holds up to two more. When the first is delivered or
  lost, the next is moved into `game.job`, so all the old code still sees "the job in hand".
- **Only plain deliveries may share.** An extra job may be taken only if the first job and the new one are both plain: no boarding,
  raider hunt, intercept, choice on arrival, deck, lent pod, lure, smuggling or bar-lead job. Those keep the one-at-a-time rule.
- **Room:** the new job's crates must fit the free hold now (`Market.space` already subtracts every held job once `used` is made to
  count the extras). Trade goods and expedition finds use the same hold, so a full hold means no second job.
- **Time:** the new job must be deliverable on time together with those already held. A new helper `Jobs.fits(game, offer)` tries the
  visiting orders of the places the held jobs and the new one go to (at most three, so at most six orders), adds the leg days of each leg
  (`Fuel.days`, depot days included) from the ship's port, and requires every job to arrive within its own days allowed (counted
  from the day it was taken). The same place twice costs nothing extra: deliveries to the same place are the easy case.
- **Limit:** at most three jobs held (`rules.json` `jobs_held`), so the page and the bots stay simple.
- **Arrival:** `Jobs.arrive` pays every held job whose place is the port; each is paid, late-reduced, standing-counted on its own. A job
  that falls more than the late limit behind is lost on its own.
- **Save:** no version change: the extra jobs are kept in `game.matters.jobs` (a free-form saved table), so older saves load with none.

## What the player sees
1. **Dock:** the offers show while a job is held. Each says whether it can be taken now; one that cannot says why ("no room in the
   hold", "cannot be delivered in time with the job in hand", "that kind of job is done alone"). Command's and special jobs still
   say "Finish the job in hand first".
2. **Jobs tab:** every held job in a list, with its place, days left and pay.
3. **Map:** pick a place and the jobs on offer at the ship's port that go there are listed under it, each with its Take it button
   when it can be taken (same reasons as the Dock when not). Orange marks show where each held job goes.
4. The ship's console advice, the guide's "Taking jobs" section and the Help text say it plainly.

## Steps
1. Core: `jobs_more`, `Jobs.plain`, `Jobs.fits`, `offers` and `accept` changed, `Market.used` counting all, arrival and lateness for each,
   promotion, save 37, `legal_actions` unchanged in shape. Tests: two to one place, two in sequence along the way, one that would be
   late, one that will not fit the hold, a special job refusing company, three at most, a save and load, delivery of each, loss of one.
2. Screens: Dock reasons, Jobs list, Map list; UI tests.
3. Bot: take a second job when it fits; run the audit (40 games a style) to see the money and the deaths do not move much; the tuning
   note records any change.
4. Guide, Help and console advice updated; `docs/final_todo.md` untouched.

## Open choices (taking the first unless the operator says otherwise)
- Strictly on time, not "late but paid less": a job that would be late is not offered as a second job.
- Three held at most.
