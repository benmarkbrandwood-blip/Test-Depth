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

## Second part (2026-12-24): hidden troubles, looking over rooms, quarrels

- A trouble now begins **hidden** (`known: false`). The crew report it after `notice_days` (2) days; until then each fester costs morale with only "The ship is ill at ease, and no one will say why." So an active Captain gains by looking.
- `check_room {post}` (once a day, any post aboard, under way): looks over the room, door log, food count and bunk record. Finds a hidden trouble that involves that person (`matter_found`, with a line per kind) or reports nothing amiss (`room_clear`).
- A new kind, `quarrel`, involves two people (`with`). A quiet or firm word with either one works poorly (35% / 25%); `bring_together {post}` sits both down and works well (80%, morale +2). All other kinds are unchanged. Failure costs the day; a failed firm word still costs trust with the one spoken to.
- Old saves: an entry without `known` counts as known.
- Tests: `test_matters` (hidden trouble offers no word, either party's room finds a quarrel, one look a day, both names in the line, the two together settle it, reports come out in time).
- Not built: a crew member bringing a quarrel to the Captain unprompted; matters in port.
