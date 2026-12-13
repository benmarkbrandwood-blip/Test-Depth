exec(open('confirm.py').read().split('def point')[0])
for mode in ("safe","bold"):
    R=[Game(n,"sharp",collections.Counter(),dict(PRESET["medium"],choice=mode)).play() for n in range(8000)]
    net=sorted(x["net"] for x in R)
    print(f"{mode}: finish {100*sum(x['win'] for x in R)/len(R):.0f}%  median {net[4000]}  p10 {net[800]}  p90 {net[7200]}")
