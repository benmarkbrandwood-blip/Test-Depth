# G19: Botanicals, the biosample career

**Librarian type:** plan
**Status:** written 2026-12-17, not built. Asked for by the operator on 2026-12-17: "botanicals can be a career; travelling to far off planets and collecting bio samples then selling for $$ to industrial tech type worlds."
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
| B3 | Screens, order words, Ship page lab view | to do |
| B4 | The `botanist` bot and the balance run, recorded here | to do |
| B5 | The eight pictures | to do |
