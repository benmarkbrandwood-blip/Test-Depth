# G75: the ship knows what to do next (2026-12-30)

Operator: "when we're on a plot task and I ask the ship console about what to do next, it should also know ... so it can also explain the job at hand? can that work for a non llm ollama installed version using keywords? when I asked it about the lab, it talked about the botany career but does not know about the plot task."

## What it does

- **No model is needed.** The console answers in code before the model is ever asked (`plan_told` in `game/llm/ship_voice.gd`), from words in `game/data/ship_voice.json`, "plan". A letter or two wrong in a long word still counts.
- **What next** ("what should we do next", "what now", "where should we go"): the next thing wanted, where it is and how far; anything that has to be settled first (under, stopped in the lane, a decision); the delivery in hand.
- **The plan** ("what's the plan", "what does Brandt want", "explain the task"): every step, done and to do.
- **The job** ("explain the job"): what it is, from where to where, what it still needs, and by when; with no delivery in hand, the story's work.
- **A word that belongs to the chapter** (laboratory, brig, second bay, medical bay, surgeon in chapter 4; files in chapter 2; trials, the package, the next world later) is answered about the chapter, but only while that part is open, and never when the line is about plants, samples or relics.
- The same words are used by the Dock, the Jobs page, the Officers' Mess and the console: `game/ui/plot.gd`, taken out of `pages.gd`.

## Rules kept

Nothing is told of work that hasn't been asked for yet. Before the ship has woken, chapter 2 has plain lines of its own. In the first chapter it gives the advice for starting out, and nothing depends on who the spy is. Asking never changes the game.

## Two hints that were wrong

- The ship and Command asked for "a brig and a laboratory" when one was already fitted, and Command said any yard could do it. They now name only what's missing, and the yard.
- With somebody in the brig and no laboratory, the hint and the Jobs page said to have the surgeon examine them, which couldn't be done. They now say the laboratory comes first.

Test: `test_ship_plan`.
