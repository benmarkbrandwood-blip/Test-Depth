# E7: Standing and Notoriety (plan)

**Librarian type:** plan
**Status:** E7a started 2026-12-17. Design: `design-systems-expansion.md` R13 (accepted; O16 decided yes). Parent plan: `plan-g15-expansion.md`.

R13 asks for two counters per trade faction, kept apart: **Standing** (good deeds, -2 to +2 today) and **Notoriety** (bad deeds, only rises), labels that combine them, a dark arrival on Silent Running at closed markets, and trade and war states. It is built in four parts, each tested and committed alone.

| Part | What | State |
|---|---|---|
| E7a | Notoriety counter per faction (0 to 4). **Deeds raise it:** a negative standing change from a job decision, boarding a faction's ship for its goods, or selling a lent pod. **Failures do not:** a forfeited or late job lowers Standing only. At Notoriety 3 the faction's jobs pay the poor-standing percent. The Ship page shows both and a label ("Respected Troublemaker"). Save version 16. | built 2026-12-17 |
| E7b | Dark arrival: at Standing -2 a place's market is closed; a ship that arrives on Silent Running reaches its black market for heat and Search cost. | waiting |
| E7c | Trade and war states as timed records (a closed lane, a blockade, a price shock), chosen by the job director. | waiting |
| E7d | The supply check from `tools/world/validate.py` running in play, so a state cannot starve a system. | waiting |

Not in E7: the optional Haldmark commission (R13 suggestion 4, "Try") and cover cargo as a disguise (suggestion 3, "Try").
