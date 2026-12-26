# G19: Botanicals, the biosample career

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24:** still accurate. B5, the pictures of finds, is not made. Related and newer: the scanner and prizes (`plan-g36-scanner.md`, `plan-g38-piracy.md`) share the Signals Room. (Earlier audit: 2026-12-20:** B1 to B4 done (the botanist bot and its results are below). B5, the pictures of finds, is not made.)

**Audit 2026-12-24 (later):** rechecked: still accurate. B5, the pictures of finds, is not made.

**Librarian type:** plan
**Status:** built (B1 to B3b, 2026-12-17: the expedition recipe, garden worlds, lab pod, tests and selling). Still to do: B4 the player-bot botanist and balance run, B5 pictures. Written 2026-12-17. Asked for by the operator on 2026-12-17: "botanicals can be a career; travelling to far off planets and collecting bio samples then selling for $$ to industrial tech type worlds."
**Design reference:** `design-systems-expansion.md` rules B5 and B6, body L4 (garden world), L13 (research station), pod P3 (science lab), job J12 (biosample collection), the bio chain in section 6. This file is how to build it. Follows `staged_implementation.md`: one stage at a time, tests green, commit.

## What the player does

1. **Fits a laboratory pod** at a yard (Kilnholm today; the pod is in `pods.json` as `lab`, "not yet fitted by anyone").
2. **Sails to a garden world**: a green, empty world with a landing site and a camp, no market and no crew of its own. Nobody farms it; the life on it is free to take, and it can hurt.
3. **Collects samples** on the spot: it costs days, and each collection rolls on what turns up (a common plant, a rare find, or a hazard that needs a decision).
4. **Tests them in the lab** while under way (days in the lab turn *biosamples* into *biochemicals*, which sell for more). This is the "samples can be tested for days" line of P3.
5. **Sells to buyers that cannot grow them**: high-tech worlds and research stations pay well; farm worlds and food ports do not want them.

Without a lab pod the ship cannot collect (B5: "sold only through a lab"). This is the career's gate, as the mining pod is the miner's.

## Rules kept (from the accepted design)

- B5: unpopulated green worlds hold biosamples, rare plants and dangerous fauna.
- B6: high-tech worlds buy biosamples and rare materials dear, and cannot grow them.
- Biochemicals are **restricted** (not illegal): a sharks-and-patrol check like stimulants. Biosamples are legal.
- No new factions (the E6 rule): a landing site is owned by "nobody"; its `faction` is `none`, and no standing rises or falls for taking from it until E7 says so.
- The game owns the facts: finds are rolled from the game's own seed, never made up by the model.

## Data (no code change)

| Item | Where | Shape |
|---|---|---|
| Two goods | `goods.json` | `biosamples` (crates per visit 0: never in a market's own stock, only found), `biochemicals` (crates per visit 3, `legal: restricted`) |
| Garden-world places (about 8) | `ports.json`, `systems.json` | kind `garden world`, `faction: none`, no `buy` or `sell` of any good but biosamples and biochemicals; placed in Terrace, Brine's land moons, Halden Gate, Cairn, Lantern and three more; the builder `tools/world/build_systems.py` makes them from a new type `L4` in `systems_spec.py` |
| Buyers | `ports.json` | biosamples and biochemicals added to the `buy` table of every L13 research station (3) and every L2, L9 and high-tech port; none for farm, mining or relief places |
| Lab pod | `pods.json` | `lab`: `offered: true`, a yard, cost about 1100, 2 days, 1 bay |
| Collect jobs (optional first-ten) | `jobs.json` | job type `survey`: "bring back N crates of biosamples from X to Y" with a pay floor, so a new career has work as well as free trade |

## Code

| File | Change |
|---|---|
| `core/botany.gd` (new) | `can_collect(game)` (lab fitted, at a garden world, not already collected here this visit), `collect(game)` (1 day, rolls the find from `Rng`; adds crates of `biosamples`; may start a decision), `test(game)` (turns crates of biosamples into biochemicals over days under way) |
| `core/game.gd` | one action word `collect`, one `test`; both through the same `act` path as `trade` so typed orders and the bot can use them |
| `ui/pages.gd` | a "Garden" section on the place page when `can_collect`; the sample table and the lab shown on the Ship page |
| `llm/reader.gd` | "gather samples" and "test the samples" order words |
| `core/save.gd` | save version 15: `collected` (place -> last day), `lab_queue` (crates in test). Older saves load with both empty. |
| `tests/run.gd` | collect needs the lab; collect rolls are deterministic from the seed; test turns biosamples into biochemicals; a failed collect with a hazard needs a decision; save round trip and old saves load |
| `tests/bot.gd` | a `botanist` style: fits the lab, loops garden world, research buyer |

## Balance (settled by the bot, not by guess)

The target is that a botanist who flies a long loop earns **a little more per day than a careful jobber** over 90 days, and carries more risk (hazards cost days, crates, and sometimes morale). Run 600 botanist games and 600 jobber games after building and compare `net_worth` at day 90; adjust the buyers' prices, not the rules. Record the result here.

## Pictures (about 8, once the code is in)

Four rare plants (one picture each, on a plain lab bench, no lettering), a sample bench in the lab pod, a garden-world landing site (green, empty, a lit camp), a hazard (spore bloom), and a research-station buyer counter. Prompts follow the usual rules: no lettering, no people, nothing that looks like the sea.

## Stages

| Stage | What | State |
|---|---|---|
| B1 | Data: `botany.json` (not goods: no market lists samples), two garden worlds Verge and Canopy in Terrace (faction guild, a camp market, jobs, pictures), buyers by place kind, lab pod at Kilnholm for 1100 | built 2026-12-17 |
| B2 | `botany.gd`: collect, test, sell; save version 15; tests | built 2026-12-17 |
| B3 and B3b | Screens, order words; the expedition recipe (planetside, picks, hidden worth) | built 2026-12-17 |
| B4 | The `botanist` bot and the balance run, recorded here | to do |
| B5 | The eight pictures | to do |

## Operator direction, 2026-12-17: an expedition recipe for many careers

Said while B3 was being tested. It changes the shape of the build from "a Collect button" to "a planetside visit".

- **Not a market buy.** Samples are found, never bought. A garden world gets a **Planetside** option on its menu (B3 gave only a Gather chip; B3b replaces it).
- **Explore and pick.** Planetside, the player explores and is shown several finds. **The player may not know what a find is worth**; they pick some and take them. Value shows only when they sell (or when a lab test or a buyer's quote tells them). So knowledge is a skill the player builds across a game, and a bad pick is a lesson, not a block.
- **Value rises with distance.** The richest worlds are at the **fringe of star systems** (far from the lane and the buyers), so a long trip is the risk and the reward.
- **One recipe, many careers.** The same shape serves:
  - **Relic and tech hunting:** asteroid belts and unsettled worlds; go planetside, retrieve relics and technology, sell to collectors, yards and research places.
  - **Assassin or bounty hunter:** planetside or on a station, looking for or following people. It can start with **following a ship in subspace** (the tracking minigame M1, jobs J16 and J26 in `design-systems-expansion.md`).
  - Other careers along the same lines.
- **Recipe:** *site* (a place that can be visited, with a danger level and a distance value) → *survey* (a few finds or leads, hidden value) → *pick* (the player chooses, with limited hold or time) → *outcome* (a roll and maybe a hazard, as in the 17 decision jobs) → *buyer* (who pays, and a quote that teaches value).
- **Build consequence:** write the recipe once (`core/expedition.gd` and `data/expeditions.json`, a site type, finds, hazards, buyers) and make botanicals its first user. Relics, bounty and tracking then add data and a few rules, not new systems. Settle this before B3b.

## B3b built (2026-12-17): the expedition recipe

`core/expedition.gd` and `data/expeditions.json` replace `botany.gd` and `botany.json`. A **kind** in the data names its site type, the pod it needs, its items (sorted poor to rare, each with a worth and a danger), richness by site, and its buyers. Botanical is the first kind.

- **Planetside** (`survey`): one day; four finds are laid out (richer sites, such as Canopy, turn up better ones). Up to three may be **taken** (`take`), limited by the hold; `finish` comes back. While the party is out, only those actions work.
- **Value is hidden.** The player sees a name and a description. A dangerous find may spoil in the taking (morale -1, find lost).
- **The lab test** (`test_finds`, 2 days) turns raw finds into tested ones and shows what each is worth (poor, fair, fine, rare). **Selling** (`sell_finds`, by item, raw or tested) also teaches it. Buyers pay more for tested finds; 6 crates of each a visit.
- Save version 17: `finds`, `surveyed`, `expedition`, `known`. Older saves load; their two plant counts become silverfern.
- **To add a kind** (relics, trophies): a record in `expeditions.json` with its site type, pod, items and buyers, and a pod in `pods.json`. No new code until a kind needs a new rule.

Still to do: B4 (the botanist bot and the balance run) and B5 (pictures: five plants, the lab bench, the planetside survey, and the landing site).

## B4 first results (2026-12-20)
`tests/bot.gd` now has `style=botanist` (saves for the lab, then garden worlds in turn, lab test, sell) and `worth=NNN` (percent on buyer prices, for trials). 100 games each, sandbox, median net worth:

| Buyer prices | Day 30 | Day 60 | Day 90 |
|---|---|---|---|
| 100% (today) | -638 | -5133 | -14363 |
| 150% | -459 | -3419 | -10431 |
| 200% | -141 | -2469 | -6033 |
| 250% | -58 | -1372 | -3741 |
| Jobber, for comparison | | | +11951 |

**Prices alone cannot reach the target** of a little better than the jobber. The garden worlds are many days from the yard and the buyers, the ground needs six days to regrow, and debt from the slow start compounds. The bot is also a plain player: it takes no jobs once the lab is fitted. **No prices were changed.** Choices for the operator: (a) raise buyer prices to about 250% and the number of finds a visit (a rules change); (b) accept botanicals as a side income taken alongside jobs, and measure that instead; (c) cheaper lab and nearer garden worlds.

**Operator, 2026-12-20:** start the career without the lab; the seller offers it on a payment plan after several visits. Planned as stage A3 of `plan-g21-life-ashore.md`.

## The start without a laboratory (G21 A3, built 2026-12-20)

**Built:** no laboratory is needed to gather; raw finds sell at raw prices. After three selling visits to one buyer (a visit counts once, however much is sold), that buyer offers the laboratory, fitted there and then. It is paid as 40% of each later sale of finds, with no interest and no date, and cannot be taken off while anything is owed. Numbers are in `expeditions.json` ("deal"). Save version 23.

**Bot results (botanist only, no jobs, sandbox, median net worth at day 90):** about -54,000 cr; with late penalties switched off about -14,800 cr; the job bot is about +11,900 cr.

**Why:** (1) over 90 days finds sell for about 130 cr a day, while wages, fuel, crew nights out and repairs cost more. (2) The ship borrows automatically when short, the lenders take payment only at Grenzstern ports, and the garden worlds are in Terrace, so the loans grow by a quarter every eight days out of reach. The payment plan removes the cost of the laboratory but neither of these. No prices were changed.

**Choices for the operator:** botany as a second income beside jobs (measure that); much richer finds or larger hauls; lenders that can be paid from anywhere (this would change the repayment places asked for in G2).

**The wrecked-ship laboratory (built 2026-12-20):** the first plant search comes on a crashed ship whose laboratory can be brought aboard free, given a free bay (one day; once only). The payment plan remains for a captain whose bay was full. Bot, botanist only, day 90: about -44,400 cr (was -53,700 with the payment plan): the free laboratory helps a little, and the running costs and far-off lenders still decide it.

## Made to work (operator, 2026-12-20)

Rare plants are bought for whatever they cost by medical, technology and gene-splicing firms: at research stations, the marine laboratory, capital and embassy cities, Foundry and Haldmark works, a "fine" plant fetches three times the going rate and a "rare" one eight times. Rich finds are commoner (Verge 25%, Canopy 50%). Both lenders can now be repaid from anywhere. Bot, botanist only, 100 games: about -1,000 cr at day 30, +12,000 at day 60, +27,100 at day 90 (job bot: +2,600, +7,200, +11,900). The first month is still lean.

## Certification, 2026-12-20 (operator)

"If the lab certifies the plant as a required or rare botanical, it can be sold at any market ... After doing several jobs with them, they certify your lab."

- Three visits selling to a specialist firm certify the laboratory (`lab_deal.firm`; `certify` in `expeditions.json`).
- From then on tested **fine** and **rare** plants sell at any open market, at the research station's rate times the specialist premium (`agent` 250). Common and untested plants still need a buyer.
- Bot, 100 games, sandbox: median net worth about -1,000 cr at day 30, +12,000 at day 60, +26,000 at day 90. The lean first month is unchanged: certification comes after it.

## Since (2026-12-20)

Added: the plant buyers' consortium lends 2,000 against samples, repaid from 40% of plant sales (`expeditions.json` "backing"); Command offers botany as a career with funds or an advance (`plan-g25-career-start.md`).

## Balance run of 2026-12-27 (FT8)
60 games each, seeds 2000 to 2059, sandbox, 120 days, the bot as it stands (career grant and advance now in; the free wreck laboratory; Command's 80/50/30 offer).

| Style | Median net worth, day 30 / 60 / 90 / 120 | Ended by lenders ("killed") | In debt at the end |
|---|---|---|---|
| Jobber | not recorded by day; cash 14,869 at day 121 | 0 of 60 | 0 |
| Botanist (rich worlds) | 62 / -5,196 / -3,514 / **+13,990** | 32 of 60 | 41 of 60 |
| Botanist, `local=1` (nearest ground) | -4,457 / -19,002 / -49,562 / **-122,009** | 46 of 60 | 60 of 60 |

- **Botanist (rich worlds) now matches the jobber by day 120** (13,990 against 14,869), where it was about -14,000 to -54,000 before the grant, the advance and the free laboratory. It is slow at first (negative until day 90) and the target of "a little better than a jobber" is not reached, but it is close.
- **The risk is the lenders.** The bot borrows when short and never repays, so Grenzstern's collectors close the game in about half the runs. A player who repays is not in that position. This is a bot habit, not proof of a design fault; a bot that repays when it passes a lender would show the true rate. **Not done.**
- **Working the nearest ground (`local=1`) ruins the botanist** (-122,000, 46 of 60 killed): the near worlds are poor. Left as it is; the game does not push a player to it.
- No change was made to prices or rules.
