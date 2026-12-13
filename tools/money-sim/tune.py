exec(open('v2.py').read())
from multiprocessing import Pool
LV={"easy":(60,.6,1800,1),"medium":(70,.7,1500,0),"hard":(80,.8,1200,-1)}
def mk(n,c):
    w,f,st_,l=LV[n]; return dict(wage=w,fuel=f,moor=f,pay=1.0,gap=1.0,start=st_,luck=l,upg=1,prices=dict(comforts=c,tools=c+500,engine=c+1500))
def point(a): o,_=run(mk(*a),700); return a[0],a[1],mix(o),mix(o,'free')
if __name__=="__main__":
    with Pool() as p: res=p.map(point,[(n,c) for n in LV for c in range(1200,3601,200)],chunksize=1)
    for n in LV: print(n,"  ".join(f"{c}:{w:.0f}" for k,c,w,f in res if k==n))
    A={(n,c) for n in LV for c in range(1200,3601,200)}
import itertools
def dom():
    bad=[]
    for k,(_,opts) in D.items():
        def vec(o):
            _,pay,need,fail,sp,sf,mor,dd,cost=o; p=1 if need==0 else (7-need)/6
            v={"money":p*pay-(1-p)*fail-cost-105*dd,"days":-dd,"morale":mor,"sure":need==0}
            for f in ["Guild","Consortium","Union","Brokers","Syndicates","Choir","Command"]: v[f]=p*sp.get(f,0)+(1-p)*sf.get(f,0)
            return v
        for a in opts:
            for b in opts:
                if a is not b and all(vec(a)[x]>=vec(b)[x] for x in vec(a)) and vec(a)!=vec(b): bad.append((k,a[0][:30],"beats",b[0][:30]))
    return bad
print("dominated options:",dom() or "none")
