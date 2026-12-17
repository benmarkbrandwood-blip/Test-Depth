# Real-system data the builder follows (design 4.3)

The operator decided (2026-12-17) that systems are made from **real planetary-system data**, not from a rule about gas giants and belts. A system may have a giant, a belt, both or neither.

## Sources chosen

1. **Our own solar system.** The pattern: rocky planets inside, a belt near the frost line, giants outside it, an icy belt beyond. Facts of this kind are not owned by anyone; no licence needed.
2. **NASA Exoplanet Archive, "Planetary Systems" table** (DOI 10.26133/NEA12), for the mix and spacing of bodies in published multi-planet systems. The archive asks that use is acknowledged with the standard wording and by citing its current paper (Christiansen and others, 2025; see <https://exoplanetarchive.ipac.caltech.edu/docs/acknowledge.html>, last updated August 2025: check the live page before the credits are final). Individual datasets inside it may ask for their own wording.

## What is taken, and what is not
- Taken: how many bodies, their order from the star, which are giants, rocky, icy or belts, and rough spacing (as bands: hot, temperate, cold, far).
- Not taken: names (the game's systems have their own), exact numbers, any text.
- The archive is not copied into the repository. The builder will hold only the small pattern table it made from it, with the archive row names as references.

## Still to do
- [ ] Pick the systems to follow (for the 12 systems after Grenzstern). Needs the operator's taste: for each, a real system with the wanted mix (design section 8).
- [ ] When the first one is used, add the archive acknowledgement to `game/data/credits.json` (a test checks the credits list; see `docs/plan-g13-credits.md`).

## Proposed systems (2026-12-17, awaiting the operator's veto)
`real_systems.json` lists the twelve proposals with the real system each follows and why; `system_art.py` draws them (SVG per system in `art/`, and `art/sheet.png`). The planet distances and counts are **from memory and approximate**; check each against the archive before a system is built. Moon counts for Ashfall and the 'belt' at Choir's Vigil are invented.

### Checked against published values (2026-12-17, by web search)
- **Kepler-16**: planet at 0.705 AU from the binary's centre; the two stars 0.22 AU apart (discovery paper, arXiv 1109.3432). Checked.
- **Barnard's Star**: four planets, all inside about 0.05 AU (Basant and others, 2025; NASA Exoplanet Archive). b 0.0229 AU, c 0.0274 AU as published; d and e are **worked out from their published periods** (2.34 and 6.74 days) and are approximate. My first guess was wrong and has been replaced.
- **Teegarden's Star**: b 0.025, c 0.044, d about 0.079 AU (Dreizler and others, 2024). Checked.
- **47 Ursae Majoris**: b 2.1, c 3.5 to 3.8, d 11.6 to 12 AU (catalogue values; d is poorly known). Checked.
- **Epsilon Eridani**: planet b about 3.5 AU; inner belt about 3 AU; resolved belts at 12 to 16 and 54 to 68 AU (my first guess of 20 AU was wrong and has been replaced by belts at 14 and 65). Checked. Planet b has no confirmed direct detection.
- **Kepler-186**: b 0.034 to 0.038, e 0.11, f 0.432 AU. c and d from memory. Mostly checked.
- **TRAPPIST-1 checked 2026-12-17** (Gillon et al. 2017 and the Open Exoplanet Catalogue): b 0.0115, c 0.0158, d 0.0223, e 0.0293, f 0.0385, g 0.0469, h 0.0619 AU. The proposal rounded these to 0.011 to 0.062; it agrees.
- **Not yet checked** (from memory): 55 Cancri, Kepler-22, Alpha Centauri, Beta Pictoris, and the solar system (well known).
