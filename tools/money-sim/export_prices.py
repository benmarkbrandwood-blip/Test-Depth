# Writes game/tests/fixtures/prices.json from the simulator's price formulas (v2.py bprice and sprice,
# without shortages): {"port:good:standing": [buy, sell]}. Usage: python3 export_prices.py ../..
import json, sys
repo = sys.argv[1]
exec(open("trade_data.py").read())
half = lambda x: int(x + .5)
out = {f"{p.lower()}:{g.lower()}:{v}": [half(buy(p, i) * (.95 if v > 0 else 1.1 if v < 0 else 1)),
                                        half(sell(p, i) * (1.05 if v > 0 else .9 if v < 0 else 1))]
       for p in PORTS for i, g in enumerate(GOODS) for v in (-1, 0, 1)}
json.dump(out, open(f"{repo}/game/tests/fixtures/prices.json", "w"), indent=1)
print(len(out), "prices")
