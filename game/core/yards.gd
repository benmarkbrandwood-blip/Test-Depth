# Where the ship can be worked on. Two yards do everything (data/rules.json "full_yards"): one near the start, one far away. The small
# ones ("small_yards") mend faults, sell the parts listed, and fit the pods that name them in data/pods.json.
extends RefCounted

const Routes = preload("routes.gd")


static func full(data, place: String) -> bool:
	return place in data.rules.full_yards


static func mends(data, place: String) -> bool:
	return full(data, place) or data.rules.small_yards.has(place)


static func parts(data, place: String) -> Array:
	return data.rules.upgrades.keys() if full(data, place) else data.rules.small_yards.get(place, [])


static func pods(data, place: String) -> Array:
	return data.pods.keys().filter(func(id): return data.pods[id].offered and place in data.pods[id].yards)


# The nearest of some places by days on the way, counting the one the ship is at; the first of them if there's no way to any.
static func nearest(game, places: Array) -> String:
	var near: String = Routes.nearest(game, places)
	return near if near != "" else places[0]


# What a place's yard does, in a line, or "" where there is none.
static func about(data, place: String) -> String:
	if full(data, place):
		return "There's a full shipyard here. It mends everything, and fits every pod and part."
	if not mends(data, place):
		return ""
	var fits: Array = (pods(data, place).map(func(id): return data.pods[id].name) + parts(data, place).map(func(id): return data.rules.upgrades[id].name)).map(func(n): return n.to_lower())
	return "There's a small shipyard here. It does repairs, and can fit: %s." % ", ".join(fits)
