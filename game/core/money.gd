# Costs, loan sharks and what owing them brings.
extends RefCounted

const Market = preload("market.gd")
const Verdict = preload("verdict.gd")
const Peril = preload("peril.gd")


# In port the Captain chooses who to borrow from, or what to sell, when a cost cannot be met (2026-12-24); the tests turn it off.
static var ask := true


# A cost that must be met. Short of cash, in port, the cash stays below zero until the Captain has covered it. Anywhere else
# (under way, at a station, in a scene) the game borrows from the first lender itself, so cash never stays below zero there.
static func pay(game, amount: int) -> void:
	game.cash -= amount
	_draft(game)
	if game.cash < 0 and not can_ask(game):
		cover(game)


static func cover(game) -> void:
	_draft(game)
	while game.cash < 0:
		_lend(game, _lender(game))


static func can_ask(game) -> bool:
	return ask and game.voyage.is_empty() and game.at == "" and game.ending.is_empty()


static func short(game) -> bool:
	return game.cash < 0 and can_ask(game)


static func busy(game) -> bool:         # a scene, a fight or a hunt first
	return game.matters.has("rig") or not (game.deciding.is_empty() and game.fight.is_empty() and game.expedition.is_empty() and game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty())


# What can cover a shortfall now: a loan, cargo sold, a pod sold back at a yard.
static func options(game) -> Array:
	return game._moves().filter(func(a): return a.type in ["borrow", "sell", "unfit"])


# After every action: a shortfall nobody can ask about, or nobody can cover, is borrowed at once.
static func settle_short(game) -> void:
	_draft(game)
	if game.cash >= 0:
		return
	if not can_ask(game) or (not busy(game) and options(game).is_empty()):
		cover(game)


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


# What any job pays, against the sums in the data: the general rate, and the setting.
static func job_pay(game) -> int:
	return percent(game.data.rules.job_pay_percent, game.difficulty.pay)


static func wage(game) -> int:
	return percent(game.data.rules.wage_per_day, game.difficulty.costs)


static func fuel(game, place: String) -> int:
	var lean: int = game.data.rules.upgrades.lean_drive.fuel_percent if "lean_drive" in game.matters.get("upgrades", []) else 100
	return percent(percent(game.data.ports[place].fuel_per_day, game.difficulty.costs), lean)


static func mooring(game, place: String) -> int:
	return percent(game.data.ports[place].mooring, game.difficulty.costs)


static func repayment(game) -> int:
	var rules: Dictionary = game.data.rules
	return rules.loan_amount + percent(rules.loan_repay - rules.loan_amount, game.difficulty.loan)


# ---- Savings at Quillon Bank (G62): safe from thieves, but only to be had at a branch ----

static func savings(game) -> int:
	return game.matters.get("savings", 0)


static func branch(game) -> bool:
	return game.at == "" and game.voyage.is_empty() and game.port in game.data.rules.bank.savings.branches


# The sums that can be put in or taken out here. The bank keeps a little of what is put in; everything can be taken out at once.
static func saving_moves(game) -> Array:
	if not branch(game):
		return []
	var out: Array = []
	for sum in game.data.rules.bank.savings.sums:
		if not game.debts.has("bank") and game.cash >= sum:
			out.append({"type": "bank_in", "amount": sum})
	for sum in game.data.rules.bank.savings.sums:
		if savings(game) > sum:
			out.append({"type": "bank_out", "amount": sum})
	if savings(game) > 0:
		out.append({"type": "bank_out", "amount": savings(game)})
	return out


static func save(game, amount: Variant, putting_in: bool) -> String:
	if not branch(game):
		return "Quillon Bank has no branch here"
	if putting_in and game.debts.has("bank"):
		return "the bank wants its loan back first"
	var type: String = "bank_in" if putting_in else "bank_out"
	if not amount is int or not saving_moves(game).has({"type": type, "amount": amount}):
		return "the bank can't do that"
	var fee: int = percent(amount, game.data.rules.bank.savings.fee_percent) if putting_in else 0
	game.cash += -amount if putting_in else amount
	game.matters["savings"] = savings(game) + (amount - fee if putting_in else -amount)
	if savings(game) <= 0:
		game.matters.erase("savings")
	game.events.append({"kind": type, "amount": amount, "fee": fee, "left": savings(game)})
	return ""


# A bill the cash cannot meet is paid out of savings, for a charge, before anybody is asked for a loan.
static func _draft(game) -> void:
	if game.cash >= 0 or savings(game) <= 0:
		return
	var by: int = 100 + game.data.rules.bank.savings.draft_percent
	var got: int = mini(-game.cash, savings(game) * 100 / by)
	if got <= 0:
		return
	var took: int = mini(savings(game), percent(got, by))
	game.cash += got
	game.matters["savings"] = savings(game) - took
	if savings(game) <= 0:
		game.matters.erase("savings")
	game.events.append({"kind": "bank_draft", "amount": got, "fee": took - got, "left": savings(game)})


# The sharks owed, without the bank.
static func shark_debts(game) -> Array:
	return game.data.rules.sharks.filter(func(who): return game.debts.has(who))     # always in the same order: a loaded game sorts its keys


static func bank_repayment(game) -> int:
	var bank: Dictionary = game.data.rules.bank
	return bank.loan + percent(bank.repay - bank.loan, game.difficulty.loan)


# Why the bank will not lend now, or "". It wants a Captain who owes nobody and whose accounts show a profit.
static func bank_refuses(game) -> String:
	var bank: Dictionary = game.data.rules.bank
	if not game.debts.is_empty() or game.lab_deal.get("loan", 0) > 0:
		return "the bank lends only to those who owe nobody, and one loan at a time"
	if savings(game) > 0:
		return "you have savings with them, so they don't see why you'd need a loan"
	var then: Array = []
	for row in game.ledger:
		if row[0] <= game.day() - bank.history:
			then = row
	if then.is_empty():
		return "the bank wants to see %d days of accounts first" % bank.history
	if game.cash - (then[1] - then[2]) < bank.gain:
		return "the bank wants your accounts to show %d cr more than %d days ago" % [bank.gain, bank.history]
	return ""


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
	for paid in game.data.rules.sharks.filter(func(s): return game.visit.repaid.has(s)):
		for lender in game.data.rules.sharks.filter(func(s): return game.visit.borrowed.has(s)):
			if lender != paid and game.debts.has(lender):
				var extra: int = _part(game.visit.repaid[paid], game.data.rules.rollover_percent - 100)
				game.debts[lender].owed += extra
				game.visit.repaid.erase(paid)
				game.events.append({"kind": "refinanced", "shark": lender, "extra": extra})
				break


static func borrow(game, who: Variant) -> String:
	if who is String and who == "bank":
		var why := bank_refuses(game)
		if why != "":
			return why
		game.debts["bank"] = {"owed": bank_repayment(game), "due": game.day() + game.data.rules.bank.days}
		game.cash += game.data.rules.bank.loan
		game.events.append({"kind": "borrowed", "shark": "bank", "got": game.data.rules.bank.loan})
		return ""
	if not who in game.data.rules.sharks:
		return "no such lender"
	if game.visit.borrowed.has(who):
		return "once a visit from them is enough"
	_lend(game, who)          # a shark lends even to one who owes them already
	return ""


# Each shark takes payment only in certain places; the bank takes it anywhere. Borrowing and rolling over work anywhere.
static func paid_here(game, who: String) -> bool:
	return who == "bank" or game.port in game.data.rules.repay_at[who] or game.debts.get(who, {}).get("met", 0) >= 1


static func repay(game, who: Variant) -> String:
	if not game.debts.has(who):
		return "you owe them nothing"
	if not paid_here(game, who):
		return "they aren't paid here"
	var owed: int = game.debts[who].owed
	if game.cash < owed:
		return "not enough cash"
	game.cash -= owed
	game.debts.erase(who)
	game.events.append({"kind": "repaid", "shark": who, "cost": owed})
	if who != "bank":
		game.visit.repaid[who] = game.visit.repaid.get(who, 0) + owed
		_refinanced(game)
	return ""


# One shark buys everything owed, dearer.
static func rollover(game) -> String:
	if shark_debts(game).is_empty():
		return "there's nothing to roll over"
	if game.visit.rolled > 0:
		return "once a visit is enough for them"
	var total := 0
	for who in shark_debts(game):
		total += game.debts[who].owed
	var buyer := _lender(game)
	var owed := _part(total, game.data.rules.rollover_percent)
	for who in shark_debts(game):
		game.debts.erase(who)
	game.debts[buyer] = {"owed": owed, "due": game.day() + game.data.rules.loan_days}
	game.visit.rolled = 1
	game.events.append({"kind": "rolled_over", "shark": buyer, "owed": owed})
	return ""


# What the Captain has and owes, part by part, if the goods aboard were sold at `place`.
# Returns {"have": [...], "owe": [...]} of {"kind", "label", "amount"}. Nothing here is a promise.
static func picture(game, place: String) -> Dictionary:
	var have: Array = [{"kind": "cash", "label": "Cash in hand", "amount": game.cash}]
	if savings(game) > 0:
		have.append({"kind": "saved", "label": "Savings at Quillon Bank", "amount": savings(game)})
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
		if who != "bank":
			late += _part(game.debts[who].owed, Peril.by_setting(game).late) - game.debts[who].owed
	if late > 0:
		owe.append({"kind": "late", "label": "More if paid late", "amount": late})
	return {"have": have, "owe": owe}


# A shark's late debt grows, and a collector helps himself from the hold; from then on they are looking for the Captain.
# The bank does not wait: the day after its date it takes the ship.
static func overdue(game) -> void:
	var rules: Dictionary = game.data.rules
	for who in shark_debts(game) + (["bank"] if game.debts.has("bank") else []):
		var debt: Dictionary = game.debts[who]
		if who == "bank":
			if game.day() > debt.due:
				Peril.reclaim(game)
				return
			if debt.due - game.day() <= rules.bank.warn and not debt.has("warned"):
				debt["warned"] = 1
				game.events.append({"kind": "bank_warning", "due": debt.due, "owed": debt.owed})
			continue
		while game.day() > debt.due:
			debt["late"] = 1
			debt.owed = maxi(debt.owed, _part(debt.owed, Peril.by_setting(game).late))      # rounding must never wipe out a tiny debt
			debt.due += rules.loan_days
			var left: int = rules.collector_crates
			for good in game.data.goods:
				var take: int = mini(left, game.cargo.get(good, 0))
				if take > 0:
					Market.remove(game, good, take)
					left -= take
			game.events.append({"kind": "overdue", "shark": who, "owed": debt.owed, "taken": rules.collector_crates - left})
	var sharks_owe := 0
	for who in shark_debts(game):
		sharks_owe += game.debts[who].owed
	Peril.ruin_check(game, sharks_owe)


static func assassin(game) -> void:
	var rules: Dictionary = game.data.rules
	var sharks: Array = shark_debts(game)
	var big: bool = sharks.any(func(who): return game.debts[who].owed >= rules.big_debt)
	if not (sharks.size() >= 2 or big) or game.roll() > 1:
		return
	if game.roll() >= 3:
		game.change_morale(-1)
		game.events.append({"kind": "assassin", "wounded": false})
		return
	game.events.append({"kind": "assassin", "wounded": true})
	pay(game, rules.wound_cost)
	game.lay_up(rules.wound_days)
