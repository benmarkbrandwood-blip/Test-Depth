# Plan: G16, a player bot that plays thousands of games

**Librarian type:** plan
**Status:** built and run, 2026-12-17 (results below). Asked for by the operator after E5: "test the game with a player bot for a couple thousand games, including trying the 22 crate job", before the other systems (E6) and before the picture plan.

## What is asked for
A bot that plays whole games through the same `apply()` the screens use, with several styles of play, and reports what happens: games that get stuck, actions the game offers and then refuses, money that runs away or never comes, the new E5 parts (pods, the Command pod loan on the 22-crate job, faults and the director, the relay station and its "seen" count), and how often the spy case is solved.

## What decides whether it is worth building
1. It must use only the public rules (`legal_actions`, `apply`, the data), so it finds what a real player could hit. It does not read the spy.
2. It must be quick enough to run about 2,400 games in a few minutes, so it runs in the headless engine without the screens.
3. Anything odd must be kept with the seed and the style, so a finding can be replayed.

## Design
`game/tests/bot.gd` (extends the test script's helpers, run on its own, not part of `tests/run.sh`). Command: `godot --headless --path game -s tests/bot.gd -- style=<name> from=<seed> count=<n> days=<cap>`. Five styles:
- **random:** any legal action.
- **trader:** buys where the next place pays more, sells on arrival, repays debts, patches and repairs, treats the crew.
- **jobber:** takes the best-paying job on offer, delivers, otherwise as the trader's housekeeping.
- **pod:** goes to Bulwark for the 22-crate Command job (the cargo pod is lent), delivers it, then hands the pod back or sells it; goes to the relay station when it is known and stores cargo there.
- **mode=story** (any style but random) also questions the crew each day and accuses when the notes are strong enough, with the real deadline (day 20), to find how often the case is solved and how often the wrong person is charged. **mode=sandbox** removes the deadline so the spy never gets away and the economy, pods, faults and the station can be tested over the whole day cap.

Every game ends on a spy ending or the day cap. After every action the bot checks: the game's own legal list is accepted; cash is not below zero; the hold is not overfull; time moves; a save and load gives the same text (every 60 steps). Anything else odd is noted with seed and style.

## Results
Appended below as each run finishes. Changes to the game that follow from a finding are listed with the commit.

### Run of 2026-12-17: 2,400 games (8 runs of 300, seeds 1000 to 1299, 90 days at most)
Styles random, trader, jobber and pod, each in sandbox and story mode, with the director at the tuned numbers below.

**Nothing broke.** Across all 2,400 games: no stuck game, no action the game offered and then refused, no cash below zero, no overfull hold, no time standing still, no save that did not load back to the same text, and no script error. Dives, boardings, intercepts, accident, assassins, the relay station and the Command pod loan were all reached.

**Findings (for the operator to judge; only the first was changed):**
1. **The director was too frequent for the economy.** With the first numbers (a fault every 4 to 7 days) a sensible bot lost about 700 cr per fault (the yard repair, the trip to Kilnholm and the days) and ended 90 days 22,000 in debt. With no director it ends about +3,700. Faults now come about once every 20 days (young gap 14, gap 16, chance 15 plus 5 for each day past the gap, at most 50): jobber median net worth +1,750 at day 90. A patch that fails again in three journeys is a bad buy, so the bot repairs properly when it has the money; a player will too. **Kilnholm is the only repair yard**, so a Halden Gate player must cross the lane to fix anything: worth fixing in E6 (Slipway as a second repair yard).
2. **The economy is thin.** A sound ship with a decent job bot nets about +20 cr a day; the crew's night out alone costs about 19 a day. Jobs are 100 to 270 net a day while sailing but jobs renew every 8 days, so idle days (70 wages) eat the rest. Median net worth by day for the jobber: 973 (day 10), 1,988 (20), 2,168 (30), 2,482 (45), 2,302 (60), 1,748 (90); 154 of 300 finish richer than they started. Trading is a loss for a simple bot (bought 1,049, sold 1,311 over 60 days, against 7,000 in fares). Jobs are the way to live, as designed.
3. **Debt has no floor.** Money.pay lends whenever cash would go below zero and interest compounds, with no limit and no ending, so a poor player's debt grows without bound (random bot: about -175,000 by day 90). Probably wanted as a pressure, but it makes a bad run feel hopeless. A decision is open: a debt ceiling with a consequence (the sharks take the ship?), or leave it.
4. **The spy case is solved too easily by thorough random questioning.** Spending all five questions a day at random, a bot solves the case in 72 percent of story games by day 20 (and all 300 given unlimited days); my jobber and pod bots, which ask only one random question at each stop, solved 3 to 7 percent and let the spy escape the rest. A human sits between. Worth a look in the next case pass (G3).
5. **The 22-crate Command job** works as designed (the pod is lent, the job is taken, the pod can be returned for +1 standing at Bulwark or Slipway or the claimed station). It can be repeated every 8 days and the pod lent again each time, so Haldmark standing can be raised to +2 with a few round trips; the cap makes this harmless, but it is a cheap way to +2.
6. **The relay station** was claimed in 246 of 300 pod-style sandbox games (the pod bot goes looking once Command's papers are delivered); in story mode, where the game ends on day 21, it is rarely reached (28 of 300). Visiting it three times within a few days brings pursuit, as designed.

**Tools:** `game/tests/bot.gd` (`-- style=<random|trader|jobber|pod> mode=<sandbox|story> from= count= days= set=director.gap:16 quiet=1 sound=1`). `set=` changes a rules number for the run: the way the director's numbers were chosen. The bot's own weaknesses (it wanders when no trade pays, and repeats a station trip) are not game faults.
