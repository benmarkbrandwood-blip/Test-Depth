# Better parts for the ship, fitted at the yard: each one replaces a part that wears out, so that fault never begins again.
# Kept in game.matters["upgrades"], a list of ids.
extends RefCounted

const Money = preload("money.gd")
const Yards = preload("yards.gd")


static func has(game, id: String) -> bool:
	return id in game.matters.get("upgrades", [])


# True when the part that this fault is about has been replaced.
static func proofed(game, fault: String) -> bool:
	for id in game.data.rules.upgrades:
		if game.data.rules.upgrades[id].fault == fault and has(game, id):
			return true
	return false


static func offered(game, id: String) -> bool:
	return game.voyage.is_empty() and game.at == "" and not game.yard_busy() and id in Yards.parts(game.data, game.port) and not has(game, id)


static func buy(game, id: Variant) -> String:
	if not id is String or not game.data.rules.upgrades.has(id):
		return "no such part"
	if not offered(game, id):
		return "the yard has nothing to fit"
	var part: Dictionary = game.data.rules.upgrades[id]
	if game.cash < part.cost:
		return "not enough cash"
	Money.pay(game, part.cost)
	var ups: Array = game.matters.get("upgrades", [])
	ups.append(id)
	game.matters["upgrades"] = ups
	if part.fault != "":
		game.faults[part.fault] = {"broken": 0, "patched": 0, "in": 0}
	game.events.append({"kind": "upgraded", "part": id})
	return ""
