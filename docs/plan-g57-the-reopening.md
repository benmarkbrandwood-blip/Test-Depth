# G57: the Reopening (what happens after the wave): plan only

**Librarian type:** plan

**Status:** plan, 2026-12-27. Nothing here is built. It follows `docs/plan-g49-after-the-wave.md` (ten days after the wave the war states end and none begins again). Written from the operator's questions of 2026-12-27 and two rounds with the free-workers council (advice, then devil's advocate), plus a web search on what keeps players of sandbox and trading games going after the story (notes in §8).

## 1. The problem

After the wave the story is over and the sandbox goes on, but today the world simply goes quiet: war states stop, everything else runs as before. A player who has just freed humanity finds the same jobs and the same prices. Nothing says the world has changed, nothing is left to want, and the ending's mood fades. The plan gives the long afterwards a shape: a changed world, a few warm threads to follow, one lasting outcome that depends on what the player did, and a way to finish by choice.

## 2. Tone rules (from the council and the operator's tone notes)

- Warm and determined, a market-stall mood. Freedom was won; do not undo it. No arc may say the war was pointless.
- **No alien invasion. No new layer behind the Demons. No depression.** (All three were advised against; the Demons are gone, and a grim slump would drain the ending.)
- Friction is allowed, but as dockside annoyance (fees, tariffs, rough bars, short supply), never as a new war.
- One sharp thread is kept on purpose so the world is not flat (§4.4).
- Every arc is told with parts the game already has: news cards, price states, patrols, bar gossip and rooms, job kinds, crew talk, rare scenes. Two people, part time.

## 3. What continues, always (the Reopening)

Ten days after the wave (G49) the Reopening begins. These run for everyone, whatever else happens:

1. **Retooling.** The yards that built war goods turn to civilian work. New price states in `states.json` (kinds that fit the current table: `retool` makes parts, alloys and electronics cheaper for a spell; `festival` makes luxuries and staples dearer at the place that holds it; `reunion` brings crowds and passages). The war warship (G50) and patrol hunters are not sent any more; patrols thin out.
2. **A smaller price of being known.** Notoriety fades faster (half the days); bounty work is scarcer, so careers that lived on the war need something else (a few new job kinds, §5).
3. **The Freed.** People who were hosts are home and hated or pitied. Bars show a few of them looking for work or for someone who will carry them home. Jobs of the kind passage and relief carry them (existing kinds, new text). This is the warm answer to "what do the parasites' victims do now". It also gives a use for the lab and brig pods that are otherwise idle.
4. **The Moons' small requests** (§4.1).
5. **The Choir falls quiet.** Its public singing has nothing left to sing against. The three Choir places go from song to a quiet routine of carrying messages for the Moons (this is how the Moons' requests in §4.1 reach the player). One faction changes its purpose without anyone dying.

## 4. The arcs

### 4.1 The Moons ask for little things (always on)
Each of the five freed Moons sends someone to a bar or dock asking for something small: a spare part, a rare good, a message carried to another Moon, a drawing delivered (Hollow draws). The reward is "favour" with that Moon, a small meter, and a keepsake line, a picture, or a one-off helpful thing (a lane chart, a free hold of something rare, a favour called in). The point is warmth and tiny goals, not diplomacy. No sovereignty, no colonies.

### 4.2 Faction mood (always on)
Each faction has one mood, one of content, uneasy or restive, moved by how the player and the world trade with it (share of the player's trade, relief jobs done for it, lanes it holds open). The mood changes prices a little, how strict patrols are, and what bars say. It replaces any idea of splitting factions into wings.

### 4.3 The Settling (one lasting outcome, chosen by what happened)
**Visible and earned (council check A).** From the first day of the Reopening the Notes tab and the dock board show a plain "Standing of the lanes": for each of four shapes, a score from the player's own dealings (share of trade, relief jobs, loans taken or given by each faction), with the last three things that moved it. No hidden tally and no random variance: the world owns the facts and the same dealings give the same outcome. The Settling comes **when one shape leads by a clear margin for ten days in a row, or on day 60, whichever is first**; a tie or no clear lead gives Open Lanes. A news card five days before says which way it is leaning ("Fixers are moving into the yards at ..."), so the player can tip it. In the first build it is not overturned once settled. The four:

| Outcome | What the player sees | What moves its score (to be tuned) |
|---|---|---|
| **The Open Lanes** (default) | No one leads. Prices stay lively; every faction's mood matters. | Trade spread widely; no faction clearly ahead |
| **Haldmark Coordinates** | Haldmark lends for the rebuilding and writes the rules: customs checks, tariffs, a standard tariff table, loans at fair rates. Others keep their names and markets. | Dealings and relief jobs for Haldmark and its allies |
| **The Syndicates' Dockside** | The Syndicates take the gap the war left: fees at some docks, fixers on the boards, more smuggling jobs and rougher bars. Never a war. | Dealings with the Syndicates and the Brokers; smuggling |
| **The Labour Compact** | The Union and the Guild win a charter: wages and docking cost more, repairs are cheaper and faster, strikes end. | Dealings and relief jobs for the Union and the Guild |

Faction mood (§4.2) does not pick the outcome; it sets how the chosen outcome feels in each place (a restive faction under Haldmark's rules grumbles and charges more at the counter). The Consortium (arms yards, idle after the war) does not win; its yards retool (§3.1). That is what makes the sharp thread in §4.4.

### 4.4 The sharp thread (kept on purpose)
A few people did well out of the war and do not like the peace: yard owners with idle yards, some hunters with no hunt. They are not villains and not a new war. They show up as a small number of job and bar scenes, once every 8 to 12 days of play at most: a request to "keep the lanes uneasy", a bribe, a sabotage of a retooling job. The player may refuse or take it, and **both cost something small** (council checks B): refusing earns a little faction mood and favour but a profiteer-held dock may close its berth for a day or two; taking it pays well but puts the ship "under scrutiny" for a few days (patrols stricter, bar talk hostile) and costs standing with the faction it harms. The thread ends when the Settling does.

## 5. New content needed (small)

- A few new job texts (relief to lanes that reopened; reunion passages for the Freed; a survey of quiet lanes; salvage of war hulks). Existing kinds and mechanics: `relief`, `passage`, `salvage`, `witness`, `courier`.
- New states: `retool`, `festival`, `reunion` (data only).
- News cards: about 30 lines (arcs, outcomes, Moon requests).
- Bar gossip lines per outcome: about 40.
- Pictures: a handful (a Moon's drawing delivered, a reunion at a dock, a lane reopened, a Settling scene per outcome). Not needed for the first build.

## 6. Crew futures and a way to finish (the two things that keep a player to the end)

1. **What next for each of the four.** After the Reopening each crew member has one scene about their own future: the Chief Engineer wants to open a yard; the Navigator wants to chart the quiet lanes; Security is tired; the First Officer is offered a post. The player may keep them, release them with a send-off (a replacement or mercenary comes), or help one of them start something (cost, a pay-off later). These are scenes and choices; they cost no new systems.
2. **The Captain's retirement.** At any time after the Settling the player may retire: a closing page with the deeds (§7), money, the outcome of the Settling, and a few lines for each crew member. It is a soft ending by choice, with the option to go on. It gives closure and a reason to start again as another career.

## 7. The Ledger (a reason to keep going)

A list of about 14 deeds on its own tab or the Notes tab, each small and seen: carry a request for each of the five Moons; touch every one of the 13 systems at peace; bring a Freed person home; be known in each faction as content; clear a debt; keep the same crew for a year; and so on. A deed pays a small keepsake (a line, a picture), not power. It is a checklist for players who want one and costs nothing to ignore.

## 7a. Projects (the repeating goal; council check C)
The council's strongest point: once the Ledger is ticked and the Settling has landed, there is nothing to spend money or time on. The game has few sinks for a rich captain. Add **Projects**: things the player can fund at a place that change the world a little, repeatable and scaled by cost: sponsor a festival at a place (the `festival` state and a news card, crowds that pay better for luxuries); fund a lane beacon (a lane is a day shorter for everyone, shown on the lane chart); found a crew academy (cheaper, steadier hires and better fighters); put a garden on a Moon's place. Each costs a sum that grows with the number already funded, has a picture or news card, and is listed in the Ledger as a "made" deed. This is the long-run loop for a veteran, and it is a money sink that does not bring power back into the sandbox.

Also (council check C): after the Settling a slow **rhythm of neighbourhood needs** keeps coming from the existing state director, now with civilian text: a short supply of something at one place, a strike that ends, a lane reopening contract, a refugee passage, so the ship stays useful as a mobile utility. These are new texts for existing states and job kinds, not new systems.

## 7b. Holes the council found, and the fixes
- Retirement does not end the Ledger: the player may go on after the closing page, and deeds still count. "Keep the same crew for a year" counts a crew member released with a send-off as kept until they leave; the deed is worded "for a year of the Reopening" and is skipped if the player chooses a release.
- Crew futures read differently under each outcome (one line each: the engineer's yard is cheaper to fit out under the Labour Compact, and so on), so they do not clash with the Settling.
- The Ledger's visit-all-13-systems deed is fine over any time; retirement does not remove it.

## 8. What the search said (anecdotal, not research)

Reviews and forums on sandbox and trading games agree on a few things: players stay for varied activities rather than one grind; progress they can see; a world that feels populated and not sparse; and small events that break up repetition. Players complained about empty sandboxes ("plenty of sand, not enough toys") and about trading as a bare grind. Design pieces on endgames say much the same: harder content is not an endgame; an endgame needs something that turns a veteran into a participant, and an ending with no ongoing mechanics or content has an expiry date. Faction pieces favour several dimensions over one good-or-evil number. This plan answers those with variety (the new job texts), a populated feel (Moon requests, the Freed, bar gossip), visible progress (the Ledger), a shape (the Settling) and an exit (retirement).

## 9. Risks

- **Too soft.** Mitigated by the sharp thread (§4.4) and by dockside friction in the Settling outcomes.
- **Outcome feels random.** The tally must be legible: the Ledger and the Notes tab show how each faction's mood stands, and the Settling's card says why it happened.
- **Content cost.** The 30 news lines and 40 gossip lines are the main work; the arcs can be cut to 4.1 and 4.3 and still stand.
- **Spoilers.** Everything here is after the ending. The guide and early advice must not mention it.
- **Save and tests.** Store under `game.matters.after` (whole numbers and short text); no save version change expected. Tests: tally and each outcome, the Moon favour, the retirement page, no arc before the wave, wording scan for banned words.

## 9a. Council check, 2026-12-27 (summary)
Three of four providers answered. Agreed: the Settling must be legible (done in §4.3); the sharp thread is about right if refusing also costs something (done in §4.4); retention is thin without a repeating loop and a money sink (§7a); and the cheapest first slice is the Reopening, the Moons' requests and a visible standing of the lanes. Not adopted: a battle-free decommissioned fleet display, and "legacy characters" after retirement (out of scope).

## 10. Build order (when started)

1. State and tally in `game.matters.after`, with the visible "Standing of the lanes" and the five-day warning; the `retool`, `festival` and `reunion` states; the Reopening's news cards; thinner patrols (data and a little code).
2. The Moons' small requests and the favour meter.
3. Faction mood and the Settling with its four outcomes, effects through prices, patrols and bar lines.
4. The sharp thread; the Freed in bars and passage jobs.
5. Crew futures; the Ledger; retirement.
5a. Projects and the rhythm of neighbourhood needs (§7a).
6. A bot pass: the bots reach the wave rarely; use the plot bot's end-state and a forced `freed` flag to run each outcome for 120 days and check money and deaths.
