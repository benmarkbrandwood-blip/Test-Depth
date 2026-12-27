# G51: peril (harder endings, warp bombs, ruin)

Operator's request 2026-12-27 after the bot audit (`docs/audit-bots-2026-12-27.md`): more ways to lose, tied to how
the ship and crew are kept. Checklist: `docs/todo-deaths-2026-12-27.md`. Code: `game/core/peril.gd`. Numbers and ending
words: `game/data/peril.json`. Nothing here happens before the spy case is closed (`game.chapter` empty), and saved
games can be loaded again after any of these endings.

## Neglect
`matters.peril.neglect` (0 to 18). On every docking: plus 1 if any fault is broken, plus 1 more if morale is 0; with
nothing broken it falls by 2 (3 if morale is 3 or more). "Gross" is 12 or more (a dozen dockings of neglect). The crew
warn at 8 and at 12 (`neglect_warning`), and again after the count has dropped below 6. (First tuning, gross at 6, ended
every bot game by day 14 to 40: see `docs/audit-bots-peril-2026-12-27.md`.)

## Lost in warp (A, B1, B2)
- Leaving on a trip with gross neglect: a chance of 3 percent per point past 11 (plus 5 if morale is 1 or less), at most 25.
  Hit: half the time "vanished" (the ship never comes out), half "trapped" (out beside a star, drive dead).
- Jumping in a duel, or surfacing on a quarry in a hunt, with gross neglect: 2 percent per point, at most 15, same two endings.
- A hunter that comes out right in front of the ship in a duel: with neglect 5 or more, 5 percent per point (at most 40), the ship is "swallowed".

## Warp bombs and long hunts (C)
- After the Waking, a hunter's dive may drop a warp bomb each turn. Story stage (0 to 5: Waking, passenger, first Moon,
  all Moons, three worlds released) sets the chance per turn: 0, 8, 16, 28, 45, 70 percent. Sporadic at first, routine late.
- A bomb adds heat (2 if something is broken) and search (2 if morale is 2 or less), and shakes the hole. Three bombs close it
  (two if something is broken, one if both): the ship is thrown out and the dive ends as "found" (a duel).
- First bomb is explained in the news line. Drone waits and chord holds drop none.
- Some hunters linger: the dive lasts 18 turns, not 9 (chance by stage 0, 12, 22, 32, 45, 60 percent). Heat must be vented.

## On the radar (operator, 2026-12-27)
As the ship goes on with the main plot it comes to the notice of the Demons and the parasite leaders, and they send hunters
and warships after it as it goes about its business. Story stage (the same 0 to 5 as the bombs) sets the chance that any
ordinary departure draws one: 0, 8, 14, 22, 32, 45 percent; from stage 3 a third of them are warships (`radar` in
`data/peril.json`, `Peril.radar`, called in `Jobs.travel` after the older hunter rules). Each one is a silent-running dive
halfway along the run, with bombs and possibly a long wait, then a duel. Bots can fake a stage with `stage=N` (`Peril.forced_stage`).
Measured in `docs/audit-bots-peril-2026-12-27.md`.

## Fights (D, G)
- A bad fight (lost, or a crewman knocked out) is noted. For 4 days after it the next fight finds the crew
  tired: their strength is halved, and from the third turn they give out and leave the Captain alone. If that fight is
  lost the Captain is surrounded: ending "surrounded".
- Every fight takes a shift (won) or two (lost or badly hurt). In port time passes properly (wages, jobs); under way it never runs past something due.
- A doomed fight (`why: doom`) has the Captain alone against several, with no door out; it always ends as a loss and the game ends.

## Debts (E)
- The bank taking the ship (a day after its date) now leads to a doomed fight, ending "ambushed". Before the spy case closes it is still just "impounded".
- Shark debts together of 20,000 cr or more: a demand with 3 days to bring it under; a second demand; then "Oh well, shame.
  I'll have your ship, then. I hear it's special.": 40 percent the ship is found, knocked out of subspace and boarded (ending
  "boarded"), otherwise a doomed fight (ending "ambushed"). Paying it below 20,000 clears the demands.
- Sharks are paid in any port once they have caught up with the Captain once (`debts.<who>.met >= 1`).

## Wealth (F)
- At 15,000 cr and more the bar-thief chance (15 percent) rises 5 points for each further 15,000 cr, to at most 40 percent.
- Each robbery also hurts the Captain (two days laid up). The third within 25 days: ending "wounds" (dies in the medical pod).

## Pictures and clips
`images/events/ending-<outcome>.webp` for vanished, trapped, swallowed, ambushed, boarded, wounds (surrounded uses ambushed). Clips
`story_ending-*` (model: vanished, swallowed, boarded; push-ins: trapped, ambushed, wounds), mapped in `tools/video/make_videos_json.py`.

## Tests and bots
`test_peril`, `test_bombs`, `test_doom` in `game/tests/run.gd`; `ONLY_TEST=test_name` runs one test. Bot: `duo=kidnapper+bounty duo_days=15`.
