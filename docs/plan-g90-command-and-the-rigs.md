# G90: Command names its own, and work on rocks and clouds

**Librarian type:** plan
**Spoilers** (the first two parts). Asked for by the operator on 2027-01-01. Built the same day, for the second build of 0.2.0.

## What was asked

1. Nobody knows who made the relics: not people, and not the Moons. They set a mood early on, and leave room for later.
2. Ledger's calendar, laid beside the orders of six people in Haldmark's upper ranks, shows Brandt and the Captain who is being used. They're left where they are, so that the Demons don't know that we know. It's settled after Warden. Nothing confirms or rules out Brandt (`core/command.gd`).
3. Mining and gas skimming as careers, with jobs, for somebody who would rather do that than the story, or after it.
4. The decryption core goes: the ship can break in by itself since G89.
5. The void liner and the passenger berths become real, with jobs of their own.
6. The drive is a secret. Passengers who see it will talk. **The choice is the player's**; the crew advise, and the consequences are enforced. Passengers are never told or warned.

## Ore and gas (`core/rigs.gd`, `data/rigs.json`, `ui/rig_page.gd`)

One set of rules for both. At a place with rock or gas the Dock page offers a trip: one day out, then up to eight turns of one watch. Each turn a sign says how the rock or the cloud is behaving, and every choice shows the strain it would add, as a least and a most. At 12 something gives way: half the load is lost, and there's 250 cr to pay. So nothing is hidden, and a careful crew seldom breaks anything.

- **By hand** anybody can take the easy pickings, and nothing better than the second grade. **With the rig** there are two more ways to work, and the best grades: more than twice the worth.
- A place has to settle for four days after a trip, so the work moves about.
- It's sold at works, yards and markets that need it; the diggings themselves pay little. After selling to four buyers there's a card, and it sells anywhere: that is the step that removes a chore.
- **Orders** (25 of them) ask for so many crates of a grade. The ore or gas has to be found first. An order waits until there's enough of it, and takes the plainest that will do.
- It can be done under any career, and after the war.

| System has | Places |
|---|---|
| Ore | Rafe, Tinker, Oxide, Cinder, Umbra, Slag, Dune, Skerry, Verger |
| Gas | Kettle, Skimmer, Farside, Rigg, Pennant, Respite, Quad, Wick, Glimmer |

Twelve of the thirteen systems have one or the other; there is none in Brine. **Mining rig** (900 cr): Kilnholm, Hulk, Tinker. **Gas skimmer** (900 cr): Kilnholm, Hulk, Kettle, Tinker, Slipway, Crossing. Those are the yards nearest to the work.

## Carrying people, and hiding things

- **Passenger berths** (800 cr; Kilnholm, Hulk, Slipway, Crossing): twelve parties of people.
- **Void liner** (1,000 cr, and 4 crates of room; Kilnholm, Hulk, Crossing): hidden goods are found on one arrival in 30, and then the fine is double. Without it they're found on one in 12, and elixir at Rafe on one in three. (The first figure tried was one in eight, which made the liner worse than nothing.) Eight jobs that are given only to a ship with one.
- **The drive** (`core/aboard.gd`). With passengers aboard, the navigator says beside every silent run what it would cost. A hunter on the way is met in the open, as a jump duel; "Go under anyway" is there on the first turn. If the ship goes under for any reason while they're aboard, they talk when they get off, and for 25 days each ordinary trip has an extra chance of a hunter: 25 in 100 on Easy, 35 on Normal, 45 on Hard. The Dock page says so while it lasts.

## Rejected

- Making rigs a kind of expedition: a place can only have one kind there, and several already have plants.
- Forbidding subspace with passengers aboard: the operator wants it to be the player's choice.

## How it was measured

Test players on seeds not used for tuning, 120 days, with the story moving on; the share still alive (targets 80, 50 and 30), 24 games a figure, so each can be out by 10 points:

| Career | Easy | Normal | Hard |
|---|---|---|---|
| Mining | 91% | 58% | 33% |
| Gas skimming | 79% | 58% | 37% |

The danger figures are 225, 222 and 220 for mining, and 205, 223 and 240 for skimming (`rules.json` "career" "edge").

**Passengers:** a test player who buys berths once there is money to spare, and goes where people are waiting: 9 of 12 alive on Normal, 9 of 12 with berths, and about one passenger trip a game between other jobs. So carrying people works beside trade, and has not been shown to be a living by itself. None of those games went under with people aboard; that part is covered by fixed tests only.

**Others:** the botanist plays exactly as before on the same 16 seeds, and the relic hunter nearly so (8 games).

**Found by testing:** the "Go under anyway" button was greyed out on the Helm; a void liner made an inspection worse than having none; and when the last day to name the spy came while the crew were out with the rig, the game offered only the rig's buttons and refused them; an order for ore or gas, once taken, pointed at whoever wanted it and not at where to find it, on the Jobs page, the Map, the hints and the console; and the liner hid any amount, though it says four crates (more than four is now found as often as ever). All are put right, each with a test.

**Tests:** 174 of 174 rule tests, 24 batches of random games and all seven screen parts, no failures.

## Afterwards: the guide to each career (2027-01-01, build 3)

The operator asked whether the guide says enough about where to find each kind of work. It didn't. `data/guide.json` has a section `work` with eleven entries (an optional `entries` list, each with its own button), and `ship_voice.json` has the same advice, with new answers for relics, following ships, contracts, piracy and smuggling. `test_guide_careers` works out the yards, prices, buyers, sites and job places from the game's data again and fails if the text doesn't match, so change the text when you change the data.

**The 45 hours on the itch page** is an estimate: 15 for the main story and 6 or 7 for Part 2, as measured before, and the rest for ten other careers at about 2 hours each (test players took 171 to 383 actions in 90 days, at the operator's 30 seconds an action), with a little for the other endings.

**Build 4:** the guide's page "Your crew" says what the rules do about pay, nights out, morale, rest, the medical bay and hiring, and the same test checks its numbers. Two mistakes put right: replacements are found in a bar, not at a dock, and only relic digs make people ill, not plants.
