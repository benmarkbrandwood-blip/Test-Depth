# Plan: E5, pods, bays, the asteroid store and ship faults

**Audit 2026-12-27:** built. Newer: the second bay was built with the Passenger chapter (Kilnholm yard, `game/core/passenger.gd`), and neglect of faults now leads to peril on arrival (`docs/plan-g51-peril.md`); what E5 is and is not, below, is unchanged.

**Audit 2026-12-20:** built (E5a to E5d). Still open: the second bay (chapter 4 needs it) and the medical pod.

Stage E5 of `docs/plan-g15-expansion.md`. Design basis: `docs/design-systems-expansion.md` 9.1 to 9.4 (bays, pods, careers), R9 (job director), the operator's two additions of 2026-12-17 (the abandoned asteroid station; more ship faults). **Status: the operator answered on 2026-12-17 (section 9); building E5a to E5f in order. all of E5 (E5a to E5f) built.**

The slice today has one hold of 16 crates, one fault (the water recycler), and trouble that comes from fixed random draws at arrival. E5 gives the ship things to buy and things that break, without yet needing the careers or the story gates.

## 1. What E5 is and is not

**In:** one or two bays, a small set of pods, a yard where they are fitted, a Command loan of a pod, the abandoned asteroid station as storage, a catalogue of ship faults with causes and fixes, and one seeded director that decides when trouble comes.

**Out (later stages):** careers and Renown (E7 and after), gates G1 to G5 and the pods that unlock them (a lab that makes assays, a brig that holds a host), the minigames (E9), and pictures of pods in play (E10; the pod pictures already exist in `images/ship/new-hull-tests/pods/`).

## 2. Build order, one commit each after the tests pass

| Step | What | Save version |
|---|---|---|
| **E5a** | Bays and the cargo pod. Data: `pods.json`. The hold's size becomes 16 plus the pods fitted. A yard fits and removes pods for money and days. | 14 |
| **E5b** | Command lends a pod on a Mandate job (a Haldmark job; the pod must be returned or the loan costs standing). | 14 |
| **E5c** | Ship faults as records, with the existing recycler turned into the first record, then three more. | 14 or 15 |
| **E5d** | The job director: one seeded stream that decides when a fault or incident comes, gentle in the first days. | same |
| **E5e** | The abandoned asteroid station: found or told, claimed, then storage. | same |
| **E5f** | The Ship page and the Jobs tab show pods, faults and the store. | none |

Each step ends with the whole suite passing, the golden save and case files either unchanged or deliberately replaced, and a check that the operator's own saves still load (version 12 and 13 saves are filled in with an empty bay list, as version 12 was filled in with Haldmark standing).

## 3. Bays and pods (E5a, E5b)

**Rules, from design 9.1:** one bay at the start; a second is unlocked later (by Renown 3 in a career, or a yard conversion; **O3**, decided: the operator accepted the recommendation). A pod uses a bay. A Reset wipes pods.

**Proposed first set, before any career work:** only **P1 Cargo extension** and **P4 Brig** are real in E5a. The others (medibay, lab, antenna, decryption core, mining, void liner, skimmer, berths) are listed in `pods.json` as "not yet fitted by anyone": they exist as data with a name, a bay cost and a picture, but the yard does not offer them until the system that uses them is built. This stops the shop being full of pods that do nothing.

| Pod | Effect in E5 | Cost to fit | Days | The catch |
|---|---|---|---|---|
| Cargo extension | +8 crates to the hold (24 in all) | 900 cr | 2 | The Snare roll needs 1 more (a slower, bulkier ship) |
| Brig | A held crew member or prisoner can be kept off the crew's decks; the spy case's "confine" gets its own room | 700 cr | 2 | Prisoners cost a ration a day |

**Where:** a **yard** fits pods. The slice's Kilnholm is a Foundry world and Slipway (Halden Gate) is the Haldmark yard. Proposal: both fit pods; Slipway is cheaper for a player in good standing with Haldmark, Kilnholm is open to anyone.

**Command's loan (E5b):** on a Haldmark Mandate job, Command may lend a pod for the length of the job. The player may keep it afterwards for a fee, or return it. If they keep it without paying, standing with Haldmark falls. This is the answer to "a pure trader can still finish" (design 9.4(c)).

**Hold space:** `Market.space` and the job's crate check read the hold size from the ship, not from the rules constant. Jobs that need more than the hold are simply not offered.

## 4. Ship faults (E5c)

**One record per fault**, in `game/data/faults.json`:

- `id`, `name`
- `where`: the room or ship part, so the Ship page can show it
- `trigger`: what can start it (arrival wear, a heat level, a pod fitted, a strike)
- `signs`: what the crew can see before it is serious (a line on the console, a record, a picture)
- `cheap_fix`: cost, days, and what remains (a "patched" state that can fail again)
- `proper_fix`: cost, days, only at a yard or repair port
- `heat`: what it does to the hunters' clock while unfixed (none, +1 a watch, hotter radiator)

**First set of four** (operator's list of 2026-12-17):

1. **Water recycler** (exists; becomes the first record unchanged).
2. **Micro-meteoroid strike on the array.** Hits the Signals Room. While unfixed, passive listening is weaker and intercepts are refused. Cheap fix: tape and a patch for 150 cr; proper fix at a yard.
3. **Harmonics in the warp engine.** Shows as a hum on the console and a heat record that no longer adds up. Trouble when under: heat rises one step faster. Cheap fix: retune (a die roll by the Engineer); proper fix at a yard.
4. **Radiator fin stuck (the Lung).** The ship cannot shed heat fast; the surface time needed to vent grows. Cheap fix: free it by hand (a crew risk); proper fix at a yard. The heat picture for the radiator already exists (`ship_heat.py`).

A **pod coupling fault** is held back until pods exist (E5a).

Faults never appear without a sign first, and never in the first three days.

## 5. The job director (E5d)

Design R9. One new random stream, `director`, seeded from the game seed like the others, so a replay repeats. Each day it is asked once; it can start one fault or one incident, never two at once, and never inside a decision.

**Gentle start (O15, decided: one fixed pacing):** no fault in days 1 to 3; at most one fault a week in days 4 to 14; after that, up to one every four days, more likely the longer the ship has been under. Wear at docking (the existing `Ship.inspect_and_wear`) keeps working and feeds the same list.

**Honest limit:** adding a new stream changes the draws only for the new stream; the existing four streams stay as they are, so the golden case and the old save results should not move. The save file gains the `director` state, so the golden save is replaced on purpose.

## 6. The asteroid station (E5c to E5e)

The operator's idea (2026-12-17): the crew can find an abandoned station, claim it and use it as storage, or Command can tell the Captain where it is.

**Proposed rules:**

- **Where:** a place in Grenzstern's asteroid field, a seventh place on the map, drawn but dim until it is known. The wreck of the yard is already in that field, so this is a second, smaller wreck: a Haldmark relay station.
- **How it is found (two ways, the player gets whichever comes first):**
  1. **By Command:** a Mandate job from Haldmark, after the first lane crossing, ends with the coordinates.
  2. **By the crew:** the Signals Room sometimes hears its beacon while the ship is under (a result of the existing array, a small chance, only after day 10).
- **To claim it:** travel there and spend a day; a die roll with the crew's morale as the modifier; a failure costs a day and a little heat.
- **What it does:** it **holds up to 12 crates**, free, with no theft at the station. Goods can be put in and taken out whenever the ship is docked there. The station is not a port: no market, no jobs.
- **What it costs:** nothing to hold, but the player must go there to use it. Its distance from Haven is 2 days.
- **A Reset wipes it** (everything is wiped).
- **A danger to weigh:** a store that is free and safe would make trading too easy; that is why it holds 12 crates and sits 2 days out of the way. This is the number most worth playing before we keep it.

## 7. Questions for the operator

Each has my recommendation first. Reply with "go with your answers" or change any of them.

1. **Which pods in E5?** Recommendation: only the cargo extension and the brig (the others wait for the systems that use them).
2. **Where can pods be fitted?** Recommendation: Kilnholm (anyone) and Slipway (cheaper with Haldmark standing).
3. **Prices and effects:** cargo pod +8 crates for 900 cr and 2 days, with a harder Snare; brig for 700 cr. Are these the right size? (The hold is 16 now, so 8 more is a 50% rise.)
4. **Command's loan of a pod:** as described (lent for a Mandate job, kept for a fee, standing falls if kept unpaid). OK?
5. **The four first faults:** recycler, array strike, engine harmonics, stuck radiator fin. Add or drop any?
6. **Gentle start of the director:** no faults in days 1 to 3, then at most one a week to day 14. OK?
7. **The asteroid station:** is 12 free crates, 2 days out of the way, found by Command or by the crew's array, the right shape? Should it be bigger, smaller, or cost something to keep?
8. **The second bay:** E5 builds the rule (one bay, a second later) but nothing yet unlocks it, because careers are not built. Leave the second bay locked until E7, or give a way to buy it at a yard now?

## 8. Risks

- **Save changes in three steps.** Each step bumps or extends the save; each must keep version 12 and 13 saves loading. A shared fill-in for missing fields keeps this small.
- **The hold size is read in many places** (`Market.space`, jobs, the Finances page, boarding loot). E5a must find every use; the constant `hold_crates` becomes the hold of the bare ship.
- **Heat and hunters** are the most delicate numbers in the game. Faults that raise heat change how long a dive lasts. The fault records must carry their heat effects in the open, and the `tools/world` trials should be extended to test them before any fault is turned on.
- **No pictures are made in E5.** Pod pictures exist; a picture for each new fault is E10. Until then the Ship page uses text and the fallback picture.

## 9. The operator's answers (2026-12-17) and what they change

1. **Pods:** cargo and brig only. **Change to the spy case:** nothing says "brig" for the spy any more. A charged crew member is **cuffed in the bunk room** (the confined person is shown in the Bunks scene; the closing screen shows the Bunks; the wording says cuffed in the bunk room). The brig pod is therefore a separate thing, for later prisoners.
2. **Yard:** Kilnholm only for now. `pods.json` has a `yards` list per pod, so more yards (a fringe world, Slipway, and others) are a data change. More pods may be sold only at fringe worlds later.
3. **Prices:** as proposed (cargo 900 cr and 2 days, +8 crates, Snare roll needs 1 more; brig 700 cr and 2 days).
4. **Command's pod loan (E5b):** Command may give a pod outright (it is their ship and navy). Selling it loses Haldmark standing. Command says where it can be returned, or it can go to the storage asteroid.
5. **Faults:** the four. **The fault code must take new faults as data**: a new fault is a new record in `faults.json` plus, at most, a named effect in one table, with no change to the director.
6. **Gentle start:** no fault before **day 6**, and none until **the spy's last sabotage** is past, so the player cannot mistake a fault for sabotage.
7. **Asteroid station:** size not known (12 crates is the starting guess). **Use it too often as a base and attacks grow more frequent**, because ships are located by sightings and rumour (a "traffic" count kept by the director; it decays when the ship stays away).
8. **Second bay:** locked until E7.

## 10. Results

**E5a, built 2026-12-17.** `pods.json` (10 pods; cargo and brig offered, the rest listed as "not yet fitted by anyone"), `core/pods.gd`, `Market.hold`/`used`/`space`, actions `fit` and `unfit` (a fit lays the ship up its days and pays wages; taking off refunds half and takes half the days), the Shipyard section on the Dock page at Kilnholm, "Fitted: ..." on the Ship page, the Snare roll plus 1 with the cargo pod, the confined person cuffed in the Bunks. Save version 14 (versions 12 and 13 still load, with no pods). Not yet: typed orders for fitting (the reader does not know the word), pictures of pods on the screens (E5f and E10), any effect for the brig.

**E5a follow-ups, 2026-12-17.** A **Shipyard tab** now appears beside the Dock only where there is a yard (repairs at the repair port, pods where `pods.json` lists the port in `yards`, and Command's own places) and not while under way; the recycler's proper repair moved there from the Dock. The pod pictures are wired (`game/art/pic/pods/`, from `tools/pictures/to_game.py`). A new picture, `images/events/cuffed.webp` (a faceless crew member cuffed on a bunk; seed 1117), shows a charged crew member; with the **brig pod fitted** the charged are held in the brig instead (brig picture and wording). Typed orders can fit and take off pods. The librarian was re-indexed and its post-commit hook installed.

**E5b, built 2026-12-17.** Job j35 (Bulwark to Respite, 22 crates, 600 cr, a Haldmark job) is bigger than the bare hold. Command **fits the cargo pod free** when the job is taken (if a bay is free) and the ship may keep it; the pod is marked Command's (`game.loaned`, saved; an older save without it reads as none). **Handing it back** at Bulwark or Slipway (`rules.command_return_at`) gives Haldmark standing +1 and no refund; **selling** it at a normal yard (Kilnholm) pays the usual half but costs Haldmark standing 1. The pod cannot come off while the job's crates need the room. The storage asteroid (E5e) will be a third place to return it. Tests: `test_lent_pod`; the golden save gains `"loaned": []`.

**E5c, built 2026-12-17.** Ship faults are records in `game/data/faults.json` (first four: recycler, array strike, warp harmonics, radiator fin), state in `game.faults` (id -> broken, patched, in), logic in `core/faults.gd`. **A new fault is one new record** (name, room, `wear`, text for each stage, `effects`, `patch` {cost, journeys, roll}, `repair` {cost}); an older save fills in any fault added since as sound. The effects are named in one place (the header of `faults.gd`): `arrival_morale`, `no_jobs`, `dive_heat`, `order_heat`, `array_weak`; a new kind of effect is one line where it is read. Patch and repair are `{"type": "patch", "fault": id}` (no `fault` means the recycler, so old histories replay). The recycler is the only fault with a wear countdown, so the random draws and the golden case are unchanged; the other three start only when something starts them (`Faults.start`): that is E5d's director. Effects: array strike refuses intercept jobs and makes listening learn nothing; harmonics add 1 heat to every Silent Running order; the fin weakens the vent order by 1; the retune (needs 4) and the hand-freeing of the fin (needs 3) are die rolls that can fail and still cost. The Dock lists every broken fault with its patch button; the Shipyard tab offers each repair; the console lists faults other than the recycler when one is present. **Not yet:** the heat trial in `tools/world/` has not been extended to test these effects before the director turns them on (to do before E5d goes live); no pictures for the three new faults (E10).

**E5d, built 2026-12-17.** `core/director.gd` and a new random stream `director` (the other four streams are untouched). Once for each new day it may start an **omen** (a sign: a console note and a line in the report) and the fault begins the **day after**. Rules (`rules.json`, "director"): not before **day 6**, and, while the spy case is still open, not before the day after the last sabotage is reported; at most one fault in days 6 to 14 and then one a week (`young_gap` 7), after day 14 at least 4 days apart and more likely the longer since the last (25 percent, plus 10 for each day past the gap, to 75); never while a fault is broken, so never two at once; the recycler keeps its own wear countdown and is never picked; the director waits while a choice is open or a hunter is overhead. Saved: `director` {asked, omen, due, last} and the stream's state; older saves start it from the day they load. Tests: `test_director` (8 seeds over 45 days: not early, an omen before every fault, spaced, never two, the same seed gives the same faults).

**Heat trial, 2026-12-17 (`tools/world/dive_faults.py`).** With the dice at their worst, 17,918 of the 262,144 order sequences for a nine-turn dive survive on a sound ship. A first harmonics (+1 heat on every order) left only 1,281 (a dive nearly forced up), so harmonics now add the step **only on a turn when the hunter sweeps** (`sweep_heat`): 11,187 survive, and the best possible dive ends at search 7 (a costly one) instead of 3. The stuck fin changes nothing for quiet running but takes a step off every vent (it matters once heat has built up). With both faults, 8,819 survive. The numbers are a worst case; ordinary dice are kinder.

**E5e, built 2026-12-17.** `data/stations.json` (one station, the **old relay station**, `relay`), `core/stations.gd`. It is **not a port** (no market, no jobs): the ship goes there from Haven (2 days, fuel and wages paid) and `game.at` says it is docked there; only wait, claim, store, take out, hand back Command's pod and leave are allowed while there (looking into things is always allowed). **Found** by Command (job j30, Bulwark to Haven, `"reveals": "relay"`, on delivery) or by the array (while listening in a dive after day 10, one chance in six each time, drawn from the director's stream). **Claimed** by a die roll (4 or better; a failure costs a day and raises the hunters' interest). **Store:** 12 crates, no theft, each crate keeps its share of the price paid. **Seen too often:** each visit adds traffic; traffic fades 1 for every 6 days away; above 2 each arrival raises pursuit (more above that, at most 2 at a time), which brings a hunter sooner. A Reset wipes it (a new game starts every station unknown). Saved: `stations` and `at`; older saves fill them as none. Not drawn on the Map tab yet (a Station tab and a Dock line appear instead), no pictures of its own (the wreck picture stands in; E10), no typed orders for it.

**E5f, built 2026-12-17.** The Ship page and the Jobs tab (also when there is no job) show a "Ship" block: pods fitted (and Command's), bays used, hold size, every broken or patched fault with its sign, the omen of a coming fault, and the contents of a claimed store.

**E5 left for later:** the second bay (E7), more pods and yards (a fringe world), the three pods' real effects (brig prisoners, lab, medibay...), pictures for the new faults and the station (E10), typed orders for the station, the station on the Map tab.

**Director tuning after the bot run, 2026-12-17 (supersedes the numbers in E5d above).** The first numbers made faults too costly for the economy (see `docs/plan-g16-bot.md`). Now: from day 6; first window to day 14 with a gap of 14 days and a 20 percent daily chance; after day 14 at least 16 days apart, a 15 percent daily chance, plus 5 for each day past the gap, to a most of 50. About one fault every 20 days.
