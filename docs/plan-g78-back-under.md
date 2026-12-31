# G78: going back under after dealing with a hunter

**Status:** built 2026-12-30, in the second build of 0.1.8.

Operator, 2026-12-30: "When a hunter comes and the player doesn't stay under, but comes to the surface to fight the hunter, can we have an option to go back under before arriving at the destination?"

**Before:** turning on a hunter, or being found by one, ended the silent run (`voyage.dark` erased) for the rest of the leg, even if the hunter was beaten halfway there. A raid, a blockade run or a black market was lost with it.

**Now** (`core/jobs.gd` `can_go_under`, `go_under`; action `go_under`):
- **Offered** once the hunter is dealt with, whether it was destroyed, boarded, left or got away, and only if there is still a reason to arrive unseen (`dark_reason`). It works on a leg begun openly too, if there is such a reason.
- **Not offered** after losing or declining the duel: the ship has been thrown off course.
- **Price:** half a day (`rules.json` `go_under.watches`), with its wages and fuel, and 2 chances in 6 (`another_in_6`) of another hunter halfway along what is left. So coming up to fight is still a real choice, and not a free way past a hunter.
- **Where:** a line and a button above "Continue the journey" (Dock, Ship, Helm and any page that says the ship is travelling), and typed ("take us back under").
- **The crew's warning** (operator, the same day: "have one of the crew warn the captain to stay under"): on a silent run with a hunter overhead, whoever holds the navigator's post says on the Helm page, before the orders, what coming up would cost here and what going back under takes (`Words.stay_under`). Nobody says it on an open run, where coming up loses nothing.
- The save format is unchanged: one more key in the journey (`surfaced`). A game saved after the hunt in an older version is not offered it on that leg.

## The signals jammer, and a fair chance (the same day)

Operator: "this is too difficult; I have resumed from a save ... 4 times but each time I am forced up by a ship malfunction into a duel with the hunter. can we make the game track saved game restarts and change or reset the likelihood of troubles? or let's allow the installing of a signals jammer", and "there should be a chance if all other things are well (ship maintenance ok, morale good, etc) that a required silent run can be achieved, if not every time."

**What was wrong.** The operator's save was played on 800 ways: found every time. Three faults:
1. The dice are kept in the save and one is thrown each turn, so the same bombs fell on the same turns however often the save was loaded, and the third always shut the hole on the 12th turn.
2. `radar` (how often hunters are sent after the ship: 150 percent, times the career's edge) was also multiplied into the bombs and the long hunts. Bombs fell twice as often as the table says, and on every turn late in the story.
3. A hunter that waits twice as long dropped twice as many bombs.

**What was done**
- **Loading a save is a new try:** the screen gives the loaded game a number (action `again`, kept in `matters.again` and in the history, so a fault report still replays), and the bombs, long hunts and troubles aboard are moved along by it (`Peril.fresh_roll`). A game that was never loaded rolls as before.
- **Bombs and long hunts follow their own tables** and the "hunters" setting only. The early figures in the bomb table were raised (8 and 16 percent to 14 and 20). In a long hunt bombs fall at 60 percent of the rate (`bombs.long_percent`).
- **A run that has to be silent gets fairer odds** (`Jobs.must_hide`: through a blockade, to take somebody, to watch from hiding, past the Choir with a relic). Operator: "make that requirement only for when running silent is required; when it isn't, the silent run can be less successful. Otherwise the player will think they are immune", and "normal can be a bit harder too, but keep most times ok for easy". The rates are `must_percent` and `other_percent`, by setting (below).
- **On a required run a sound ship stands one more bomb:** nothing broken and morale 4 or 5 (`sound_morale`, `sound_more`).
- **Signals jammer** (600 cr; Kilnholm, Hulk and Kettle; Signals Room on the Ship map): after dealing with a hunter, no other comes when the ship goes back under. The half day to cool down stays. The crew speak of it on the Map before a silent run and at the Helm if there isn't one aboard.

- **Distance** (operator: "increase the odds of escaping warp bombs by drifting away in subspace ... but requires well timed heat releases"; "make the success with bad timing worse"; "onboard noises can contribute to proximity increase as well"). `dive.away` runs from -2 to 3 (`Dive._distance`). Each drift between sweeps is a step further off, and each step takes 25 percent off the chance of a bomb (`away_less`). Drifting, venting or searching during a sweep brings the hunter closer than it began, and each step below 0 adds 30 percent (`close_more`). A trouble aboard that can be heard (`troubles.noisy`) and is left alone during a sweep brings it one step closer. When the sweeps fall differs from hunter to hunter, so the player has to listen first.
- **The Proximity bar** (operator: "don't call it bomb risk bar ... proximity is better because the game starts without the warp bombs") is on the Helm from the first hunter: `dive.away` as a bar, green, amber or red. It counts before the bombs too: a hunter that's close adds 1 to Search on a sweep, and one that's as far off as it can be takes 1 away (`Dive._near`). Once there are bombs, the real chance of one this turn is given beside it (`Peril.bomb_percent`). The guide ("Evading a hunter") says how it's done.
- Bomb rates were raised to go with this: required runs 105, 155, 180 percent on Easy, Normal and Hard, all others 145, 190, 205.

**Measured** (300 dives for each figure, from the operator's save with the story moved on; the ship sound, morale 4). Percent that stay hidden. *Good*: listens first, is quiet on sweeps, drifts between them, vents between them when hot, sends the right person. *Never drifts*: the same without drifting. *Careless*: never listens, drifts and vents at any time.

| | Before the bombs | After the Waking | After the Passenger | After the first Moon |
|---|---|---|---|---|
| Easy, required: good / never drifts / careless | 100 / 100 / 63 | 99 / 94 / 40 | 96 / 82 / 36 | 90 / 62 / 22 |
| Normal, required | 100 / 100 / 66 | 94 / 80 / 32 | 84 / 54 / 22 | 70 / 31 / 12 |
| Hard, required | 100 / 100 / 69 | 89 / 66 / 27 | 74 / 40 / 18 | 52 / 13 / 9 |
| Easy, other runs: good / careless | 100 / 62 | 92 / 34 | 81 / 24 | 66 / 13 |
| Normal, other runs | 100 / 62 | 80 / 23 | 62 / 15 | 36 / 7 |
| Hard, other runs | 100 / 64 | 75 / 21 | 48 / 10 | 25 / 3 |

Before, on Normal: 64, 25 and 1. Once all five Moons are met, Warden's gift takes over (`chord.json`), which these figures leave out.

## Setting out openly by mistake (G80, 2026-12-31)
Fault: the operator set out for Tollhouse with *Set course*, hid from the hunter on the way, and was seen at the dock, because the trip had never been a silent one. The rules did as they were written, but nothing on the screen told the two apart.
- **On the Map**, with a reason to arrive unseen, *Run silent* comes first and *Set course* stands under "Or go openly, and they'll see you arrive". The same for a route of several legs.
- Every button that runs silent is **dark red** (operator), including a route that goes through a blockade.
- **Under a hunter on an open trip**, one of the crew says the ship will still be seen when it docks, and that it can run silent once the hunter has gone.
- **An open trip can become a silent one** at any point, for the same half day and money as going back under (`Jobs.go_under`). If no hunter has come yet, one comes for certain, as on any silent run, so this is no way round it. If one has come and gone, however it went, another comes 2 times in 6, or never with a jammer. A ship beaten in the duel and thrown off course still can't (`voyage.beaten`).
