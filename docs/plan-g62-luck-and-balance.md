# G62: luck, danger by setting, and money that can pay for the story

**Librarian type:** plan
**Status:** Stage 3 — built, being balanced and tested (2026-12-28). Nothing here is in the 0.1.2 packs.

## What was asked for (operator, 2026-12-28)

- "a mix of death or game fail rates from all causes, more for harder diff settings", with the game "consistent, varied, nuanced"; some jobs harder than others, and "an element of luck for replayability".
- "a balance between richness and debt, which can fund the main storyline jobs which shouldn't pay that much".
- Luck "less often on hard". A random problem that forces the ship out of warp, "so the deadline for a contract isn't met". Perhaps "only some jobs are available at every location visit on hard".
- "don't just tune what's there; we can add stuff too", with new pictures and videos, and the player's ship kept the same.
- "relic hunters could get a disease now and then."
- A final bot test: about 30% of bots reach a set day on Hard, and more on Easy.

## What decides whether it works

1. A death must come from something the player could have seen coming. Every new danger is either announced with a choice, or follows from a state the screen already warns about.
2. The bots must play sensibly, or the numbers measure the bot. Several older results did (see the audit).
3. Rolls for the new events are made from the game's seed, the place and the day. They leave the dice stream alone, so a saved game reloads to the same result.

## What is built

| Part | Where |
|---|---|
| Dangers scaled by setting: thieves, robberies survived, late interest, enemy strength, hunters' reach, neglect, boarding | `game/data/peril.json` "settings", `game/core/peril.gd` |
| Savings at Quillon Bank: money a thief can't take, for a fee | `game/core/money.gd`, `game/ui/finance_view.gd` |
| Five random stops in the lanes, each with a slow safe answer and a quick risky one | `game/core/chances.gd`, `game/data/chances.json` |
| Four lucky breaks, commonest on Easy | the same |
| Fewer jobs on offer on Normal and Hard, never none; faction and bar jobs always stay | `game/core/jobs.gd`, `rules.json` "job_board" |
| Another crew at a relic site: share the find, or fight for it | `chances.gd` |
| Dig sickness at relic sites, dealt with on board by a medical bay | `chances.gd` |
| The medical bay can be bought: a crew is fit again a day after a fight instead of three, and patching up costs half | `game/data/pods.json`, `peril.gd` |
| Pay by setting for warrants, plants, relics and prize orders | `rules.json` "career", `orders.gd` |

Merchant crews fight at the same strength on every setting; only people who come looking for the Captain are stronger on Hard.

## Pictures and clips

Eight pictures (`images/events/lane-*.webp`). The ship in them is the one cut-out used everywhere, laid over a new backdrop by `tools/pictures/ship_at.py`, so it can't change. The clips are made by script from those pictures with no video model (`docs/skill-video-clips.md`, 8e).

## Acceptance

- Alive at day 120, over all sensible styles together: Easy above Normal above Hard, with Hard at 30 to 40%. The random player is reported apart.
- No career near zero on Hard, and none safe on every setting.
- No single cause of death dominating.
- Buying ship improvements must not make a captain worse off.
- Checked on seeds not used for tuning, at least 100 games a setting.
- All logic and screen tests pass, and the operator's saves still load.

## Results

See `docs/audit-balance-2026-12-28.md`.
