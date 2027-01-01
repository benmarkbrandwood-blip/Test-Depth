# The bar (docs/plan-g21-life-ashore.md, B1): a round buys what people are saying. Everything said is chosen by the game
# from its own figures; no model text. Talk also gets the ship noticed by whoever is after it.
extends RefCounted

const Peril = preload("peril.gd")
const Market = preload("market.gd")
const Money = preload("money.gd")
const Fight = preload("fight.gd")
const Moons = preload("moons.gd")
const Faults = preload("faults.gd")
const Rng = preload("rng.gd")


static func here(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.data.ports.has(game.port)


# What the place has for the Captain to sit in: a bar, a garden at a monastery, a watch room at a research station, else a cafe.
static func venue(game) -> String:
	var kind: String = game.data.ports[game.port].kind
	if kind in game.data.bar.kinds:
		return "bar"
	return game.data.bar.venue_of.get(kind, "cafe")


static func venue_info(game) -> Dictionary:
	return game.data.bar.venues[venue(game)]


# Who may come along: every post that is filled.
static func companions(game) -> Array:
	return game.data.crew.keys().filter(func(id): return id != game.vacancy and game.hired.get(id, id) != "") + game.mercs


static func party(game) -> Array:
	var with: Dictionary = game.visit.get("with", {})     # ids as keys: a visit holds only whole numbers
	return companions(game).filter(func(who): return who in with)     # in ship's order: a loaded game sorts its keys


# Those who can still be asked along, or told to stay behind: never a sixth.
static func choosable(game) -> Array:
	var with := party(game)
	var most: int = limit(game)
	return companions(game).filter(func(who): return with.size() < most or who in with)


# How many can go together: four, or fewer across to a small ship (rules.board_party, by the kind of ship being boarded).
static func limit(game) -> int:
	var table: Dictionary = game.data.rules.board_party
	if not mustering(game):
		return table.default
	var kind: String = ""
	if game.deciding.has("step") and game.data.jobs[game.job.id].has("boarding"):
		kind = game.data.jobs[game.job.id].boarding.get("ship", "")
	elif game.duel.get("crippled", 0) == 1:
		kind = game.duel.get("prey", "")
	return table.get(kind, table.default)


static func price(game) -> int:
	return game.data.bar.round + game.data.bar.round_each * party(game).size()


static func bring(game, who: Variant) -> String:
	if not (can_drink(game) or mustering(game)) or not who is String or not who in companions(game):
		return "they can't come"
	var with: Dictionary = game.visit.get("with", {}).duplicate()
	if who in with:
		with.erase(who)
	elif with.size() >= limit(game):
		return "five is as many as can go in together" if limit(game) >= 4 else "the lock takes only %s with the Captain" % ["nobody", "one", "two", "three", "four"][limit(game)]
	else:
		with[who] = 1
	game.visit["with"] = with
	game.events.append({"kind": "brought", "who": game.hired.get(who, who), "coming": who in with})
	return ""


# Each port's bar is one of the rooms in data/fight.json, always the same one.
static func room(game) -> String:
	var rooms: Array = game.data.fight.bars
	return rooms[game.data.ports.keys().find(game.port) % rooms.size()]


# A boarding about to be made: the Captain picks who goes across.
static func mustering(game) -> bool:
	return game.fight.is_empty() and (game.deciding.get("step", -1) == 0 or game.duel.get("crippled", 0) == 1)


# Who stands to go unless the Captain says otherwise: the security officer and one other.
static func muster(game) -> void:
	if game.party_chosen:                 # the Captain has said who (ready.gd)
		return
	var with := {}
	for who in usual(game):
		with[who] = 1
	game.visit["with"] = with


static func usual(game) -> Array:
	var aboard: Array = companions(game)
	if "okoye" in aboard:
		aboard.erase("okoye")
		aboard.push_front("okoye")
	return aboard.slice(0, mini(2, limit(game)))


static func wanted(game) -> bool:
	return not Money.shark_debts(game).is_empty() or notorious(game) or Moons.pressure(game, "ambush")


# Notoriety with any faction at the wary level: somebody remembers the ship.
static func notorious(game) -> bool:
	return game.notoriety.values().any(func(n): return n >= game.data.rules.notoriety_wary)


static func can_drink(game) -> bool:
	return here(game) and game.cash >= price(game) and game.visit.get("rounds", 0) < game.data.bar.rounds_per_visit


# Jobs talked of only in this bar that the Captain has not heard of yet.
static func unheard(game) -> Array:
	return game.data.jobs.values().filter(func(j): return j.get("bar", false) and j.from_port == game.port and not j.id in game.heard)


# Relic sites the Captain has not heard of. Only once the lanes are open: all of them lie far off.
static func unfound(game) -> Array:
	if not game.lanes_open():
		return []
	return game.data.expeditions.kinds.relic.places.filter(func(p): return not "relic:" + p in game.heard)


# The best thing to carry from here to another place, from today's prices: {} if nothing pays. `far` looks beyond this system.
static func tip(game, far := false) -> Dictionary:
	var best := {}
	var margin := 9
	for good in game.data.goods:
		if game.data.goods[good].legal != "legal":
			continue
		var buy: int = Market.price(game, good, "buy")
		for port in (game.data.ports.keys() if far else game.data.systems[game.data.system_of(game.port)].ports):
			if port == game.port:
				continue
			var sell: int = Market.price(game, good, "sell", port)
			if sell - buy > margin:
				margin = sell - buy
				best = {"good": good, "to": port, "buy": buy, "sell": sell}
	return best


# A round trip within this system, from today's prices, of two to four stops that ends where it began and pays on every leg.
# {} if none does. Each leg carries the legal good that pays most; the best loop is the one that earns most a day.
static func round_trip(game, longest := 4) -> Dictionary:
	var data = game.data
	var places: Array = data.systems[data.system_of(game.port)].ports
	var best := {}
	var best_rate := 0.0
	var stack: Array = [[game.port]]
	while not stack.is_empty():
		var path: Array = stack.pop_back()
		for next in places:
			var last: String = path[-1]
			if next == last or not data.linked(last, next) or data.days_between(last, next) <= 0:
				continue
			if next == game.port and path.size() >= 2:
				var done := _loop(game, path + [game.port])
				if not done.is_empty():
					var rate: float = float(done.per_crate) / done.days * (1.3 if path.size() >= 3 else 1.0)      # a longer round is the more interesting
					if rate > best_rate:
						best = done
						best_rate = rate
			elif not next in path and path.size() < longest:
				stack.append(path + [next])
	return best


static func _loop(game, path: Array) -> Dictionary:
	var legs: Array = []
	var total := 0
	var days := 0
	for i in range(path.size() - 1):
		var pick := {}
		var margin := 0
		for good in game.data.goods:
			if game.data.goods[good].legal != "legal":
				continue
			var gain: int = Market.price(game, good, "sell", path[i + 1]) - Market.price(game, good, "buy", path[i])
			if gain > margin:
				margin = gain
				pick = {"from": path[i], "to": path[i + 1], "good": good, "buy": Market.price(game, good, "buy", path[i]), "sell": Market.price(game, good, "sell", path[i + 1])}
		if pick.is_empty():
			return {}
		legs.append(pick)
		total += margin
		days += load("res://core/fuel.gd").leg(game, path[i], path[i + 1])
	return {"legs": legs, "per_crate": total, "days": days}


# Somebody at the stalls who knows the lanes, on some days: a pure function of the seed, the place and the day.
static func traveller(game) -> bool:
	return Rng._fnv1a("%d:traveller:%s:%d" % [game.game_seed, game.port, game.day()]) % 100 < game.data.bar.traveller_percent


static func drink(game) -> String:
	if not can_drink(game):
		return "there is no drinking to be done here now"
	Money.pay(game, price(game))
	game.visit["rounds"] = game.visit.get("rounds", 0) + 1
	_hear(game)
	trouble(game, party(game))
	return ""


# Talk travels, and somebody comes through the door: a brawl, when the ship is wanted for debt or known to a faction.
static func trouble(game, with: Array) -> void:
	if here(game) and venue(game) in ["bar", "cafe"] and wanted(game) and game.roll() <= (2 if Moons.pressure(game, "ambush") else 1):
		var foes: int = 1 + Money.shark_debts(game).size() + (2 if notorious(game) else 0) + game.rng.between("events", 0, 2)
		Fight.start(game, room(game), with, maxi(2, foes), "ambush")


# What a bar fight costs: a badly hurt fighter is patched at the Captain's expense, and a beating costs the crew's heart.
static func after(game, e: Dictionary, lay := true) -> void:
	if e.result == "lost":
		game.change_morale(-1)
	if e.result == "lost" or e.share <= 50:
		var who: String = e.hurt if e.hurt != "" else "captain"
		game.events.append({"kind": "patched_up", "who": game.hired.get(who, who), "cost": Peril.wound_cost(game)})
		Money.pay(game, Peril.wound_cost(game))
		if lay:          # nobody lies up in a berth that is under way
			game.lay_up(game.data.rules.wound_days)


# Talk about the Moons starts once the spy chapter is closed, and grows after the Waking.
static func _told(game, needs: String) -> bool:
	var held: bool = game.waking.has("day") and not game.passenger.has("done")      # the blockade is on
	return needs == "" or (needs == "chapter" and not game.chapter.is_empty()) or (needs == "waking" and game.waking.has("day")) \
		or (needs == "blockade" and held) or (needs == "lifted" and game.passenger.has("done"))


static func _hear(game) -> void:
	var die: int = game.rng.between("events", 1, 6)
	var jobs: Array = unheard(game)
	if not jobs.is_empty() and die <= 2:
		game.heard.append(jobs[0].id)
		game.events.append({"kind": "bar_job", "job": jobs[0].id})
		return
	var found: Dictionary = tip(game, die == 4 and game.lanes_open())     # now and then, a long haul worth making
	if not found.is_empty() and die <= 4:
		found["kind"] = "bar_tip"
		found["from"] = game.port
		game.events.append(found)
		return
	var leads: Array = game.data.bar.leads.filter(func(l): return l.get("venue", venue(game)) == venue(game) and (game.lanes_open() or not l.get("needs_lanes", false)) and _told(game, l.get("needs", "")))
	var sites: Array = unfound(game)
	if die <= 5 or die == 6 and sites.is_empty() and game.rng.between("events", 1, 2) == 1:
		game.events.append({"kind": "bar_lead", "where": venue(game), "text": leads[game.rng.between("events", 0, leads.size() - 1)].text})
	elif not sites.is_empty():
		var place: String = sites[game.rng.between("events", 0, sites.size() - 1)]
		game.heard.append("relic:" + place)
		game.events.append({"kind": "bar_relic", "place": place})
	else:
		game.events.append({"kind": "bar_nothing"})


# A mechanic who mends something over a drink talks while working, and the talk turns, if it can, to what is going on in the world.
static func after_repair(game, fault: String) -> void:
	game.events.append({"kind": "bar_repair", "fault": fault})
	var leads: Array = game.data.bar.leads.filter(func(l): return l.get("venue", venue(game)) == venue(game) and l.get("needs", "") != "" and (game.lanes_open() or not l.get("needs_lanes", false)) and _told(game, l.get("needs", "")))
	if leads.is_empty():
		_hear(game)
	else:
		game.events.append({"kind": "bar_lead", "where": venue(game), "text": leads[game.rng.between("events", 0, leads.size() - 1)].text})


static func mendable(game) -> Array:
	return game.data.faults.keys().filter(func(id): return (game.faults[id].broken or game.faults[id].patched) and game.data.faults[id].has("bar_repair") and Faults.in_bar(game))
