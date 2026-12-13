# Travel, jobs and arrival decisions. Each function changes the game and returns "" or why not.
extends RefCounted


# Jobs offered where the ship is, with today's pay.
static func offers(game) -> Array:
	var out: Array = []
	if not game.job.is_empty():
		return out
	var data = game.data
	var renew: int = data.rules.job_renew_days
	for entry in data.jobs.values():
		if entry.from_port != game.port or _closed(game, entry.from_port) or _closed(game, entry.to_port):
			continue
		if game.taken.has(entry.id) and game.day() - game.taken[entry.id] < renew:
			continue
		if entry.crates > data.rules.hold_crates:
			continue
		var offer: Dictionary = entry.duplicate(true)
		# Today's pay, in ten-thousandths of the listed pay. A choice's pay is scaled by it too.
		var percent: int = game.pay_percent.get(entry.id, 100)
		var low: int = data.rules.low_standing_pay_percent if game.standing[data.ports[entry.from_port].faction] < 0 else 100
		offer.scale = percent * low
		offer.pay = scaled(entry.pay, offer.scale)
		out.append(offer)
	return out


# To the nearest 10.
static func scaled(pay: int, scale: int) -> int:
	return (pay * scale + 50000) / 100000 * 10


static func _closed(game, place: String) -> bool:
	return game.standing[game.data.ports[place].faction] <= -2


static func accept(game, id: Variant) -> String:
	for offer in offers(game):
		if offer.id == id:
			game.job = {"id": offer.id, "day": game.day(), "pay": offer.pay, "scale": offer.scale}
			game.taken[offer.id] = game.day()
			var percents: Array = game.data.rules.job_renew_pay_percents
			game.pay_percent[offer.id] = percents[game.rng.between("market", 0, percents.size() - 1)]
			game.events.append({"kind": "accepted", "job": offer.id, "pay": offer.pay})
			return ""
	return "that job is not on offer here"


static func travel(game, to: Variant) -> String:
	var data = game.data
	if not to is String or not data.ports.has(to) or to == game.port:
		return "no such journey"
	var days: int = data.days_between(game.port, to)
	var cost: int = days * _day_cost(game, game.port) + data.ports[to].mooring
	game.cash -= cost
	game.voyage = {"to": to, "arrive": game.watch + days * game.WATCHES_PER_DAY}
	game.events.append({"kind": "departed", "to": to, "days": days, "cost": cost})
	return ""


# Runs once, when the clock reaches the arrival watch.
static func arrive(game) -> void:
	var data = game.data
	var to: String = game.voyage.to
	game.voyage = {}
	game.port = to
	game.events.append({"kind": "arrived", "at": to})
	if not game.job.is_empty() and data.jobs[game.job.id].to_port == to:
		var entry: Dictionary = data.jobs[game.job.id]
		var late: int = maxi(0, game.day() - game.job.day - entry.days_allowed)
		if entry.has("decision"):
			game.deciding = {"late": late}
			game.events.append({"kind": "decision", "job": entry.id})
		else:
			_pay(game, game.job.pay, late)
			game.delivered[entry.from_port] = game.delivered.get(entry.from_port, 0) + 1
			if game.delivered[entry.from_port] % 2 == 0:
				game.change_standing({data.ports[entry.from_port].faction: 1})
			game.job = {}


static func _day_cost(game, place: String) -> int:
	return game.data.rules.wage_per_day + game.data.ports[place].fuel_per_day


static func _pay(game, amount: int, late: int) -> void:
	var keep: int = maxi(0, 100 - game.data.rules.late_percent_per_day * late)
	var got: int = amount * keep / 100
	game.cash += got
	game.events.append({"kind": "paid", "amount": got, "late": late})


# Delays chosen here cost wages and fuel but no late penalty.
static func decide(game, choice: Variant) -> String:
	if game.deciding.is_empty():
		return "there is nothing to decide"
	var options: Array = game.data.jobs[game.job.id].decision.options
	if not choice is int or choice < 0 or choice >= options.size():
		return "no such choice"
	var option: Dictionary = options[choice]
	var late: int = game.deciding.late
	var pay: int = scaled(option.pay, game.job.scale)
	game.cash -= option.up_front_cost
	if option.extra_days > 0:      # the delay passes watch by watch, like a journey
		game.voyage = {"to": game.port, "arrive": game.watch + option.extra_days * game.WATCHES_PER_DAY}
		game.cash -= option.extra_days * _day_cost(game, game.port)
	var passed := true
	if option.roll_needed > 0:
		var die: int = game.rng.between("dice", 1, 6)
		var bonus: int = game.data.rules.risk_bonus if game.day() <= game.nerve_until else 0
		var total: int = die + bonus - (1 if game.morale <= 2 else 0)
		game.nerve_until = game.day() + game.data.rules.risk_bonus_days
		passed = total >= option.roll_needed
		game.events.append({"kind": "rolled", "die": die, "total": total, "needed": option.roll_needed, "passed": passed})
	if passed:
		_pay(game, pay, late)
		game.change_standing(option.standing_pass)
	else:
		game.cash -= option.fail_cost
		if option.paid_on_fail:
			_pay(game, pay, late)
		game.change_standing(option.standing_fail)
	game.change_morale(option.morale)
	game.job = {}
	game.deciding = {}
	return ""
