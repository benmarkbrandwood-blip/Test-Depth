exec(open('confirm.py').read().split('def point')[0])
import random, json
OUT="../../docs/playtest/trade/"   # run from tools/money-sim
R=json.load(open('results.json'))
rng=random.Random(11)
def table(h,rows): return "\n".join(["| "+" | ".join(map(str,h))+" |","|"+"---|"*len(h)]+["| "+" | ".join(str(c) for c in r)+" |" for r in rows])
L=["easy","medium","hard"]; P=PRESET
dist=table(["From \\ to"]+PORTS,[[a]+["-" if a==b else days(a,b) for b in PORTS] for a in PORTS])
settings=table(["","Easy","Medium","Hard"],[
 ["Starting cash"]+[P[l]["start"] for l in L],
 ["Crew wages and food per day of travel"]+[P[l]["wage"] for l in L],
 ["Luck (added to every die roll)"]+[f'{P[l]["luck"]:+d}' for l in L],
 ["Crew comforts"]+[P[l]["prices"]["comforts"] for l in L],
 ["Workshop tools"]+[P[l]["prices"]["tools"] for l in L],
 ["Engine tune"]+[P[l]["prices"]["engine"] for l in L]])
ports=table(["Port","What it is","Faction","Fuel per day (E / M / H)","Mooring (E / M / H)"],
 [[p,KIND[p],STAND[p]," / ".join(str(int(FUEL[p]*P[l]["fuel"])) for l in L)," / ".join(str(int(MOOR[p]*P[l]["moor"])) for l in L)] for p in PORTS])

player=f"""# D8 money playtest, version 2: Player Kit

**Librarian type:** plan
**Status:** DRAFT, 2026-12-13. Bot-tested, not yet played. Read this; do **not** open `trade-facilitator.md`.

## Your situation
You are the Captain. You have **24 days** and a ship with a **16-crate hold**. Choose **Easy, Medium or Hard**. Finish **owing no loan shark, with crew morale 3 or more and at least one upgrade**. After that, richer is better.

## Difficulty
{settings}

## Ports
{ports}

### Days of travel
{dist}

A day of travel costs wages plus the fuel price of the port you leave. Mooring is paid where you arrive.

## A port visit
The facilitator shows the market, what you know about prices elsewhere, and the job board, and totals up any purchase before you confirm it. You may trade, take **one job**, buy a rumour, repair, upgrade, borrow, repay or treat the crew, then travel.

## Jobs
- Finish by the deadline for full pay; late pays 10% less a day. A delay you *choose* in a job decision carries no extra penalty.
- **Jobs come back.** A job reappears 8 days after you took it, with its pay up or down a little.
- About half carry a decision. **Risk pays:** options that need a roll pay more. After any such roll, win or lose, your next one gets **+1** (does not stack).

## Trade
- Each port sells and buys only a few crates of each good per visit; a good you bought restocks after 4 days.
- You know prices at ports you have visited, and whatever rumours tell you.
- **A few ports are short of something** and pay far above normal for it. Find these by visiting or by rumour. The demand returns 6 days after you fill it.
- **Rumour:** a day in the bars costs that day's wages plus 60 cr and tells you one such run. It can bring trouble (200 cr), more likely if you owe money or have upset someone.
- Stimulants are restricted and Elixir is illegal: both can be seized.

## Factions
Guild (Greenreach), Consortium (Kilnholm), Union (Rafe), Brokers (Haven), Syndicates (Saltmere), Choir (Sanctum) run from -2 to +2, starting at 0. Above 0: that port's prices are 5% better for you (+2 is no better than +1). Below 0: 10% worse and its jobs pay 20% less. At -2: no market there and no jobs to or from it. Every second ordinary job you complete for a port earns +1 with it.

## Morale
0 to 5, starting at 4. The crew expect a **treat** (150 cr) on days 8, 16 and 24; buying it up to 2 days early counts. You may buy one more per visit for +1. At 2 or less: -1 on all rolls, and accidents (150 cr).

## Loan sharks
- **Mother Vell** and **Dace** each lend 1,000 cr, at any port. Repay 1,300 within 8 days. If you cannot pay a cost, you must borrow.
- Late: the debt grows by a quarter, you get 8 more days, and a collector takes up to 4 crates.
- **Rollover:** one shark will buy your debts from you. You then owe that one 35% more, due in 8 days. Do it again and it grows again.
- Owing **both**, or owing **2,300 or more**, can bring an assassin.

## Ship faults
A heat fault stops new jobs and adds a day to each journey until repaired. A broken water recycler drains morale and stops rescue jobs.

## Upgrades (bought at Kilnholm)
- **Crew comforts:** morale never falls below 2; treats expected on days 12 and 24 only.
- **Workshop tools:** recycler repair costs half and patches hold.
- **Engine tune:** every journey of 3 or more days takes 1 day less.
"""
open(OUT+"trade-player-kit.md","w").write(player)

mk=[]
for p in PORTS:
    rows=[]
    for i,g in enumerate(GOODS):
        name=g+(f" ({LEGAL[g]})" if g in LEGAL else "")
        if (p,g) in PREM: rows.append([name,"none for sale",f"**{PREM[(p,g)][1]}** (shortage)",depth(i)])
        else: rows.append([name,buy(p,i),sell(p,i),depth(i)])
    mk.append(f"### {p} ({STAND[p]})\n"+table(["Good","Buy at","Port pays","Max crates"],rows))
order=list(PREM); rng.shuffle(order)
ev=list(EVENTS); random.Random(5).shuffle(ev)
def eff(sd,mor=0):
    t=[f"{k} {v:+d}" for k,v in sd.items()]+([f"morale {mor:+d}"] if mor else [])
    return ", ".join(t) if t else "no standing change"
def opt(k,Lt,o):
    text,pay,need,fail,sp,sf,mor,xd,cost=o
    out=f"**{Lt})** {text.rstrip('.')}. "
    if cost: out+=f"Costs {cost} now. "
    if xd: out+=f"Adds {xd} day(s), charged at wages plus fuel. "
    if need:
        bad='pay '+str(fail) if fail else 'no pay'
        if (k,'ABC'.index(Lt)) in PAID_ON_FAIL: bad=f'still paid {pay} cr'+(f', less {fail} repairs' if fail else '')+(', morale -1' if k=='J12' else '')
        out+=f"Roll {need}+. Pass: {pay} cr, {eff(sp)}. Fail: {bad}, {eff(sf)}."
    else: out+=f"{pay} cr, {eff(sp,mor)}."
    return out
dec=[[k,t.replace(" within 10 days"," within 10 days"),"<br>".join(opt(k,"ABC"[i],o) for i,o in enumerate(os_))] for k,(t,os_) in D.items()]
dice=[rng.randint(1,6) for _ in range(160)]
jobrows=[[j[0],j[1],j[2],j[3],j[4],j[5],j[6],"**decision**" if j[0] in D else "routine"] for j in J]
fac=f"""# D8 money playtest, version 2: Facilitator File (the Player must not read this)

**Librarian type:** plan
**Status:** DRAFT, 2026-12-13. Bot-tested (`trade-balance.md`), not yet played.

## 1. How to run it
- Ask for Easy, Medium or Hard and use that column of the player kit's settings. Start: day 1, Haven, hold 16, morale 4, all standing 0, no debt.
- **Every die roll:** take the next number from the dice list (section 7), add the difficulty's luck, subtract 1 if morale is 2 or less, add 1 if the Player has the risk bonus and this is a job-option roll. Never invent a roll.
- **Arrival, in order:** (1) journey costs; (2) the event (section 5) if not already resolved; (3) job result; (4) treat due dates passed; (5) accident roll if morale 2 or less (1-2: 150 cr); (6) overdue debts; (7) assassin roll if owing both sharks or 2,300 or more: a final result of 1 or less is an attempt, then roll: 3+ escape (morale -1), else 300 cr and 2 days.
- **At the port:** show this port's market, then **known prices elsewhere** (only visited ports and rumoured shortages), then the job board. Before any purchase, show: cost, cash left, next journey cost, cash after.
- **Ledger at the end of every reply:** Day | Port | Cash | Hold (with price paid) | Job (deadline) | Morale | Standing | Debts (due day) | Faults | Upgrades | Risk bonus.
- **End:** once day 25 or later is reached, finish that journey, let the Player sell and repay, then ask section 8.

## 2. Markets
Standing above 0: Player buys 5% cheaper and sells 5% dearer. Below 0: buys 10% dearer, sells 10% cheaper. Round half up. -2: closed. Max crates is per visit for selling; a good bought here restocks after 4 days. A shortage sale can be repeated 6 days after the last one.

"""+"\n\n".join(mk)+f"""

## 3. Jobs
Show only those offered **here**. One job at a time, hold space permitting. A taken job returns 8 days later; then roll: 1-2 pay -10%, 3-4 unchanged, 5-6 pay +10% (of the listed pay, rounded to 10). Late: -10% a day. Standing below 0 with the offering port: -20% pay. Every second routine job completed for a port (by where it was offered): +1 there.
{table(["ID","Offered at","Type","Deliver to","Days","Pay","Crates","Kind"],jobrows)}

**Command packet** (MANDATE below) is extra: it needs no hold space and does not count as the one job. At Command +1, offer one further packet at the next Haven visit: Haven to Kilnholm, 6 days, 700, routine.

## 4. Decisions (read on arrival)
Choice delays carry no late penalty. Any option with a roll gives the Player the risk bonus (+1) for the *next* one. Name who will mind before the Player chooses.
{table(["Job","Situation","Choices and results"],dec)}

## 5. Events, one per journey, in this order; start again after 14
{table(["Journey","Event"],[[i+1,e[1]] for i,e in enumerate(ev)])}
Notes: scrubber is paid at the port reached. A heat fault is repaired (250) at this port or any later one. A recycler patch holds for good with workshop tools. The Syndicate offer pays double the arrival port's price. **Elixir aboard on arriving at Rafe:** roll 3+, else it is seized and the Player pays 300.

## 6. Sharks, rumours, upgrades
- **Vell** and **Dace:** 1,000 lent, 1,300 due in 8 days, at any port; one loan each at a time. If the Player cannot pay a cost and owes both, Vell lends again (adds 1,300 to her debt).
- **Overdue:** debt x1.25 (round to 10), 8 more days, collector takes up to 4 crates.
- **Rollover:** the other shark (Vell if both are owed) takes all debt at x1.35 (round to 10), due in 8 days. **Borrowing from one and repaying the other in one visit is a rollover.** No assassin roll for a single debt under 2,300.
- **Rumour** (one per visit): +1 day, 60 cr plus a day's wages. Reveal the next unknown shortage in this order, skipping ports visited: {"; ".join(f"{d} wants {g}" for d,g in order)}. Say where it can be bought and both prices. Then roll for trouble: a final result of 1 or less (2 or less if in debt or any standing below 0) costs 200.
- **Upgrades** at Kilnholm only; prices in the player kit.
- **Recycler:** repair 400 at Kilnholm (200 with tools); patch 120 anywhere.

## 7. Dice (use in order)
{", ".join(map(str,dice))}

## 8. Afterwards (ask one at a time)
1. Which difficulty, and did it feel like that?
2. Was travel still too dear?
3. Did you find the shortage runs? Did you go back to one? Were rumours worth it?
4. Did you take risks? Did they feel worth it?
5. Did renewing jobs keep the board interesting, or feel repetitive?
6. Did you borrow or roll over? Did the growing debt worry you?
7. 1-5: fun ___ tension ___ clarity ___ . Would you play again?
Record also: end cash, debts, morale, upgrades, standing, minutes, and any case these rules did not cover.
"""
open(OUT+"trade-facilitator.md","w").write(fac)

names={"careful":"Careful","sharp":"Calculating","spender":"Spender","loyalist":"Loyalist","jobber":"Jobs only","trader":"Trader","gambler":"Gambler","debtor":"Borrower","random":"Random choices"}
o=sorted(names,key=lambda k:(k=="random",-R["medium"][k]["win"]))
bal=f"""# Money test version 2: automated balance test

**Librarian type:** reference
**Status:** 2026-12-13. Simulated players, not people.

## Result
Share of games meeting the goal (no shark owed, morale 3+, one upgrade). 4,000 games per style per difficulty.

{table(["Style","Easy","Medium","Hard"],[[names[k]]+[f'{R[l][k]["win"]}%' for l in L] for k in o]+[["**Average of the eight personalities**"]+[f'**{round(sum(R[l][k]["win"] for k in names if k!="random")/8)}%**' for l in L]])}

Targets were 70 / 50 / 30. "Random choices" is left out of the average.

## Median net worth at day 24 (cr)
{table(["Style","Easy","Medium","Hard"],[[names[k]]+[R[l][k]["net"] for l in L] for k in o])}

## Settings
{settings}

Fuel and mooring are 60% / 70% / 80% of the first kit's; wages were 114 and are now 60 / 70 / 80. Job pay for safe options is unchanged.

## What changed from version 1, and why
| Change | Reason |
|---|---|
| Cheaper travel | Operator: cost of travelling was quite high |
| Shortage runs and rumours | Trade earned 54 cr in run 1 |
| Jobs return after 8 days | Operator: renewing jobs |
| Risky options pay 30% more; +1 luck after taking a risk | In the simulation, always gambling ended poorer than always playing safe (median 3,242 against 3,931) and met the goal less often (43% against 63%). With the change: 4,588 against 3,931, and 53% against 63% |
| No choice moves standing by more than 1 | One failed roll closed Greenreach in run 1 |
| Rollover at +35%, assassins at 2,300 | Operator: refinancing delays the assassin and bites later |
| Upgrade prices raised | Cheap travel and shortage runs made 800 cr comforts trivial; price is now the main difficulty lever |

## Limits
- The bots know the odds and do sums instantly. They take a 2nd or 3rd best choice a quarter of the time, but a person may do worse: run 1's player did worse than the "careful" bot of that version.
- The styles are my own invention. A different mix would give different percentages.
- Risk settings were compared using one bot style at Medium. At the final rules, always gambling against always playing safe: median 4,734 against 3,682 cr, bad-luck tenth 2,319 against 1,920, good-luck tenth 7,582 against 5,958, goal met 60% against 66%.
- The Trader style meets the goal least often among the careful styles although it is the richest on Easy and Medium: it often lacks an upgrade (bought in 59 / 40 / 22% of games), because upgrades are sold only at Kilnholm.
- The Command packet is not simulated.
- Engine tune is rarely affordable in 24 days (bought in under 1% of games).
- Easy luck (+1) means a roll can only reach 1 when morale is low, so assassins and rumour trouble almost never happen on Easy.
"""
open(OUT+"trade-balance.md","w").write(bal)

prompt="""# Prompt: money playtest version 2 with Claude as facilitator

**Librarian type:** skill
**Status:** DRAFT, 2026-12-13.

Open a **new** Claude Code session in `/home/benbrandwood/Documents/dev/Starship_Game`, paste the box, and do not open `trade-facilitator.md` yourself. Do not expand tool output.

```
You are the FACILITATOR for a paper playtest of a game's money system. I am the PLAYER (the Captain).

SETUP, silently: read CLAUDE.md (design-only: no code in the project, no design-doc edits, no commits). Read docs/playtest/trade/trade-facilitator.md (your tables and procedure) and docs/playtest/trade/trade-player-kit.md (what I have been told). Read nothing else. The only file you may create or edit is docs/playtest/runs/trade-2-log.md.

RULES: follow the facilitator file exactly. Never invent a price, job, event or die roll; use the dice list in order. If something is not covered, make the smallest fair ruling, say it is a ruling, and log it. Do not advise me, and do not reveal coming events, markets I have not seen, or results a choice will lead to beyond its stated odds. Do the arithmetic carefully and show each cost and income line.

EVERY REPLY ends with the ledger.

KEEP docs/playtest/runs/trade-2-log.md up to date after every port visit (day, port, actions, money lines, die rolls used, event number, ledger). If your context is compacted, re-read the facilitator file and the log and tell me.

END: ask the section 8 questions one at a time and record the answers and an outcome summary in the log.

When ready, ask me only: Easy, Medium or Hard?
```
"""
open(OUT+"trade-claude-prompt.md","w").write(prompt)
