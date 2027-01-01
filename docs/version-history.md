# Version history

**Librarian type:** reference

One entry per released version, newest first. Rules: `docs/project-guide.md` ("Releases, versions and fault reports"). The version number is in `VERSION`, copied into `game/data/build.json` by `tools/release/build.sh`, shown in every fault report, and tagged in git as `v<version>`. To recreate a user's game on their version: `git checkout v<version>`, build with `tools/release/build.sh`, then load their report's save (the report holds the seed and every action; `game/tests/replay.gd` replays it). Never reuse a number for different contents.

## Versions

### 0.2.0 (2027-01-01), tags `v0.2.0`, `v0.2.0-build2`, `v0.2.0-build3` and `v0.2.0-build4`
Save format 40 (39 in the first build): older saves load, and a save from this version should not be opened in an older one. Packs: Linux, Windows, macOS (unsigned).
- Built four times on 2027-01-01, before anybody had been given one: tag `v0.2.0` is the first build, without G90; `v0.2.0-build2` has G90 but not the careers section of the guide; `v0.2.0-build3` has that, but little about the crew; `v0.2.0-build4` is the one in the packs.
- The player guide has a section, "Finding work in each career", and the ship's console gives the same answers (relics, following ships, contracts, piracy and smuggling are new there). The page about the crew now covers pay, morale, rest and hiring.
- Mining and gas skimming (G90, `docs/plan-g90-command-and-the-rigs.md`, spoilers in its first part): a trip out from 18 places in 12 systems, turn by turn, by hand or with a mining rig or a gas skimmer; 25 orders for ore or gas; two more careers that Command may offer.
- Passenger berths and the void liner can be bought, with 12 and 8 jobs of their own. If the ship goes under with passengers aboard, they talk about the drive, and more hunters come for 25 days.
- The decryption core pod is gone: the ship breaks in by itself. It could never be bought.
- Nobody knows who made the relics. Two lines said that the Moons did.
- After Ledger, Brandt and the Captain work out which of six people in Haldmark's upper ranks are being used, and it's settled after Warden (G90, spoilers).
- The Moons' work is their own (G89, `docs/plan-g89-the-moons-own-work.md`, spoilers), and no longer more of the ordinary jobs. For Mirror, three orders are caught from message drones that pass on any trip, which touches nobody's job; drones already caught in an older save count. Mirror then builds the ship a warp drive, and trips take half the time. What was found can be sent to Brandt. The order is now Mirror, Ledger, Hearth, Warden.
- New pictures and clips for all of it, and every pod can be looked into on the Ship map, like a room. The keel shows the new drive. New diary pages, and the ship can be asked about what was found (G89 step 6).
- For Warden, the ship breaks into the records at Glimmer, through three doors, and no relics are wanted (G89 step 5, spoilers). Where at least half the worlds of a system are ringing, a release takes seven turns and not nine.
- For Hearth, the Captain asks for samples on six worlds and from two animals, compares them in a laboratory, and gets one person aboard to be freed (G89 step 4, spoilers). A Hearth begun in an older save starts afresh, after Ledger.
- For Ledger, the ship breaks into two archives, at Brinehall and Buoy, on the same map as the hacking jobs (G89 step 3, spoilers). Ships' logs taken for Ledger in an older save no longer count.
- Hacking jobs: the ship goes into somebody else's computer, drawn as a map of lit rooms with a watchman going round, and the Captain guides it turn by turn, or lets it try alone. Twelve jobs, four of them lawful tests of a client's own locks, and a page in the guide (G89 step 2).
- A second test start, "Test Save: after Hollow".
- With a weak array, the crew tell you to search actively for a drone, and don't say that it has to be a guess.
- On a silent run, a short scan may hear the hunter coming, and the ship then starts further from it. Now and then the hunter hears the scan instead (G87, `docs/plan-g87-hear-it-coming.md`).
- One of the crew says what can be done here for a Moon's trial, or where to go for it (G88, `docs/plan-g88-the-right-work.md`, spoilers; its marks on other people's jobs went when the Moons' work became their own).
- What was heard from a ship you followed can be reported from the Jobs page as well as the bar, and from the Dock page when a trial is waiting for it; the crew say who to tell and where.
- On the ship's console, the list of what can be asked is behind a slowly pulsing red light, "Ship Console": hold the cursor over it.
- On a drone job, whoever is listening says what to do: listen first, then capture. If the Captain drifts away as if from a hunter, they say so.
- When there's nothing where the ship is docked for a Moon's trial, the navigator and the ship say where the nearest work for it is and how far, or how long to wait if it's coming round again here.
- Known problems: the new work has been played right through by test players on each setting, and its pages looked at, but not yet played by hand from Hollow to the end. The Windows and macOS packs have not been run by us.

### 0.1.9 (2026-12-31), tag `v0.1.9`
Save format 38, as in 0.1.4 to 0.1.8: older saves load. A save played on in 0.1.9 should not be opened in an older version, which knows nothing of the new jobs. Packs: Linux, Windows, macOS (unsigned).
- Trouble in the crew shows itself first: something is noticed, three people who could be behind it are named, and only their rooms can be looked over. The quiet word is offered once the Captain knows whose trouble it is (G79, `docs/plan-g79-trouble-in-the-crew.md`).
- On an ordinary trip too, a ship that has dealt with a hunter can go back under, and it arrives silent (G80, in `docs/plan-g78-back-under.md`). Buttons for running silent are dark red.
- Three quick saves, and a Save and load page with save points: date and time, game day and watch, and a comment (G81, `docs/plan-g81-save-and-load.md`).
- A Get ready page before every fight the Captain starts: how many are waiting, who goes, and how the sides stand. Up to four can go after a leader, and more of them bring out more guards (G82, `docs/plan-g82-getting-ready.md`).
- Chapter 4 ends with what was found, what the hour was for, and two moving pictures side by side; there's no choice to make about the person taken (G83, `docs/plan-g83-the-parasite-explained.md`).
- Hollow's talk at Scree fills the screen: the Captain walks out over the ice alone, with the ship in their ear, and each question is tied to freeing people from the parasites (G84, `docs/plan-g84-hollow-on-the-ice.md`). It used to open low down on the Dock page, where it was missed.
- Hollow has been pushing on the lattice all this time, and nobody knew to listen (G85, `docs/plan-g85-the-push.md`, spoilers): one more lesson and three pages after the lessons, a transducer on the Ship map that sets every world you dock at ringing, Moons that go cold for good when they join, a last explanation when all five are together, and drawings that move.
- The story read through from every side (`docs/audit-story-2026-12-31.md`, spoilers): the cold place and Command's errand to Cantor make sense in either order; each Moon's trial says how the work is done and where it's offered; Warden needs two relics in the hold and keeps them; Hearth needs somebody alive in the brig; ships boarded by the Captain's own hand count for Ledger; Brandt names the leaders whose files don't hold yet; the page about the seven worlds says what Attention does.
- The other four Moons are each met in a scene of their own, on the way to handing over what they asked for: a space walk, a walk past the kilns, a line of posts on a dry moon, and a flight into Warden (G86, `docs/plan-g86-five-meetings.md`, spoilers). Brandt can be told about Hollow, and says why the pickets came back. The last world warns that most of its answers end the story. Seven more jobs to catch or read a message. The Choir give respect, not a name.
- The coil in the keel and the Ship map's tab pulse until the coil has been clicked once.
- Credits is on the first page only, so the row of buttons at the bottom keeps to one line.
- Known problems: the four new Moon scenes have been read and tested by us but not yet played by hand in a whole game. The Windows and macOS packs have not been run by us. A finished game that is deep in debt can lose the ship to its lenders in Part 2.

### 0.1.8 (2026-12-30), tag `v0.1.8`
Save format 38, as in 0.1.4 to 0.1.7: older saves load. A ship held in a yard by an older save finds the place open. A save played on in 0.1.8 should not be opened in an older version, which knows nothing of the new parts or of a yard at work. Packs: Linux, Windows, macOS (unsigned).
- Brandt never comes to the ship: every word to and from Brandt goes by message drone (G72, `docs/plan-g72-brandt-by-drone.md`).
- Finished story work leaves the Jobs page and the maps. Command's file is then kept in the Officers' Mess, and once a leader's file holds there is no more gossip about them and nothing more to tell Brandt (G70).
- A diary page finished by the player can be read at once, and is never lost. Saving no longer clears the text on the right.
- What is wrong aboard is on the Ship page, which opens when the ship drops out of warp; the crew can patch faults on a journey (G73, `docs/plan-g73-trouble-on-the-ship-page.md`).
- The Log is written down as things happen, and kept in the save (G74, `docs/plan-g74-the-log-is-kept.md`). It used to be worked out afresh, and could stop early.
- The Signals tab is no longer there while the ship is held at a dock or in a yard.
- Chapter 4 lists what to do in five steps, with what is done and where the next one is.
- While a yard works on the ship the place stays open: the market, the bar, the jobs, the Map and Money all work, and only leaving waits. The Shipyard shows a picture and a clip of the work, a different one for each pod (G76, `docs/plan-g76-yards.md`). A ship held at a dock for another reason is told so on every page; none says it is still travelling. An older save held in a yard opens the place too; a save made while a yard is at work should not be opened in an older version.
- A second full shipyard, at Hulk in the Scatter, does everything Kilnholm does. Bulwark, Slipway, Kettle, Tinker and Crossing have small yards: repairs, and a few pods and parts each. The Map says what each yard can do (G76).
- The Ship map is a picture of the ship cut open, with the rooms, the pods in the bays, and the parts, as built or bought; it has the whole width of the page, with the messages under it (G77, `docs/plan-g77-the-ship-cut-open.md`).
- Four new parts: a lean drive (a fifth less reactant), harmonic dampers, sprung radiator fins and proper bunks (G76).
- The ship's console knows what to do next, the plan and the job in hand, with or without the language model; hints name only what is still missing.
- On the Ship map the room's picture and clip are right under the ship, above the parts, with the way to the room's records under them.
- A ship that comes up to deal with a hunter can go back under for the rest of the way, and one of the crew says what coming up would cost (G78, `docs/plan-g78-back-under.md`).
- A signals jammer (600 cr): a hunter can't call another. Loading a save no longer brings the same warp bombs on the same turns; fewer bombs fall, fewest on Easy and on runs that have to be silent, and on those a ship in good order with a cheerful crew stands one more. Drifting away between sweeps makes bombs less likely to find the ship, noise during a sweep makes them more likely, and a Proximity bar on the Helm shows how close the hunter is (G78).
- Built twice on 2026-12-30: tag `v0.1.8` is the first build (without G78), tag `v0.1.8-build2` is the one in the packs.
- Known problems: the five new parts make a rich captain a little better off, and only bots have tried them. The Windows and macOS packs have not been run by us. A finished game that is deep in debt can lose the ship to its lenders in Part 2.

### 0.1.7 (2026-12-30), tag `v0.1.7`
Save format 38, as in 0.1.4 to 0.1.6: older saves load, and the new diary pages start from that day. A save played on in 0.1.7 should not be opened in an older version: its diary can name pages the older one doesn't have. Packs: Linux, Windows, macOS (unsigned).
- The diary reads like a novel (G69, `docs/plan-g69-diary-as-a-novel.md`): 793 passages (415 before), second paragraphs about other things, nine small running stories of which each game tells four, and conditions on place, mood, money, job, target and chapter.
- A card for a night on the town, about one night in three (otherwise a line): one of the crew at one of 42 evenings, each with a picture, a slow zoom and a video-model clip (G67, G68).
- The market as a lit board, the places in each system on the lane chart, and a message buoy at the dock and in the bar when the story is left lying (G68, `docs/plan-g68-market-and-evenings.md`).
- Jobs from here to a place picked on the Map, the ship and the way to a job on the lane chart, bar work in your direction, and the console on people met or heard of (G67, `docs/plan-g67-ways-and-people.md`).
- The Jobs page lists the work on offer where the ship is docked, with Take it or the reason it can't be taken; jobs too big for the hold are shown, not left out (G70, `docs/plan-g70-work-on-the-jobs-page.md`, from a fault report on an earlier build of 0.1.7).
- A game whose chapter 2 was closed by the rule before 2026-12-27 (one file was enough) opens that chapter again until all four files hold, unless chapter 3 has begun. The Jobs page no longer asks for more on a leader whose file holds, or once the chapter is closed.
- Blockades: the Map says in red why a lane is closed and until about when, both maps mark it, and a ship running silent can now get through. One button sets out for a far place and names the first stop; a route interrupted on the way is kept, and Carry on finishes it. While a blockade lasts there is special, well-paid work going in and coming out: 24 new jobs. A blockade run always meets a hunter, sometimes a warship, and warp bombs once the story has them. A warp bomb now has a picture and a clip: one from a hunter, several from a warship. Messages asking you to get on with the story can be cleared; you're asked again after twelve days if it's still waiting (G71).
- Built more than once on 2026-12-30 before anyone had it; the tag is on the last.
- Known problems: the Windows and macOS packs have not been run by us. A finished game that is deep in debt can lose the ship to its lenders in Part 2. Nobody has reported playing the longer Part 2 through by hand yet.

### 0.1.6 (2026-12-28), tag `v0.1.6`
Save format 38, as in 0.1.5: older saves load. Packs: Linux, Windows, macOS (unsigned). A Part 2 save made in 0.1.5 goes on as it was; if it is before the end, it meets the new work from the next thing it settles. A save with the new work in it should not be opened in 0.1.5.
- Part 2 is about three times as long (G65, `docs/plan-g65-part-two-longer.md`): after each incident is solved the place still has to be put right, eleven people have ordered the thing that puts out lamps and have to be dealt with, and the yard has its own people to meet. 61 new steps: talks where one answer can't be true, locks to open with the ship, silent running, listening, fights and choices. By the bots' measure it takes about 7.9 hours, 52% of the main game (0.1.5: 2.7 hours).
- The yard's hired hunters come half as often, since Part 2 lasts twice as many days. Bots that finished: Easy 20, Normal 19, Hard 11 of 20 (0.1.5: 20, 18, 9).
- Part 2's 19 pictures each have a moving clip (`docs/skill-video-clips.md` §8f), taking turns with the slow zooms. The Citadel picture is redrawn, because it was hard to tell what was in it.
- Known problems: nobody has played the longer Part 2 by hand yet, only bots. A finished game that is deep in debt can lose the ship to its lenders in Part 2. The Windows and macOS packs have not been run by us. Those of 0.1.4 still stand.

### 0.1.5 (2026-12-28), tag `v0.1.5`, withdrawn
**Never released:** replaced by 0.1.6 the same day, before anyone outside had it, and its packs were deleted (operator, 2026-12-28). The tag stays.
Save format 38, as in 0.1.4: older saves load. A save that has begun Part 2 should not be opened in 0.1.4, which knows nothing of it. Packs: Linux, Windows, macOS (unsigned).
- Part 2 (G64, `docs/plan-g64-part-two.md`): after the end of the war the player is asked whether to carry on. Four incidents to solve, two people behind them, an end, and play goes on after it. "Start Part 2" on the start page begins there with a captain made ready.
- Fixed: when a lender's people took money from you, the line that should have told you was missing.
- Known problems: nobody has played Part 2 by hand yet, only a bot (finished without reloading: Easy 20, Normal 18, Hard 9 of 20 games). A finished game that is deep in debt can lose the ship to its lenders in Part 2. The Windows and macOS packs have not been run by us. Those of 0.1.4 still stand.

### 0.1.4 (2026-12-28), tag `v0.1.4`
Save format 38: saves from 0.1.3 and earlier load, with an empty diary that starts from that day; a 0.1.4 save does not open in 0.1.3. Packs: Linux, Windows, macOS (unsigned).
- The Captain's diary (G63): a Diary tab with the Captain's own thoughts about what happened, about three pages a week; a line of it on the screen after a big moment; now and then a page left open, with three ways to finish it. It changes nothing else in the game.
- Two tests (`test_guide`, `test_console_without_model`) still expected the wording from before G59, and had been left out of the quick test list when 0.1.3 was cut. The game's text was right; the tests are corrected.
- Known problems: diary pages thin out in games of more than a year, because no line is used twice. The Windows and macOS packs have not been run by us. Those of 0.1.3 still stand.

### 0.1.3 (2026-12-28), tag `v0.1.3`, commit `a33d96b`
Save format 37: saves from 0.1.2 load; a 0.1.3 save does not open in 0.1.2. Packs: Linux, Windows, macOS (unsigned).
- Clearer English through the whole game, with a manner of speaking for each people and character (G59).
- What every place is like, who runs it, and which jobs go your way, on the map (G60).
- Piracy: ordered prizes, better scanning and prizes with Haldmark's letter, 12 jobs between systems, three faults put right (G61).
- Luck and danger by setting (G62): the ship can drop out of warp with a problem to solve, and now and then something goes right; fewer jobs on offer on the harder settings; savings at Quillon Bank; rival crews and sickness at relic digs; a medical bay, padded vests and reinforced hatches at the yard. Eight new pictures and twenty clips.
- Six new figures on the settings page (hunters, strength of attackers, thieves, trouble, lucky breaks, work on offer); the page scrolls. A title picture at the start and on the start page.
- Prices changed: wages 95 a day (were 70), jobs pay about 14% less, most warrants pay less, relics and plants pay by setting. Each career has its own danger figure (`rules.json` "career" "edge").
- Haldmark Command, and later the Moons, pay toward the main story: the brief, each leader's file, the second bay, the laboratory report, each trial and each release (`rules.json` "story_pay", `game/core/funds.gd`).
- Fixed: once all five Moons were satisfied, warp bombs ended nearly every silent run (none got through in 1,800 tries by a bot), so the last chapter could hardly be finished. Warden's gift now stops hunters waiting twice as long, and three bombs in four.
- Fixed: in two of the Moons' trials, following somebody to the end did not count if you sold what you learned to Command.
- The Wait buttons are hidden while a stop in the lanes, a fight or a dig is waiting for an answer.
- Bots alive at day 120: Easy 79%, Normal 54%, Hard 32%, careers within about 6 points of that (`docs/audit-balance-2026-12-28.md`).
- Known problems: the report from 0.1.2 of missing Wait buttons after running silent has not been explained. The Windows and macOS packs have not been run by us. The bots do not play the main plot, so its money has not been measured.

### 0.1.2 (2026-12-28), tag `v0.1.2`
Save format 36. Packs: Linux, Windows, macOS (unsigned).
- Trouble aboard while running silent (G56): fires, faults, leaks, drive harmonics, low-morale crew fights; sending someone takes the turn.
- Up to three plain jobs at once, with an "in your direction" hint (G55).
- Report a fault (one file with the version, the screen, the log tail and the save), a Continue the journey line and button for a trip in progress (G58), and the replay tool.
- Note: the 0.1.2 packs were built twice on 2026-12-28 before anyone outside used them (the first lacked the report button and Continue the journey); only the second was handed out. From the first outside use of a version, a changed build is a new number.
- Known problems: reported 2026-12-28 by the operator, a trip interrupted by a hunter showed no way on (answered by Continue the journey; the exact stuck state could not be recreated from the autosaves).

### 0.1.1 (2026-12-27), tag `v0.1.1`
Save format 36. Packs: Linux, Windows, macOS. Lacks G55's bot changes, trouble aboard (G56), the report and the replay tool. Replaced the 0.1.0-beta1 packs.

### 0.1.0-beta1 (2026-12-27), tag `v0.1.0-beta1`
First packaging (G52). Withdrawn: replaced by 0.1.1 the same day.

## Fault reports received

Reports are kept in `reports/` (git-ignored; they can hold a saved game). One row each.

| Date | Version | Symptom | Recreated? | Fixed in |
|---|---|---|---|---|
| 2026-12-30 | 0.1.7 (an earlier build) | With one delivery in hand at Envoy, the player could not take another job and could not see why | Yes, from the report's save: one job needed a crate more room than was free, the other is done alone. The rules were right; the Jobs page didn't say | 0.1.7 (last build): the Jobs page lists the work here with the reasons (G70) |
| 2026-12-31 | 0.1.8 build 2 | A ship that got away from its hunter on the way to Tollhouse arrived openly, though the player had run silent | Yes, from the player's save: going back under was offered only on runs that had to be silent | 0.1.9: offered on every trip, with a warning about coming up |
| 2026-12-31 | 0.1.8 build 2 | Listening at Scree seemed to do nothing | Yes, from the player's save: the talk had begun, below what the Dock page shows, after a card that read like an ending | 0.1.9: a scene of its own |
| 2026-12-31 | 0.1.8 build 2 | Only three people could go after a leader, whoever had been picked in the bar | Yes: taking a leader set the party again to the usual two and the Captain | 0.1.9: chosen on the Get ready page, up to four |
| 2026-12-30 | 0.1.7 (an earlier build) | The Map wouldn't plan a way to Anvil, and didn't say why | Yes, from the player's save: a blockade of Cairn shut its lanes to every ship | 0.1.7: told in red, and passable by running silent |
| 2026-12-30 | 0.1.7 (an earlier build) | "Chapter closed: Cold Conduct", but the page still said a leader had not been watched | Yes, from the player's save: closed on day 38 on one file, by the rule before 2026-12-27; new games were right | 0.1.7: such a chapter opens again |
| 2026-12-30 | 0.1.7 (an earlier build) | After chapter 2 was closed, talk about the leaders was still added to the file, and Brandt still asked for it | Yes, from the player's saves | 0.1.7: stops when a file holds, in old saves too |
| 2026-12-30 | 0.1.7 (an earlier build) | The Log stopped at day 8 in a game on day 135 | Yes, from the player's save: playing the moves again was refused the career, which had been taken under the Quick storyline setting | 0.1.7: the Log is kept from now on; older games list their earlier trips and jobs |
| 2026-12-30 | 0.1.7 (an earlier build) | The Signals Room could be used while a bay was being fitted at Kilnholm | Yes: a ship held in a yard counted as on a journey | 0.1.7: only while travelling |
| 2026-12-28 | 0.1.2 (first build) | After a hunter and a jump duel on a trip from Rafe to Haven, the player saw no Wait buttons and could not dock | No: the autosaves played on normally; the buttons were back after the duel. Cause not found | Continue the journey line and button added (0.1.2, second build); needs a report if it happens again |
