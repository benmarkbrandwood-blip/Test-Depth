# Money simulator

A balance test for the paper money playtest. **Not game code.** The operator approved keeping it before D8 sign-off (2026-12-13).

Run from this folder, with Python 3.10 or later and no extra packages:

| Command | Does |
|---|---|
| `python3 confirm.py` | 4,000 games per personality per difficulty; prints tables and rule coverage; writes `results.json` |
| `python3 make_v2.py` | Regenerates the kit in `docs/playtest/trade/` from the same rules and `results.json` |
| `python3 export_f1.py ../..` | Wrote `game/data/` and the test fixture; overwrites hand edits (add `--fixture` to leave the data alone) |
| `python3 export_prices.py ../..` | Writes the market-price fixture the game's tests compare against |
| `python3 charts.py` | Redraws the charts for `docs/playtest/RESULTS-trade-jobs.md` |
| `python3 risk.py` | Compares always gambling with always playing safe |
| `python3 tune.py` | Scans upgrade prices for each difficulty and checks no job choice dominates |

`trade_data.py` holds ports, goods, jobs, decisions and events (version 1 numbers). `v2.py` applies the version 2 changes and holds the rules and the personalities. The presets are in `confirm.py`.

`game/data/jobs.json` now holds jobs added by hand (the two intercepts) and `rooms.json` hand-written text; `export_f1.py` would overwrite them. The simulator does not model intercept jobs or pursuit.
