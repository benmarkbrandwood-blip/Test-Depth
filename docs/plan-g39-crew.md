# G39: crew management (to-do T5, first part)

**Librarian type:** plan
**Status:** first part built 2026-12-24.

## What it is
Small troubles come up among the crew (`data/matters.json`): taking more than a ration, bunk lights kept on, cleaning let slide, maintenance rounds skipped. Each day there is a 14% chance of one beginning (never more than two open), on a crew member aboard, shown in the day's news and on that person's page of the **Crew** tab.

- **Left alone**, a matter festers: every third day morale falls by 1.
- **A quiet word** (70% to work) or **a firm one** (55%; if it fails, that person's trust falls by 1) can be tried once a day per matter. Settled, morale rises by 1.
- **A friendly word** given before there is trouble keeps that person out of trouble for 10 days.
- The dice are a pure function of the seed and the day: no random stream moves, so nothing older changes. `matters` is a new optional save key (default empty); no version bump. The golden save was rewritten for it; older-save tests ignore it, and the older tests set the daily chance to 0.

## Not built
Talking to two people together to settle a quarrel; checking rooms (door logs, the food dispenser, bunk records) to find a matter before the crew report it; matters that spill into the ship's faults.
