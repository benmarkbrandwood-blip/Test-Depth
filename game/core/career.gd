# Haldmark's career offer (docs/plan-g25-career-start.md): once the spy case is closed Command suggests a line of work.
# It puts up money only on the easier settings; a bounty hunter gets a brig either way, on payments when not given.
extends RefCounted

const Pods = preload("pods.gd")

const KINDS := ["bounty", "botany", "trade"]


static func offered(game) -> bool:
	return not game.chapter.is_empty() and game.ending.is_empty() and game.career.is_empty() and game.voyage.is_empty() and game.at == "" \
		and game.deciding.is_empty() and game.expedition.is_empty()


# The money put up: none at the usual setting or harder, the whole of it at Easy, part for a setting between.
static func grant(game) -> int:
	return game.data.rules.career.grant * clampi(game.difficulty.cash - 100, 0, 50) / 50


static func needs_brig(game, kind: String) -> bool:
	return kind == "bounty" and not Pods.has(game, "brig")


static func can_take(game, kind: String) -> bool:
	return offered(game) and kind in KINDS and (not needs_brig(game, kind) or Pods.bays_used(game) + game.data.pods.brig.bays <= game.data.rules.bays)


static func take(game, kind: Variant) -> String:
	if not kind is String or not can_take(game, kind):
		return "Command is offering no such thing"
	var money := grant(game)
	var owed := 0
	if needs_brig(game, kind):
		game.pods.append("brig")
		if money == 0:
			owed = game.data.pods.brig.cost
	game.cash += money
	game.career = {"id": kind, "owed": owed}
	game.events.append({"kind": "career", "id": kind, "amount": money, "brig": kind == "bounty", "owed": owed})
	return ""
