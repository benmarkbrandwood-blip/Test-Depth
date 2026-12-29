# G67: jobs from here to there, the ship on the map, people on the console, and a night out

**Librarian type:** plan
**Status:** built 2026-12-29; the night-out pictures were finished on 2026-12-30 (G68)

## What was asked (operator, 2026-12-29)

> The ship console needs to know about characters we've met or heard of, and what we know about them.
>
> When i'm in a location a and I click on the map for location b, I want to see the jobs listed under the map page that go from location a to location b. whatever is being done now is unclear. i think it's showing me jobs in location b?? if so that is wrong. if not, how can it be made clearer? show the source and destination locations in the job? I also want to know which bar jobs are in the same direction as jobs that will be in the same direction that I'm already travelling, either for plot tasks or jobs. also when i click on show me the job location, it should show the ship position over the lanes (show an arrow on the lane, or when i zoom out, it should show me both systems the job and ship is in. pressing back should come back to the job.
>
> on the system map, show the place names in smaller text.
>
> Also, a night on the town should show one or more of the crew having fun. one or two crew would be fine. drinking, shopping, watching a fight, playing cards or roulette or other games of chance.

## What the code did

- The Map did list only jobs from the ship's place to the place picked. It called them "on offer here" while the player was looking at somewhere else, and said nothing at all when there were none.
- The chart of the lanes didn't draw the ship. Another system's map gave no sign of where the ship was. There was no way back to the job.
- Bar work never said where it would take you until you had taken it.
- The console answered any crew name with "crew movements are on the Ship page", and knew nobody else.

## Rules

- Nothing here changes the game: no new saved state, no dice. It is all read from what the game already has, so replays are unchanged.
- The console tells only what the player has been told. It never reads the spy case, a wanted person's true whereabouts, or who is behind Part 2. Somebody not yet heard of gets the same answer as a name that doesn't exist.
- Bar work says where somebody is *known to go*, never where they are today.
- The "in your direction" hints stay off on Hard, as before (Settings has the switch).

## Steps

1. **Jobs from A to B.** The Map says "Jobs from Haven to Rafe", says so when there are none, and lists the other jobs from here that go the same way. Every job says where it starts and ends. Names on the system map are smaller.
2. **Show on map.** The system map has an arrow on the lane that leads to the ship; the chart of the lanes draws the ship (an arrow along the lane under way), the way between, and rings the place picked. "Back to the job" returns to the same page at the same spot.
3. **Bar work in your direction** (`ui/job_hints.gd`): warrants, contracts, ships to follow, jobs heard of, relic sites and prize orders. Also new for all jobs: a job whose way goes *through* a place you have business at.
4. **People on the console** (`core/people.gd`): who somebody is and what we know of them, and "who do we know?".
5. **A night on the town:** a card with one or two of the crew enjoying themselves, chosen by the game's number and the day. Pictures `images/night/`, words in `game/data/night.json`.

## Results

Built 2026-12-29.

- Steps 1 to 5 are in the game. Tests: `test_people`, `test_ways`, `test_night_out`, and more checks in `two_jobs_page` (`game/tests/ui.gd`).
- On the console, "who is" somebody not yet heard of now gets "I have no record of anybody by that name", real or not. A test changes the spy, and who is behind Part 2, and checks that nothing the ship says of anybody changes.
- The crew can also be asked for by post ("who is the engineer?") or all together ("tell me about the crew"). A Moon gets its encyclopedia entry and where it is.
- Bar work now names all the places somebody is known to go, before it is taken. Before, you learned one or two of them only after taking it. It's a small help to the player.
- **Pictures:** the usual picture service wasn't connected. The same public service without an account gave three pictures and then its allowance ran out. One was refused by us (numerals on the table, goggles over the eyes) and two are used: `images/night/rauth-roulette.webp`, `rauth-hat.webp`. Everybody else is shown by the bar or night market they're at, and their portrait. A new picture needs only to be filed as `images/night/<who>-<what>.webp` (the names are in `night.json`) and put through `to_game.py`: the card finds it by itself. The descriptions to draw from are in `tools/pictures/night_prompts.py`.
- Rules for these pictures: no numerals (so a roulette wheel with plain coloured pockets, and cards seen from the back), no goggles off duty, and nothing that is evidence in the spy case.
