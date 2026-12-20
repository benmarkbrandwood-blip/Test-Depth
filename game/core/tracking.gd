# Tracking (docs/plan-g26-tracking.md): a client in a bar wants a ship followed. Ask after it, be where it is, lie
# quietly alongside and take down what it says; then tell the client, or Haldmark Command.
extends RefCounted

const Bar = preload("bar.gd")
const Money = preload("money.gd")


static func entry(game, id: String) -> Dictionary:
	for t in game.data.tracking.traces:
		if t.id == id:
			return t
	return {}


static func offered(game) -> Dictionary:
	if not Bar.here(game) or not game.trace.is_empty():
		return {}
	for t in game.data.tracking.traces:
		if t.from == game.port and game.day() - game.served.get(t.id, -1000) >= game.data.tracking.again and (game.lanes_open() or game.data.system_of(t.from) == "grenzstern"):
			return t
	return {}


static func take(game, id: Variant) -> String:
	var t := offered(game)
	if t.is_empty() or t.id != id:
		return "nobody here wants that ship followed"
	var start: int = game.rng.between("events", 0, t.stops.size() - 1)
	game.trace = {"id": t.id, "day": game.day(), "start": start, "seen": -1, "heard": 0}
	game.events.append({"kind": "trace_taken", "trace": t.id})
	return ""


static func place(game) -> String:
	var t := entry(game, game.trace.id)
	return t.stops[(game.trace.start + (game.day() - game.trace.day) / game.data.tracking.move_days) % t.stops.size()]


static func can_ask(game) -> bool:
	return Bar.here(game) and not game.trace.is_empty() and game.trace.heard == 0 and not game.visit.has("asked_ship") and game.cash >= game.data.tracking.ask


static func ask(game) -> String:
	if not can_ask(game):
		return "there is nobody to ask here now"
	Money.pay(game, game.data.tracking.ask)
	game.visit["asked_ship"] = 1
	var where := place(game)
	if where == game.port:
		game.visit["ship_here"] = 1
		game.events.append({"kind": "ship_sighted", "trace": game.trace.id})
	else:
		game.trace.seen = entry(game, game.trace.id).stops.find(where)
		game.events.append({"kind": "ship_trail", "trace": game.trace.id, "place": where})
	return ""


static func can_shadow(game) -> bool:
	return Bar.here(game) and not game.trace.is_empty() and game.trace.heard == 0 and game.visit.has("ship_here")


# A day lying in its shadow. Seen, and its owners remember; the work is lost.
static func shadow(game) -> String:
	if not can_shadow(game):
		return "that ship is not here to be shadowed"
	var t := entry(game, game.trace.id)
	game.visit.erase("ship_here")
	var before: int = game.day()
	game.watch += game.WATCHES_PER_DAY
	Money.pay(game, (game.day() - before) * Money.wage(game))
	if game.roll() >= game.data.tracking.shadow_needed:
		game.trace.heard = 1
		game.events.append({"kind": "intercepted", "trace": t.id})
	else:
		game.change_standing({t.owner: -1}, true)
		game.served[t.id] = game.day()
		game.trace = {}
		game.events.append({"kind": "spotted", "trace": t.id})
	return ""


static func can_report(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and not game.trace.is_empty() and game.trace.heard == 1 and entry(game, game.trace.id).from == game.port


static func can_tell_command(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and not game.trace.is_empty() and game.trace.heard == 1


static func _close(game, amount: int, kind: String) -> void:
	var id: String = game.trace.id
	game.cash += amount
	game.served[id] = game.day()
	game.trace = {}
	game.events.append({"kind": kind, "trace": id, "amount": amount})


static func report(game) -> String:
	if not can_report(game):
		return "your client is not here"
	_close(game, entry(game, game.trace.id).pay * game.difficulty.pay / 100, "trace_paid")
	return ""


# Command pays its own price, from anywhere; the client is left waiting.
static func tell_command(game) -> String:
	if not can_tell_command(game):
		return "there is nothing to send"
	var t := entry(game, game.trace.id)
	game.change_standing({"haldmark": 1, t.owner: -1} if t.owner != "haldmark" else {"haldmark": 1})
	_close(game, t.command * game.difficulty.pay / 100, "trace_told")
	return ""


static func expire(game) -> void:
	if not game.trace.is_empty() and game.trace.heard == 0 and game.day() > game.trace.day + game.data.tracking.days:
		game.served[game.trace.id] = game.day()
		game.events.append({"kind": "trace_lapsed", "trace": game.trace.id})
		game.trace = {}
