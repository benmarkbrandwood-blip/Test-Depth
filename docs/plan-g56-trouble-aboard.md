# G56: trouble aboard while running silent

**Librarian type:** plan

**Operator, 2026-12-27:** warp bombs can cause trouble aboard (fires, electrical faults, venting, a problem with the drive harmonics); sending crew to deal with it takes a turn while under; if morale is really low a fight between the crew is fine; leave the spy out of this.

**Status 2026-12-27: built** (`game/core/troubles.gd`, hooks in `dive.gd` and `hunt.gd`, `Troubles` page box in `pages.gd`, words in `words.gd`, bot sends the right post; `nosend=1` turns that off). A fight comes at most once a dive. Audit (24 games, stages 1, 3, 5, jobber and trader, with and without sending): no clear change in survival or money; troubles per game are higher when sending, because a mended trouble frees the slot for the next bomb.

## What it is
While a hunter is overhead (Silent Running), a warp bomb may start one trouble aboard. Each turn it stays open it costs a little heat or search. The player may spend a turn sending someone to it. A fight between two crew can start when morale is 1 or lower, with no bomb needed. Nothing here touches the spy case.

## Rules
- One trouble at a time. Hunter dives only (no drone wait, no chord-world hold).
- **Start:** a warp bomb that does not shake the hole shut starts a trouble with a keyed roll (`start_percent`), if none is open. A fight can start at the end of any turn under when morale is 1 or lower (`fight_percent`). A trouble shows the turn it starts and bites from the next turn.
- **The five** (`game/data/peril.json`, `troubles`): fire (heat), electrical fault (search on sweep turns), air leak (search every turn), drive harmonics (the next bomb shakes the hole twice as hard), a crew fight (search on sweep turns; needs two people aboard).
- **Worse with age:** from the third turn open the bite is one larger.
- **Sending someone** is an order with a post: `{"type":"order","order":"send","post":P}`. It takes the turn, like Run quiet but a little noisier on a sweep (`rules.dive.orders.send`). The right post fixes it for certain; another post fixes it by a keyed roll (`other_percent`). A fix that works ends the bite that turn. Posts with nobody in them are not offered; in a fight neither of the two fighters is offered.
- **Left open when the dive ends** (or when the player turns to hunt): if it had been open two turns or more, it costs what its `neglect` says (a little cash and/or morale). No faults are started, no crew die, nobody is hurt: the cost is small on purpose.
- The warnings on the order buttons (`Safe`, `Risky`, `Dangerous`, the search range) include the bite, so they stay honest.
- All rolls are keyed (`Matters.roll`), not drawn from the game's random streams, so existing seeds do not shift.
- Saved inside `game.dive.trouble` (whole numbers and short text). No save version change.

## Player text
Warp bombs come only after the ship has woken, so the guide and early advice do not name them. They say: "If something goes wrong aboard while the ship is under, sending someone takes the turn."

## Built when
Core (`game/core/troubles.gd`), data, the dive and bomb hooks, the Silent Running page, words, the bot (sends the right post), tests, then an audit at stages 1, 3 and 5 (`stage=`).
