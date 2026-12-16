# World tools

Design tools for the expansion (`docs/plan-g15-expansion.md`, stage E2). Not game code; nothing here changes the game.

- `validate.py`: reads `game/data` and checks the systems against the design rules. First version covers the checks the one-system data can show: membership and size of a system, a complete travel graph, the supply check, and the best-good-per-route check. Run `python3 tools/world/validate.py`; exit status 1 means a HARD rule failed.

First run on Grenzstern (2026-12-17): no HARD failures. Notes: stimulants has no port 15% under the median price (Saltmere is cheapest, at 86%); staples, water and coolant are never the best trade (they are cheap bulk goods, so that is expected, but check it is wanted); prices do not move in the data, so the "best route changes" test waits for the price simulation.

Other files: `locations.json` is the location catalogue L1 to L23 (from design section 5; the validator checks it is complete); `sources.md` records the real-system data the builder follows and its acknowledgement duty.

Still to build (E2): the choice of real systems to follow (needs the operator), the economy tests over time (R8; needs moving prices), and a builder that proposes new systems.
