# G63: the Captain's diary

**Librarian type:** plan
**Added to by:** `plan-g69-diary-as-a-novel.md` (2026-12-30), which wins where they differ.
**Status:** Built (2026-12-28), for 0.1.4. See "As built" at the end. Nothing here is in 0.1.3.
**The words:** `docs/diary/entries.txt` (203 entries, 415 lines). **The checker:** `tools/diary/build.py`.

## What was asked for (operator, 2026-12-28)

- The player's own thoughts: "what they would think about events; maybe a diary each day. Same as if the game was a book."
- A diary page, "and or just splashing up text after events". Nothing for a journey "unless things happen between crew".
- "Crew names change after the spy is found."

## What the player gets

1. **A Diary tab.** The newest page is on top, each headed with its day and place ("Day 12, Kilnholm"). It's a book of this game, and it's kept in the save.
2. **A thought on screen after a big moment.** Entries marked `flash` also appear at the end of the story text on the right, set apart as the Captain's own words. Everything else waits quietly on the Diary tab, which gets the usual * when there's a new page.
3. **Now and then, a choice.** After seven kinds of event the page is left open with three things the Captain might write: a warm one, a hard one and a wry one. It never blocks play. If it's left alone until the next page is due, that page is simply never written.
4. **A memory.** Some entries look back, days later, at something that really happened in this game.

Later, not in this plan: saving the finished diary as a text file, and a blank first page after a Reset.

## Rules the code must keep

1. **The diary changes nothing.** No money, morale, trust or dice. It must never call `game.roll()` or `game.rng`: that would change every game after it. Picks come from `Rng._fnv1a("%d:diary:%s:%d" % [game.game_seed, entry_id, game.day()])`.
2. **It knows only what the player knows.** The code must never read `game.case.spy` or anything else hidden, not even to leave a line out: a gap is a clue too.
3. **Names are filled in once, when the page is written, and the finished text is saved.** So an old page still says Teller after someone else has the job. Never store the slot and fill it in later.
4. **Names go by post.** `{engineer}` is whoever holds that post today (`Words.holder`). If the post is empty, any line that names it can't be used.
5. **A line marked `original` leans on who that person is** (Kovac hiding oranges). Use it only while every post it names is held by the crew member who began the game: `game.hired` has no entry for the post and the post isn't in `game.gone`.
6. **Never the same line twice in one game.** When an entry has no unused line left, it's silent. Silence is better than repeating.
7. **Not every day.** At most one page a day. A `quiet` page only when at least 3 days have passed since the last page, and then on about 1 day in 3.

## The words file

Edit `docs/diary/entries.txt`, never the JSON. `python3 tools/diary/build.py` checks it; `--write` makes `game/data/diary.json`.

```
@snag_hauler_helped | on=snag_over | if=snag:hauler;result:mended | needs=... | w=4 | flash | once
- One way of saying it.
- ~Another. The ~ means "original": see rule 5.
```

| Field | Meaning |
|---|---|
| `on` | Event kinds from `game.events`, any of them. Four are not events: `start` (day 1), `quiet` (see rule 7), `tail` (a closing line), `confronted` (add this when a `confront` action succeeds, with its `person`) |
| `if` | Every field of the event must equal this |
| `needs` | Every one must be true: see the next table |
| `w` | Weight. The heaviest thing that happened today gets the page |
| `flash` | Also shown on screen at once |
| `once` | Used at most once in a game |
| `after`, `days` | A look-back: due a number of days in that range after the named entry was written |
| `ask` | A choice; each line then has a tone |
| `tone` | On a `tail`: the tone it belongs to |

### `needs`

| Name | True when |
|---|---|
| `spy_open` | The spy case isn't closed (`game.chapter` is empty) and no verdict has been given |
| `deadline_near` | `spy_open`, and 5 days or fewer to `game.deadline` |
| `job_decision` | The roll was for a job's decision, not a station claim or a repair |
| `pay_record` | More than any single payment before, and at least 1,000 cr |
| `dig_botanical`, `dig_relic` | The kind of the expedition, or of the item taken |
| `snag_risky` | The snag's "push" choice had a roll to pass (`need` above 0) |
| `travelling` | `game.voyage` isn't empty |
| `first_visit` | The first arrival there in this game (never Haven, which is home) |
| `known_here` | Day 20 or later |
| `broke` / `rich` | Cash under 300 / over 8,000 |
| `in_debt` | `game.debts` isn't empty |
| `customs` | The event has `goods` (the other kind of `seized` is a lender's) |
| `big_profit` | Sold for at least 500 cr more than the cargo cost |
| `crew_post` / `mercenary` | `died` with a `post` / with an empty `post` |
| `crew_hurt` | One of our own went down, or was badly hurt, and lived |
| `morale_low` / `morale_high` | Morale 1 or less / 5 (it runs from 0 to 5, and a game starts at 4) |
| `six_released` | Six of the seven worlds are done |
| `war_over` | The war has ended |
| `paid_late` | The payment was at least a day late |

Put the figures in `rules.json` under `"diary"`, not in the code.

### Slots

`{first_officer}`, `{engineer}`, `{navigator}`, `{security}`: the holders of the posts `rauth`, `teller`, `kovac`, `okoye`. `{anyone}`: one of the four, picked by hash (never by the spy case).

| Slot | Comes from |
|---|---|
| `{who}` | The event's `who`; for a crew matter, the holder of `post`; for `fight_end`, the one worst hurt |
| `{with}` | The holder of the event's `with` |
| `{person}` | `Words.person` of the event's `person`. In a look-back, the name kept from the first entry |
| `{name}` | The event's `name`; for `hired` and `signed`, the newcomer |
| `{leader}`, `{moon}`, `{at}`, `{system}`, `{good}` | The proper name of that id, never the id |
| `{amount}`, `{cash}`, `{n}` | The number |

If a slot can't be filled, skip the line. **Never let a `{` reach the player.**

## The code

**New: `game/core/diary.gd`** (no UI). **State: `game.diary`**, one dictionary:

```
{"pages": [{"day": 12, "port": "kilnholm", "id": "paid", "text": "..."}],
 "used": {"paid": [0, 3]},             # lines already used
 "best": {...},                        # today's heaviest so far: id, line, finished text, weight
 "ask": {...},                         # an open choice: id, slots, day
 "due": [{"id": "echo_death", "day": 31, "slots": {"who": "Teller"}}],
 "tones": {"warm": 2, "hard": 0, "wry": 1}, "last_tail": 0, "seen": 0}
```

- `Diary.note(game, e)`: called for each event at the end of `Game.apply` (after `Losses.after` and the others have added theirs). It finds the entries that match, takes the heaviest that still has a line, fills it in **now** (names may change tonight), and keeps it in `best` if it's heavier than what's there. Ties: the first one stays.
- `Diary.close_day(game)`: called when the day changes. Due look-backs compete with `best` by weight. Then the page is written, look-backs that follow from it are added to `due`, and `best` is cleared. With nothing to write, try `quiet`.
- **When the entry has both a plain and an `ask` form** (a first death, the ship waking), the plain one is the page and the choice is added beneath it as a second paragraph.
- **Tone.** Each choice adds one to its tone. When one tone leads by two or more, a page may end with one `tail` line of that tone, at most once in 30 days.
- `Diary.choose(game, n)`: action `{"type": "diary", "choice": n}`. It takes no time and is allowed at any point where the page can be read.

**A wait of several days is one action.** Its events arrive together, so go by the day each thing happened where the event says so, and otherwise use the day the action ended. One page for the whole wait is right.

**Save:** version 38. Older saves get an empty diary and start writing from where they are: no `start` entry and no "a month" or "one hundred days" entry unless the day is still to come. Follow how version 37 was added in `save.gd`, and make a new golden file (`WRITE_GOLDEN`, see `test_golden_save`).

**UI:** a Diary tab after Notes; pages in `Pages._diary`, as handwriting-coloured text at a comfortable width, 20 pages at a time with "Older pages". The `flash` text is added to `message` in `ui/main.gd` `act`.

## Traps

- **Spy leaks.** Entries before the verdict treat all four alike. If you add one, it must be as true of an innocent as of the spy.
- **Later truths.** Resets, parasites, and Moons that help must not appear in anything that can fire before those chapters. The entries on file obey this by the event they hang on.
- **Death ends the diary.** No page is written after `ended`. The last page is whatever the last evening was, and that's the right ending for it.
- **Brandt gets no pronoun**, and nothing may settle whether Brandt is a host.
- `Words` belongs to the UI folder but has no UI in it; other core files already use the same names, so check how they do it before adding a dependency.
- `test_wording` reads every file in `game/data/`, so `diary.json` is checked for words of the sea as well.

## Stages (one commit each, tests passing)

1. `diary.json` made by the tool, loaded, `Diary.note` and `close_day`, save version 38. Tests: same seed gives the same diary; **a game with the diary on and one with it off have identical saves apart from `diary`**; no line twice; no `{` in any page; an empty post is never named; an original line is never used for a replacement.
2. The Diary tab and the flash text. UI tests, and look at it in a real window.
3. Look-backs, choices and closing lines. Tests for each, including a save made while a choice is open.
4. Reading. Have the bot play 20 games of 60 days, print the diaries, and **read five of them from start to end**. Count pages a week (the aim is 3 to 4), and list any entry that never fires. This stage decides whether the feature is good, so don't skip it.

## The voice, for anyone adding lines

The Captain is tired, dry, fair, fond of people, and harder on themselves than on anyone else. Says "I", never says their own name or gender. Notices small physical things: mugs, bunks, who's humming.

- Start from an object or something that was said, not from the feeling.
- Being funny and being sad are allowed in the same entry.
- Don't end on a moral. If the last sentence sums it up, cut it.
- The Captain can be wrong, petty and pleased about biscuits.
- Never tell the player what they decided. Say what it was like after they'd decided it.
- Contractions, British spelling, and none of the words of the sea.

## As built (2026-12-28)

All four stages are in `game/core/diary.gd`, `game/data/diary.json` and the Diary tab (`Pages._diary`). Checked by `test_diary`, `test_diary_apart` (a game with the diary and one without are the same apart from it), `test_diary_words`, `test_golden_save` and `diary()` in the screen tests.

Reading turned up two small faults in the words, both put right: a count of the crew that was one short, and a sum of money without the word "credits".

What differs from the plan above:

- **Everyday entries keep their distance.** Entries of weight 1 or 2 are skipped if a page was written in the last few days (`common_after` in `rules.json`), or small jobs fill the book.
- **What was shown on the screen always stays in the book.** If two big things happen on one day, the second is a second paragraph on the same page.
- **A page is headed with where the ship was**, or "on the way to" a place.

**Reading, instead of 20 games of 60 days:** six games of up to 92 days by six kinds of player, and the checkpoints of eight whole-story games, one of them read through to day 1,181 (200 pages). Pages a week in the first 90 days: 2.4 to 3.9, about three on average, which is a little under the aim of 3 to 4 at the low end. In the very long game it fell to about 1.2 a week over the whole game, because no line is ever used twice and lines run out after a year or so. More lines for everyday events are the way to help that, if players get that far.

71 of the 203 entries never headed a page in those games. Most are second paragraphs, or belong to careers and choices these bots didn't take. The condition on each was compared with the event the code really sends, and all of them match.

## A finished page can be read at once (2026-12-30)

Operator: "when the player has the choice to make a diary entry, it doesn't get written in the diary." The words were kept, but only shown once the day was over; now today's page is shown as soon as it is finished (`Diary.today`). Words written on a later day were lost when that day had no page of its own; now they become its page.
