# G11: pictures in the game

Asked for by the operator (2026-12-14): work all the new pictures into the game, with composite
pictures such as crew in the ship's rooms. Sources are under `images/`; recipes are in
`game/art/pictures.json`; how to add more is in `docs/skill-images.md`.

## Files

`tools/pictures/to_game.py` copies the pictures the game uses, made smaller, into `game/art/pic/`.
Reference views and review sheets stay out of the game. Run it again after changing a source.

## Where each picture shows

| Screen | Picture |
|---|---|
| Start menu, opening story | the ship; the wrecked station |
| Dock | ship at the port and the port's dock hall; the wreck when adrift; the voyage while travelling; the target ship during a boarding; the recycler broken or patched; a face for each replacement offered |
| Departing | the ship against one of the voyage backdrops (replaces the drawn shapes; same rule for which) |
| Market | the market hall |
| Money | the two lenders |
| Ship | the chosen room, empty; below it what an inspection of that room found, once inspected |
| Ship map | the chosen room, empty |
| Crew | the face (the replacement's, once hired); the person at their post; the locker, and after a search what was in it |
| Officers' Mess | everyone aboard, in the mess |
| Helm | the hunter or the messenger drone; whoever is on the EAR, in the Signals Room |
| Ending | the brig |

Composites are laid together on screen (`game/ui/scene_view.gd`): a room picture with the crew
cut-outs over it, so hired replacements and empty posts are right without a file for every case.

## Spoiler rules

- A picture of evidence shows only when a note the player holds says it: an incident scene and a
  trace after `inspect`, a locker's items after `search`.
- No picture is chosen from who the spy is.
- Room pictures on Ship and Ship map have no people: who is where is what the player must work out.
- Crew appear only at their own post (by job title), in the mess (everyone aboard) and on the EAR
  (`Dive.on_array`). Never in an incident picture.

## Not changed

No game rules, save format or dice. Incident pictures are matched by the report's wording to
`picture` in `data/spy_case.json`.

## Checks

`game/tests/run.sh`, plus in `tests/ui.gd`: every picture the screens can ask for loads; nothing
about an incident or a locker shows before its note; departing still changes nothing.

## Still to redraw (2026-12-15: the picture service was timing out)

Z-Image Turbo, 1536x864, then `tools/pictures/ship_at.py`, `tools/pictures/to_game.py`, tests.

- `places/saltmere-station` (seed 1123). Now a harbour on a sea, not a station. Prompt: a water
  trading orbital station floating in vacuum, round white water tanks, blue-green habitat rings,
  docking arms, a small blue planet far off; no sea, no boats, no ground.
- `places/sanctum` (seed 1124). Now a chapel on a moon. Prompt: a monastery orbital station, stone
  cloister and bell tower on a free-floating metal platform, a pale moon far off; no ground.
- `rooms/rec` (seed 1125). The games box stands open, which could read as a clue. Prompt: the same
  room with one closed games box, lid shut, no cards.
