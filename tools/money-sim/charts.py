import json
R=json.load(open('results.json')); OUT="../../docs/playtest/charts/"
L=["easy","medium","hard"]; COL={"easy":"#84b9f3","medium":"#2370cd","hard":"#0e3d7e"}
NAMES={"careful":"Careful","sharp":"Calculating","spender":"Spender","loyalist":"Loyalist","jobber":"Jobs only","trader":"Trader","gambler":"Gambler","debtor":"Borrower","random":"Random choices"}
INK="#0b0b0b"; SUB="#52514e"; GRID="#e4e3df"
def head(w,h,title,sub):
    return [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" font-family="system-ui, Helvetica, Arial, sans-serif"><title>{title}</title><rect width="{w}" height="{h}" fill="#fcfcfb"/>',
            f'<text x="16" y="26" font-size="17" font-weight="600" fill="{INK}">{title}</text>',f'<text x="16" y="46" font-size="12" fill="{SUB}">{sub}</text>']
def legend(o,x=16,y=68):
    for l in L:
        o.append(f'<rect x="{x}" y="{y-10}" width="11" height="11" rx="2" fill="{COL[l]}"/><text x="{x+17}" y="{y}" font-size="12" fill="{INK}">{l.title()}</text>'); x+=90
def bar(o,x,y,w,h,c):
    if w<=0: return
    r=min(4,w)
    o.append(f'<path d="M{x},{y}h{w-r}a{r},{r} 0 0 1 {r},{r}v{h-2*r}a{r},{r} 0 0 1 -{r},{r}h-{w-r}z" fill="{c}"/>')
def grouped(file,title,sub,rows,maxv,ticks,fmt):
    W=760; x0=150; span=540; bh=11; gap=2; group=3*(bh+gap)+14; H=96+len(rows)*group+10
    o=head(W,H,title,sub); legend(o)
    for t in ticks:
        x=x0+span*t/maxv
        o.append(f'<line x1="{x}" y1="84" x2="{x}" y2="{H-26}" stroke="{GRID}"/><text x="{x}" y="{H-10}" font-size="11" text-anchor="middle" fill="{SUB}">{fmt(t)}</text>')
    y=92
    for name,vals,bold in rows:
        o.append(f'<text x="{x0-10}" y="{y+24}" font-size="12" text-anchor="end" fill="{INK}" font-weight="{700 if bold else 400}">{name}</text>')
        for i,(l,v) in enumerate(zip(L,vals)):
            yy=y+i*(bh+gap); w=span*max(v,0)/maxv
            bar(o,x0,yy,w,bh,COL[l])
            o.append(f'<text x="{x0+max(w,0)+5}" y="{yy+bh-1.5}" font-size="10.5" fill="{SUB}">{fmt(v)}</text>')
        y+=group
    o.append('</svg>'); open(OUT+file,'w').write("\n".join(o))
order=sorted((k for k in NAMES if k!="random"),key=lambda k:-R["medium"][k]["win"])
avg=[round(sum(R[l][k]["win"] for k in order)/len(order)) for l in L]
grouped("goal-by-style.svg","Simulated games meeting the goal","4,000 games per style per difficulty. Targets for the average: 70 / 50 / 30%.",
        [("Average of eight",avg,True)]+[(NAMES[k],[R[l][k]["win"] for l in L],False) for k in order+["random"]],100,[0,25,50,75,100],lambda v:f"{v}%")
grouped("net-worth-by-style.svg","Simulated median net worth at day 24","Cash plus cargo less debts, in credits. Negative values show as no bar.",
        [(NAMES[k],[R[l][k]["net"] for l in L],False) for k in order+["random"]],8000,[0,2000,4000,6000,8000],lambda v:f"{v:,}")
# run 1: where the money went
items=[("Starting cash",1500),("Jobs and packets",4720),("Trade, net",54),("Loans less repaid",700),("Nine journeys",-4397),("Faults and repairs",-670),("Comforts and treats",-1100),("Left at day 24",807)]
W=760; H=70+len(items)*30+10; o=head(W,H,"Playtest run 1: where the money went","One human run on the first kit, in credits.")
for i,(n,v) in enumerate(items):
    y=66+i*30; w=430*abs(v)/5000
    o.append(f'<text x="160" y="{y+13}" font-size="12" text-anchor="end" fill="{INK}">{n}</text>')
    bar(o,170,y,w,18,"#e34948" if v<0 else "#2370cd")
    o.append(f'<text x="{170+w+6}" y="{y+13}" font-size="11" fill="{SUB}">{"−" if v<0 else ""}{abs(v):,}{" spent" if v<0 else ""}</text>')
o.append('</svg>'); open(OUT+"run1-money.svg","w").write("\n".join(o))
print("average",avg)
