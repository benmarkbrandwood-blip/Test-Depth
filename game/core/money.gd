# Costs, loan sharks and what owing them brings.
extends RefCounted

const Market = preload("market.gd")


# A cost that must be met. Short of cash, the Captain has to borrow: cash never goes below zero.
static func pay(game, amount: int) -> void:
	game.cash -= amount
	while game.cash < 0:
		_lend(game, _lender(game))


# The first shark not yet owed, else the first, who will always lend once more.
static func _lender(game) -> String:
	for who in game.data.rules.sharks:
		if not game.debts.has(who):
			return who
	return game.data.rules.sharks[0]


# The nearest 10 to `percent` of an amount.
static func _part(amount: int, percent: int) -> int:
	return (amount * percent + 500) / 1000 * 10


# The difficulty settings are percents (rules.json "difficulty"); at 100 a figure is exactly as written.
static func percent(value: int, by: int) -> int:
	return (value * by + 50) / 100


static func wage(game) -> int:
	return percent(game.data.rules.wage_per_day, game.difficulty.costs)


static func fuel(game, place: String) -> int:
	return percent(game.data.ports[place].fuel_per_day, game.difficulty.costs)


static func mooring(game, place: String) -> int:
	return percent(game.data.ports[place].mooring, game.difficulty.costs)


static func repayment(game) -> int:
	var rules: Dictionary = game.data.rules
	return rules.loan_amount + percent(rules.loan_repay - rules.loan_amount, game.difficulty.loan)


static func _lend(game, who: String) -> void:
	var rules: Dictionary = game.data.rules
	if game.debts.has(who):          # more on the same terms: the old due date stands
		game.debts[who].owed += repayment(game)
	else:
		game.debts[who] = {"owed": repayment(game), "due": game.day() + rules.loan_days}
	game.cash += rules.loan_amount
	game.visit.borrowed[who] = 1
	game.events.append({"kind": "borrowed", "shark": who, "got": rules.loan_amount})
	_refinanced(game)


# Borrowing from one shark to pay another in the same visit costs what a rollover would.
static func _refinanced(game) -> void:
	for paid in game.visit.repaid.keys():
		for lender in game.visit.borrowed:
			if lender != paid and game.debts.has(lender):
				var extra: int = _part(game.visit.repaid[paid], game.data.rules.rollover_percent - 100)
				game.debts[lender].owed += extra
				game.visit.repaid.erase(paid)
				game.events.append({"kind": "refinanced", "shark": lender, "extra": extra})
				break


static func borrow(game, who: Variant) -> String:
	if not who in game.data.rules.sharks:
		return "no such lender"
	if game.debts.has(who):
		return "you already owe them"
	_lend(game, who)
	return ""


# Each lender takes payment only in certain places. Borrowing and rolling over work anywhere.
static func paid_here(game, who: String) -> bool:
	return game.port in game.data.rules.repay_at[who]


static func repay(game, who: Variant) -> String:
	if not game.debts.has(who):
		return "you owe them nothing"
	if not paid_here(game, who):
		return "they are not paid here"
	var owed: int = game.debts[who].owed
	if game.cash < owed:
		return "not enough cash"
	game.cash -= owed
	game.debts.erase(who)
	game.visit.repaid[who] = game.visit.repaid.get(who, 0) + owed
	game.events.append({"kind": "repaid", "shark": who, "cost": owed})
	_refinanced(game)
	return ""


# One shark buys everything owed, dearer.
static func rollover(game) -> String:
	if game.debts.is_empty():
		return "there is nothing to roll over"
	if game.visit.rolled > 0:
		return "once a visit is enough for them"
	var total := 0
	for who in game.debts:
		total += game.debts[who].owed
	var buyer := _lender(game)
	var owed := _part(total, game.data.rules.rollover_percent)
	game.debts = {buyer: {"owed": owed, "due": game.day() + game.data.rules.loan_days}}
	game.visit.rolled = 1
	game.events.append({"kind": "rolled_over", "shark": buyer, "owed": owed})
	return ""


# What the Captain has and owes, part by part, if the goods aboard were sold at `place`.
# Returns {"have": [...], "owe": [...]} of {"kind", "label", "amount"}. Nothing here is a promise.
static func picture(game, place: String) -> Dictionary:
	var have: Array = [{"kind": "cash", "label": "Cash in hand", "amount": game.cash}]
	if not game.job.is_empty():
		have.append({"kind": "job", "label": "Pay promised for the job in hand (not yours until it is done; less if late)", "amount": game.job.pay})
	var known := 0
	var guessed := 0
	for good in game.cargo:
		if game.seen.get(place, {}).has(good):
			known += game.cargo[good] * game.seen[place][good]
		else:
			guessed += game.cargo[good] * Market.average(game.data, good, "sell", game.data.system_of(place))
	if known > 0:
		have.append({"kind": "seen", "label": "Goods aboard, at the prices you last saw there", "amount": known})
	if guessed > 0:
		have.append({"kind": "usual", "label": "Goods aboard, at the usual price (not seen there)", "amount": guessed})
	var owe: Array = []
	var late := 0
	for who in game.debts:
		owe.append({"kind": "debt", "lender": who, "label": "Owed, interest included", "amount": game.debts[who].owed})
		late += _part(game.debts[who].owed, game.data.rules.late_percent) - game.debts[who].owed
	if late > 0:
		owe.append({"kind": "late", "label": "More if paid late", "amount": late})
	return {"have": have, "owe": owe}


# A late debt grows, and a collector helps himself from the hold.
static func overdue(game) -> void:
	var rules: Dictionary = game.data.rules
	for who in game.debts:
		var debt: Dictionary = game.debts[who]
		while game.day() > debt.due:
			debt.owed = _part(debt.owed, rules.late_percent)
			debt.due += rules.loan_days
			var left: int = rules.collector_crates
			for good in game.data.goods:
				var take: int = mini(left, game.cargo.get(good, 0))
				if take > 0:
					Market.remove(game, good, take)
					left -= take
			game.events.append({"kind": "overdue", "shark": who, "owed": debt.owed, "taken": rules.collector_crates - left})


# `seen`: the Captain has been talking in a bar, so one debt, or a bad name with Haldmark, is enough to be found.
static func assassin(game, seen := false) -> void:
	var rules: Dictionary = game.data.rules
	var big: bool = game.debts.values().any(func(d): return d.owed >= rules.big_debt)
	var wanted: bool = seen and (not game.debts.is_empty() or game.notoriety.haldmark >= rules.notoriety_wary)
	if not (game.debts.size() >= 2 or big or wanted) or game.roll() > 1:
		return
	if game.roll() >= 3:
		game.change_morale(-1)
		game.events.append({"kind": "assassin", "wounded": false})
		return
	game.events.append({"kind": "assassin", "wounded": true})
	pay(game, rules.wound_cost)
	game.lay_up(rules.wound_days)
