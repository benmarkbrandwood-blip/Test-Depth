# To do: showing the Demons

**Librarian type:** todo

Raised by the operator, 2026-12-26. Asked: have the Demons themselves ever been shown? **No.** They are only spoken of (the ship's lore entry, the Waking chapter, the Moons' talk, the endgame draft: they stand outside time and reset it). No picture, clip or scene shows one.

## The operator's idea
- Show a Demon as an upright, alligator-like being, **blurred in the video** (the video model's own faults used on purpose) so it looks not fully present in the world.
- It **comes for the player** in a few scenes, stalking the ship, with a message such as: "You thought you could subvert me? I am your God. You are nothing."
- Players who die early will wonder what it meant; the plot explains it later (the Demons stand outside time and cause the Resets).

## Notes toward a plan (not designed yet)
1. **When it appears.** The Captain is not told of the Demons before the Waking (Command keeps them back), so an early appearance is an unexplained omen. That fits the operator's intent (early deaths unexplained, explained later) but needs care: the first sighting should come only when the player is already in trouble, or at a rising count of the ship's **Attention** (it exists from chapter 6: `game/core/chord.gd`; effects beyond chapter 6 are listed as not built).
2. **How it stalks.** Reuse the hunter and scanner machinery: a contact on the Signals tab that does not behave like a ship, shown with the blur clip; it closes in as Attention rises; a final scene when it arrives (a death or a Reset, in keeping with "nothing in-world persists").
3. **The look.** Blur and flicker are kept deliberately: no weapons on anyone, no lettering in the picture (the message is game text, shown on the page, not drawn). Keep the tone of the existing rules: a being drawn to suffering, not warmth. Make it one picture (the being half-formed in a dark window or corridor) and two or three video clips (approach, blur out, present for a moment).
4. **The message** is game text, written once and checked for the wording rules (no making-of words). A short set of lines rather than one, so it does not repeat: the first sighting, a closer one, the last.
5. **Consistency.** Check against `docs/design-draft-endgame.md` (they stand outside time) and findings Round 3 (parasites are alien and the Demons' hands; Demons are drawn to human suffering).
6. **Cost.** Pictures about 3 to 4 runs of the daily allowance; clips are made locally.

Needs the operator's decisions on: whether the first sighting may come before the Waking; whether a sighting can end the game or only a Reset; how many scenes.

## Operator's decisions (2026-12-26)
- **Not before the ship's Attention has risen.** No sighting in play before that.
- **A closing sequence, shown after the game only** (on death or failure, never during play): an end reel of **10 parts**, and **how many parts are shown depends on how much of the main plot the player completed**. It is a success meter in film form.
  - Starts at **chapter 4**: from then on a death shows part 1, a vague, semi-present, blurred figure.
  - Parts 1 to 5: glimpses only, no words.
  - From part 6 the figure speaks, **one line per part** (the first line along the lines of "You thought you could subvert me? I am your God. You are nothing.").
  - **A win adds a last scene:** the Demon evaporating, saying "Nooo....!", then a "You have won" message.
- Players who die early see little or nothing and wonder; the plot later explains it (the Demons stand outside time).

## Plan sketch (to write as `plan-g46-demon-reel.md` when asked)
1. Map main-plot progress to a count of parts: chapters 4, 5 and 6 and the seven releases give the ten steps (to be tabulated against `game/core/chord.gd`, `moons.gd`, `passenger.gd`). The count is worked out from game state at the end, no new save field needed.
2. Ten pictures or one picture with ten clips of the being in increasing presence (blur to sharp), plus the evaporating clip for the win; spoken lines are game text over the clip, not drawn in it.
3. Where it plays: the ending cards (`ui/pages.gd` closed/ending pages and `Game.ending`), after the existing ending text, skippable, with the Videos setting respected. Deaths and failed endings only; winning endings add the final scene.
4. Wording: the ten lines (five spoken, plus the win line) go in `game/data/` and must pass the wording test.
5. Pictures cost about 3 to 4 daily allowance runs; clips are local.

## Built 2026-12-26
The after-game reel is built: `docs/plan-g46-demon-reel.md`. The win scene is shown when the wave goes out (built). **The in-play stalking idea above was dropped by the operator, 2026-12-26; do not build it.**
