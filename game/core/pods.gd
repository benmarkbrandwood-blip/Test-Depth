# Pods: bolt-on parts the ship carries in its bays. A yard fits and removes them.
# The hold of the bare ship is rules.hold_crates; each pod may add to it.
extends RefCounted

const Money = preload("money.gd")
const Market = preload("market.gd")


static func hold(game) -> int:
	return Market.hold(game)


static func bays_used(game) -> int:
	var n := 0
	for id in game.pods:
		n += game.data.pods[id].bays
	return n


static func has(game, id: String) -> bool:
	return id in game.pods


# What the Snare needs on top of the die: a bulkier ship is harder to catch.
static func snare_penalty(game) -> int:
	var n := 0
	for id in game.pods:
		n += game.data.pods[id].snare
	return n


# True where the ship is docked at a yard that fits this pod.
static func yard_offers(game, id: String) -> bool:
	var pod: Dictionary = game.data.pods[id]
	return pod.offered and game.voyage.is_empty() and game.port in pod.yards


static func can_fit(game, id: String) -> String:
	if not game.data.pods.has(id):
		return "no such pod"
	var pod: Dictionary = game.data.pods[id]
	if not pod.offered or not game.port in pod.yards:
		return "this yard does not fit that"
	if id in game.pods:
		return "that pod is already fitted"
	if bays_used(game) + pod.bays > game.data.rules.bays:
		return "no free bay"
	if game.cash < pod.cost:
		return "not enough cash"
	return ""


static func fit(game, id: Variant) -> String:
	if not id is String:
		return "no such pod"
	var why := can_fit(game, id)
	if why != "":
		return why
	var pod: Dictionary = game.data.pods[id]
	Money.pay(game, pod.cost + pod.days * game.data.rules.wage_per_day)
	game.pods.append(id)
	game.lay_up(pod.days)
	game.events.append({"kind": "fitted", "pod": id})
	return ""


# What the yard pays back for a pod taken off: part of what it cost to fit.
static func refund(game, id: String) -> int:
	return game.data.pods[id].cost * game.data.rules.unfit_refund_percent / 100


static func can_unfit(game, id: String) -> String:
	if not id in game.pods:
		return "that pod is not fitted"
	if not game.port in game.data.pods[id].yards:
		return "this yard does not take that off"
	if Market.used(game) > hold(game) - game.data.pods[id].hold:
		return "the hold is too full to lose that pod"
	return ""


static func unfit(game, id: Variant) -> String:
	if not id is String:
		return "that pod is not fitted"
	var why := can_unfit(game, id)
	if why != "":
		return why
	var pod: Dictionary = game.data.pods[id]
	game.pods.erase(id)
	game.cash += refund(game, id)
	Money.pay(game, _unfit_days(pod) * game.data.rules.wage_per_day)
	game.lay_up(_unfit_days(pod))
	game.events.append({"kind": "unfitted", "pod": id})
	return ""


static func _unfit_days(pod: Dictionary) -> int:
	return maxi(1, pod.days / 2)
