# G34: the Moons' gifts and chapter 6, the seven releases

**Librarian type:** plan
**Status:** built 2026-12-21 (operator: "build the gifts and chapter 6"). All story text is a draft. Numbers (cost, limit, three recalls) are my picks, to be tuned in play.

## Gifts (`game/core/gifts.gd`, `game/data/chord.json`)
A gift counts once its Moon has been met.

| Moon | Gift | Effect |
|---|---|---|
| Hearth | power without waste | the heat limit under a hunter is 3 higher |
| Warden | leave to stay under | the search limit under a hunter is 2 higher |
| Ledger | a few days taken back | three recalls; each makes the job in hand 3 days younger (the late penalty counts from a later day). A chip on the Moons page, when a job is in hand and already past 3 days old |
| Mirror | the protocol | words only: the ship can speak the note (needed for the seven) |
| Hollow | the key | words only |

The limits are used by the dive (`dive.gd`), the hunt (`hunt.gd`), the console and the top bar.

## Chapter 6 (`game/core/chord.gd`)
- Begins when all five Moons have been met. The ship (or Brandt, until the first Moon) names the next world.
- Seven fixed worlds, one per system: Kilnholm, Slipway, Tarn, Tally, Farside, Verge, Tether.
- **A release:** arrive unseen (run silent; a world of the chord is a reason, shown on the course page), pay 500 cr of reactant, take the action "Hold the window". It is a dive in port (a hunter overhead, nine turns): if the ship is not found, the world is released; found, nothing is.
- **Attention** (0 to 10): +1 per release, +2 per failure; a dive at a world starts with the search at half the Attention. At 3 and more, hunters are on every departure. At 10 the day is closed over the ship: an ending card, back to the menu (a Reset).
- **Seventh release:** the wave. A card, the war begins to end, and the game goes on (the true ending: sandbox continues). Saved as `moons.chord.freed`.
- Saved in `game.moons`: `chord {released[], attention, failed, freed}`, `recalled`. No version bump (optional keys). A dive with `window` may be saved with the voyage empty.

## Not built
The ship's consent (Ship Mind level 4: "may I?"), the other endings (Seal, Ascension, Bargain, Stay Under, Haldmark Victory), a prepare job for each world beyond the charge, and pictures for the worlds.

## Also in this pass
A failed host raid keeps the unseen arrival, with one more guard each time (up to 3 more); routes cross the blockade silently and can end silent ("Follow the route, and run silent on the last leg"); the ship answers "where is the cold place" and typed orders go there; Help explains running silent.
