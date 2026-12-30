# G70: the Jobs page says what work is here, and why it can't be taken

**Librarian type:** plan
**Status:** built 2026-12-30

From a fault report (0.1.7, day 56, Envoy, one delivery in hand): "I don't seem to be able to take on new jobs." Nothing was broken. Two jobs were on offer: one needed 7 crates with 6 free, and the other is a kind that is done alone. The Dock said so in a few words; the Jobs page, where the player was looking, said nothing.

- **Jobs page** (`_work_here`, `ui/pages.gd`): "Work on offer at ..." lists what's here, with Take it, or the reason it can't be taken. Not shown while something else has to be settled first.
- **Room** (`Jobs.refusal`): the reason gives the crates needed and free, and says how many to sell if this market will take them. It comes after the other reasons, because it's the one the player can do something about.
- **Dock:** with no job in hand, a job too big for the hold used to be left out. It's now shown with the reason.
- No rule changed: the same jobs can be taken as before.

## Added the same day: a chapter closed too soon

The operator's save showed "Chapter closed on day 38: Cold Conduct" and, under it, a leader still to be watched. It had been closed by the old rule (one file was enough), changed on 2026-12-27 to all four. Operator: "we should either close it or require the whole stage be finished".

- `Dossier._reopen`: such a chapter opens again, with a word from Brandt naming who is missing, and closes in the usual way when all four files hold. If the next chapter has begun, nothing is reopened.
- The page asks for watching only while the chapter is open and that leader's file doesn't hold yet.

## Finished story work leaves the Jobs page (2026-12-30)

Operator: "after finishing the job collecting data on the leaders for brandt, the command brief file job should leave the jobs screen and only show from officer's mess. please check other storyline jobs as well."

- The file on the leaders is on the Jobs page only while there is something to collect (`Dossier.collecting`). Once all four files hold it is only in the Officers' Mess, under Command's file. In the few days before the chapter closes it now says there is nothing more to collect; it used to say "You still need: ." with no name.
- "What the Choir told you" stayed on the Jobs page for good. It is now with Command's file.
- The maps marked "watch" at a leader whose file already held, or after the chapter was closed. Not any more (`Dossier.to_watch`). Nor does the Dock offer to watch one after the chapter is closed.
- Checked and right already: Command's package, the one to be taken alive, the host aboard, the cold place, the Moons' trials, Part 2's places, prize orders and bar work all go when they are done.
- Operator, the same day: "I had the opportunity to tell brandt about overseer sennet again after the chapter closed." Once a file holds, no more gossip is written down for it and there is nothing more to tell Brandt (`Dossier.untold`), in old saves too. An intercepted message is still kept, without a report, because one way to take a leader in chapter 4 needs one.
