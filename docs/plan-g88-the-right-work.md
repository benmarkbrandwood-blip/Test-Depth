# G88: the right work for a Moon

**Librarian type:** plan
**Status:** built 2026-12-31, after 0.1.9. For the next version. Spoilers.

Operator, 2026-12-31: "we maybe need to write a notice on or have a crew member suggest the follow-a-courier jobs for mirror. I think I have the right job at antiphon but it's unclear."

**What was wrong.** The job in hand was food for Verger, which does nothing for Mirror. The right one, following the Evensong, is in the bar at Antiphon, but a bar shows one line of other work at a time, by turns (`notices.gd`), and that day it was somebody else's turn. The trial's text sent the Captain to a place where the work wasn't on show.

**Now**
- **Always on show:** while a trial asks for a ship to be followed, or for a warrant (Hearth's last piece), the bar never holds that work back. Jobs that count are never left off the board either (`Moons.wants`, `wants_job`).
- **Marked:** "This is the kind of work that Mirror wants to see", on the offer in the bar, on the Dock and on the Map.
- **Said by the crew:** the navigator names the work on offer here, or says that the work in hand will do, under the Moons on the Dock page and beside the trial on the Jobs page (`Plot.work_here`).
- `test_five_meetings` (G86) had been left out of the full list in `tests/run.gd`; it is in now.
- **Reporting back** (operator, 2026-12-31: "the moon task at antiphon did not trigger"): the Evensong had been followed and heard, and the ship was back at Antiphon, but it only counts once it's reported, and the button was only in the bar. The navigator now says so, and "Tell your client" and "Send it to Haldmark Command" are on the Dock page (under the trial) and the Jobs page too.
- **Caught early** (operator, 2026-12-31): drone reports caught, or ciphers read, while Mirror is still waiting for the courier are put by (`moons.early`, `Moons._put_by`, words under "early" in `moons.json`) and count when the courier is reported. With all three put by, the second part is passed at once and its money is still paid. Hunters still only come on every run once the second part has begun.
- **The console's list of what can be asked** got in the way (operator, 2026-12-31): it's now behind a pulsing red light, "Ship Console" (`game/ui/hint_light.gd`), and shows while the cursor is on it.
