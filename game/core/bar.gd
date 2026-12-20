# The bar (docs/plan-g21-life-ashore.md, B1): a round buys what people are saying. Everything said is chosen by the game
# from its own figures; no model text. Talk also gets the ship noticed by whoever is after it.
extends RefCounted

const Market = preload("market.gd")
const Money = preload("money.gd")


static func here(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.data.ports[game.port].kind in game.data.bar.kinds


static func can_drink(game) -> bool:
	return here(game) and game.cash >= game.data.bar.round and game.visit.get("rounds", 0) < game.data.bar.rounds_per_visit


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


static func drink(game) -> String:
	if not can_drink(game):
		return "there is no drinking to be done here now"
	Money.pay(game, game.data.bar.round)
	game.visit["rounds"] = game.visit.get("rounds", 0) + 1
	_hear(game)
	Money.assassin(game, true)
	return ""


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
	var leads: Array = game.data.bar.leads.filter(func(l): return game.lanes_open() or not l.get("needs_lanes", false))
	var sites: Array = unfound(game)
	if die <= 5 or die == 6 and sites.is_empty() and game.rng.between("events", 1, 2) == 1:
		game.events.append({"kind": "bar_lead", "text": leads[game.rng.between("events", 0, leads.size() - 1)].text})
	elif not sites.is_empty():
		var place: String = sites[game.rng.between("events", 0, sites.size() - 1)]
		game.heard.append("relic:" + place)
		game.events.append({"kind": "bar_relic", "place": place})
	else:
		game.events.append({"kind": "bar_nothing"})
