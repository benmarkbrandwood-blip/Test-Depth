# The loan sharks' people (docs/plan-g23-lenders.md): once a shark's debt is late they are looking for the Captain.
# They find them coming into port. The first meetings are a beating and money taken; after those warnings it may be a
# knife or worse. Nobody dies at their hands before the spy case is closed.
extends RefCounted

const Peril = preload("peril.gd")
const Money = preload("money.gd")
const Verdict = preload("verdict.gd")
const Fight = preload("fight.gd")
const Bar = preload("bar.gd")


static func looking(game) -> bool:
	return Money.shark_debts(game).any(func(who): return game.debts[who].has("late"))


# How often they have caught up with the Captain over debts still late.
static func meetings(game) -> int:
	var most := 0
	for who in Money.shark_debts(game):
		most = maxi(most, game.debts[who].get("met", 0))
	return most


# May this meeting, or the one just had, end a life?
static func deadly(game, met: int) -> bool:
	return not game.chapter.is_empty() and met >= game.data.rules.shark_hunt.warnings


# Run on arrival. True when they have found the Captain.
static func find(game) -> bool:
	var hunt: Dictionary = game.data.rules.shark_hunt
	if not game.ending.is_empty() or not game.deciding.is_empty() or not game.fight.is_empty() or not looking(game) or game.roll() > hunt.found:
		return false
	var lethal := deadly(game, meetings(game))
	for who in Money.shark_debts(game):
		if game.debts[who].has("late"):
			game.debts[who]["met"] = game.debts[who].get("met", 0) + 1
	if lethal and game.roll() <= hunt.knife:
		if game.roll() <= hunt.killed:
			Verdict.close(game, "killed")
		else:
			game.events.append({"kind": "assassin", "wounded": true})
			Money.pay(game, Peril.wound_cost(game))
			game.lay_up(game.data.rules.wound_days)
		return true
	var foes: int = hunt.foes + Money.shark_debts(game).size() - 1 + game.rng.between("events", 0, 1)
	Fight.start(game, Bar.room(game), escort(game), foes, "sharks")
	if not lethal:
		game.fight.hopeless = 0      # a warning: they break bones, not necks
	return true


# Who is walking with the Captain: the security officer if aboard, and one other.
static func escort(game) -> Array:
	var aboard: Array = Bar.companions(game)
	var out: Array = []
	if "okoye" in aboard:
		out.append("okoye")
		aboard.erase("okoye")
	var paid: Array = aboard.filter(func(p): return p in game.mercs)
	if not paid.is_empty():
		out.append(paid[0])
	elif not aboard.is_empty():
		out.append(aboard[game.rng.between("events", 0, aboard.size() - 1)])
	return out


# A beating from them may be the end; if not, they take half of what the Captain carries off the debt.
static func after(game, e: Dictionary) -> void:
	Bar.after(game, e)
	if e.result != "lost":
		return
	if deadly(game, meetings(game) - 1) and game.roll() <= game.data.rules.shark_hunt.taken:
		Verdict.close(game, "killed")
		return
	for who in Money.shark_debts(game):
		var taken: int = mini(game.cash / 2, game.debts[who].owed)
		game.cash -= taken
		game.debts[who].owed -= taken
		game.events.append({"kind": "seized", "shark": who, "cost": taken})
		if game.debts[who].owed == 0:
			game.debts.erase(who)
		return
