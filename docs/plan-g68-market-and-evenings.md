# G68: a market you can read, the places in each system, and more kinds of evening

**Librarian type:** plan
**Status:** built 2026-12-30, with pictures and clips for the evenings (42, see below); released in 0.1.7

## What was asked (operator, 2026-12-30)

> the night on the town looks good. Sometimes it can be coffee, bar for drinks, VR games, a walk in an observation room to look at nebulas or moons, gardens.. sometimes nothing should show at all, just a notice. Please make the new images, still videos and ai model videos. Hmm, for the jobs from the bar with multiple locations, just say, "might be on the way to your location". Also, can we organise the market into a more easy - to -read table or holographic menu? it is difficult to see what's cheap where etc. Keep the same info that's currently in the markets though, and the current info and pics, movies. by small text for place names, I meand a list of places in a system when in the system (zoomed out) map. maybe this can be with a window that open on hover, but it would help the player see which locations are in a sytem on the zoomed out map.

## Rules

- Nothing changes the game: no new saved state, no dice. The market shows only what it showed before.
- The page is about 800 pixels wide at 1280x720, because the messages stand beside it. The market has to fit.

Added the same day:

> ensure the main plot will catch up with the player if they're ignoring it. brandt can sends them a message via message bouy that comes to them at locations (bar, dock) that reminds them what they should be doing or where they need to go. Same for the choir tasks. I'm not sure we added that last time.

## Steps

1. **Market** (`_stalls`, `ui/pages.gd`): a lit board with a row for each good. To buy, to sell, what's usual for each, what's aboard and what was paid, the best price seen elsewhere and where, and the buttons. Cheap goods are green and say "cheap"; good prices are amber and say "high"; both are listed in a line above the board. Picture, film, stallholders, travellers and finds are as before.
2. **The chart of the lanes** (`ui/lane_view.gd`): pointing at a system opens a panel with its places, and what you want at each. The names on a system's own map are back to their old size: G67 had made those small by mistake.
3. **Bar work with several places** says only "Might be on the way to your location." The list of places somebody is known to go, which G67 added before the work is taken, is gone again. Work with one place to go keeps its full hint.
4. **Evenings:** 16 more (coffee, a game booth, the observation room, the gardens), one for each person, so everybody has three. One night in four has no card, only a line.
5. **Pictures and clips:** one picture for each evening (48). Each has a push-in (`still_night_*`) and a clip from the video model (`scene_night_*`), which take turns.

6. **A message buoy** (`Comms.buoy`, `_buoy` in `ui/pages.gd`): after 12 days with nothing moving in the story, one is waiting wherever the ship docks, on the Dock and in the bar, with what is wanted, where, and a button to show it on the map. It gets plainer after 24 and 40 days. A line on arrival says that it's there. It never takes time or money, and never ends anything.

### What the buoy put right

Half of this was there from G33, on the Dock only. In practice it stopped in chapter 4: the check left out any game where a host had been taken, and that stays true for good, so nobody was reminded of anything in the Moons, the Choir's errand or the seven worlds. Now:

- Brandt goes on writing after the first Moon is met. The ship's own line stays as well.
- The Choir send their own about the cold place, once their errand is done.
- A host left in the brig is asked after, before and after the examination.
- A step in a Moon's trial, a release (or a failed one) and a step of Part 2's work now count as something moving. They only set a date that nothing else reads.
- Nobody asks for anything between the wave and Part 2. In Part 2, Brandt writes as a friend, with no hurry.

### Changed the same day, after the operator looked at the screenshots

- The card shows one person, not two, and comes up about one time in three. Otherwise there's a line, and there are 12 of those now.
- Six evenings are gone, with their pictures and clips: the four in the game booth (Rauth, Haro, Krol, Oyelaran), Haro's sweets and Rennick's popcorn. They made grown officers look small. **Rule for new ones: a crew member off duty is still somebody you'd trust with the ship.** Warm and funny is fine; childish, goggling or playing with toys is not. 42 are left.

## Notes

- `hf-mcp-server` was missing because it had been set up for the project's old folder, and that setting didn't move with the project.
- `tools/pictures/draw_local.py` draws with the same picture model on this computer.
