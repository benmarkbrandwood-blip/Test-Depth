# Haldmark's career offer (docs/plan-g25-career-start.md): once the spy case is closed Command suggests a line of work.
# It puts up money only on the easier settings; a bounty hunter gets a brig either way, on payments when not given.
extends RefCounted

const Pods = preload("pods.gd")

const KINDS := ["bounty", "botany", "trade"]


static func offered(game) -> bool:
	return not game.chapter.is_empty() and game.ending.is_empty() and game.career.is_empty() and game.voyage.is_empty() and game.at == "" \
		and game.deciding.is_empty() and game.expedition.is_empty()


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


# What goes back to Command out of `earned` by a line of work, if that is the one taken up.
static func repay(game, kind: String, earned: int) -> int:
	if game.career.get("id", "") != kind:
		return 0
	var back: int = mini(game.career.owed, earned * game.data.rules.career.share / 100)
	game.career.owed -= back
	return back


static func needs_brig(game, kind: String) -> bool:
	return kind == "bounty" and not Pods.has(game, "brig")


static func can_take(game, kind: String) -> bool:
	return offered(game) and kind in KINDS and (not needs_brig(game, kind) or Pods.bays_used(game) + game.data.pods.brig.bays <= game.data.rules.bays)


static func take(game, kind: Variant) -> String:
	if not kind is String or not can_take(game, kind):
		return "Command is offering no such thing"
	var money := grant(game, kind)
	var lent := advance(game, kind)
	var owed := lent
	var brig := needs_brig(game, kind)
	if brig:
		game.pods.append("brig")
		if money == 0:
			owed += game.data.pods.brig.cost
	game.cash += money + lent
	game.career = {"id": kind, "owed": owed}
	game.events.append({"kind": "career", "id": kind, "amount": money, "lent": lent, "brig": brig, "owed": owed})
	return ""
