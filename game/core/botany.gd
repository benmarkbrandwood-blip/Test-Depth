# Gathering plant samples on garden worlds and selling them to places that cannot grow them (docs/plan-g19-botanicals.md).
# Samples are not ordinary goods: no market lists them. They ride in the hold, a crate each, raw or tested.
extends RefCounted

const Market = preload("market.gd")
const Money = preload("money.gd")
const Pods = preload("pods.gd")
const Jobs = preload("jobs.gd")


static func samples_held(game) -> int:
	return game.samples.raw + game.samples.tested


# "" when the ship can gather here now, else why not.
static func why_not_collect(game) -> String:
	if game.data.ports[game.port].kind != "garden world":
		return "there is nothing to gather here"
	if not Pods.has(game, "lab"):
		return "the ship has no laboratory fitted"
	if Market.space(game) < 1:
		return "the hold is full"
	var since: int = game.day() - game.collected.get(game.port, -1000)
	if since < game.data.botany.regrow_days:
		return "the ground was picked %d days ago; it needs %d" % [since, game.data.botany.regrow_days]
	return ""


static func collect(game) -> String:
	var why := why_not_collect(game)
	if why != "":
		return why
	var rules: Dictionary = game.data.botany
	var found: int = game.rng.between("dice", rules.yield_low, rules.yield_high)
	var hazard: bool = game.rng.between("dice", 1, rules.hazard_one_in) == 1
	if hazard:
		found /= 2
		game.change_morale(-1)
	found = mini(found, Market.space(game))
	_days(game, rules.collect_days)
	game.collected[game.port] = game.day()
	game.samples.raw += found
	game.events.append({"kind": "gathered", "crates": found, "hazard": hazard})
	return ""


static func why_not_test(game) -> String:
	if not Pods.has(game, "lab"):
		return "the ship has no laboratory fitted"
	if game.samples.raw < 1:
		return "there are no raw samples to test"
	return ""


static func test(game) -> String:
	var why := why_not_test(game)
	if why != "":
		return why
	var n: int = game.samples.raw
	_days(game, game.data.botany.test_days)
	game.samples.tested += n
	game.samples.raw = 0
	game.events.append({"kind": "tested", "crates": n})
	return ""


# What this place pays per crate: {"raw": n, "tested": n}, or empty when it does not buy samples.
static func buyer(game) -> Dictionary:
	return game.data.botany.buyers.get(game.data.ports[game.port].kind, {})


static func can_sell(game, which: String) -> int:
	if buyer(game).is_empty() or not Market.is_open(game):
		return 0
	return maxi(0, mini(game.data.botany.buyer_cap - game.visit.sold.get("bio_" + which, 0), game.samples[which]))


static func sell(game, which: Variant) -> String:
	if not which in ["raw", "tested"] or can_sell(game, which) < 1:
		return "nobody here wants those samples now"
	var n := can_sell(game, which)
	var got: int = n * buyer(game)[which]
	game.cash += got
	game.samples[which] -= n
	game.visit.sold["bio_" + which] = game.visit.sold.get("bio_" + which, 0) + n
	game.events.append({"kind": "sold_samples", "which": which, "crates": n, "got": got})
	return ""


# Time passes in port: the watches, and the crew's wages for the days that turn over.
static func _days(game, days: int) -> void:
	var before: int = game.day()
	game.watch += days * game.WATCHES_PER_DAY
	Jobs.expire(game)
	Money.pay(game, (game.day() - before) * game.data.rules.wage_per_day)
