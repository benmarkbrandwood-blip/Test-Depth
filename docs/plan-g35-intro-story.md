# G35: the intro told in pictures

**Librarian type:** plan
**Status:** built 2026-12-23 (text, screen and eleven of twelve pictures; the operator said to proceed). All text is my draft, for the operator to change. Panel 12 uses the existing subspace picture (`images/voyage/subspace.webp`) until the "space folds round the bow" picture of to-do T4 is made. Prompts and seeds: `tools/pictures/intro_prompts.json`; filed with `tools/pictures/record_intro.py`; data `game/data/intro.json`; screen `Pages.story`.

## 1. What it is for

Today the game opens on one page of text (`Pages.STORY`, with the wreck picture). The operator wants the war told first, in about twelve pictures with a few lines each: how it began, what both sides said, why Haldmark's first moves were forced, the destruction of the new ships, and the start of the game with only the Siebenschläfer left.

It must fit what the Captain is told. The Captain is **not** told about the parasites or the Demons (Command keeps them back). So both sides' speeches are ordinary war talk, and the only oddity is that the Concord's speaker is calm to the point of being empty, which the existing text already says of enemy leaders ("calm, cruel, without feeling").

## 2. The two speeches: rhetoric to write in (research, not to copy)

War is sold the same way by both sides, and the game should show that. The patterns, taken from the public record:

- **A hidden enemy of the people.** A danger that works by infiltration, whispers and false friends instead of open attack, so nothing can be shown and everything can be suspected. (Kennedy's 27 April 1961 address to the newspaper publishers named "a monolithic and ruthless conspiracy" working by covert means: [Miller Center text](https://millercenter.org/the-presidency/presidential-speeches/april-27-1961-president-and-press-speech).)
- **Encirclement and self-defence.** "We are surrounded; we want only peace; the first blow was theirs; to wait is to be ended; so the move we make now is a defence." The state of the 1930s and 1940s in Germany presented its aggression this way, again and again.
- **Then the call:** secrecy for safety, unity, sacrifice, a short war.

The game uses these as a warning about how war is sold, never as praise. Speakers are titles with no names ("the Speaker of the Union", "the First Consul of the Concord"); no real person, flag, party mark or slogan appears in a picture or a line. All wording is invented.

## 3. The twelve panels

Each panel is one picture and 2 to 4 short lines. Quoted lines are spoken. Order is the story's order.

| # | Picture | Lines |
|---|---|---|
| 1 | **The lanes.** A web of lit lanes between star systems, five tiny dark bodies far out on the edge. | A thousand years ago the five Moons withdrew from human affairs and banned thinking machines. Since then people have lived under rival powers, in a war whose causes no one can quite name. |
| 2 | **The ring.** Lanes closing in round Haldmark's systems, enemy fleets as small lights at the lane heads. | Haldmark is the smallest of the great powers and the proudest: yards, furnaces, and neighbours who one by one changed. Their leaders grew calm, and cold, and sure. |
| 3 | **The Concord speaks.** A vast hall, a lit lectern, a speaker in silhouette, rows of listeners. Calm. | *"We do not want war. We have never wanted it. But look at the map, citizens. Haldmark has sealed its yards and built in secret a weapon to end the peace. The free peoples are ringed by a power that hides its hand. We will not wait to be struck."* |
| 4 | **Haldmark speaks.** A smoky hall of workers under a high roof, a speaker in silhouette, a raised hand. | *"We are hunted, and the hunter has no face. It works by whispers and false friends, not by fleets. It is in our yards and our schools and our councils. Look about you: it is encircling us. A people that waits to be struck is a people that will not be here to wait."* |
| 5 | **The table.** Command's chart room, a map with three red marks at lane heads, officers in silhouette, faces away. | Haldmark's Admiralty had three days. The enemy's fleets were massed at three lane heads. The experimental ships were not yet ready. Whatever Haldmark did, it did first, or it did not do. |
| 6 | **The first move: the lanes.** A line of Haldmark warships across a lane mouth, a dark gap behind them. | The first order closed the lanes into Halden Gate and Cairn, where the yards are. Every ship stopped, searched or turned back. The Speaker called it "a wall for the peace". The Concord called it a blockade. Both were right. |
| 7 | **The first move: the declaration.** A city at night, every window lit, ships rising from the roofs. | At the sixth hour the Union declared a state of defence. Within the day the Concord declared war in return, saying Haldmark had struck first. Each side's papers printed the other's speech beside its own, so that people would see who lied. |
| 8 | **The jump.** Many enemy ships caught in a line at a lane head; some already gone in flashes of light, while other ships tear open the space in front of them. | Haldmark's second move was the oldest trick: come out in front. A ship that surfaces on a ship's bow collapses space and destroys it; one that surfaces behind it leaves it dead in space. Nine enemy ships were gone before the first alarm. |
| 9 | **The answer.** The same lane head, now dark and broken; wreckage; one Haldmark ship tumbling. | The Concord's answer was not a battle. It was a message to every yard: *"Haldmark kills with a weapon that breaks space itself. Find where they make more."* |
| 10 | **Yard Night.** A secret yard in an asteroid field; seven new hulls on the slips, a night shift, a party on the gantry. | At a yard deep in an asteroid field, seven new ships waited: hulls that could slip into subspace and hide. It was night shift. Someone had set a table with cake. |
| 11 | **The Event.** The yard burning, the hulls breaking up, bright points of bombardment. | Sabotage from inside and bombardment from out. The slips went one after another. Six hulls broke where they stood. |
| 12 | **The Siebenschläfer.** One hull going under: space folding round its bow, the ship vanishing as a submarine's hull goes under (but in space). Wrecks drifting behind. | One hull got away. Space closed round its bow and it was gone. It carried seven crew and orders it had not read yet. Then the existing orders page: *"Your orders come from Command, Captain..."* |

Panel 12 is also the first of the subspace pictures asked for in to-do T4 (entering subspace), so it is made once and used in both places.

## 4. Pictures

- Made with the picture skill (`docs/skill-images.md`): Z-Image Turbo text to picture, Apache 2.0, 8 steps. No lettering, no weapons held by people, nothing that looks like the sea, nothing that hints at the spy, no real person or symbol, no portraits (speakers are silhouettes, faces away or in shadow).
- One style line for all twelve, so they read as a set: the style used for the existing places (`docs/design-image-prompts.md`), dark, wide, slightly desaturated, with Haldmark in warm lamp light and the Concord in cold blue-white.
- Recurring things: the Siebenschläfer and the seven hulls. Make panel 10's hull and panel 12's hull from one reference picture first (skill: reference views before scenes).
- Cost: 12 pictures plus about 6 redraws is under one day's allowance (about 200 runs). Filed under `images/intro/NN-name.webp` and shipped to `game/art/pic/intro/` by the existing tool, each with its recipe.
- Credits: no new model, so `credits.json` needs no change.

## 5. How it is built

1. **Data:** `game/data/intro.json`, a list of panels: `picture`, `title`, `lines`. The text is authored; no model text.
2. **Screen:** `Pages.story` shows one panel at a time with **Next**, **Back** and **Skip the story**; the last panel leads to the existing opening page (`Pages.opening`). New game starts at panel 1. "Read your orders again" in Help still shows only the orders page.
3. **Skipping:** the operator's rule is that skipping the prologue is allowed. A "Skip" button on every panel. (Suggested: do not save a "seen" flag; it is per new game.)
4. **Missing pictures:** a panel with no picture yet shows the wreck picture, so the story can ship before all twelve are made.
5. **Tests:** every panel has a title, 2 to 4 lines and a picture name; no sea words (the SEA check in `tests/ui.gd`), no maker's wording (no "slice", "prototype", "not built"); the story page has the three buttons; Skip lands on the opening page; Next at the last panel lands on the opening page.
6. **Order:** text and screen first (one commit, with placeholders), then pictures over one or two days, each filed straight after it is made.

## 6. Open points for the operator

- The names: are "the Speaker of the Union" and "the First Consul of the Concord" the titles you want?
- Panel 8: should the player see Haldmark's jump trick shown on screen as a hint that the same trick is the duel in the game?
- Panel 10's cake: warm detail or too cute?
- Length: twelve panels is about three minutes. Fewer?


**Update 2026-12-24:** panel 12 now uses its own picture (the ship entering a tear of pale light, `tools/pictures/t4_prompts.json`), no longer the subspace copy.
