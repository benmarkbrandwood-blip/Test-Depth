# Fuel range (docs/plan-g45-fuel-range.md, Part B): a lane longer than the tanks reach takes one extra day, to put down
# at a depot for reactant on the way. An extended fuel tank (a pod) lengthens the reach, so the long lanes go straight through.
extends RefCounted

const Pods = preload("pods.gd")


# The longest lane, in days, the ship can cross without a stop for reactant.
static func reach(game) -> int:
	var out: int = game.data.rules.fuel.reach
	for id in game.pods:
		out += game.data.pods[id].get("reach", 0)
	return out


# The days a stop for reactant adds to this leg: 0 inside a system and on a short lane.
static func stop_days(game, from: String, to: String) -> int:
	if game.data.system_of(from) == game.data.system_of(to):
		return 0
	return game.data.rules.fuel.stop_days if game.data.days_between(from, to) > reach(game) else 0


static func days(game, from: String, to: String) -> int:
	return game.data.days_between(from, to) + stop_days(game, from, to)
