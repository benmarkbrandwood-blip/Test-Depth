# Haldmark's career offer (docs/plan-g25-career-start.md): once the spy case is closed Command suggests a line of work.
# It puts up money only on the easier settings; a bounty hunter gets a brig either way, on payments when not given.
extends RefCounted

const Pods = preload("pods.gd")

const KINDS := ["bounty", "botany", "tracking", "kidnap", "assassin", "relics", "mining", "skimming", "trade", "marque", "freelance"]
const POD := {"bounty": "brig", "kidnap": "brig", "tracking": "antenna", "mining": "mining", "skimming": "skimmer"}      # what a line of work cannot do without


static var quick := false      # the quick storyline setting: no days to settle in before the offer and the brief


# Brandt asks how long the Captain wants to settle in, once, after the spy is off the ship.
static func embed_pending(game) -> bool:
	return not quick and not game.chapter.is_empty() and not game.chapter.has("embed") and game.ending.is_empty() and game.career.is_empty() \
		and game.voyage.is_empty() and game.at == "" and game.deciding.is_empty() and game.expedition.is_empty()


static func embed(game, days: Variant) -> String:
	if not embed_pending(game) or not days is int or not days in game.data.rules.pace.embed_days:
		return "Brandt is asking nothing of the kind"
	game.chapter["embed"] = days
	game.chapter["embed_day"] = game.day()
	game.events.append({"kind": "embed", "days": days})
	return ""


# The days of settling in are over (or were never asked for).
static func settled(game) -> bool:
	return quick or (game.chapter.has("embed") and game.day() >= game.chapter.embed_day + game.chapter.embed)


static func offered(game) -> bool:
	return not game.chapter.is_empty() and game.ending.is_empty() and game.career.is_empty() and game.voyage.is_empty() and game.at == "" \
		and game.deciding.is_empty() and game.expedition.is_empty() and settled(game)


# The money given: none at the usual setting or harder, the whole of it at Easy, part for a setting between.
static func grant(game, kind: String) -> int:
	return game.data.rules.career.grant[kind] * clampi(game.difficulty.cash - 100, 0, 50) / 50


# Where nothing is given, Command lends instead: no interest and no date, paid back out of what the career earns.
static func advance(game, kind: String) -> int:
	if game.difficulty.cash > 100:
		return 0
	return game.data.rules.career.advance[kind][setting(game)]


# Which of the settings a game plays as, told by the money it starts with.
static func setting(game) -> String:
	return "easy" if game.difficulty.cash > 100 else ("normal" if game.difficulty.cash == 100 else "hard")


# A percent on every warrant's pay, to hold the career to the same odds on each setting.
static func warrant_percent(game) -> int:
	return game.data.rules.career.warrant_pay.get(setting(game), 100)


# How hard the people met in this line of work are to live with, as a percent: hunters, attackers, boardings. It holds the careers to like odds.
static func edge(game) -> int:
	return game.data.rules.career.edge.get(game.career.get("id", ""), {}).get(setting(game), 100)


static func trace_percent(game) -> int:
	return game.data.rules.career.trace_pay.get(setting(game), 100)


static func kind_percent(game, kind: String) -> int:
	return game.data.rules.career.kind_pay.get(kind, {}).get(setting(game), 100)


static func name_of(data, kind: String) -> String:
	return data.rules.career.names[kind]


# What goes back to Command out of `earned`, by whatever means, while anything is owed.
static func repay(game, earned: int) -> int:
	var back: int = mini(game.career.get("owed", 0), maxi(0, earned) * game.data.rules.career.share / 100)
	if back <= 0:
		return 0
	game.career.owed -= back
	return back


static func needs_pod(game, kind: String) -> bool:
	return POD.has(kind) and not Pods.has(game, POD[kind])


static func can_take(game, kind: String) -> bool:
	return offered(game) and kind in KINDS and (not needs_pod(game, kind) or Pods.bays_used(game) + game.data.pods[POD[kind]].bays <= game.data.rules.bays)


static func take(game, kind: Variant) -> String:
	if not kind is String or not can_take(game, kind):
		return "Command is offering no such thing"
	var money := grant(game, kind)
	var lent := advance(game, kind)
	var owed := lent
	var fitted: String = POD[kind] if needs_pod(game, kind) else ""
	if fitted != "":
		game.pods.append(fitted)
		if money == 0:
			owed += game.data.pods[fitted].cost
	game.cash += money + lent
	game.career = {"id": kind, "owed": owed, "day": game.day()}
	if kind == "relics":      # Command's own files: every site they have talk of
		for place in game.data.expeditions.kinds.relic.places:
			if not "relic:" + place in game.heard:
				game.heard.append("relic:" + place)
	game.events.append({"kind": "career", "id": kind, "amount": money, "lent": lent, "pod": fitted, "owed": owed})
	return ""
