# Buying and selling at the port where the ship is.
extends RefCounted

const Career = preload("career.gd")


# A port never pays more for a good than it asks, whatever the standing.
static func price(game, good: String, side: String, at := "") -> int:
	var here: String = at if at != "" else game.port
	if side == "sell":
		return mini(_listed(game, good, "sell", here), _listed(game, good, "buy", here))
	return _listed(game, good, side, here)


static func _listed(game, good: String, side: String, at: String) -> int:
	var place: Dictionary = game.data.ports[at]
	var listed: int = place[side][good]
	var entry: Dictionary = game.states.get(game.data.system_of(at), {})      # world.gd
	if entry.get("id", "") != "":
		listed = (listed * int(game.data.states[entry.id].prices.get(good, 100)) + 50) / 100
	var standing: int = game.standing[place.faction]
	if standing == 0:
		return listed
	var key: String = side + ("_good" if standing > 0 else "_poor") + "_percent"
	return (listed * game.data.rules[key] + 50) / 100


# The listed price averaged over the places of one system (the first, unless one is named), under the same cap:
# what is usual for this good there.
static func average(data, good: String, side: String, system := "") -> int:
	var places: Array = (data.systems[system] if system != "" else data.home_system()).ports
	var total := 0
	for id in places:
		var place: Dictionary = data.ports[id]
		total += mini(place.sell[good], place.buy[good]) if side == "sell" else place.buy[good]
	return (total * 2 + places.size()) / (places.size() * 2)


# The Captain remembers what each place paid.
static func look(game) -> void:
	if not is_open(game):
		return
	var prices := {}
	for good in game.data.goods:
		prices[good] = price(game, good, "sell")
	game.seen[game.port] = prices


static func is_open(game) -> bool:
	return game.standing[game.data.ports[game.port].faction] > -2 or game.visit.has("black")


# The Captain remembers what each market last paid.
static func remember(game) -> void:
	if not game.voyage.is_empty() or game.at != "" or not is_open(game):
		return
	var here := {}
	for good in game.data.goods:
		here[good] = price(game, good, "sell")
	game.quotes[game.port] = here


# The best of the last prices seen elsewhere: {"at": place, "price": n}, or {}.
static func best_seen(game, good: String) -> Dictionary:
	var best := {}
	var places: Array = game.quotes.keys()
	places.sort()      # a loaded game sorts its keys: the same answer either way
	for place in places:
		if place != game.port and game.quotes[place].get(good, 0) > best.get("price", 0):
			best = {"at": place, "price": game.quotes[place][good]}
	return best


# Crates in the hold: the trade cargo and the job's cargo.
static func used(game) -> int:
	var n := 0
	for good in game.cargo:
		n += game.cargo[good]
	for job in game.matters.get("jobs", []) + ([game.job] if not game.job.is_empty() else []):
		n += game.data.jobs[job.id].crates
	for id in game.finds:        # expedition finds (expedition.gd): a crate each
		n += game.finds[id].raw + game.finds[id].tested
	return n


# The hold's size: the bare ship's, and what any fitted pod adds.
static func hold(game) -> int:
	var size: int = game.data.rules.hold_crates
	for id in game.pods:
		size += game.data.pods[id].hold
	return size


# Free crates, after trade cargo and the job's cargo.
static func space(game) -> int:
	var building: String = game.visit.get("yard_pod", "") if game.yard_busy() else ""      # an extension isn't there to be filled until the yard has finished it
	return hold(game) - used(game) - (game.data.pods[building].hold if building != "" else 0)


# Crates of this good already bought here and not yet restocked.
static func _taken(game, good: String) -> int:
	var key: String = game.port + ":" + good
	if not game.bought_day.has(key) or game.day() - game.bought_day[key] >= game.data.rules.restock_days:
		return 0
	return game.bought_n[key]


static func can_buy(game, good: String) -> int:
	if not is_open(game):
		return 0
	var stock: int = game.data.goods[good].crates_per_visit - _taken(game, good)
	return maxi(0, mini(mini(stock, space(game)), game.cash / price(game, good, "buy")))


static func can_sell(game, good: String) -> int:
	if not is_open(game):
		return 0
	var demand: int = game.data.goods[good].crates_per_visit - game.visit.sold.get(good, 0)
	return maxi(0, mini(demand, game.cargo.get(good, 0)))


static func buy(game, good: Variant, crates: Variant) -> String:
	if not game.data.goods.has(good) or not crates is int or crates < 1 or crates > can_buy(game, good):
		return "that can't be bought here now"
	var cost: int = crates * price(game, good, "buy")
	var key: String = game.port + ":" + good
	game.bought_n[key] = _taken(game, good) + crates
	game.bought_day[key] = game.day()
	game.cash -= cost
	game.cargo[good] = game.cargo.get(good, 0) + crates
	game.cargo_cost[good] = game.cargo_cost.get(good, 0) + cost
	game.events.append({"kind": "bought", "good": good, "crates": crates, "cost": cost})
	return ""


static func sell(game, good: Variant, crates: Variant) -> String:
	if not game.data.goods.has(good) or not crates is int or crates < 1 or crates > can_sell(game, good):
		return "that can't be sold here now"
	var got: int = crates * price(game, good, "sell")
	var cost: int = game.cargo_cost[good] * crates / game.cargo[good]
	game.cash += got - Career.repay(game, got - cost)      # out of the profit only, never the stake
	game.visit.sold[good] = game.visit.sold.get(good, 0) + crates
	remove(game, good, crates)
	game.events.append({"kind": "sold", "good": good, "crates": crates, "got": got, "profit": got - cost})
	return ""


# Takes crates out of the hold, with their share of what was paid.
static func remove(game, good: String, crates: int) -> void:
	var have: int = game.cargo[good]
	game.cargo_cost[good] -= game.cargo_cost[good] * crates / have
	game.cargo[good] = have - crates
	if game.cargo[good] == 0:
		game.cargo.erase(good)
		game.cargo_cost.erase(good)
