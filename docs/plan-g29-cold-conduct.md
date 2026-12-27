# G29: chapter 2, Cold Conduct

**Librarian type:** plan
**Status:** built, steps 1 to 4 (save version 33). Design: `design-draft-main-plot.md` §2.

## Steps
| Step | What | State |
|---|---|---|
| 1 | Brandt's first brief and the first sighting | built |
| 2 | Other sources of sightings, from careers and bars; more leaders | built |
| 3 | Telling Brandt what is known, and the answer | built |
| 4 | The ship's records begin to disagree; the chapter closes | built |

## Step 1
- **Trigger:** the spy chapter is closed and 8 days have passed. A career is not needed. In any port, Brandt brings the brief to the Dock page.
- **Brief:** watch Governor Orrey of the Tollhouse (Vossen's Gap, Arc Concord).
- **At the Tollhouse, one way of watching:** ask among the gate clerks (80 cr; talk; the gate has no bar), watch from the dock (a day; seen), or listen from under (a day, and the Concord notices; picked up). Each gives a different fact of the same conduct.
- **Kept:** the fact goes in **the file** on the Jobs tab, with where it came from. Step 3 needs two kinds of source.
- **No deadline, no failure.** No word of parasites or demons.
- **Code:** `core/dossier.gd`, `data/dossier.json`, a saved field `dossier`, save version 33 (older saves start with none).
- **Checks:** not offered early; each way gives its fact and its cost; saved and reloaded; old saves load; a chip for every action; the screen word tests.

## Step 2
- **Leaders:** Orrey (Tollhouse), Vant (Citadel), Sennet (Anvil), Pry (Envoy). The last three open once the first has been watched; one watching in person each.
- **From the Captain's own work,** once the brief is taken, at most one a day: a round bought in a bar near a leader; a message taken down (a followed ship or a drone), which may speak of any of them; cargo delivered near a leader.
- Every leader shows the same conduct. Which of them are hosts is rolled when it first matters (chapter 4); that step must add the merely cruel and keep saved files true.

## Pathways and telling Brandt (operator, 2026-12-21)
Knowledge comes by several roads, some through the player's own career, and is shared in conversation with the liaison.
- **More sources:** a statement from someone taken (warrant or kidnapping), a relic, a sample or find while collecting, and something picked up while following a wanted person or a ship. Messenger drones count under messages.
- **Telling:** docked anywhere, Brandt can be sent for and told what is new on a leader; each kind of proof gets its own answer. Two different kinds make a file that holds. A thin file costs nothing (changed from the design: it is a conversation). No wrong files yet.

## Step 4
- Once a file holds, the chapter closes at the next dock after the ship has been under, or six days on: a card, and lines on the console that do not add up (the ship's first doubt).
- Proof found in passing now goes first to a leader who already has some.

## Measured (test player, 30 games each, 90 days, 2026-12-21)
Files that hold, going to watch the leader asked for: job 23, trader 22, botanist 29, bounty, tracker, kidnapper, assassin and relic 30; median day 19 to 36. Without going: botanist and relic 0, others 5 to 30. 

After proof was made to gather on one leader (30 games, 120 days, going to watch): file holds / chapter 2 closed / chapter 3 reached: job 23/22/15, bounty 30/30/30, botanist 29/27/11, relic 30/30/30. The gaps are games where the ship was lost first; no anomalies.

The closing text of this chapter is a draft the operator has not read.

## Step 5 (operator, 2026-12-27): all four files must hold
A saved game closed the chapter on the first file that held (Vant), with Sennet at Anvil and Pry at Envoy never checked. Now
`Dossier.all_hold` (every leader's file holds: two kinds of proof, told to Brandt) is needed before `held` is set and before the chapter
closes (`core/dossier.gd` `tell`, `_close`). Proof found in passing goes first to a leader who has some but not enough, then to one with
none, and last to one already proved, so it spreads. The file page says which leaders are still to hold. Saved games already closed stay
closed. Bot check (bounty style, going to watch, 12 games, 120 days): the chapter closed in 11 of 12.
