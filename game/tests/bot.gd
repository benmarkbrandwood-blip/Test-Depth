# A player bot: plays whole games through apply() in several styles and reports what happens.
#   godot --headless --path game -s tests/bot.gd -- style=trader mode=sandbox from=1 count=100 days=120
# Not part of tests/run.sh (it takes minutes). Prints one JSON line per style at the end.
extends "res://tests/run.gd"

const Hack = preload("res://core/hack.gd")
const Storylets = preload("res://core/storylets.gd")
const Peril = preload("res://core/peril.gd")
const Troubles = preload("res://core/troubles.gd")
const Dossier = preload("res://core/dossier.gd")
const Bounty = preload("res://core/bounty.gd")
const Tracking = preload("res://core/tracking.gd")
const Rigs = preload("res://core/rigs.gd")
const RigPlayer = preload("res://tests/rig_player.gd")

var style := "trader"
var last_ctx := ""       # what was going on when the last action was given: dive, hunt, duel, raid, fight, travel, other
var recent: Array = []   # the last event kinds of the game being played, to say how it ended
var heed := true         # heed=0: the crew's warnings about the state of the ship are ignored
var duo: Array = []      # duo=kidnapper+bounty: takes the first line, then turns between the two kinds of work
var duo_days := 15       # days spent on each kind before turning to the other
var mode := "sandbox"      # sandbox: the spy never gets away (no deadline), so the whole economy is tested; story: the real deadline, and the bot investigates
var cap_days := 120
var preset := "normal"    # the difficulty, set through the game as a player's choice is
var duel_turns := 0       # turns of the jump duel played, over all games
var quiet := false          # no director (no new faults): to see what the faults cost
var repays := false     # repay=1: when cash covers a debt, go to where it can be paid
var tend := true          # tend=0: crew troubles are left to fester, as the bot played before 2026-12-28
var along := true         # along=0: a career bot never takes an ordinary job that lies on its way
var greedy := false       # greedy=1: jobs by listed pay alone, and always the first choice, as the bot played before 2026-12-28
var rash := false         # rash=1: fights again while the crew are still hurt from the last fight
var shops := true         # shops=0: never buys the permanent parts or a medical bay, as the bot played before 2026-12-28
var shop_day := -1000     # when it last went to the yard to buy
var hoard := false        # hoard=1: never uses the bank's savings, and carries every credit
var story_clock := false  # stage=clock: the story moves on with the days, as for a player who follows it, bringing its hunters and bombs
var scans := 2            # scans=N: how often the pirate scans on each trip
var nosend := false      # nosend=1: never sends anyone to trouble aboard, to see what it costs
var single := false      # single=1: only one job at a time (the old way), to compare
var nocareer := false    # nocareer=1: Command's offer is never taken (the freelance player)
var dossier := 0        # dossier=1: take the liaison's brief and report as the work allows; 2: also go to watch the leader asked for
var funded := 0          # extra cash at the start, for a player who has earned before taking up a career
var kit := ""            # a pod already fitted
var local := false        # the botanist works whatever is nearest
var sound := false          # no recycler wear either
var anomalies: Array = []
var counts: Dictionary = {}
var seen_pick := Rng.new()


func _init() -> void:
	data.load_from("res://data")
	load("res://core/career.gd").quick = true
	data.rules.start_adrift = false          # begin docked, as the tests do
	var from := 1
	var count := 100
	for arg in OS.get_cmdline_user_args():
		var kv: PackedStringArray = arg.split("=")
		match kv[0]:
			"style": style = kv[1]
			"duo":
				duo = kv[1].split("+")
				style = duo[0]
			"duo_days": duo_days = int(kv[1])
			"bounty":          # percent on every warrant's pay, to try a balance
				for w in data.bounty.warrants:
					w.pay = w.pay * int(kv[1]) / 100
			"escape": data.bounty.escape = int(kv[1])
			"tend": tend = kv[1] == "1"
			"along": along = kv[1] == "1"
			"greedy": greedy = kv[1] == "1"
			"rash": rash = kv[1] == "1"
			"shops": shops = kv[1] == "1"
			"hoard": hoard = kv[1] == "1"
			"scans": scans = int(kv[1])
			"tune":               # tune=peril.warp.step:2 changes one number in any data table for this run
				var way: PackedStringArray = kv[1].split(":")[0].split(".")
				var into: Variant = data.get(way[0])
				for i in range(1, way.size() - 1):
					into = into[way[i]]
				into[way[-1]] = int(kv[1].split(":")[1])
			"backing":        # Command's advance for the unlawful trades and relics
				for line in ["kidnap", "assassin", "relics"]:
					data.rules.career.advance[line] = {"normal": int(kv[1]), "hard": int(kv[1])}
			"contract":       # percent on kidnapping and killing fees, and relic buyers' prices
				for w in data.bounty.warrants:
					if w.has("kind"):
						w.pay = w.pay * int(kv[1]) / 100
			"relicpay":
				for offer in data.expeditions.kinds.relic.buyers.values():
					offer.raw = offer.raw * int(kv[1]) / 100
					offer.tested = offer.tested * int(kv[1]) / 100
			"trace":          # percent on every trace's pay
				for t in data.tracking.traces:
					t.pay = t.pay * int(kv[1]) / 100
					t.command = t.command * int(kv[1]) / 100
			"hunting": data.rules.shark_hunt.found = int(kv[1])      # 0: nobody follows a late debt
			"worth":          # percent on what buyers pay for finds, to try a balance
				for kind in data.expeditions.kinds.values():
					for offer in kind.buyers.values():
						offer.raw = offer.raw * int(kv[1]) / 100
						offer.tested = offer.tested * int(kv[1]) / 100
			"preset": preset = kv[1]
			"funded": funded = int(kv[1])
			"repay": repays = kv[1] == "1"
			"single": single = kv[1] == "1"
			"nosend": nosend = kv[1] == "1"
			"nocareer": nocareer = kv[1] == "1"
			"stage":
				story_clock = kv[1] == "clock"
				Peril.forced_stage = -1 if story_clock else int(kv[1])
			"heed": heed = kv[1] == "1"
			"dossier": dossier = int(kv[1])
			"advance":
				for kind in data.rules.career.advance.values():
					for key in kind:
						kind[key] = int(kv[1])
			"grant":
				for key in data.rules.career.grant:
					data.rules.career.grant[key] = int(kv[1])
			"kit": kit = kv[1]
			"local": local = kv[1] == "1"
			"rest": data.expeditions.kinds.botanical.rest_days = int(kv[1])
			"glut": data.expeditions.kinds.botanical.glut_percent = int(kv[1])
			"season": data.expeditions.kinds.botanical.season_days = int(kv[1])
			"mode": mode = kv[1]
			"quiet": quiet = kv[1] == "1"
			"set":                              # set=director.gap:12 changes a number in the rules for this run
				var path: PackedStringArray = kv[1].split(":")[0].split(".")
				var table: Dictionary = data.rules
				for i in path.size() - 1:
					table = table[path[i]]
				table[path[-1]] = int(kv[1].split(":")[1])
			"sound": sound = kv[1] == "1"
			"from": from = int(kv[1])
			"count": count = int(kv[1])
			"days": cap_days = int(kv[1])
	var rows: Array = []
	for s in range(from, from + count):
		rows.append(play_one(s))
	print("BOT ", JSON.stringify(summary(rows)))
	quit()


func note(kind: String, seed_number: int, detail: String) -> void:
	counts[kind] = counts.get(kind, 0) + 1
	if anomalies.size() < 40 or not kind in ["cash below zero", "refused"]:
		anomalies.append("%s seed %d (%s): %s" % [kind, seed_number, style, detail])


func play_one(s: int) -> Dictionary:
	var game = full_game(s)
	if preset != "normal":
		game.new_game(s, data.rules.difficulty.presets[preset])
	if mode == "sandbox":
		game.deadline = 9999
		game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}      # the lanes are open, as after the spy: the whole map is played
	game.cash += funded
	if kit != "":
		game.pods.append(kit)
	if quiet:
		game.director.asked = 99999
	if sound:
		game.faults.recycler["in"] = 0
	var pick := Rng.new()
	pick.setup(s + 7000000)
	seen_pick = pick
	var steps := 0
	recent = []
	shop_day = -1000
	var last_day: int = game.day()
	var since_move := 0
	var kinds: Dictionary = {}
	var min_cash: int = game.cash
	var jobs_done := 0
	var worth: Dictionary = {}
	var flow: Dictionary = {}
	var accepted: Dictionary = {}
	var held_day := -1      # the first day a file on a leader holds
	while game.ending.is_empty() and game.day() <= cap_days and steps < 4000:
		if story_clock:
			Peril.forced_stage = clampi((game.day() - 10) / 20, 0, 5)
		var legal: Array = game.legal_actions()
		if legal.is_empty():
			note("stuck: no legal action", s, "day %d port %s" % [game.day(), game.port])
			break
		var action: Dictionary = choose(game, legal, pick)
		if action.get("type") in ["jump", "hold", "yield", "board_hunter", "leave_hunter"]:
			duel_turns += 1
		last_ctx = "dive" if not game.dive.is_empty() else ("hunt" if not game.hunt.is_empty() else ("duel" if not game.duel.is_empty() else ("raid" if not game.fight.is_empty() and game.fight.get("why", "") in ["prize", "raid", "boarding"] else ("fight" if not game.fight.is_empty() else ("travel" if action.get("type") == "travel" else "other")))))
		var why: String = game.apply(action)
		if why != "":
			note("refused", s, "%s -> %s" % [JSON.stringify(action), why])
			# the bot's own choice was refused: fall back to the game's own list, to see if that is accepted
			action = legal[pick.between("events", 0, legal.size() - 1)]
			why = game.apply(action)
			if why != "":
				note("refused legal", s, "%s -> %s" % [JSON.stringify(action), why])
				break
		steps += 1
		if held_day < 0 and data.dossier.leaders.keys().any(func(id): return Dossier.holds(game, id)):
			held_day = game.day()
		for e in game.events:
			recent.append(e.kind)
			if recent.size() > 14:
				recent.pop_front()
			kinds[e.kind] = kinds.get(e.kind, 0) + 1
			if e.kind == "dive_over":
				var tag := "dive_over." + str(e.outcome) + (".duel" if e.get("duel", false) else "")
				kinds[tag] = kinds.get(tag, 0) + 1
			for key in ["amount", "cost", "fine", "got"]:
				if e.has(key) and e[key] is int:
					flow[e.kind + "." + key] = flow.get(e.kind + "." + key, 0) + e[key]
			if e.kind == "accepted":
				accepted[e.job] = accepted.get(e.job, 0) + 1
			if e.kind == "paid":
				jobs_done += 1
		min_cash = mini(min_cash, game.cash)
		for mark in [10, 20, 30, 45, 60, 90, 120]:
			if game.day() >= mark and not worth.has(mark):
				var owed := 0
				for d in game.debts.values():
					owed += d.owed
				owed += game.lab_deal.get("loan", 0) + game.career.get("owed", 0)
				worth[mark] = game.cash + Money.savings(game) - owed
		if game.cash < 0:
			note("cash below zero", s, str(game.cash))
		if Market.space(game) < 0:
			note("hold overfull", s, "%d" % Market.space(game))
		if game.day() == last_day:
			since_move += 1
			if since_move > 200:
				note("no time passes", s, "200 actions on day %d (%s)" % [game.day(), JSON.stringify(action)])
				break
		else:
			last_day = game.day()
			since_move = 0
		if steps % 60 == 0:
			var text := Save.to_text(game)
			var back: Dictionary = Save.from_text(text, data)
			if back.game == null or Save.to_text(back.game) != text:
				note("save mismatch", s, back.error + " " + JSON.stringify(game.trace))
	if steps >= 4000:
		note("step cap", s, "day %d" % game.day())
	var debt := 0
	for d in game.debts.values():
		debt += d.owed
	debt += game.lab_deal.get("loan", 0) + game.career.get("owed", 0)
	if game.ending.get("outcome", "") in ["killed", "fell", "impounded", "vanished", "trapped", "swallowed", "ambushed", "boarded", "wounds", "surrounded"]:
		note("endctx:" + game.ending.outcome + ":" + last_ctx, s, "")
		note("end:" + game.ending.outcome, s, "ctx=%s | %s | day %d cash %d debts %s career %s port %s neglect %d morale %d broken %s" % [last_ctx, " ".join(recent.filter(func(k): return k in ["hunter", "patrol", "raider", "warp_bomb", "hunter_lingers", "dive_over", "duel_lost", "duel_boarded", "raiders_board", "fight_start", "fight_end", "duel_destroyed", "duel_crippled", "ended", "thrown"])), game.day(), game.cash, JSON.stringify(game.debts), game.career.get("id", ""), game.port, game.matters.get("peril", {}).get("neglect", 0), game.morale, str(Faults.broken_ids(game))])
	return {"seed": s, "day": game.day(), "steps": steps, "cash": game.cash + Money.savings(game), "debt": debt, "min_cash": min_cash, "ended": not game.ending.is_empty(),
		"outcome": game.ending.get("outcome", game.chapter.get("outcome", "")), "worth": worth, "flow": flow, "kinds": kinds, "accepted": accepted, "jobs_done": jobs_done, "held_day": held_day,
		"pods": game.pods.duplicate(), "stored": Stations.stored(game, "relay") if game.stations.has("relay") else 0,
		"station_claimed": game.stations.relay.claimed, "standing": game.standing.duplicate()}


# ---- choosing ----------------------------------------------------------------------------------------------------

func has(legal: Array, type: String) -> bool:
	return legal.any(func(a): return a.type == type)


func first_of(legal: Array, type: String) -> Dictionary:
	for a in legal:
		if a.type == type:
			return a
	return {}


func wait_to_arrival(game) -> Dictionary:
	return {"type": "wait", "watches": maxi(1, game.voyage.arrive - game.watch)}


func choose(game, legal: Array, pick) -> Dictionary:
	if nocareer:
		legal = legal.filter(func(a): return a.type != "take_career")
	if Rigs.out(game):
		return RigPlayer.pick(game) if style != "random" else legal[pick.between("events", 0, legal.size() - 1)]
	if style != "random":      # only those whose work it is take an order for ore or gas, or a trip for a party of people
		legal = legal.filter(func(a): return a.type != "accept" or not data.jobs[a.job].has("fetch") or data.jobs[a.job].fetch.kind == {"miner": "ore", "skimmer": "gas"}.get(style, ""))
	if not game.fight.is_empty():
		return fight_move(game, legal, pick)
	if not game.hunt.is_empty():
		return hunt_move(game, legal, pick)
	if not game.duel.is_empty():
		return duel_move(game, legal, pick)
	if not game.dive.is_empty():
		return dive_order(game, legal)
	if has(legal, "snag"):       # mend it when there is time; press on when a job would be late, or when it only costs a little pride
		var stop: Dictionary = data.chances.snags.filter(func(x): return x.id == game.matters.snag)[0]
		var tight: bool = Jobs.held(game).any(func(j): return 1 + (game.voyage.arrive + stop.mend.watches) / 4 > j.day + Jobs.allowed(game, j))
		return legal[1] if tight or style == "random" and pick.between("events", 0, 1) == 1 else legal[0]
	if game.vacancy != "":
		return legal[0]
	if legal.any(func(a): return a.type == "name_none"):            # the last call: name whoever the notes point at hardest
		var named: Array = legal.filter(func(a): return a.type == "name_spy")
		named.sort_custom(func(a, b): return Strength.level(game.notes, a.person) > Strength.level(game.notes, b.person))
		return named[0] if not named.is_empty() and Strength.level(game.notes, named[0].person) >= 1 else {"type": "name_none"}
	if has(legal, "rivals"):
		return legal[0] if Peril.tired(game) or style == "random" and pick.between("events", 0, 1) == 0 else legal[1]
	if not game.expedition.is_empty():
		return pick_find(game, legal)
	if game.deciding.has("hack"):
		return Hack.way(Hack.plan(game), game.deciding)[0]
	if not game.deciding.is_empty():
		return choose_decision(game, legal, pick)
	if style == "random":
		return vary(game, legal[pick.between("events", 0, legal.size() - 1)], pick)
	if tend:
		var eased: Dictionary = tend_crew(game, legal)
		if not eased.is_empty():
			return eased
	if not game.voyage.is_empty():
		if style == "pirate":
			for type in ["stalk", "scan"]:
				if has(legal, type) and (rash or not Peril.tired(game)) and (type != "scan" or (game.voyage.get("scans", 0) < scans and game.cash > 200)):
					return first_of(legal, type)
		return wait_to_arrival(game)
	if game.at != "":
		return at_station(game, legal)
	if not duo.is_empty():          # the first line of work is the career; every few days the other kind is worked
		style = duo[(game.day() / duo_days) % duo.size()]
	var line: String = {"bounty": "bounty", "botanist": "botany", "tracker": "tracking", "kidnapper": "kidnap", "assassin": "assassin", "relic": "relics", "pirate": "marque", "miner": "mining", "skimmer": "skimming"}.get(duo[0] if not duo.is_empty() else style, "trade")     # Command's offer, taken at once
	for a in legal:
		if a.type == "take_career" and a.career == line:
			return a
	if dossier > 0:
		for a in legal:
			if a.type in ["waking", "take_host", "assay", "take_brief", "tell_brandt", "watch_leader"]:
				return a
		if dossier == 2 and game.job.is_empty() and Dossier.leader(game).has("port"):
			var hop := toward(game, legal, [Dossier.leader(game).port])
			if not hop.is_empty():
				return hop
	var housekeeping: Dictionary = keep_house(game, legal)
	if not housekeeping.is_empty():
		return housekeeping
	if repays:
		var hop: Dictionary = lender_hop(game, legal)
		if not hop.is_empty():
			return hop
	if mode == "story":
		var inquiry: Dictionary = inquire(game, legal, pick)
		if not inquiry.is_empty():
			return inquiry
	match style:
		"trader": return trade(game, legal, pick)
		"pod": return pod_run(game, legal, pick)
		"botanist": return botany_run(game, legal, pick)
		"miner": return rig_run(game, legal, "ore")
		"skimmer": return rig_run(game, legal, "gas")
		"ferry": return ferry_run(game, legal, pick)
		"bounty": return bounty_move(game, legal)
		"tracker": return tracker_move(game, legal)
		"kidnapper": return contract_move(game, legal, "snatch")
		"assassin": return contract_move(game, legal, "mark")
		"relic": return relic_run(game, legal)
		"mixed": return mixed_move(game, legal, pick)
		"pirate": return pirate_move(game, legal, pick)
		_: return job_run(game, legal, pick)


# A quarrel or a trouble the crew have brought up is dealt with once a day, as the Crew tab prompts a player to.
func tend_crew(game, legal: Array) -> Dictionary:
	if has(legal, "bring_together"):
		return first_of(legal, "bring_together")
	for a in legal:
		if a.type == "talk" and a.how == "gentle":
			return a
	if has(legal, "check_room"):
		return first_of(legal, "check_room")
	return {}


# On the way to the nearest of these places. A job in hand is delivered first; an ordinary job that ends on the way is taken along;
# with nowhere to go, ordinary work fills the time.
func head_for(game, legal: Array, goal: Array) -> Dictionary:
	goal = goal.filter(func(p): return p != game.port)
	if not along:
		var plain: Dictionary = toward(game, legal, goal)
		return plain if not plain.is_empty() else {"type": "wait", "watches": 4}
	if not game.job.is_empty():
		return job_run(game, legal, seen_pick)
	if goal.is_empty():
		return job_run(game, legal, seen_pick)
	var best: Array = []
	var least := 1 << 30
	for p in goal:
		var path: Array = Routes.plan(game, p)
		var days := 0
		var at: String = game.port
		for stop in path:
			days += data.days_between(at, stop)
			at = stop
		if not path.is_empty() and days < least:
			least = days
			best = path
	var offers: Array = legal.filter(func(a): return a.type == "accept" and data.jobs[a.job].to_port in best and Jobs.plain(data.jobs[a.job]))
	if not offers.is_empty():
		offers.sort_custom(func(a, b): return data.jobs[a.job].pay > data.jobs[b.job].pay)
		return offers[0]
	var hop: Dictionary = toward(game, legal, goal)
	return hop if not hop.is_empty() else {"type": "wait", "watches": 4}


# The privateer: Command's prize orders first, ordinary work in the lands the letter covers, watching the lanes on every trip.
func pirate_move(game, legal: Array, pick) -> Dictionary:
	if has(legal, "take_order"):
		var open: Array = legal.filter(func(a): return a.type == "take_order")
		open.sort_custom(func(a, b): return _order_days(game, a.order) < _order_days(game, b.order))
		return open[0]
	for a in legal:
		if a.type == "bar_repair" and game.cash >= 600:
			return a
	var sale: Dictionary = sell_all(game, legal)
	if not sale.is_empty():
		return sale
	if game.matters.has("order"):
		var ends: Array = data.orders.orders.filter(func(o): return o.id == game.matters.order.id)[0].between
		return head_for(game, legal, [ends[1] if game.port == ends[0] else ends[0]] if game.port in ends else ends)
	if not data.systems[data.system_of(game.port)].sovereign in data.scanner.marque_sovereigns:
		return head_for(game, legal, data.ports.keys().filter(func(p): return data.systems[data.system_of(p)].sovereign in data.scanner.marque_sovereigns))
	return job_run(game, legal, pick)


func _order_days(game, id: String) -> int:
	return data.orders.orders.filter(func(o): return o.id == id)[0].between.map(func(p): return route_days(game, p)).min()


# Takes what it has learned is worth most; what it does not know, in the order laid out.
func pick_find(game, legal: Array) -> Dictionary:
	var best: Dictionary = first_of(legal, "take")
	for a in legal:
		if a.type == "take" and game.known.get(game.expedition.finds[a.find], "") in ["fine", "rare"]:
			best = a
			break
	return best if not best.is_empty() else {"type": "finish"}


# The first hop of the shortest way (in days) to the nearest of these places, as a travel action; {} when none is offered.
func toward(game, legal: Array, places: Array) -> Dictionary:
	var days := {game.port: 0}
	var first := {}
	var open: Array = [game.port]
	while not open.is_empty():
		var at: String = open[0]
		for p in open:
			if days[p] < days[at]:
				at = p
		open.erase(at)
		if at != game.port and at in places:
			for a in legal:
				if a.type == "travel" and a.to == first[at] and not a.get("dark", false):
					return a
			return {}
		for next in data.ports:
			if next != at and data.linked(at, next) and days[at] + data.days_between(at, next) < days.get(next, 100000):
				days[next] = days[at] + data.days_between(at, next)
				first[next] = first.get(at, next)
				open.append(next)
	return {}


# The plant collector: the two garden worlds in turn and the places that pay, then the laboratory offered on payments.
func botany_run(game, legal: Array, pick) -> Dictionary:
	if has(legal, "take_backing") and game.cash < 1500:
		return first_of(legal, "take_backing")
	for a in legal:
		if a.type == "borrow" and a.shark == "bank" and game.cash < 800:
			return a
	if has(legal, "salvage_lab"):
		return first_of(legal, "salvage_lab")
	if has(legal, "lab_deal"):
		return first_of(legal, "lab_deal")
	if has(legal, "test_finds") and (Expedition.count(game) >= 6 or data.expeditions.kinds.botanical.buyers.has(data.ports[game.port].kind)):
		return first_of(legal, "test_finds")
	for type in ["sell_finds", "survey"]:
		if has(legal, type):
			return first_of(legal, type)
	# A sensible botanist sells to the specialist firms and works the rich worlds; local=1 takes whatever is nearest.
	var botany: Dictionary = data.expeditions.kinds.botanical
	var buyers: Array = data.ports.keys().filter(func(p): return botany.buyers.has(data.ports[p].kind) and (local or data.ports[p].kind in botany.premium.places))
	var gardens: Array = (botany.richness.keys().filter(func(p): return p in ["verge", "canopy"] or Expedition.wild_now(game, botany, p)) if local else ["verge", "canopy"]).filter(func(p): return p != game.port and game.day() + 2 - game.surveyed.get(p, -1000) >= data.expeditions.regrow_days)
	var goal: Array = buyers if Expedition.count(game) >= 6 or gardens.is_empty() else gardens
	for who in game.debts.keys().filter(func(w): return data.rules.repay_at.has(w)):       # the sharks are far off: go back once a debt can be cleared, with the fare to spare
		if game.cash >= game.debts[who].owed + 600:
			goal = data.rules.repay_at[who]
	return head_for(game, legal, goal)


# The miner and the gas skimmer: work a place, carry it where it pays, and fill an order on the way.
func rig_run(game, legal: Array, kind: String) -> Dictionary:
	var it: Dictionary = data.rigs.kinds[kind]
	for a in legal:
		if a.type == "borrow" and a.shark == "bank" and game.cash < 800:
			return a
		if a.type == "fit" and a.pod == it.pod and game.cash >= 1500:
			return a
	var order: Dictionary = data.jobs[game.job.id].get("fetch", {}) if not game.job.is_empty() else {}
	var held := 0
	for id in game.finds:
		held += game.finds[id].raw if Expedition.kind_of_item(data, id) == kind else 0
	for a in legal:
		if a.type == "sell_finds" and Expedition.kind_of_item(data, a.item) == kind and Rigs.percent(game, kind) >= 100:
			if order.is_empty() or Rigs.held_for(game, order) - (game.finds[a.item].raw if a.item in Rigs.suits(game, order) else 0) >= order.crates:
				return a
	if has(legal, "rig_out") and Market.space(game) >= 6:
		return first_of(legal, "rig_out")
	if game.job.is_empty():
		for a in legal:
			if a.type == "accept" and data.jobs[a.job].has("fetch"):
				return a
	var goal: Array = it.sites.keys().filter(func(p): return p != game.port and Rigs.rested(game, p) <= 2)
	if not order.is_empty() and Rigs.held_for(game, order) >= order.crates:
		goal = [data.jobs[game.job.id].to_port]
	elif held >= 7 or goal.is_empty():
		goal = data.ports.keys().filter(func(p): return p != game.port and not it.sites.has(p) and data.expeditions.kinds[kind].buyers.has(data.ports[p].kind))
	if not Pods.has(game, it.pod) and game.cash >= 1900 and Pods.bays_used(game) < Pods.bays(game):
		goal = data.pods[it.pod].yards
	for who in game.debts.keys().filter(func(w): return data.rules.repay_at.has(w)):
		if game.cash >= game.debts[who].owed + 600:
			goal = data.rules.repay_at[who]
	if not order.is_empty():      # an order is filled before it's carried
		var step: Dictionary = toward(game, legal, goal.filter(func(p): return p != game.port))
		return step if not step.is_empty() else {"type": "wait", "watches": 4}
	return head_for(game, legal, goal)


# Passengers: berths once there's money to spare, then parties of people before any other job, and never under while they're aboard.
func ferry_run(game, legal: Array, pick) -> Dictionary:
	for a in legal:
		if a.type == "fit" and a.pod == "berths" and game.cash >= 2600 and game.debts.is_empty():
			return a
	for a in legal:
		if a.type == "accept" and data.jobs[a.job].get("needs", "") == "berths":
			return a
	if not Pods.has(game, "berths") and game.cash >= 3000 and game.debts.is_empty() and game.job.is_empty():
		return head_for(game, legal, data.pods.berths.yards)
	if Pods.has(game, "berths") and game.job.is_empty() and game.cash >= 600:      # on to where people are waiting
		return head_for(game, legal, data.jobs.values().filter(func(j): return j.get("needs", "") == "berths").map(func(j): return j.from_port))
	return trade(game, legal, pick)


# The bounty hunter: take the warrant on offer, ask after them where they were talked of, fight, take them back.
func bounty_move(game, legal: Array) -> Dictionary:
	var done := take_quarry(game, legal)
	if not done.is_empty():
		return done
	for a in legal:
		if a.type == "fit" and a.pod == "brig" and game.cash >= 1200:
			return a
		if a.type == "borrow" and a.shark == "bank" and game.cash < 800:
			return a
	var goal: Array = []
	if not game.prisoner.is_empty():
		goal = [Bounty.entry(game, game.prisoner.id).from]
	elif not game.warrant.is_empty():
		var w: Dictionary = Bounty.entry(game, game.warrant.id)
		goal = [w.hides[game.warrant.seen_a], w.hides[game.warrant.seen_b]]
	elif not Pods.has(game, "brig") and game.cash >= 1700:
		goal = data.rules.full_yards
	else:
		var free: Array = game.data.bounty.warrants.filter(func(w): return Bounty.kind(w) == "" and Bounty.can_hold(game, w) and game.day() - game.served.get(w.id, -1000) >= w.again)
		var top := 0
		for w in free:
			top = maxi(top, w.pay)
		goal = free.filter(func(w): return w.pay == top).map(func(w): return w.from)
	for who in game.debts.keys().filter(func(w): return data.rules.repay_at.has(w)):
		if game.cash >= game.debts[who].owed + 600:
			goal = data.rules.repay_at[who]
	return head_for(game, legal, goal)


# The unlawful trades: a contract on offer, the trail, the fight, the fee. Hires a mercenary when it needs one.
func contract_move(game, legal: Array, which: String) -> Dictionary:
	var mine: Array = legal
	for a in mine:
		if a.type == "hire_merc" and game.mercs.is_empty() and (which == "mark" or game.cash >= 2000):
			return a
		if a.type == "borrow" and a.shark == "bank" and game.cash < 800:
			return a
	var done := take_quarry(game, mine, which)
	if not done.is_empty():
		return done
	var goal: Array = []
	if not game.prisoner.is_empty():
		goal = [Bounty.entry(game, game.prisoner.id).from]
	elif not game.warrant.is_empty():
		var w: Dictionary = Bounty.entry(game, game.warrant.id)
		goal = [w.hides[game.warrant.seen_a], w.hides[game.warrant.seen_b]]
	else:
		goal = game.data.bounty.warrants.filter(func(w): return Bounty.kind(w) == which and game.day() - game.served.get(w.id, -1000) >= w.again).map(func(w): return w.from)
		if which == "mark" and game.mercs.is_empty():
			goal = data.ports.keys().filter(func(p): return data.ports[p].kind in data.bar.kinds)
	for who in game.debts.keys().filter(func(w): return data.rules.repay_at.has(w)):
		if game.cash >= game.debts[who].owed + 600:
			goal = data.rules.repay_at[who]
	return head_for(game, mine, goal)


# The relic hunter: dig at the sites Command named, sell where it pays.
func relic_run(game, legal: Array) -> Dictionary:
	for a in legal:
		if a.type == "borrow" and a.shark == "bank" and game.cash < 800:
			return a
	for type in ["lab_deal", "test_finds", "sell_finds", "survey"]:
		if has(legal, type):
			return first_of(legal, type)
	var relic: Dictionary = data.expeditions.kinds.relic
	var buyers: Array = data.ports.keys().filter(func(p): return relic.buyers.has(data.ports[p].kind))
	var sites: Array = relic.places.filter(func(p): return p != game.port and Expedition.heard_of(game, p) and game.day() + 2 - game.surveyed.get(p, -1000) >= data.expeditions.regrow_days)
	var goal: Array = buyers if Expedition.count(game) >= 4 or sites.is_empty() else sites
	for who in game.debts.keys().filter(func(w): return data.rules.repay_at.has(w)):
		if game.cash >= game.debts[who].owed + 600:
			goal = data.rules.repay_at[who]
	return head_for(game, legal, goal)


# Whatever can be done about a warrant where the ship is. A strong party goes after anyone with friends.
func take_quarry(game, legal: Array, which := "") -> Dictionary:
	legal = legal.filter(func(a): return a.type != "take_warrant" or Bounty.kind(Bounty.entry(game, a.warrant)) == which)
	for type in ["deliver", "seize", "ask_around", "take_warrant"]:
		if has(legal, type):
			if type == "seize" and Peril.tired(game) and not rash:      # the crew are still hurt from the last fight: rest first
				return {"type": "wait", "watches": 4}
			if type == "seize":
				for a in legal:
					if a.type == "bring" and Bar.party(game).size() < 4 and not a.who in Bar.party(game):
						return a
			return first_of(legal, type)
	return {}


# The tracker: take the work on offer, follow, listen, and sell it to whoever pays more.
func tracker_move(game, legal: Array) -> Dictionary:
	if has(legal, "send_command"):
		var t: Dictionary = Tracking.entry(game, game.trace.id)
		if t.command > t.pay:
			return {"type": "send_command"}
	for type in ["report_trace", "shadow", "ask_ship", "take_trace"]:
		if has(legal, type):
			return first_of(legal, type)
	for a in legal:
		if a.type == "borrow" and a.shark == "bank" and game.cash < 800:
			return a
	var goal: Array = []
	if not game.trace.is_empty():
		var t: Dictionary = Tracking.entry(game, game.trace.id)
		if game.trace.heard == 1:
			goal = [t.from]
		elif Tracking.rigged(game):
			goal = [Tracking.place(game)]
		else:
			goal = t.stops if game.trace.seen < 0 else [t.stops[game.trace.seen]]
	else:
		var free: Array = data.tracking.traces.filter(func(t): return game.day() - game.served.get(t.id, -1000) >= data.tracking.again)
		goal = free.map(func(t): return t.from)
	for who in game.debts.keys().filter(func(w): return data.rules.repay_at.has(w)):
		if game.cash >= game.debts[who].owed + 600:
			goal = data.rules.repay_at[who]
	return head_for(game, legal, goal)


# Ordinary jobs, with whatever warrant can be served on the way.
func mixed_move(game, legal: Array, pick) -> Dictionary:
	var done := take_quarry(game, legal)
	if not done.is_empty():
		return done
	for a in legal:
		if a.type == "fit" and a.pod == "brig" and game.cash >= 3000:
			return a
	return job_run(game, legal, pick)


# Send each fighter once to the square that strikes best (else nearest to a foe), then carry out the orders.
func fight_move(game, legal: Array, pick) -> Dictionary:
	if style == "random":
		return legal[pick.between("events", 0, legal.size() - 1)]
	var units: Array = game.fight.units
	for i in units.size():
		var me: Dictionary = units[i]
		if me.side != "us" or not Fight.up(me) or not me.plan.is_empty():
			continue
		var best := {}
		var score := _strike_score(game, me, me.pos)
		for a in legal:
			if a.type == "fight_move" and a.who == i:
				var s: int = _strike_score(game, me, a.cell)
				if s > score:
					score = s
					best = a
		if not best.is_empty():
			return best
	return {"type": "fight_go"}


func _strike_score(game, me: Dictionary, cell: Array) -> int:
	var best := -1000
	for them in game.fight.units:
		if them.side != "them" or not Fight.up(them):
			continue
		var d: int = Fight.distance(cell, them.pos)
		var trial: Dictionary = me.duplicate()
		trial.pos = cell
		best = maxi(best, 1000 + Fight.force(game, trial, them, false) * 10 - them.hp if d <= data.fight.styles[me.style].reach else -d * 10)
	return best


# Surface where the guess says it wins; else sweep.
func hunt_move(game, legal: Array, pick) -> Dictionary:
	if style == "random":
		return legal[pick.between("events", 0, legal.size() - 1)]
	if game.hunt.has("prey"):          # come up behind it, never in front: the crew and the hold are wanted whole
		var behind: Array = legal.filter(func(a): return a.type == "surface" and Hunt.outlook(game, a.cell) == "disable")
		if not behind.is_empty():
			return behind[0]
		var at: Array = Hunt.estimate(game)
		var off: Array = [at[0] - game.hunt.you[0], at[1] - game.hunt.you[1]]
		return {"type": "creep", "way": Duel.DIRS.find([signi(off[0]), 0] if absi(off[0]) >= absi(off[1]) and off[0] != 0 else [0, signi(off[1]) if off[1] != 0 else 1])}
	if Hunt.quiet(game):      # creep toward where it should be; listen when close; one sweep if the fix is old
		var guess: Array = Hunt.estimate(game)
		var dx: int = guess[0] - game.hunt.you[0]
		var dy: int = guess[1] - game.hunt.you[1]
		if game.hunt.turn - game.hunt.seen_turn >= 3 and game.hunt.alert < data.rules.hunt.alert_max - 1:
			return {"type": "sweep"}
		if absi(dx) + absi(dy) < 2:
			return {"type": "listen"}
		return {"type": "creep", "way": Duel.DIRS.find([signi(dx), 0] if absi(dx) >= absi(dy) else [0, signi(dy)])}
	var good: Array = legal.filter(func(a): return a.type == "surface" and Hunt.outlook(game, a.cell) != "")
	return good[pick.between("events", 0, good.size() - 1)] if not good.is_empty() else {"type": "sweep"}


# Jump where it may destroy or disable the hunter, preferring squares with no risk.
func duel_move(game, legal: Array, pick) -> Dictionary:
	if style == "random":
		return legal[pick.between("events", 0, legal.size() - 1)]
	if has(legal, "board_hunter"):
		if not game.duel.has("prey") or (Peril.tired(game) and not rash):
			return first_of(legal, "leave_hunter")
		for a in legal:
			if a.type == "bring" and Bar.party(game).size() < Bar.limit(game) and not a.who in Bar.party(game):
				return a
		return first_of(legal, "board_hunter")
	var jumps: Array = legal.filter(func(a): return a.type == "jump")
	var good: Array = jumps.filter(func(a): return Duel.outlook(game, a.cell).values().any(func(k): return k in ["destroy", "disable"]))
	var pool: Array = good if not good.is_empty() else jumps
	return pool[pick.between("events", 0, pool.size() - 1)]


func dive_order(game, legal: Array) -> Dictionary:
	if not nosend:
		var sends: Array = legal.filter(func(a): return a.type == "order" and a.order == "send")
		if not sends.is_empty():           # something is wrong aboard: send the one who knows it, if aboard, else the first
			var right: Array = sends.filter(func(a): return a.post in Troubles.best(game))
			return (right if not right.is_empty() else sends)[0]
	var names: Array = legal.filter(func(a): return a.type == "order").map(func(a): return a.order)
	if "capture" in names:
		return {"type": "order", "order": "capture"}
	if game.dive.heat >= 6 and "vent" in names:
		return {"type": "order", "order": "vent"}
	if "quiet" in names:
		return {"type": "order", "order": "quiet"}
	return legal[0]


func choose_decision(game, legal: Array, pick) -> Dictionary:
	var n: int = legal.size()
	if style == "random":
		return legal[pick.between("events", 0, n - 1)]
	if greedy or not has(legal, "decide") or game.job.is_empty() or not data.jobs[game.job.id].has("decision"):
		return legal[0]          # the first choice, whatever its odds: how the bot played before 2026-12-28
	var options: Array = Storylets.options(game, game.job.id)
	var best: Dictionary = legal[0]
	var top := -1000000.0
	for a in legal:
		if a.type == "decide":
			var worth: float = option_worth(game, options[a.option], game.job.scale)
			if worth > top:
				top = worth
				best = a
	return best


# What a choice brings on average, as a careful player would judge it from the odds and sums shown.
func option_worth(game, option: Dictionary, scale: int) -> float:
	var chance: float = 1.0 if option.roll_needed <= 0 else (7 - option.roll_needed) / 6.0
	var pay: float = Jobs.scaled(option.pay, scale)
	return chance * pay + (1.0 - chance) * ((pay if option.get("paid_on_fail", false) else 0.0) - option.fail_cost) - option.get("up_front_cost", 0) - option.extra_days * Jobs._day_cost(game, game.port) + option.get("morale", 0) * 60


# What a job on the board leaves over for each day it takes: its pay on average, less fuel, wages and docking on the way.
func job_rate(game, offer: Dictionary) -> float:
	var entry: Dictionary = data.jobs[offer.id]
	var pay: float = offer.pay
	if entry.has("decision"):
		var most := -1000000.0
		for option in entry.decision.options:
			most = maxf(most, option_worth(game, option, offer.scale))
		pay = most
	elif entry.has("deck") or entry.has("boarding"):
		pay *= 0.75
	var days := 0
	var cost := 0
	var at: String = game.port
	for stop in Routes.plan(game, entry.to_port):
		var leg: int = data.days_between(at, stop)
		days += leg
		cost += leg * Jobs._day_cost(game, at) + Money.mooring(game, stop)
		at = stop
	return (pay - cost) / maxf(1.0, days)


func at_station(game, legal: Array) -> Dictionary:
	if has(legal, "claim"):
		return first_of(legal, "claim")
	for good in game.cargo:
		if style == "pod":
			return {"type": "stash", "good": good, "crates": game.cargo[good]}
	if style == "pod" and game.stations.relay.claimed == 1 and game.pods.size() > 0 and Pods.is_return_place(game, "cargo") and Pods.can_unfit(game, "cargo") == "":
		return {"type": "unfit", "pod": "cargo"}
	return {"type": "leave"}


# Debts, faults, the crew's night out: what any careful captain does in port. A fault is repaired properly at the yard
# when there is the money for it (a patch fails again within three journeys); patched only when there is not.
func keep_house(game, legal: Array) -> Dictionary:
	for a in legal:
		if a.type == "repay":
			return a
	var active: Array = Faults.active_ids(game)
	if heed and Peril.urgent(game) and not Faults.broken_ids(game).is_empty():      # warned: see to the ship before the next run, job or no job
		for a in legal:
			if a.type == "repair" and game.cash >= data.faults[a.fault].repair.cost:
				return a
		for a in legal:
			if a.type == "travel" and a.to == data.rules.repair_port and game.port != data.rules.repair_port and game.cash >= 400:
				return a
		var yard: Dictionary = toward(game, legal, [data.rules.repair_port]) if game.port != data.rules.repair_port and game.cash >= 1000 else {}
		if not yard.is_empty():
			return yard
		for a in legal:
			if a.type == "patch":
				return a
	if not active.is_empty() and not smart_patch_only():
		for a in legal:
			if a.type == "repair" and game.cash >= data.faults[a.fault].repair.cost + 150:
				return a
		if game.job.is_empty() and game.cash >= 700 and game.port != data.rules.repair_port:
			for a in legal:
				if a.type == "travel" and a.to == data.rules.repair_port:
					return a
	for a in legal:
		if a.type == "patch" and (game.cash < 700 or smart_patch_only()):
			return a
	if not hoard:      # a rich ship banks what it does not need, and draws it out when it runs low
		for a in legal:
			if a.type == "bank_in" and a.amount == 5000 and game.cash >= 11000:
				return a
			if a.type == "bank_out" and a.amount == Money.savings(game) and game.cash < 800:
				return a
	if shops:                   # better parts and a medical bay are for money that is really spare: nothing owed, and a good reserve left
		var spare: int = game.cash + Money.savings(game) - game.lab_deal.get("loan", 0) - game.career.get("owed", 0)
		for d in game.debts.values():
			spare -= d.owed
		var ups: Array = game.matters.get("upgrades", [])
		for id in ["padded_vests", "strong_hatches"] + data.rules.upgrades.keys():
			var cost: int = data.rules.upgrades[id].cost
			if game.cash >= cost + 1500 and spare >= cost + 4000 and legal.has({"type": "upgrade", "part": id}):
				return {"type": "upgrade", "part": id}
		if game.cash >= 2600 and spare >= 5000 and legal.has({"type": "fit", "pod": "medibay"}):
			return {"type": "fit", "pod": "medibay"}
		var wanted: bool = ups.size() < data.rules.upgrades.size() or not game.pods.has("medibay")
		if wanted and game.job.is_empty() and game.warrant.is_empty() and game.prisoner.is_empty() and game.trace.is_empty() and spare >= 7000 and game.day() - shop_day > 20 and game.port != data.rules.repair_port:
			var yard: Dictionary = toward(game, legal, [data.rules.repair_port])
			if not yard.is_empty():
				if yard.to == data.rules.repair_port:
					shop_day = game.day()
				return yard
	if has(legal, "treat") and game.cash > 600 and (game.day() >= game.next_treat - data.rules.treat_early or game.morale <= 2):
		return first_of(legal, "treat")
	return {}


# The first step toward a place where a debt the purse can cover would be paid.
func lender_hop(game, legal: Array) -> Dictionary:
	for who in game.debts:
		if game.cash >= game.debts[who].owed + 200 and not Money.paid_here(game, who):
			var places: Array = data.rules.repay_at.get(who, [])
			if places.is_empty():
				continue
			return toward(game, legal, places)
	return {}


func smart_patch_only() -> bool:
	return style == "random"


func inquire(game, legal: Array, pick) -> Dictionary:
	for person in Verdict.accusable(game):
		if Strength.level(game.notes, person) >= 3:
			return {"type": "accuse", "person": person}
	var options: Array = legal.filter(func(a): return a.type in Investigate.KINDS)
	if options.is_empty():
		return {}
	return vary(game, options[pick.between("events", 0, options.size() - 1)], pick)


func sell_all(game, legal: Array) -> Dictionary:
	for a in legal:
		if a.type == "sell":
			var n: int = Market.can_sell(game, a.good)
			if n > 0 and Market.price(game, a.good, "sell") * game.cargo[a.good] >= game.cargo_cost.get(a.good, 0) * 9 / 10:
				return {"type": "sell", "good": a.good, "crates": n}
	return {}


func trade(game, legal: Array, pick) -> Dictionary:
	var sale: Dictionary = sell_all(game, legal)
	if not sale.is_empty():
		return sale
	var best := {"margin": 0}
	for a in legal:
		if a.type != "travel":
			continue
		for good in data.goods:
			var n: int = mini(Market.can_buy(game, good), Market.space(game))
			var margin: int = (mini(data.ports[a.to].sell[good], data.ports[a.to].buy[good]) - Market.price(game, good, "buy")) * n - data.days_between(game.port, a.to) * (data.rules.wage_per_day + data.ports[game.port].fuel_per_day)
			if n > 0 and margin > best.margin and not data.goods[good].legal != "legal":
				best = {"margin": margin, "good": good, "n": n, "to": a.to}
	if best.margin > 0 and game.cargo.is_empty():
		return {"type": "buy", "good": best.good, "crates": best.n}
	if not game.cargo.is_empty() and best.margin > 0:
		return {"type": "travel", "to": best.to}
	return job_run(game, legal, pick)          # no trade worth the trip: work


func route_days(game, to: String) -> int:
	var days := 0
	var at: String = game.port
	for stop in Routes.plan(game, to):
		days += data.days_between(at, stop)
		at = stop
	return days


func job_run(game, legal: Array, pick) -> Dictionary:
	if not game.job.is_empty() and not single and Jobs.held(game).size() < data.rules.jobs_held:
		var more: Array = legal.filter(func(a): return a.type == "accept")      # the game lists only those that fit the hold and the time
		if not more.is_empty():
			var held_to: Array = Jobs.held(game).map(func(j): return data.jobs[j.id].to_port)
			var same: Array = more.filter(func(a): return data.jobs[a.job].to_port in held_to)
			return (same if not same.is_empty() else more)[0]
	if not game.job.is_empty():
		var entry: Dictionary = data.jobs[game.job.id]
		if game.port == entry.to_port and not game.job.has("got") and not entry.has("boarding") and not entry.get("intercept", false):
			return {"type": "wait", "watches": 4}       # nothing left to do here; the arrival should have settled it
		if has(legal, "travel"):
			var to: String = entry.to_port
			var hop: Dictionary = toward(game, legal, [to])
			if not hop.is_empty():
				return hop
			var trips: Array = legal.filter(func(a): return a.type == "travel")
			return trips[pick.between("events", 0, trips.size() - 1)]
		return {"type": "wait", "watches": 4}
	var offers: Array = legal.filter(func(a): return a.type == "accept")
	if not offers.is_empty():
		var best: Dictionary = offers[0]
		var best_rate := -1000000.0
		var on_board := {}
		for offer in Jobs.offers(game):
			on_board[offer.id] = offer
		for a in offers:
			var e: Dictionary = data.jobs[a.job]
			var rate: float = float(e.pay) / maxf(1.0, float(route_days(game, e.to_port))) if greedy else job_rate(game, on_board[a.job])
			if rate > best_rate:
				best_rate = rate
				best = a
		return best
	var trips2: Array = legal.filter(func(a): return a.type == "travel")
	if trips2.is_empty():
		return {"type": "wait", "watches": 4}
	return trips2[pick.between("events", 0, trips2.size() - 1)]


# The 22-crate Command job, the pod it lends, and the relay station.
func pod_run(game, legal: Array, pick) -> Dictionary:
	if game.stations.relay.known == 1 and game.stations.relay.traffic < 2 and game.port == "haven" and game.job.is_empty() and has(legal, "go_station") and game.cash > 300:
		return first_of(legal, "go_station")
	if game.job.is_empty() and has(legal, "accept"):
		var big: Array = legal.filter(func(a): return a.type == "accept" and a.job == "j35")
		if not big.is_empty():
			return big[0]
	if game.job.is_empty() and game.pods.has("cargo") and game.loaned.has("cargo") and Pods.can_unfit(game, "cargo") == "" and Pods.is_return_place(game, "cargo"):
		return {"type": "unfit", "pod": "cargo"}
	if game.job.is_empty() and not game.port in ["bulwark", "respite", "slipway"]:
		var to_bulwark: Array = legal.filter(func(a): return a.type == "travel" and a.to == "bulwark")
		if not to_bulwark.is_empty():
			return to_bulwark[0]
	return job_run(game, legal, pick)


func summary(rows: Array) -> Dictionary:
	var out := {"style": "+".join(duo) if not duo.is_empty() else style, "mode": mode, "games": rows.size(), "anomalies": counts, "examples": anomalies}
	var cash: Array = rows.map(func(r): return r.cash)
	cash.sort()
	var days: Array = rows.map(func(r): return r.day)
	days.sort()
	var steps: Array = rows.map(func(r): return r.steps)
	steps.sort()
	var q := func(list: Array, p: float): return list[mini(list.size() - 1, int(list.size() * p))]
	out["cash"] = {"min": cash[0], "p10": q.call(cash, 0.1), "median": q.call(cash, 0.5), "p90": q.call(cash, 0.9), "max": cash[-1]}
	out["day"] = {"min": days[0], "median": q.call(days, 0.5), "max": days[-1]}
	out["duel_turns"] = duel_turns
	out["steps_median"] = q.call(steps, 0.5)
	var floor_worth: int = -3 * Money.percent(data.rules.start_cash, data.rules.difficulty.presets[preset].cash)
	out["afloat"] = rows.filter(func(r): return not r.ended and r.worth.has(60) and r.worth[60] >= floor_worth).size()      # at day 60
	out["ended"] = rows.filter(func(r): return r.ended).size()
	out["richer_than_start"] = rows.filter(func(r): return r.cash - r.debt > 1500).size()
	var bar_worth := 5000 if preset == "hard" else 10000
	out["succeeded"] = rows.filter(func(r): return not r.ended and r.cash - r.debt >= bar_worth).size()      # alive, and well clear
	out["rich"] = rows.filter(func(r): return not r.ended and r.cash - r.debt >= 30000).size()
	out["in_debt_at_end"] = rows.filter(func(r): return r.debt > 0).size()
	out["ever_below_300"] = rows.filter(func(r): return r.min_cash < 300).size()
	var outcomes := {}
	var kinds := {}
	var taken := {}
	for r in rows:
		outcomes[r.outcome] = outcomes.get(r.outcome, 0) + 1
		for k in r.kinds:
			kinds[k] = kinds.get(k, 0) + 1          # games in which it happened at least once
		for j in r.accepted:
			taken[j] = taken.get(j, 0) + 1
	var track := {}
	for mark in [10, 20, 30, 45, 60, 90, 120]:
		var vals: Array = rows.filter(func(r): return r.worth.has(mark)).map(func(r): return r.worth[mark])
		vals.sort()
		if not vals.is_empty():
			track[str(mark)] = q.call(vals, 0.5)
	out["median_net_worth_by_day"] = track
	var flows := {}
	for r in rows:
		for k in r.flow:
			flows[k] = flows.get(k, 0) + r.flow[k]
	for k in flows:
		flows[k] = flows[k] / rows.size()
	out["mean_flow_per_game"] = flows
	var per_game := {}
	for r in rows:
		for k in r.kinds:
			per_game[k] = per_game.get(k, 0) + r.kinds[k]
	for k in per_game:
		per_game[k] = snappedf(float(per_game[k]) / rows.size(), 0.1)
	out["mean_events_per_game"] = per_game
	out["outcomes"] = outcomes
	if dossier > 0:
		var held: Array = rows.map(func(r): return r.held_day).filter(func(d): return d >= 0)
		held.sort()
		out["file_holds"] = {"games": held.size(), "median_day": held[held.size() / 2] if not held.is_empty() else -1}
	out["games_with_event"] = kinds
	out["games_taking_job"] = taken
	out["games_with_pod"] = rows.filter(func(r): return not r.pods.is_empty()).size()
	out["games_claimed_station"] = rows.filter(func(r): return r.station_claimed == 1).size()
	return out
