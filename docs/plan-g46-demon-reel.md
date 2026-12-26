# G46: the Demon reel, shown after the game (built 2026-12-26)

**Librarian type:** plan

From the operator's decisions in `docs/todo-demon-appearance.md`. A figure is glimpsed in **ten parts**, shown only after the game ends, never in play. How many parts the player sees depends on how much of the main plot was done by the end; from part 6 it speaks, one line per part; a win adds a last scene (the figure coming apart, "Nooo....!", then "YOU HAVE WON").

## How the parts are earned (`game/core/reel.gd`, worked out from the game as it stands; nothing is saved)
1. The passenger chapter has begun (chapter 4). 2. The host is dealt with. 3. Hollow met. 4. One of the four trial Moons met. 5. All four trial Moons met. 6. One release (chapter 6). 7. Three releases. 8. Five. 9. Six. 10. All seven (freed).
A part counts only if all earlier ones do. Before part 1 (a case lost in chapter 1 or 2) the player sees nothing.

## What is shown
- Ending page: a button "What followed" (`ReelStart`), then parts one at a time with Next (`ReelNext`), Skip or Back to the end (`ReelEnd`).
- **The look (operator, 2026-12-26):** in all ten parts the ship's room is seen clearly (a different room each part: bunks, mess, cargo, keel, rec, chart, signals, captain, control, control). The figure, a humanoid with reptilian features in a dark uniform (`events/reel-figure`, Z-Image-Turbo seed 5301, cut out by `tools/pictures/reel_cutout.py`), is the only thing that changes: in part 1 it is a pale, blurred, flickering shape with trails that crosses a long way through the room; each part it is sharper and more solid and moves less; part 10 stands still, solid, facing the viewer. The win scene is the solid figure in the control room coming apart into golden sparks. The keystone pictures are composites made by `tools/video/reel_compose.py` (the figure's cut-out pasted into the room picture, blurrier in the early parts: this is the only use of the cut-out); the **clips are made by the video model** from those keystones (`reel_compose.py --keys DIR`, then `gen_clip.py` with a prompt for each stage: a ghostly figure drifting through the room and brushing things in passing, then a semi-transparent one walking and touching a surface, then one nearly still and more solid, then a solid one turning to stare, and for the win the figure coming apart into golden sparks). The figure may morph a little in the clips; that is wanted, a being not quite physical showing itself in the world. Pictures `events/reel-1` to `reel-10` and `reel-win`, clips `story_reel-N`.
- Lines (`game/data/reel.json`): part 6 "You thought you could subvert us." (plural throughout: there are several of them, operator 2026-12-26; part 9 "We are your gods. You are nothing.") to part 10 "Begin again, little ship. We will be waiting." Win: "Nooo....!".
- The win scene is shown when the ending's outcome is in `reel.json` `wins` (`free`). **No ending sets it yet**: the ship's consent and the other endings are not built (`docs/design-draft-endgame.md`), so the win scene waits for that ending.

## Left
- The sighting of the figure during play, once Attention has risen (the operator's first decision), is not built: a contact on the Signals tab and the stalking scenes.

## How the clips were made (2026-12-26, after the operator's review)
- Parts 1 and 3 to 5 are model clips from composite keystones (the figure pasted into the room, blurred); part 2 a whitish blurred figure walking; 6 a blurred figure walking across the chart room; 7 the reptilian figure in paler clothes turning and walking through the wall (`tools/video/reel_keys2.py`); 8 and 9 model pictures of the face and of the body (`events/reel-8`, `reel-9`); 10 the realistic figure walking and breaking up. The reel's order swaps what was made as parts 2 and 3.
- The win scene is 19 keystones (`tools/video/reel_win_keys.py`: the figure blurred a step at a time into a pale drifting cloud, its parts hardly parted, thinning to the empty room, with the blue overlapping rings of the harmonic wave (as in `events/wave`) spreading through the room throughout: it can no longer exist in this space because the Moons' harmonic waves have changed the harmonics of three-dimensional space; not a dismembering, operator 2026-12-26) linked by `tools/video/gen_link.py` with `--neg` replacing its no-morphing negative prompt, which would forbid what the scene needs. The model is allowed to morph: a being not quite physical.
- `reel-figure` / `reel-figure2` are only the sources the cut-outs come from (`tools/pictures/reel_cutout.py`).
