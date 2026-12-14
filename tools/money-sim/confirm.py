exec(open('v2.py').read())
import json
from multiprocessing import Pool
def P(c): return dict(comforts=c,tools=c+500,engine=c+1500)
PRESET={"easy":dict(wage=60,fuel=.6,moor=.6,pay=1.0,gap=1.0,start=1800,luck=1,upg=1,prices=P(2000)),
        "medium":dict(wage=70,fuel=.7,moor=.7,pay=1.0,gap=1.0,start=1500,luck=0,upg=1,prices=P(2200)),
        "hard":dict(wage=80,fuel=.8,moor=.8,pay=1.0,gap=1.0,start=1200,luck=-1,upg=1,prices=P(2600))}
# The video game's rules (the paper kit has neither): where each lender is paid, and days late before a job is lost.
REPAY_AT=dict(Vell=["Haven","Kilnholm","Rafe"],Dace=["Haven","Greenreach","Saltmere"])
for _p in PRESET.values(): _p.update(repay_at=REPAY_AT,grace=3)
def point(n): o,c=run(PRESET[n],4000); return n,o,c
if __name__=="__main__":
    with Pool(3) as p: res=p.map(point,list(PRESET))
    json.dump({n:o for n,o,c in res},open('results.json','w'))
    for n,o,c in res: print("\n==",n.upper()); show(o)
    cov=sum((c for n,o,c in res),collections.Counter())
    want=["job "+j[0] for j in J]+[f"option {k}{'ABC'[i]}" for k,(t,o) in D.items() if k!="MANDATE" for i in range(len(o))]+["premium "+g for _,g in PREM]+["event "+e[0] for e in EVENTS]+["visit "+p for p in PORTS]+["upgrade "+u for u in UPG]+["loan Vell","loan Dace","rollover","missed payment","assassination attempt","assassination wounds","rumour","rumour trouble","cargo seized","heat repaired","recycler repaired","recycler patched","patch failed","accident","treat missed","treat extra","syndicate offer taken","loan repaid"]
    print("\nchecked",len(set(want)),"rules; never happened:",[w for w in want if not cov[w]] or "none")
    print("rarest:",sorted((cov[w],w) for w in set(want))[:5])
    c=res[1][2]
    for k,(t,o) in D.items():
        n=sum(c[f"option {k}{'ABC'[i]}"] for i in range(len(o)))
        if n: print(k,[f"{'ABC'[i]} {100*c[f'option {k}'+'ABC'[i]]//n}%" for i in range(len(o))])

    print("upgrade buys (all runs):",{u:cov["upgrade "+u] for u in UPG},"of",3*4000*9,"games")
