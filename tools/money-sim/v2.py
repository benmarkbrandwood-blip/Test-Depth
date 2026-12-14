import random, statistics as st, collections
exec(open('trade_data.py').read())
# ---- v2 changes to the data ----
def setopt(k,i,**kw):
    t,o=D[k]; f=["text","pay","need","fail","sp","sf","morale","days","cost"]; x=dict(zip(f,o[i])); x.update(kw); l=list(o); l[i]=tuple(x[n] for n in f); D[k]=(t,l)
setopt("J08",0,sf={"Guild":-1})
setopt("J14",0,pay=2400,text="Take them for 1,200 extra. On a fail everything is seized and you are fined 400")
setopt("J11",0,pay=1150)
setopt("J14",0,pay=2000,text="Take them for extra pay. On a fail everything is seized and you are fined 400")
# risk must pay: every option that needs a roll pays 30% more
for k,(t,o) in list(D.items()):
    for i,x in enumerate(o):
        if x[2]: setopt(k,i,pay=int(x[1]*1.3/10+.5)*10)
# no single choice moves a faction two steps down
for k,(t,o) in list(D.items()):
    for i,x in enumerate(o):
        setopt(k,i,sp={f:max(-1,v) for f,v in x[4].items()},sf={f:max(-1,v) for f,v in x[5].items()})
EVENTS=[EVENTS[i] for i in (0,1,2,10,3,8,6,7,5,9,12,4,11,13)]
# premium run: (destination, good) -> (source, price paid there)
PREM={("Sanctum","Alloys"):("Rafe",115),("Saltmere","Parts"):("Kilnholm",175),("Rafe","Medicine"):("Greenreach",220),
      ("Haven","Coolant"):("Saltmere",160),("Greenreach","Luxuries"):("Sanctum",440),("Rafe","Elixir"):("Saltmere",320)}
SHARK={"Vell":"Brokers","Dace":"Union"}
STAND={"Greenreach":"Guild","Kilnholm":"Consortium","Rafe":"Union","Haven":"Brokers","Saltmere":"Syndicates","Sanctum":"Choir"}
UPG={"engine":2500,"tools":1500,"comforts":800}
END=24; ROLL=1.35; BIG=2300; REFILL=8
OLD=dict(wage=114,fuel=1.0,moor=1.0,pay=1.0,start=1500,luck=0,gap=1.0,upg=1.0)
PAID_ON_FAIL={("J05",2),("J12",0)}   # the delivery still happens
SLIP=0.25   # chance a non-random bot takes its 2nd or 3rd best choice
def r10(x): return int(x/10+.5)*10
def half(x): return int(x+.5)

class Game:
    def __init__(s,seed,style,cov,cfg):
        s.r=random.Random(seed); s.style=style; s.cov=cov; s.c=cfg
        s.cash=cfg["start"]; s.at="Haven"; s.d=1; s.morale=4; s.debt={}; s.stand=collections.defaultdict(int)
        s.cargo={}; s.known={}; s.heard=[]; s.upg=set(); s.fault=set(); s.patch=0; s.ev=0
        s.done={}; s.jobmult={}; s.fromport=collections.Counter(); s.bought={}; s.premsold={}; s.treated=set(); s.tip=0
        s.events=list(EVENTS); s.r.shuffle(s.events)
        s.nerve=0
        s.borrowed=False; s.trade=0; s.jobpay=0; s.attempts=0
    def price(s,u): return s.c['prices'][u] if 'prices' in s.c else r10(UPG[u]*s.c['upg'])
    def hit(s,k): s.cov[k]+=1
    def die(s): return s.r.randint(1,6)+s.c["luck"]-(1 if s.morale<=2 else 0)
    def day(s,p): return s.c["wage"]+int(FUEL[p]*s.c["fuel"])
    def moor(s,p): return int(MOOR[p]*s.c["moor"])
    def addst(s,d):
        for f,v in d.items(): s.stand[f]=max(-2,min(2,s.stand[f]+v))
    def closed(s,p): return s.stand[STAND[p]]<=-2
    def bprice(s,p,i):
        if (p,GOODS[i]) in PREM: return None
        v=s.stand[STAND[p]]; return half(buy(p,i)*(.95 if v>0 else 1.1 if v<0 else 1))
    def sprice(s,p,i):
        if (p,GOODS[i]) in PREM:
            src,price=PREM[(p,GOODS[i])]; cost=buy(src,i); base=cost+(price-cost)*s.c['gap']
        else: base=sell(p,i)
        if GOODS[i]=="Luxuries" and p=="Sanctum" and s.d<=s.tip: base*=2
        v=s.stand[STAND[p]]; return half(base*(1.05 if v>0 else .9 if v<0 else 1))
    def room(s,p,i):
        if (p,GOODS[i]) in PREM and s.d-s.premsold.get((p,i),-99)<6: return 0
        return depth(i)
    def borrow(s,who):
        s.borrowed=True; old=s.debt.get(who,[0,0,0])
        s.debt[who]=[old[0]+1300,s.d+8,old[2]]; s.cash+=1000; s.hit("loan "+who)
    def pay(s,x):
        s.cash-=x
        while s.cash<0: s.borrow(next((w for w in SHARK if w not in s.debt),"Vell"))
    def rollover(s):
        owed=sum(v[0] for v in s.debt.values()); n=max(v[2] for v in s.debt.values())+1
        new=next((w for w in SHARK if w not in s.debt),"Vell")
        s.debt={new:[r10(owed*ROLL),s.d+8,n]}; s.hit("rollover")
    def look(s):
        if not s.closed(s.at): s.known[s.at]=True
    def knows(s,p,i):
        if p in s.known or (p,GOODS[i]) in s.heard: return s.sprice(p,i)
        return None
    def sell_here(s,final=False):
        if s.closed(s.at): return
        for i,(n,c) in list(s.cargo.items()):
            price=s.sprice(s.at,i)
            best=max((s.knows(p,i) or 0 for p in PORTS if p!=s.at),default=0)
            keep = best>price*1.15 and best>c
            if s.style=="random": keep=s.r.random()<.4
            if final: keep=False
            k=min(n,s.room(s.at,i))
            if k and not keep:
                s.cash+=k*price; s.trade+=k*price
                if (s.at,GOODS[i]) in PREM: s.premsold[(s.at,i)]=s.d; s.hit("premium "+GOODS[i])
                if n-k: s.cargo[i]=(n-k,c)
                else: del s.cargo[i]
    def space(s,job): return HOLD-sum(n for n,c in s.cargo.values())-(job[6] if job else 0)
    def plan_cargo(s,to,space,money,illegal):
        out=[]; items=[]; prof=0
        if s.closed(s.at) or s.closed(to): return out,prof
        for i,g in enumerate(GOODS):
            if g in LEGAL and not illegal: continue
            p=s.bprice(s.at,i); q=s.knows(to,i)
            if p is None or q is None or q<=p or s.d-s.bought.get((s.at,i),-99)<4: continue
            items.append((q-p,i,p,s.room(to,i)))
        for m,i,p,room in sorted(items,reverse=True):
            n=max(0,min(space,depth(i),room,int(money//p)))
            if n: out.append((i,n,p)); space-=n; money-=n*p; prof+=n*m
        return out,prof
    def buy_goods(s,lst):
        for i,n,p in lst:
            if n<=0 or n*p>s.cash: continue
            s.cash-=n*p; s.trade-=n*p; s.bought[(s.at,i)]=s.d
            on,oc=s.cargo.get(i,(0,0)); s.cargo[i]=(on+n,(on*oc+n*p)/(on+n))
    def rumour(s):
        left=[k for k in PREM if k not in s.heard and k[0] not in s.known]
        s.d+=1; s.pay(60+s.c["wage"]); s.hit("rumour")
        if left: s.heard.append(s.r.choice(left))
        if s.die()<=(2 if (s.debt or any(v<0 for v in s.stand.values())) else 1): s.pay(200); s.hit("rumour trouble")
    def offers(s):
        if "heat" in s.fault: return []
        out=[]
        for j in J:
            if j[1]!=s.at or s.closed(j[1]) or s.closed(j[3]): continue
            if s.d-s.done.get(j[0],-99)<REFILL: continue
            if "recycler" in s.fault and j[2]=="rescue": continue
            m=s.c["pay"]*s.jobmult.get(j[0],1)*(.8 if s.stand[STAND[j[1]]]<0 else 1)
            j=j[:5]+(r10(j[5]*m),)+j[6:]
            if j[6]<=s.space(None): out.append(j)
        return out
    def scale(s,x): return r10(x*s.c["pay"])
    def value(s,o):
        _,pay,need,fail,sp,sf,mor,xd,cost=o; need=max(0,need-s.c["luck"]) if need else 0
        p=1 if need==0 else (7-need)/6
        stand=p*sum(sp.values())+(1-p)*sum(sf.values())
        ev=p*s.scale(pay)-(1-p)*fail-cost-s.day(s.at)*xd+150*mor
        if s.style=="random": return s.r.random()
        if s.style=="careful": return (10000 if need==0 else 0)+ev+100*stand
        if s.style=="gambler": return pay+(0 if need==0 else 500)
        if s.style=="loyalist": return 2000*stand+ev
        return ev+150*stand
    def turn(s):
        k=s.style; R=s.r
        s.hit("visit "+s.at); s.look(); s.sell_here()
        for who in list(s.debt):
            amt=s.debt[who][0]; reserve={"careful":300,"spender":100,"debtor":99999,"gambler":1200}.get(k,400)
            want=R.random()<.3 if k=="random" else s.cash>=amt+reserve
            if want and s.cash>=amt and s.at in s.c.get('repay_at',{}).get(who,[s.at]): s.cash-=amt; del s.debt[who]; s.hit("loan repaid")
        if s.debt and min(v[1] for v in s.debt.values())-s.d<=3:
            owed=sum(v[0] for v in s.debt.values())
            if k in("debtor","gambler") or (k=="sharp" and s.cash<owed) or (k=="random" and R.random()<.2): s.rollover()
        if (k=="debtor" and not s.debt and s.cash<1500) or (k=="gambler" and not s.debt and s.cash<900) or (k=="random" and R.random()<.08):
            who=next((w for w in SHARK if w not in s.debt),None)
            if who: s.borrow(who)
        will = k in("careful","sharp","trader","spender","loyalist","jobber") or R.random()<.5
        if "heat" in s.fault and will: s.pay(250); s.fault.discard("heat"); s.hit("heat repaired")
        if "recycler" in s.fault or s.patch:
            if s.at=="Kilnholm" and will: s.pay(400//(2 if "tools" in s.upg else 1)); s.fault.discard("recycler"); s.patch=0; s.hit("recycler repaired")
            elif "recycler" in s.fault and will: s.pay(120); s.fault.discard("recycler"); s.patch=0 if "tools" in s.upg else 3; s.hit("recycler patched")
        if s.at=="Kilnholm":
            for u,need in (("comforts",{"spender":0,"careful":500,"random":0,"gambler":900}.get(k,400)),("tools",{"spender":100,"random":0}.get(k,900)),("engine",{"spender":100,"random":0}.get(k,900))):
                if u not in s.upg and s.cash>=s.price(u)+need and (k!="random" or R.random()<.25): s.cash-=s.price(u); s.upg.add(u); s.hit("upgrade "+u); break
        keen=k in("careful","sharp","spender","loyalist") or R.random()<.5
        due=(12,24) if "comforts" in s.upg else (8,16,24)
        owed=next((t for t in due if t-2<=s.d and t not in s.treated),None)
        if owed and keen and s.cash>=150: s.cash-=150; s.treated.add(owed); s.hit("treat due")
        elif s.morale<4 and s.cash>=500 and keen: s.cash-=150; s.morale+=1; s.hit("treat extra")
        if (k=="random" and R.random()<.1) or (len(s.heard)<{"trader":2,"sharp":1,"gambler":1}.get(k,0) and s.cash>500): s.rumour()
        offers=s.offers(); illegal=k in("gambler","random","debtor")
        if k=="random":
            j=R.choice(offers) if offers and R.random()<.65 else None
            to=j[3] if j else R.choice([p for p in PORTS if p!=s.at])
            lst=[]
            if R.random()<.5 and not s.closed(s.at):
                sp=s.space(j)
                for i in R.sample(range(10),2):
                    p=s.bprice(s.at,i)
                    if p:
                        n=max(0,min(sp,depth(i),int(s.cash*R.random()//p))); sp-=n; lst.append((i,n,p))
        else:
            opts=[]
            for j in offers+[None]:
                for to in ([j[3]] if j else [p for p in PORTS if p!=s.at]):
                    n=days(s.at,to); cost=n*s.day(s.at)+s.moor(to)
                    lst,prof=([],0) if k=="jobber" else s.plan_cargo(to,s.space(j),max(0,s.cash-cost),illegal)
                    held=sum(q*(s.knows(to,i) or 0) for i,(q,c) in s.cargo.items())*.5
                    jp=0
                    if j:
                        jp=j[5]
                        if j[0] in D: jp=max(s.scale(o[1])*(1 if o[2]==0 else (7-o[2])/6) for o in D[j[0]][1])
                        if k=="loyalist": jp+=200
                    explore=0 if to in s.known else {"trader":200,"sharp":150,"gambler":100}.get(k,60)
                    wt={"trader":1.8,"jobber":0}.get(k,1)
                    # head for a place where a debt that falls due soon can be paid
                    pull=sum(v[0]*.25 for w,v in s.debt.items() if v[1]-s.d<=6 and s.cash>=v[0] and to in s.c.get('repay_at',{}).get(w,[]))
                    opts.append(((jp+wt*prof+held+explore+pull-cost)/n+R.uniform(-50,50),to,j,lst))
            opts.sort(key=lambda o:-o[0]); pick=R.randint(1,min(2,len(opts)-1)) if R.random()<SLIP else 0
            _,to,j,lst=opts[pick]
        s.buy_goods(lst)
        s.travel(to,j)
    def travel(s,to,j):
        k=s.style
        if j: s.done[j[0]]=s.d; s.jobmult[j[0]]=s.r.choice((.9,.9,1,1,1.1,1.1)); s.hit("job "+j[0])
        base=days(s.at,to)-(1 if "engine" in s.upg and days(s.at,to)>=3 else 0)+(1 if "heat" in s.fault else 0)
        kind=s.events[s.ev%len(s.events)][0]; s.ev+=1; s.hit("event "+kind)
        extra=0
        if "recycler" in s.fault: s.morale-=1
        elif s.patch:
            s.patch-=1
            if not s.patch: s.fault.add("recycler"); s.morale-=1; s.hit("patch failed")
        if kind=="recycler": s.fault.add("recycler"); s.morale-=1
        if kind=="heat": s.fault.add("heat")
        if kind=="raiders":
            if k in("careful","jobber","loyalist") or (k=="random" and s.r.random()<.5): extra=1
            elif s.die()<4: s.pay(400); s.morale-=1
        illegal=[i for i in s.cargo if GOODS[i] in LEGAL]
        if kind=="customs" and illegal and s.die()<4:
            for i in illegal: del s.cargo[i]
            s.pay(200); s.hit("cargo seized")
        n=base+extra; old=s.d
        total=n*s.day(s.at)+s.moor(to); s.d+=n; s.pay(total); s.at=to
        if kind=="scrubber":
            if k not in("random","gambler","debtor") or s.r.random()<.5: s.pay(150)
            else: s.morale-=1
        if kind=="good": s.morale+=1
        if kind=="tip": s.tip=s.d+6
        if kind=="offer" and s.cargo and k in("gambler","trader","debtor"):
            i=next(iter(s.cargo)); q0,c=s.cargo[i]; q=min(2,q0); got=2*s.sprice(to,i)*q; s.cash+=got; s.trade+=got
            s.addst({"Syndicates":1,"Brokers":-1}); s.hit("syndicate offer taken")
            if q0-q: s.cargo[i]=(q0-q,c)
            else: del s.cargo[i]
        el=next((i for i in s.cargo if GOODS[i]=="Elixir"),None)
        if to=="Rafe" and el is not None and s.die()<3: del s.cargo[el]; s.pay(300); s.hit("cargo seized")
        if j:
            late=max(0,(s.d-old)-j[4]); keep=max(0,1-.1*late)
            if 'grace' in s.c and late>s.c['grace']: s.addst({STAND[j[1]]:-1}); s.hit("job forfeit")
            elif j[0] in D:
                opts=D[j[0]][1]; o=max(opts,key=s.value)
                mode=s.c.get('choice')
                if mode=='bold': o=max(opts,key=lambda o:(o[2]>0,o[1]))
                elif mode=='safe': o=max(opts,key=lambda o:(o[2]==0,o[1]))
                elif s.r.random()<SLIP: o=s.r.choice(opts)
                s.hit(f"option {j[0]}{'ABC'[opts.index(o)]}")
                _,pay,need,fail,sp,sf,mor,xd,up=o
                s.pay(up)
                if xd: s.d+=xd; s.pay(xd*s.day(s.at))
                bonus=s.nerve if need else 0
                if need: s.nerve=1
                if need==0 or s.die()+bonus>=need: got=int(s.scale(pay)*keep); s.cash+=got; s.jobpay+=got; s.addst(sp)
                else:
                    s.pay(fail); s.addst(sf)
                    if (j[0],opts.index(o)) in PAID_ON_FAIL: got=int(s.scale(pay)*keep); s.cash+=got; s.jobpay+=got
                    if (j[0],opts.index(o))==("J12",0): s.morale-=1
                s.morale+=mor
            else:
                got=int(j[5]*keep); s.cash+=got; s.jobpay+=got
                s.fromport[j[1]]+=1
                if s.fromport[j[1]]%2==0: s.addst({STAND[j[1]]:1})
        for t in ((12,24) if "comforts" in s.upg else (8,16,24)):
            if old<t<=s.d and t not in s.treated:
                s.treated.add(t)
                if (k in("careful","sharp","spender","loyalist") or s.r.random()<.5) and s.cash>=150: s.cash-=150; s.hit("treat due")
                else: s.morale-=1; s.hit("treat missed")
        s.morale=max(2 if "comforts" in s.upg else 0,min(5,s.morale))
        if s.morale<=2 and s.die()<=2: s.pay(150); s.hit("accident")
        for who,v in list(s.debt.items()):
            if s.d>v[1]:
                v[0]=r10(v[0]*1.25); v[1]=s.d+8; s.hit("missed payment")
                take=4
                for i in list(s.cargo):
                    q0,c=s.cargo[i]; q=min(q0,take); take-=q
                    if q0-q: s.cargo[i]=(q0-q,c)
                    else: del s.cargo[i]
        if (len(s.debt)>=2 or any(v[0]>=BIG for v in s.debt.values())) and s.die()<=1:
            s.attempts+=1; s.hit("assassination attempt")
            if s.die()>=3: s.morale-=1
            else: s.pay(300); s.d+=2; s.hit("assassination wounds")
    def play(s):
        while s.d<=END: s.turn()
        s.look(); s.sell_here(final=True)
        for who in list(s.debt):
            if s.cash>=s.debt[who][0] and s.style!="random" and s.at in s.c.get('repay_at',{}).get(who,[s.at]): s.cash-=s.debt[who][0]; del s.debt[who]
        owe=sum(v[0] for v in s.debt.values()); stock=int(sum(n*c for n,c in s.cargo.values()))
        s.morale=max(0,min(5,s.morale))
        return dict(net=s.cash+stock-owe,borrowed=s.borrowed,morale=s.morale,
            free=not s.debt, win=(not s.debt and s.morale>=3 and len(s.upg)>0),up=bool(s.upg),
            trade=s.trade+stock,job=s.jobpay,attempt=s.attempts>0)

STYLES=["random","careful","gambler","trader","jobber","loyalist","spender","debtor","sharp"]
def run(cfg,N=4000):
    cov=collections.Counter(); out={}
    for k,sty in enumerate(STYLES):
        R=[Game(100000*k+n,sty,cov,cfg).play() for n in range(N)]
        pc=lambda f:round(100*sum(bool(x[f]) for x in R)/N)
        net=sorted(x["net"] for x in R)
        out[sty]=dict(win=pc("win"),free=pc("free"),borrowed=pc("borrowed"),attempt=pc("attempt"),upg=pc("up"),
            net=int(st.median(net)),p10=net[N//10],p90=net[9*N//10],trade=int(st.mean(x["trade"] for x in R)),job=int(st.mean(x["job"] for x in R)))
    return out,cov
def mix(out,c="win"): return sum(out[s][c] for s in STYLES[1:])/8     # the eight personalities; random reported apart
def show(out):
    cols=["win","free","borrowed","attempt","upg","net","p10","p90","trade","job"]
    print(f"{'style':9}"+"".join(f"{c:>9}" for c in cols))
    for k,v in out.items(): print(f"{k:9}"+"".join(f"{v[c]:>9}" for c in cols))
    print(f"personality mix: finish {mix(out):.0f}%  debt-free {mix(out,'free'):.0f}%  borrowed {mix(out,'borrowed'):.0f}%")
