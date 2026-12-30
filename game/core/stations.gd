# Abandoned stations in the asteroid field: found, claimed, then used as a store. A station is not a port: no market, no jobs.
# game.stations: id -> {known, claimed, stock {good: crates}, cost {good: paid}, traffic, last}; game.at: the station the ship is at, or "".
# Using one too often as a base gets the ship seen: each visit adds traffic, traffic fades with the days away, and too much of it
# raises the hunters' interest (pursuit), which brings them sooner.
extends RefCounted

const Market = preload("market.gd")
const Money = preload("money.gd")

# What may be done while the ship is at a station (looking into things is always allowed).
const AT := ["wait", "stash", "fetch", "claim", "leave", "unfit", "accuse", "hire"]


static func blank() -> Dictionary:
	return {"known": 0, "claimed": 0, "stock": {}, "cost": {}, "traffic": 0, "last": 0}


static func stored(game, id: String) -> int:
	var n := 0
	for good in game.stations[id].stock:
		n += game.stations[id].stock[good]
	return n


# Found by Command's papers, or by the array's beacon.
static func tell(game, id: String, how: String) -> void:
	if game.stations[id].known == 0:
		game.stations[id].known = 1
		game.events.append({"kind": "station_found", "station": id, "how": how})


# The array may hear a station's beacon while the ship is under, after day 10, if it is not yet known.
static func listen(game) -> void:
	if game.day() < 10:
		return
	for id in game.data.stations:
		if game.stations[id].known == 0 and game.rng.between("director", 1, 6) == 1:
			tell(game, id, "heard")
			return


static func can_go(game, id: String) -> String:
	if not game.data.stations.has(id) or game.stations[id].known == 0:
		return "no such place is known"
	if game.at != "" or not game.voyage.is_empty():
		return "the ship isn't docked at a port"
	if game.yard_busy():
		return "the yard is still working on the ship"
	if game.port != game.data.stations[id].from:
		return "the way to it starts at %s" % game.data.ports[game.data.stations[id].from].name
	return ""


static func go(game, id: Variant) -> String:
	if not id is String:
		return "no such place is known"
	var why := can_go(game, id)
	if why != "":
		return why
	var station: Dictionary = game.data.stations[id]
	Money.pay(game, station.days * (Money.wage(game) + Money.fuel(game, game.port)))
	game.voyage = {"to": game.port, "arrive": game.watch + station.days * game.WATCHES_PER_DAY, "station": id}
	game.events.append({"kind": "departed_station", "station": id, "days": station.days})
	return ""


# The ship docks: the station's traffic is counted, and a ship seen too often is hunted sooner.
static func arrive(game, id: String) -> void:
	var state: Dictionary = game.stations[id]
	var station: Dictionary = game.data.stations[id]
	game.at = id
	if state.last > 0:
		state.traffic = maxi(0, state.traffic - (game.day() - state.last) / station.traffic_decay_days)
	state.traffic += 1
	state.last = game.day()
	game.events.append({"kind": "arrived_station", "station": id})
	var over: int = state.traffic - station.traffic_free
	if over > 0:
		for i in mini(over, 2):
			game.pursue()
		game.events.append({"kind": "station_seen", "station": id})


static func claim(game) -> String:
	var id: String = game.at
	if id == "" or game.stations[id].claimed == 1:
		return "nothing to claim"
	var station: Dictionary = game.data.stations[id]
	var die: int = game.roll()
	var passed: bool = die >= station.claim_roll
	game.events.append({"kind": "rolled", "die": die, "total": die, "needed": station.claim_roll, "passed": passed})
	if passed:
		game.stations[id].claimed = 1
		game.events.append({"kind": "station_claimed", "station": id})
	else:
		game.pursue()
		game.lay_up(1)
		game.events.append({"kind": "station_claim_failed", "station": id})
	return ""


static func stash(game, good: Variant, crates: Variant) -> String:
	var id: String = game.at
	if id == "" or game.stations[id].claimed == 0:
		return "the station isn't yours yet"
	if not good is String or not game.cargo.has(good) or not crates is int or crates < 1:
		return "nothing of that to store"
	var n: int = mini(crates, mini(game.cargo[good], game.data.stations[id].capacity - stored(game, id)))
	if n < 1:
		return "the store is full"
	var paid: int = game.cargo_cost[good] * n / game.cargo[good]
	Market.remove(game, good, n)
	var state: Dictionary = game.stations[id]
	state.stock[good] = state.stock.get(good, 0) + n
	state.cost[good] = state.cost.get(good, 0) + paid
	game.events.append({"kind": "stashed", "good": good, "crates": n})
	return ""


static func fetch(game, good: Variant, crates: Variant) -> String:
	var id: String = game.at
	if id == "" or not good is String or not game.stations[id].stock.has(good) or not crates is int or crates < 1:
		return "nothing of that is stored"
	var state: Dictionary = game.stations[id]
	var n: int = mini(crates, mini(state.stock[good], Market.space(game)))
	if n < 1:
		return "no room in the hold"
	var paid: int = state.cost[good] * n / state.stock[good]
	state.cost[good] -= paid
	state.stock[good] -= n
	if state.stock[good] == 0:
		state.stock.erase(good)
		state.cost.erase(good)
	game.cargo[good] = game.cargo.get(good, 0) + n
	game.cargo_cost[good] = game.cargo_cost.get(good, 0) + paid
	game.events.append({"kind": "fetched", "good": good, "crates": n})
	return ""


static func leave(game) -> String:
	var id: String = game.at
	if id == "":
		return "the ship isn't at a station"
	game.at = ""
	game.voyage = {"to": game.port, "arrive": game.watch + game.data.stations[id].days * game.WATCHES_PER_DAY, "back": 1}
	game.events.append({"kind": "left_station", "station": id})
	return ""


# Command's pods may be left at a claimed station too.
static func takes_pods(game) -> bool:
	return game.at != "" and game.stations[game.at].claimed == 1
