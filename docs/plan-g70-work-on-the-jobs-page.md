# G70: the Jobs page says what work is here, and why it can't be taken

**Librarian type:** plan
**Status:** built 2026-12-30

From a fault report (0.1.7, day 56, Envoy, one delivery in hand): "I don't seem to be able to take on new jobs." Nothing was broken. Two jobs were on offer: one needed 7 crates with 6 free, and the other is a kind that is done alone. The Dock said so in a few words; the Jobs page, where the player was looking, said nothing.

- **Jobs page** (`_work_here`, `ui/pages.gd`): "Work on offer at ..." lists what's here, with Take it, or the reason it can't be taken. Not shown while something else has to be settled first.
- **Room** (`Jobs.refusal`): the reason gives the crates needed and free, and says how many to sell if this market will take them. It comes after the other reasons, because it's the one the player can do something about.
- **Dock:** with no job in hand, a job too big for the hold used to be left out. It's now shown with the reason.
- No rule changed: the same jobs can be taken as before.
