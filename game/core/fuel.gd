# Fuel range (docs/plan-g45-fuel-range.md, Part B): a lane longer than the tanks reach takes one extra day, to put down
# at a depot for reactant on the way. An extended fuel tank (a pod) lengthens the reach, so the long lanes go straight through.
extends RefCounted

const Pods = preload("pods.gd")
const Gifts = preload("gifts.gd")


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


# Is the ship at the depot now: the middle day of a leg that includes the stop.
static func at_depot(game) -> bool:
	var v: Dictionary = game.voyage
	if v.is_empty() or not v.has("from") or v.from == "wreck" or v.to == game.port or stop_days(game, v.from, v.to) <= 0:
		return false
	var start: int = v.left + ((v.arrive - v.left) / game.WATCHES_PER_DAY / 2) * game.WATCHES_PER_DAY
	return game.watch >= start and game.watch < start + game.WATCHES_PER_DAY * game.data.rules.fuel.stop_days


static func days(game, from: String, to: String) -> int:
	return quick(game, game.data.days_between(from, to) + stop_days(game, from, to))


# The drive that Mirror builds (docs/plan-g89-the-moons-own-work.md): every trip in half the time, and never less than a day.
static func quick(game, n: int) -> int:
	return maxi(1, (n + 1) / 2) if n > 0 and Gifts.has(game, "mirror") else n


# A leg as the planner and the maps count it: the lane alone, until the new drive.
static func leg(game, from: String, to: String) -> int:
	return days(game, from, to) if Gifts.has(game, "mirror") else game.data.days_between(from, to)
