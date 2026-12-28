# Prize orders (docs/plan-g61-piracy-and-lane-jobs.md): with the letter of marque, Command names a ship, the stretch it travels and
# a last day. On that stretch the scanner is very likely to find it, and it can be tried again if it slips away.
# Everything is kept in game.matters (no save version): order {id, day}, orders_done {id: day}.
extends RefCounted

const Rng = preload("rng.gd")
const Career = preload("career.gd")


static func entry(game, id: String) -> Dictionary:
	for o in game.data.orders.orders:
		if o.id == id:
			return o
	return {}


static func held(game) -> Dictionary:
	return entry(game, game.matters.order.id) if game.matters.has("order") else {}


static func last_day(game) -> int:
	return game.matters.order.day + game.data.orders.days


# The two orders open to choose from: changed every few days, never one lately done. [] unless the ship is docked with the letter.
static func offered(game) -> Array:
	var cfg: Dictionary = game.data.orders
	if game.career.get("id", "") != "marque" or game.matters.has("order") or not game.voyage.is_empty() or game.at != "" or not game.ending.is_empty():
		return []
	var done: Dictionary = game.matters.get("orders_done", {})
	if done.values().any(func(d): return game.day() - d < cfg.gap):
		return []
	var free: Array = cfg.orders.filter(func(o): return game.day() - done.get(o.id, -1000) >= cfg.again)
	var turn: int = game.day() / cfg.turn_days
	free.sort_custom(func(a, b):
		var x: int = Rng._fnv1a("%d:order:%s:%d" % [game.game_seed, a.id, turn])
		var y: int = Rng._fnv1a("%d:order:%s:%d" % [game.game_seed, b.id, turn])
		return a.id < b.id if x == y else x < y)
	return free.slice(0, 2)


static func pay(game, o: Dictionary) -> int:
	return o.pay * maxi(100, game.difficulty.pay) / 100 * Career.kind_percent(game, "prize") / 100


static func take(game, id: Variant) -> String:
	for o in offered(game):
		if o.id == id:
			game.matters["order"] = {"id": o.id, "day": game.day()}
			game.events.append({"kind": "order_taken", "order": o.id})
			return ""
	return "Command has no such order for you"


# Is the ship on the stretch where its quarry travels?
static func on_leg(game) -> bool:
	var o := held(game)
	return not o.is_empty() and game.voyage.get("from", "") in o.between and game.voyage.get("to", "") in o.between


static func _close(game) -> String:
	var id: String = game.matters.order.id
	var done: Dictionary = game.matters.get("orders_done", {})
	done[id] = game.day()
	game.matters["orders_done"] = done
	game.matters.erase("order")
	return id


# The named ship has been boarded and taken.
static func taken(game) -> void:
	if not game.voyage.has("named") or held(game).is_empty():
		return
	game.voyage.erase("named")
	var amount: int = pay(game, held(game))
	game.cash += amount - Career.repay(game, amount)
	game.events.append({"kind": "order_done", "order": _close(game), "amount": amount})


# It was destroyed: what Command wanted has gone with it.
static func destroyed(game) -> void:
	if not game.voyage.has("named") or held(game).is_empty():
		return
	game.voyage.erase("named")
	game.events.append({"kind": "order_wasted", "order": _close(game)})


static func expire(game) -> void:
	if not held(game).is_empty() and game.day() > last_day(game):
		game.voyage.erase("named")
		game.events.append({"kind": "order_lapsed", "order": _close(game)})
