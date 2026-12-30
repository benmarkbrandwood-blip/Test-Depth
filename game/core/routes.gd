# Planning a journey of several legs, for a place that is not one leg away (another system, over the lanes).
# Pure reading of the map: it changes nothing. The screens sail the legs one after another.
extends RefCounted

const Money = preload("money.gd")
const Fuel = preload("fuel.gd")


# The places to sail to, in order, to reach `to` from where the ship is: fewest days first. [] if there is no way.
static func plan(game, to: String, start := "") -> Array:
	var data = game.data
	var origin: String = start if start != "" else game.port
	if to == origin or not data.ports.has(to):
		return []
	var best := {origin: 0}
	var before := {}
	var open: Array = [origin]
	while not open.is_empty():
		open.sort_custom(func(a, b): return best[a] < best[b])
		var here: String = open.pop_front()
		if here == to:
			break
		for place in data.ports:
			if not game.can_sail(here, place, true):
				continue
			var days: int = best[here] + data.days_between(here, place)
			if days < best.get(place, 1 << 30):
				best[place] = days
				before[place] = here
				if not open.has(place):
					open.append(place)
	if not before.has(to):
		return []
	var path: Array = [to]
	while before[path[0]] != origin:
		path.push_front(before[path[0]])
	return path


# The same for every place at once, for a page that asks about many: {place: path}, the ones that can't be reached left out.
static func ways(game) -> Dictionary:
	var data = game.data
	var best := {game.port: 0}
	var out := {game.port: []}
	var open: Array = [game.port]
	while not open.is_empty():
		open.sort_custom(func(a, b): return best[a] < best[b])
		var here: String = open.pop_front()
		for place in data.ports:
			if not data.linked(here, place):      # most pairs: nothing more to ask
				continue
			var days: int = best[here] + data.days_between(here, place)
			if days < best.get(place, 1 << 30) and game.can_sail(here, place, true):
				best[place] = days
				out[place] = out[here] + [place]
				if not open.has(place):
					open.append(place)
	out.erase(game.port)
	return out


# Days and cost of the whole route, as the ship would pay them leg by leg (reactant and wages at the port it leaves, the docking fee at the one it reaches).
static func summary(game, path: Array) -> Dictionary:
	var data = game.data
	var days := 0
	var cost := 0
	var from: String = game.port
	for place in path:
		var leg: int = Fuel.days(game, from, place)
		days += leg
		cost += leg * (Money.wage(game) + Money.fuel(game, from)) + Money.mooring(game, place)
		from = place
	return {"days": days, "cost": cost}


# The nearest of some places by days on the way, in one sweep outward from the ship. "" if there is no way to any.
static func nearest(game, places: Array) -> String:
	var best := {game.port: 0}
	var open: Array = [game.port]
	while not open.is_empty():
		open.sort_custom(func(a, b): return best[a] < best[b])
		var here: String = open.pop_front()
		if here in places:
			return here
		for place in game.data.ports:
			if place == here or best.has(place) and best[place] <= best[here] or not game.can_sail(here, place, true):
				continue
			var days: int = best[here] + game.data.days_between(here, place)
			if days < best.get(place, 1 << 30):
				best[place] = days
				if not open.has(place):
					open.append(place)
	return ""
