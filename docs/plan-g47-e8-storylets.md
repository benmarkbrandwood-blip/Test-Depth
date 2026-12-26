# G47 / E8: jobs as storylets (built 2026-12-26)

**Librarian type:** plan

From `docs/design-systems-expansion.md` R10 (jobs and gates as storylets), R12 (crew-gated options) and R15 (a heat and fuel profile for every job); FT1 in `docs/final_todo.md`.

## What was built
- **Crew-gated options** (`game/core/storylets.gd`, data `game/data/storylets.json` `crew_options`). Each kind of job that has a choice on arrival (cargo, smuggling, rescue, espionage, relief, medical, passage, courier, salvage, witness, favour) has two special options, each from a different crew post (First Officer, Engineer, Navigator, Security), written once per kind and paid as a share of the job's pay (`pay_percent`). They are added after the job's own options, so existing choice numbers are unchanged. Text says `{name}`, filled with whoever holds the post now (`Words.option_text`).
  - Shown only when the post is filled. If it stands empty (the holder died and nobody is signed) the page shows "(Name would know.)" and no chip.
  - **Not offered while the spy case is open** (`game.chapter` empty): the spy is one of the four posts, and what a crew member offers must not tell on them (R12's spy rule). From the case's close they are offered.
  - Legal moves and `Jobs.decide` honour it (`Storylets.usable`); a crew option that is chosen while its post is empty is refused.
- **Heat and fuel profile on every job** (`Storylets.profile`, `storylets.json` `profiles`, shown by `Words.profile` on the board and on the job in hand): days under (the route's days, over several legs for a job across a lane), fuel in cr, and heat from cool to very hot by kind of job (plain cargo, favours and relief cool; smuggling, snares, intercepts and raider hunts hot), with a short note. Heat here is how loud the work is, which is what draws a dive.
- Data checks (`game_data.gd`): every job kind has a profile; crew options have all fields, name a real post, and no kind has two from one post.
- Tests: `test_storylets` (run.gd), `storylet_screens` (ui.gd).

## Not done
- Jobs are still records in `jobs.json` with their `decision`; they were not re-cast as general storylets with qualities and callbacks (R10's Ship Log callbacks). The crew options and the profile are the part of R10, R12 and R15 that play needs.
- Boarding jobs keep their own scene.
