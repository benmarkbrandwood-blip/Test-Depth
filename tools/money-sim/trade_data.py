PORTS=["Haven","Greenreach","Kilnholm","Rafe","Saltmere","Sanctum"]
KIND={"Haven":"Free Ports hub","Greenreach":"Verdant farm world","Kilnholm":"Foundry world","Rafe":"mining station","Saltmere":"Tidal Reach water world","Sanctum":"Cold Choir monastery"}
# travel days
T={("Haven","Greenreach"):2,("Haven","Kilnholm"):2,("Haven","Rafe"):3,("Haven","Saltmere"):3,("Haven","Sanctum"):4,
("Greenreach","Kilnholm"):3,("Greenreach","Rafe"):4,("Greenreach","Saltmere"):2,("Greenreach","Sanctum"):3,
("Kilnholm","Rafe"):2,("Kilnholm","Saltmere"):4,("Kilnholm","Sanctum"):3,("Rafe","Saltmere"):3,("Rafe","Sanctum"):2,("Saltmere","Sanctum"):2}
def days(a,b): return T.get((a,b)) or T[(b,a)]
GOODS=["Staples","Water","Alloys","Parts","Medicine","Electronics","Coolant","Luxuries","Stimulants","Elixir"]
BASE=[10,8,60,110,130,180,90,280,150,160]
IDX={"Haven":[1,1,1,1,1,1,1,1,1,1],
"Greenreach":[.6,.8,1.4,1.3,.8,1.3,1,1.1,1,1.2],
"Kilnholm":[1.3,1.2,.9,.6,1,.7,.8,1.1,1.1,1.2],
"Rafe":[1.4,1.4,.6,1.2,1.3,1.2,1.2,1.2,1.3,1.2],
"Saltmere":[.7,.7,1.3,1.3,1,1.3,.8,1,.9,.6],
"Sanctum":[1.1,1,1,1,1.2,.9,1,.8,1.2,1]}
LEGAL={"Stimulants":"restricted","Elixir":"illegal"}
def buy(p,i): return int(round(BASE[i]*IDX[p][i]))
def sell(p,i): return int(round(BASE[i]*IDX[p][i]*.88))
def depth(i): return max(1,min(8,round(700/BASE[i])))
FUEL={"Haven":40,"Greenreach":50,"Kilnholm":30,"Rafe":35,"Saltmere":45,"Sanctum":55}
MOOR={"Haven":120,"Greenreach":80,"Kilnholm":110,"Rafe":80,"Saltmere":90,"Sanctum":40}
FAC={"Greenreach":"Agriculture Guild","Kilnholm":"Foundry Consortium","Rafe":"Miners' Union","Haven":"Free-port Brokers","Saltmere":"Syndicates","Sanctum":"Cold Choir"}
CREW_DAY=114
# id, port offered, type, to, days allowed, pay, hold used, decision?
J=[
("J01","Haven","cargo","Greenreach",5,520,8,False),("J02","Haven","cargo","Kilnholm",4,700,6,True),("J03","Haven","smuggling","Rafe",6,1100,4,True),
("J04","Greenreach","cargo","Haven",5,560,10,False),("J05","Greenreach","rescue","Saltmere",4,800,2,True),("J06","Greenreach","cargo","Rafe",7,900,12,False),
("J07","Kilnholm","cargo","Rafe",4,540,8,False),("J08","Kilnholm","espionage","Greenreach",6,1150,0,True),("J09","Kilnholm","cargo","Haven",4,480,6,False),
("J10","Rafe","cargo","Kilnholm",4,500,12,False),("J11","Rafe","smuggling","Haven",6,1050,4,True),("J12","Rafe","rescue","Sanctum",2,820,2,True),
("J13","Saltmere","cargo","Greenreach",4,480,8,False),("J14","Saltmere","smuggling","Haven",6,1200,4,True),("J15","Saltmere","rescue","Sanctum",4,760,2,False),
("J16","Sanctum","cargo","Rafe",4,520,6,False),("J17","Sanctum","espionage","Kilnholm",6,1200,0,True),("J18","Sanctum","cargo","Haven",7,880,8,False),
]
HOLD=16

# option: (text, pay, need_die(0=sure), fail_cost, standing_if_pass, standing_if_fail, morale, extra_days, up_front_cost)
D={
"J02":("Drive parts for Kilnholm. At the dock a buyer offers 1,000 cr for them now.",[
 ("Deliver to the Consortium",700,0,0,{"Consortium":1},{},0,0,0),
 ("Sell to the buyer",1000,0,0,{"Consortium":-1,"Brokers":-1},{},0,0,0)]),
"J03":("Sealed medicine for the miners; a patrol hails you outside Rafe.",[
 ("Dive and wait it out (2 extra days)",1100,0,0,{"Union":1},{},0,2,0),
 ("Bluff. On a fail the cargo is lost and you are fined 300",1100,3,300,{"Union":1},{},0,0,0),
 ("Pay the patrol 400",1100,0,0,{"Union":1,"Syndicates":1,"Brokers":-1},{},0,0,400)]),
"J05":("A drifting boat from the farm world. Two survivors; one is a wanted union organiser. The crew dislike the risk of carrying them openly.",[
 ("Deliver both, as asked",800,0,0,{"Guild":1,"Union":1},{},-1,0,0),
 ("Hand the organiser to the port for a 300 bounty",1100,0,0,{"Union":-2},{},0,0,0),
 ("Put the organiser ashore secretly first. On a fail the Guild hears of it",800,3,0,{"Union":1},{"Union":1,"Guild":-1},0,0,0)]),
"J08":("Copy a Guild seed ledger for the Consortium.",[
 ("Copy everything. On a fail you are caught: no pay",1150,3,0,{"Guild":-1,"Consortium":1},{"Guild":-2},0,0,0),
 ("Copy only the prices",450,0,0,{},{},0,0,0),
 ("Warn the Guild instead: no pay",0,0,0,{"Guild":2,"Consortium":-1},{},0,0,0)]),
"J11":("Ore that is on no manifest, for a Haven buyer.",[
 ("Run it through. On a fail it is seized and you are fined 300",1050,3,300,{"Syndicates":1,"Brokers":-1},{"Brokers":-1},0,0,0),
 ("Declare it at customs",500,0,0,{"Brokers":1,"Syndicates":-1},{},0,0,0)]),
"J12":("A sick miner for the monastery infirmary. The reactor is running warm.",[
 ("Hot fast lane, on time. A hard run on a warm reactor",820,4,250,{"Union":1},{"Union":1},0,0,0),
 ("Cool slow lane: he travels in comfort, one day late (738 already includes the late penalty; apply no other)",738,0,0,{"Choir":1},{},0,1,0)]),
"J14":("Elixir for Haven. The seller adds two unmarked crates.",[
 ("Take them for 900 extra. On a fail everything is seized and you are fined 400",2100,3,400,{"Syndicates":1},{"Brokers":-1},0,0,0),
 ("Refuse them and deliver as agreed",1200,0,0,{"Syndicates":-1},{},0,0,0),
 ("Open them (small arms) and give them to the Brokers at Haven, one extra day",1200,0,0,{"Brokers":1,"Syndicates":-2},{},0,1,0)]),
"J17":("The monastery wants a Consortium transmission intercepted.",[
 ("Stay under and listen long. On a fail you are detected: no pay",1200,3,0,{"Choir":1},{"Consortium":-2},0,0,0),
 ("Listen briefly",500,0,0,{"Choir":1},{},0,0,0)]),
"MANDATE":("Offered by Command's liaison on the first Haven visit: carry a sealed packet to Sanctum within 10 days for 600 cr, no hold space. The Player may decline it. On delivery a Choir brother asks to read it.",[
 ("Refuse him",600,0,0,{"Command":1},{},0,0,0),
 ("Let him read it",600,0,0,{"Choir":2,"Command":-1},{},0,0,0)]),
}
EVENTS=[
("quiet","Quiet passage."),
("quiet","A crewman asks for shore time soon. Nothing happens yet."),
("recycler","**The water recycler fails.** Morale -1 now, and -1 again after each further journey until fixed. Repair: 400 at Kilnholm; patch at any port 120 (fails again 3 journeys later). **No new rescue (passenger) jobs while it is broken.**"),
("customs","Customs inspection: if you carry Stimulants or Elixir as trade goods, die 4+ to hide them, else lose them and pay 200."),
("quiet","Quiet passage."),
("scrubber","A scrubber needs a part: 150 cr at the next port, else morale -1."),
("raiders","Raiders shadow you. A) Dive: one extra day. B) Run hot: die 4+, else repair 400 and morale -1."),
("good","A good meal from the galley. Morale +1."),
("tip","A broker's message: Luxuries sell for double at Sanctum for the next 6 days."),
("customs","Customs inspection (as above)."),
("heat","Heat fault: repair 250 at this port or any later one. **Until fixed: no new jobs, and each journey takes 1 extra day.**"),
("quiet","Quiet passage."),
("offer","A Syndicate man offers double the port price for up to 2 crates of anything aboard. Accept: Syndicates +1, Brokers -1."),
("quiet","Quiet passage."),
]
