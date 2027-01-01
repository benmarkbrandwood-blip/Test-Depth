# Pods: bolt-on parts the ship carries in its bays. A yard fits and removes them.
# The hold of the bare ship is rules.hold_crates; each pod may add to it.
extends RefCounted

const Money = preload("money.gd")
const Market = preload("market.gd")
const Stations = preload("stations.gd")


static func hold(game) -> int:
	return Market.hold(game)


static func bays_used(game) -> int:
	var n := 0
	for id in game.pods:
		n += game.data.pods[id].bays
	return n


static func has(game, id: String) -> bool:
	return id in game.pods


# Fitted, and the yard has finished with it.
static func ready(game, id: String) -> bool:
	return id in game.pods and not (game.yard_busy() and game.visit.get("yard_pod", "") == id)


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


# While Command wants someone brought in alive, the yard will store a rig not yet paid for and put it back.
static func stowable(game) -> bool:
	return game.passenger.has("asked") and not game.passenger.has("done")


static func price(game, id: String) -> int:
	return 0 if id == "antenna" and game.career.get("id", "") == "tracking" and game.career.get("owed", 0) > 0 else game.data.pods[id].cost


static func bays(game) -> int:
	return game.data.rules.bays + game.extra_bay


static func can_fit(game, id: String) -> String:
	if not game.data.pods.has(id):
		return "no such pod"
	var pod: Dictionary = game.data.pods[id]
	if not pod.offered or not game.port in pod.yards:
		return "this yard does not fit that"
	if game.yard_busy():
		return "the yard is still working on the ship"
	if id in game.pods:
		return "that pod is already fitted"
	if bays_used(game) + pod.bays > bays(game):
		return "no free bay"
	if game.cash < price(game, id):
		return "not enough cash"
	return ""


static func fit(game, id: Variant) -> String:
	if not id is String:
		return "no such pod"
	var why := can_fit(game, id)
	if why != "":
		return why
	var pod: Dictionary = game.data.pods[id]
	Money.pay(game, price(game, id) + pod.days * Money.wage(game))
	game.pods.append(id)
	game.yard_work(pod.days, id)
	game.events.append({"kind": "fitted", "pod": id, "by": game.visit.yard})
	return ""


# What the yard pays back for a pod taken off: part of what it cost to fit.
static func refund(game, id: String) -> int:
	return game.data.pods[id].cost * game.data.rules.unfit_refund_percent / 100


# Command's pod goes back at one of Command's own places.
static func is_return_place_after(game) -> bool:
	return game.port in game.data.rules.command_return_at and game.at == "" or Stations.takes_pods(game)


static func is_return_place(game, id: String) -> bool:
	return id in game.loaned and (game.port in game.data.rules.command_return_at and game.at == "" or Stations.takes_pods(game))


static func can_unfit(game, id: String) -> String:
	if not id in game.pods:
		return "that pod isn't fitted"
	if id in ["brig", "lab"] and game.passenger.has("id") and not game.passenger.has("done"):
		return "there is someone aboard who needs it"
	if id == "berths" and not game.job.is_empty() and ([game.job] + game.matters.get("jobs", [])).any(func(j): return game.data.jobs[j.id].get("needs", "") == id):
		return "there are people in the bunks"
	if id == "void_liner" and not game.job.is_empty() and game.data.jobs[game.job.id].get("needs", "") == id:
		return "there is somebody's cargo behind it"
	if id == "lab" and game.lab_deal.owed > 0:
		return "the laboratory isn't paid for"
	var theirs: String = load("res://core/career.gd").POD.get(game.career.get("id", ""), "")      # what Command fitted on payments
	if id == theirs and game.career.get("owed", 0) > 0 and not (id == "antenna" and stowable(game)):
		return "it isn't paid for"
	if not (game.port in game.data.pods[id].yards and game.at == "") and not is_return_place(game, id):
		return "this yard does not take that off"
	if not game.voyage.is_empty():
		return "the ship is under way"
	if game.yard_busy():
		return "the yard is still working on the ship"
	if Market.used(game) > hold(game) - game.data.pods[id].hold:
		return "the hold is too full to lose that pod"
	return ""


static func unfit(game, id: Variant) -> String:
	if not id is String:
		return "that pod isn't fitted"
	var why := can_unfit(game, id)
	if why != "":
		return why
	var pod: Dictionary = game.data.pods[id]
	var given: bool = id in game.loaned
	game.pods.erase(id)
	if given:
		game.loaned.erase(id)
		if is_return_place_after(game):
			game.change_standing({"haldmark": game.data.rules.pod_return_standing})
			game.events.append({"kind": "returned", "pod": id})
		else:
			game.cash += refund(game, id)
			game.change_standing({"haldmark": -game.data.rules.pod_sale_standing}, true)
			game.events.append({"kind": "sold_lent", "pod": id})
	elif price(game, id) > 0:      # nothing comes back for a rig still owed on
		game.cash += refund(game, id)
	Money.pay(game, _unfit_days(pod) * Money.wage(game))
	if game.at == "":
		game.yard_work(_unfit_days(pod), "", "off")
	else:                          # at a station the crew do it themselves
		game.lay_up(_unfit_days(pod))
	if not given:
		game.events.append({"kind": "unfitted", "pod": id})
	return ""


static func _unfit_days(pod: Dictionary) -> int:
	return maxi(1, pod.days / 2)


# Room a job's lent pod would add, if the pod can be taken aboard: a free bay and not fitted already.
static func lendable_room(game, entry: Dictionary) -> int:
	if not entry.has("lends") or entry.lends in game.pods:
		return 0
	var pod: Dictionary = game.data.pods[entry.lends]
	return pod.hold if bays_used(game) + pod.bays <= bays(game) else 0


# Command fits the pod it lends for the job, at once and for nothing. It is the ship's to keep.
static func lend(game, offer: Dictionary) -> void:
	if offer.has("lends") and not offer.lends in game.pods and lendable_room(game, offer) > 0:
		game.pods.append(offer.lends)
		game.loaned.append(offer.lends)
		game.events.append({"kind": "lent", "pod": offer.lends})
