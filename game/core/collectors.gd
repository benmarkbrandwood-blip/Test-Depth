# The loan sharks' people (docs/plan-g23-lenders.md): once a shark's debt is late they are looking for the Captain.
# They find them coming into port: mostly a brawl, sometimes a knife with no warning.
extends RefCounted

const Money = preload("money.gd")
const Verdict = preload("verdict.gd")
const Fight = preload("fight.gd")
const Bar = preload("bar.gd")


static func looking(game) -> bool:
	return Money.shark_debts(game).any(func(who): return game.debts[who].has("late"))


# Run on arrival. True when they have found the Captain.
static func find(game) -> bool:
	var hunt: Dictionary = game.data.rules.shark_hunt
	if not game.ending.is_empty() or not game.deciding.is_empty() or not game.fight.is_empty() or not looking(game) or game.roll() > hunt.found:
		return false
	if game.roll() <= hunt.knife:
		if game.roll() <= hunt.killed:
			Verdict.close(game, "killed")
		else:
			game.events.append({"kind": "assassin", "wounded": true})
			Money.pay(game, game.data.rules.wound_cost)
			game.lay_up(game.data.rules.wound_days)
		return true
	var foes: int = hunt.foes + Money.shark_debts(game).size() - 1 + game.rng.between("events", 0, 1)
	Fight.start(game, Bar.room(game), escort(game), foes, "sharks")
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
	if game.roll() <= game.data.rules.shark_hunt.taken:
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
