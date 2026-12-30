# What a place is like: the written lines (data/places.json), who runs it, and what is cheap or dear there. The trade part is worked
# out from the prices themselves, so it cannot disagree with the market. Pure reading; used by the Map and by the ship's console.
# (docs/plan-g60-places.md)
extends RefCounted

const Yards = preload("yards.gd")
const CHEAP := 85        # percent of the usual price at or under which a thing is plentiful
const DEAR := 115        # and at or over which it is scarce
const RUN_BY := {"brokers": "The Brokers run it.", "guild": "The Guild runs it.", "consortium": "The Consortium runs it.", "union": "The Union runs it.",
	"syndicates": "The Syndicates run it.", "choir": "The Choir run it.", "haldmark": "Haldmark runs it."}


# The usual price of a good: the middle one of every place's.
static func usual(data, good: String) -> int:
	var all: Array = data.ports.values().map(func(p): return int(p.buy[good]))
	all.sort()
	return all[all.size() / 2]


static func plentiful(data, port: String) -> Array:
	return data.goods.keys().filter(func(g): return int(data.ports[port].buy[g]) * 100 <= usual(data, g) * CHEAP)


static func scarce(data, port: String) -> Array:
	return data.goods.keys().filter(func(g): return int(data.ports[port].buy[g]) * 100 >= usual(data, g) * DEAR)


static func listed(words: Array) -> String:
	return "" if words.is_empty() else words[0] if words.size() == 1 else ", ".join(words.slice(0, -1)) + " and " + words[-1]


static func trade(data, port: String) -> String:
	var name := func(g): return data.goods[g].name.to_lower()
	var low: Array = plentiful(data, port).map(name)
	var high: Array = scarce(data, port).map(name)
	if low.is_empty() and high.is_empty():
		return "Prices here are about the same as anywhere."
	var out := PackedStringArray()
	if not low.is_empty():
		out.append("Plentiful, and usually cheap: %s." % listed(low))
	if not high.is_empty():
		out.append("Hard to get, and usually expensive: %s." % listed(high))
	return " ".join(out)


# The places a good is usually cheapest (or, `dear`, fetches most), best first, among the places the ship may go to.
static func best(game, good: String, dear: bool) -> Array:
	var data = game.data
	var out: Array = known(game).filter(func(p): return p in (data.ports.keys().filter(func(q): return good in (scarce(data, q) if dear else plentiful(data, q)))))
	out.sort_custom(func(a, b):
		var x: int = data.ports[a].buy[good]
		var y: int = data.ports[b].buy[good]
		return a < b if x == y else (x > y if dear else x < y))
	return out.slice(0, 3)


# The places the ship can speak of: this system's, and all of them once the lanes are open.
static func known(game) -> Array:
	return game.data.ports.keys() if game.lanes_open() else game.data.systems[game.data.system_of(game.port)].ports


# [heading, lines...] for the Map; the ship says the same in one breath.
static func about(game, port: String) -> Array:
	var data = game.data
	var place: Dictionary = data.ports[port]
	var told: Dictionary = data.places.places[port]
	var home: Dictionary = data.systems[data.system_of(port)]
	var out: Array = ["%s: %s, in %s" % [place.name, place.kind, home.name], told.world, "The people: " + told.people, "The work: " + told.work, "%s %s" % [RUN_BY[place.faction], told.ruler], trade(data, port)]
	if Yards.about(data, port) != "":
		out.append(Yards.about(data, port))
	var now: Dictionary = game.states.get(home.id, {})
	if now.get("id", "") != "":
		out.append("At the moment: " + data.states[now.id].headline % home.name)
	return out


static func system_line(data, id: String) -> String:
	return "%s: %s" % [data.systems[id].name, data.places.systems[id]]
