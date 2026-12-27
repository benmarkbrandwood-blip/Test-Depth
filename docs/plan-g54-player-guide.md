# G54: the player guide (with screenshots), opened from the Help tab and the main menu

**Librarian type:** plan

Written 2026-12-27 from the operator's request. Plan only; nothing is built yet.

## What it is
A guide inside the game that explains each screen with real screenshots, written for a new player, with **no spoilers**. It opens
from three places:
1. the main menu, as a **Guide** button beside **Settings** (and Credits);
2. the in-play menu row (the Settings row at `pages.gd` near line 568);
3. the **Help** tab, as a button at the top ("Open the player guide"), above the existing short rules.
It is a page of its own (`look_at("guide", true)`, like `setup` and `credits`), with a **Back** button and a contents list that jumps
to a section.

## What it covers (the operator's list)
1. **The screen:** the status bar, the tabs (Dock, Jobs, Map, Market, Money, Ship, Ship map, Console, Crew, Officers' Mess, Log,
   Notes, Help, and Signals/Helm when they appear), the console box at the foot, the clickable chips.
2. **The menu:** New game, Load, Continue and the autosaves, Save slots, Settings, Credits, Guide, music, and the optional language
   model (typed orders and the ship's chat; buttons do everything; points to the Ollama notes in `PLAYING.txt`).
3. **Taking jobs:** the Jobs page, what pay and deadlines mean, losing standing if late, Command's liaison work.
4. **The map:** choosing a place, the route and its days, fuel and depots, "Carry on" at stops, travelling silent.
5. **Careers:** what the board leans toward, the kinds of work (trading, jobs, bounties, plants, tracking, darker work), and how to
   change course.
6. **Hints for finding the spy:** the method only (daily questions, who was where and when, door and ship records, tampering checks,
   locker searches and their trust cost, the Officers' Mess, two kinds of evidence before a charge). It never says who, and never what a
   typical tell looks like beyond what the Help tab already says.
7. **Finding ships in the lanes with the long-range scanner:** the Signals tab, a scan, a contact, stalking, the rig wearing, scans
   being heard.
8. **Boarding:** disabling a drive, choosing a party, what the loot depends on.
9. **A brawl and how to get out of one:** the bar fight and the boarding fight, choosing the party, how a fight takes a shift and
   tires the crew, and the options to withdraw (to be confirmed from `core/fight.gd` before writing).
10. **Evading a hunter in silent running:** the Helm, listening, holding still, drifting, venting, what an active search costs.
11. **Jumping in front of or behind a ship (the duel):** the scope, in front destroys, behind disables the drive, reading the bands.
12. **Venting heat:** why the ship must surface, where (cold body, behind a giant, a station for a fee), the risk.
13. **The crew:** morale, shift reports, and settling a quarrel: open the Crew page of one of the two and press "Sit (A) and (B) down together" (it shows only on the page of the one the quarrel is held under, so try the other if it is missing), one try a day; a quiet word or taking one to task works worse; "Look over" a room finds a hidden one. (Asked by the operator 2026-12-27; code `core/matters.gd`, button on `_matter` in `pages.gd`.)
14. A short **"if you are stuck"** list, and saving.

## No spoilers: the rule and the check
- The guide stops at the end of the spy case and the open game after it. It never mentions the Demons, parasites, Resets, the Moons,
  the Waking, Attention, endings, the harmonic, or what Command is hiding. The ship's own encyclopedia does that, by stage.
- Screenshots come from a fresh early game only: no news cards of story events, no late tabs, no names of late places.
- A test scans the guide text for those words (the same list as `test_console_without_model` plus the late-story words of
  `test_encyclopedia`) and for the banned making-of and sea words (`test_wording` already scans `game/data/*.json`).

## How it is built (small pieces, in order)
1. **Verify first.** For each section, read the code that does it (`jobs.gd`, `routes.gd`, `scanner.gd`, `fight.gd`, `duel.gd`,
   `hunt.gd`/`dive.gd`, `peril.gd` for what can go wrong) and write down the exact button names. A guide that names a button that
   does not exist is worse than none. Open question: how does a player leave a fight early? Answer from `fight.gd` before section 9.
2. **Text:** `game/data/guide.json`: a list of sections `{id, title, paragraphs[], picture, caption}`. Short paragraphs, plain words,
   named buttons in quotes. Written in the ship's neutral voice, not the game's fiction.
3. **Screenshots:** extend `tools/promo/capture.gd` with guide shots (it already makes title, ship, map, dock, market, bar, scanner,
   silent, duel, boarding, fight; add jobs, crew questions, Officers' Mess, Signals contact, Helm with vent, and the menu row).
   A script `tools/guide/shots.sh` runs the real game on the invisible display, takes the frames, resizes them to 960 pixels wide as
   lossless WebP into `game/art/guide/`, and lists them. About 16 pictures, a few hundred kilobytes in all. Re-running it after any
   screen changes keeps the guide true. No numbers or names that could look like the spy: the case shot shows a generic question.
4. **The page:** `_guide(ui, page)` in `pages.gd`, using the existing text and picture helpers (`_text`, `_picture`), a contents row at
   the top, and a section list. Buttons added to the main menu row, the in-play row and the Help tab; `ui.look_at("guide")` wired like
   `setup`.
5. **Printable copy (optional):** `tools/release/build.sh` turns `guide.json` and the pictures into one `GUIDE.html` placed beside
   `PLAYING.txt` in each pack, so testers can read it before starting the game. Built from the same file, so it cannot drift.
6. **Tests:** `test_guide` in `tests/run.gd` (file loads; every section has a title and text; every named picture exists; no
   spoiler or banned words; contents match sections). UI test in `tests/ui.gd`: the Guide button opens the page from the main menu,
   from the in-play row, and from the Help tab, and Back returns to where it came from. Save version unchanged.
7. **Credits and licences:** unchanged (screenshots are of our own game). Commit with the plan, one piece at a time.

## Decisions I will take unless the operator says otherwise
- Guide is in-game first; the HTML copy is a small extra.
- Screenshots are plain captures of the real screens with a one-line caption; no drawn arrows (captions name the buttons).
- The Help tab keeps its short rules; the guide is the longer version.

## Decided by the operator (2026-12-27)
1. The guide **includes** the language model: the ship's console chat and typed orders (what they are for, what happens without the
   model, how to get it; the Ollama steps are in `PLAYING.txt`), with the keyword fallback from G53 described plainly.
2. The spy section **names the kinds of records and the questions** that can be put to the crew (as the Help tab does, and the
   Crew and Ship pages list them): where someone was, who they saw, what they say of another's habits, where they come from, the
   attack on the station; door logs, ration dispenser and bunk monitors, the power, heat, intercom and watch logs, the tamper check;
   locker searches; putting evidence to someone. Still nothing about who the spy is or what a tell looks like.

## Open questions
None now. Section 9 (leaving a fight early) is checked against `core/fight.gd` when the text is written.
