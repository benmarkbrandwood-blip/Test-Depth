# To do: check that every clip matches its picture and the thing it stands for

**Librarian type:** todo

Raised by the operator, 2026-12-26: killing a hunter played the wrong ship vanishing (the rough orange raider, not the hunter).

**Cause found:** `events/duel-destroyed` and `events/duel-disabled` were mapped to the raider's collapse and vanish clips (`tools/video/make_videos_json.py`), but the duel's foe is the hunter. Fixed for the clips (hunter versions made from `things/hunter-black`, `passage_collapse_hunter`, `passage_vanish_hunter`). **Still open:** the still pictures `events/duel-destroyed` and `-disabled` show a grey broken ship, not the pale hunter; redraw them from the hunter, or draw the hunter into them.

**Checked 2026-12-26 (operator's own pass found the raider clip after a won duel):** the mapping now sends `events/duel-destroyed` to `passage_collapse_hunter` and `events/duel-disabled` to `passage_vanish_hunter`; both `.ogv` files exist and are listed in `videos.json`. The wrong-clip bug is DONE. The operator's pass counts as the watch-through for the duel, scanner and voyage clips; the rest of the checklist stays open. The two still pictures are redrawn (2026-12-26) to show the pale hunter (`events/duel-destroyed`, `events/duel-disabled`, with new push-in clips), so the duel is DONE.

**Pass to make (by watching, not only by test):**
1. For each clip mapped to a picture, the ship, person or place in the clip is the same one as in the picture and as in the game's other pictures of it (the hunter, raider, patrol, the player's ship, the five Moons, each face).
2. The names in `make_videos_json.py` extra maps (`add(...)`) point at the right clip: duel, scanner room, lanes open, fold-in and out, voyage kinds.
3. Arrival clips (`arrive_X`, `come_X`) show the same ship the game uses for the player.
4. Faces: the clip's person is the picture's person (a keyframe mix-up would show).
5. Moods: face looks (`@angry`, `@nod`, `@smile`, `@terse`) fit the situations that choose them (`Pages._face_look`).
6. Add a test where it can be checked by code: for example, that a clip's file name contains the same ship kind as the picture it is mapped to (a list of pairs in `tests/ui.gd`).
