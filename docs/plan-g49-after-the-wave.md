# G49: after the wave (built 2026-12-27; FT5)

**Librarian type:** plan

The operator's rule: the game goes on after the wave, with peace between the factions.

- Ten days after the wave (`chord.json` `peace_days`) the war is over. Every state marked `war` in `states.json` (war surge, blockade) ends at once, and none starts again; famine, strike, plague and harvest go on as before.
- A news card says so once (`war_over`, saved as `moons.peace`).
- Attention is spent after the wave: the Ship page says nothing watches the ship, and the war is running down or over.
- Code: `World.peace_day`, `World.at_peace`, and the check at the head of `World._day`. Test: `test_peace`.
- Not done: peace dividends in prices, patrols and the Command offers; a longer aftermath.
