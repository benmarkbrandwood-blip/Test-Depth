# G69: the diary as a novel

**Librarian type:** plan
**Status:** Built (2026-12-30), not yet in a release. Builds on `plan-g63-captains-diary.md`; where the two differ, this one wins.

## What was asked for (operator, 2026-12-30)

The diary should read "more like a novel over time": the Captain's thoughts, doubts and philosophy; anecdotes that have nothing to do with the story; the smell of a new station; sand, mud and blisters; how proud poor people are; what the crew think of Brandt, of a target, of the Choir. Different in each game, and fitting the ship's mood, the money, the place and how far the story has got. Creative, but not so descriptive that it gets in the way of the plot.

## What changed

1. **About 380 new passages** (793 in all, from 415), in the second half of `docs/diary/entries.txt`: a first sight of every place, coming back to places, dirt and weather, life in the lane, the job in hand, the hunt for a target, debt and doubt, the crew, each replacement, Brandt, the ship before and after the waking, the Choir, reflections and anecdotes.
2. **Asides.** An ordinary page can end with a second paragraph about something else (`on=aside`, `aside_percent`). Never after anything grave (`grave` in `rules.json`), never on a quiet page, and nothing light for five days after a death (`mourning`).
3. **Small stories.** Nine little tales in three or four pieces (`thread=mug`): the mug, the tomato, chess by post, the book with no last page, the cricket, the knitter, the letter, the mouth organ, the bad light. Each game tells four (`threads`), chosen from its seed.
4. **A page in the middle of a long journey**, which used to be skipped because the journey is one action.
5. **Equal entries take turns.** The first in the file used to win every time.

## Conditions an entry can ask for (`needs`), besides those in G63

| Need | True when |
|---|---|
| `at:a/b`, `to:a/b`, `faction:x`, `state:famine` | docked at one of these; on the way to one; docked at a place of that faction, or in that state |
| `docked`, `returned` | docked; and the book has an older page from here |
| `job:cargo/medical` | on the way to deliver such a job |
| `hunting:warrant/snatch/mark`, `tailing` | four days or more after somebody; following a ship |
| `career:x`, `aboard:krol` | that line of work; that replacement has a post |
| `recent:id/id`, `since:N`, `until:N` | one of those pages in the last 12 days; day N or later; day N or earlier |
| `morale_fair`, `morale_poor`, `debt_heavy`, `broken`, `wanted` | morale 3 or more, or 2 or less; 2,000 cr owed; a ship fault; notoriety 3 or more |
| `spy_closed`, `spy_just_gone`, `brandt_known`, `file_open` | how far the first chapters have got |
| `ship_odd`, `ship_secret`, `ship_known` | after chapter 2 and before the waking; awake and the crew not told; the crew told |
| `moons_far`, `moon_met`, `war_on` | before any of that; a Moon met; no peace yet |

New slots for quiet pages: `{here}`, `{ahead}`, `{target}`, and `{tried}` and `{tried_last}`, the last two places the ship has been since taking the warrant.

## Rules for anyone adding lines

- **The spy.** The code never looks at who it is, so it can't leave them out: always leaving one person out would be a clue. Before the verdict, write of `{anyone}`, or of all four alike. `build.py` counts them and complains if one is named much more than another. Never use the case's own tells (a coin, beads, heels, humming).
- **Brandt gets no pronoun**, and no crew member does either, because the post may have a new holder.
- **What isn't known yet.** `build.py` refuses parasites, Demons, Resets and the names of the Moons in a page that doesn't ask for that part of the story. That there are five old machine minds, and that the Choir honour them, is common knowledge.
- Keep it to three or four sentences, start from a thing, and don't end on a moral more than now and then.
- An evening's outing is chosen by the screen, not the game, so the diary can't know which one it was.
- Only add lines at the end of an entry, and don't rename entries: saves refer to them.

## Checked

`test_diary_needs` (every condition both ways), `test_diary_threads`, and the G63 tests, including that a game is the same with the diary and without. Eight games by six kinds of player, read or compared: 2.5 to 3.7 pages a week, and two games share about 10 to 20 per cent of their passages.
