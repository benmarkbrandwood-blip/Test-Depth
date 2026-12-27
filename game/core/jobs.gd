# Travel, jobs and arrival decisions. Each function changes the game and returns "" or why not.
extends RefCounted

const Peril = preload("peril.gd")
const Market = preload("market.gd")
const Boarding = preload("boarding.gd")
const Money = preload("money.gd")
const Collectors = preload("collectors.gd")
const Bounty = preload("bounty.gd")
const Career = preload("career.gd")
const Ship = preload("ship.gd")
const Pods = preload("pods.gd")
const Passenger = preload("passenger.gd")
const World = preload("world.gd")
const Losses = preload("losses.gd")
const Moons = preload("moons.gd")
const Choir = preload("choir.gd")
const Chord = preload("chord.gd")
const Faults = preload("faults.gd")
const Stations = preload("stations.gd")
const Scanner = preload("scanner.gd")
const Rng = preload("rng.gd")
const Fuel = preload("fuel.gd")
const Storylets = preload("storylets.gd")
const Deck = preload("deck.gd")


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
		if not game.lanes_open() and data.system_of(entry.from_port) != data.system_of(entry.to_port):
			continue
		if entry.type != "smuggling" and World.cordon(game, entry.from_port, entry.to_port):
			continue          # nobody will take plain cargo through the blockade
		if entry.get("bar", false) and not entry.id in game.heard:
			continue
		if entry.get("intercept", false) and not knows_drones(game):
			continue
		if entry.crates > Market.space(game) + Pods.lendable_room(game, entry) or Faults.blocks_job(game, entry):
			continue
		var offer: Dictionary = entry.duplicate(true)
		# Today's pay, in ten-thousandths of the listed pay. A choice's pay is scaled by it too.
		var percent: int = game.pay_percent.get(entry.id, 100)
		var low: int = data.rules.low_standing_pay_percent if game.standing[data.ports[entry.from_port].faction] < 0 or game.notoriety[data.ports[entry.from_port].faction] >= data.rules.notoriety_wary else 100
		var memory: int = client_percent(game, entry.from_port)
		var lured: bool = lure(game, entry)
		offer.scale = percent * low * game.difficulty.pay / 100 * memory / 100      # exact at 100
		offer.client = "warm" if memory > 100 else ("cold" if memory < 100 else "")
		offer.pay = scaled(entry.pay, offer.scale * (game.data.rules.lure_pay_percent if lured else 100) / 100)
		offer.lure = lured
		out.append(offer)
	return out


# A word is dropped in a bar: the first time the ship is rich, a warning; after that, now and then, a thief.
static func _loose_tongues(game) -> void:
	if not rich(game):
		return
	var rules: Dictionary = game.data.rules
	if not game.matters.get("rich_warned", 0):
		game.matters["rich_warned"] = 1
		game.events.append({"kind": "rich_warning"})
	elif Rng._fnv1a("%d:thief:%d" % [game.game_seed, game.watch]) % 100 < Peril.thief_percent(game):
		var took: int = game.cash * rules.thief_take_percent / 100
		game.cash -= took
		game.events.append({"kind": "thief", "cash": took})
		Peril.robbed(game)


# A ship known to carry a fortune is talked about in bars, and the talk draws traps: a cargo job that pays far too well, and the odd thief.
static func rich(game) -> bool:
	return game.cash >= game.data.rules.rich_cash


static func lure(game, entry: Dictionary) -> bool:
	if not rich(game) or entry.type != "cargo" or game.job.has("lure"):
		return false
	return Rng._fnv1a("%d:lure:%s:%d" % [game.game_seed, entry.id, game.day() / game.data.rules.job_renew_days]) % 100 < game.data.rules.lure_percent


# A place's clients remember the last job: done on time, they pay a little more for a while; forfeited, a little less.
# Kept in game.matters["clients"], place -> {"day", "warm"}.
static func client_percent(game, place: String) -> int:
	var seen: Dictionary = game.matters.get("clients", {}).get(place, {})
	if seen.is_empty():
		return 100
	var rules: Dictionary = game.data.rules
	var age: int = game.day() - seen.day
	if seen.warm:
		return rules.client_warm_percent if age <= rules.client_warm_days else 100
	return rules.client_cold_percent if age <= rules.client_cold_days else 100


static func remember_client(game, place: String, warm: bool) -> void:
	if not game.matters.has("clients"):
		game.matters["clients"] = {}
	game.matters.clients[place] = {"day": game.day(), "warm": warm}


# The crew learn of intercepting the first time the ship is under. Read from history, so saves need nothing new.
static func knows_drones(game) -> bool:
	return game.history.any(func(a): return a.get("type") == "order")


# To the nearest 10.
static func scaled(pay: int, scale: int) -> int:
	return (pay * scale + 50000) / 100000 * 10


static func _closed(game, place: String) -> bool:
	return game.standing[game.data.ports[place].faction] <= -2


static func accept(game, id: Variant) -> String:
	for offer in offers(game):
		if offer.id == id:
			game.job = {"id": offer.id, "day": game.day(), "pay": offer.pay, "scale": offer.scale}
			if offer.get("lure", false):
				game.job["lure"] = 1
			game.taken[offer.id] = game.day()
			var percents: Array = game.data.rules.job_renew_pay_percents
			game.pay_percent[offer.id] = percents[game.rng.between("market", 0, percents.size() - 1)]
			game.events.append({"kind": "accepted", "job": offer.id, "pay": offer.pay, "day": game.day()})
			Pods.lend(game, offer)
			return ""
	return "that job is not on offer here"


# The ship can run silent into any place one leg away (E7b). The way there is a Silent Running dive. Not on a run that
# already has a dive or a boarding.
static func can_run_dark(game, to: String) -> bool:
	return not intercepting(game, to) and not Boarding.due(game, to)


# Why a silent arrival would make sense: "closed" (the market will not deal), "smuggling" (the job is that sort of work),
# "contraband" (goods an inspector would seize), or "" when there is nothing to hide.
static func dark_reason(game, to: String) -> String:
	if game.standing[game.data.ports[to].faction] <= -2:
		return "closed"
	if not game.job.is_empty() and game.data.jobs[game.job.id].type == "smuggling" and game.data.jobs[game.job.id].to_port == to:
		return "smuggling"
	if World.cordon(game, game.port, to):
		return "blockade"
	if Choir.law(game, to) and Choir.carrying(game):
		return "choir"
	if Chord.world(game, to):
		return "window"
	if Passenger.waiting_at(game, to) != "":
		return "taking"
	if game.cargo.keys().any(func(g): return game.data.goods[g].legal != "legal"):
		return "contraband"
	return ""


static func travel(game, to: Variant, dark := false) -> String:
	var data = game.data
	if not to is String or not data.ports.has(to) or not game.can_sail(game.port, to, dark):
		return "no such journey"
	if dark and not can_run_dark(game, to):
		return "the ship cannot run silent on this run"
	var days: int = Fuel.days(game, game.port, to)
	if (Moons.pressure(game, "hunters") or Chord.tight(game) or game.notoriety.get(data.ports[to].faction, 0) >= data.rules.notoriety_wary) and game.dive_in > 1:
		game.dive_in = 1          # a Moon's trial: they know what the ship is listening for
	var cost: int = days * _day_cost(game, game.port) + Money.mooring(game, to)
	Money.pay(game, cost)
	game.voyage = {"to": to, "arrive": game.watch + days * game.WATCHES_PER_DAY, "from": game.port, "left": game.watch}
	var halfway: int = game.watch + days * game.WATCHES_PER_DAY / 2
	if game.dive_in > 0:
		game.dive_in -= 1
		if game.dive_in == 0:      # halfway there
			game.voyage["hunter"] = halfway
	if dark:                       # the dark approach is a dive; a hunter due on this run is the same one
		var reason := dark_reason(game, to)
		if World.cordon(game, game.port, to):
			var speaker := ""        # the navigator's post if filled (whoever holds it now), else the first officer aboard
			for post in ["kovac", "rauth", "okoye", "teller", "lindqvist", "vass", "marsh"]:
				if Losses.holder(game, post) != "":
					speaker = Losses.holder(game, post)
					break
			game.events.append({"kind": "blockade_run", "to": to, "who": speaker})
		game.voyage["dark"] = 1 if reason != "" else 0
		game.voyage["hunter"] = halfway
		if reason == "":           # nothing to hide: the crew object, and a ship that hides for no reason is noticed
			game.change_morale(-1)
			game.dive_in = 1
			game.events.append({"kind": "crew_protest", "to": to})
	if intercepting(game, to):     # one dive: a hunter due on this run is met while waiting
		game.voyage.erase("hunter")
		game.voyage["deep"] = halfway
	if Boarding.due(game, to):     # a hunter due on this run waits for the next
		if game.voyage.has("hunter"):
			game.voyage.erase("hunter")
			game.dive_in = 1
		game.voyage["board"] = halfway
	if not dark and not game.voyage.has("hunter") and not game.voyage.has("deep") and not game.voyage.has("board"):
		if Scanner.patrol(game):                  # robbed too often: a warship comes
			game.voyage["hunter"] = halfway
			game.voyage["patrol"] = 1
		elif Scanner.ambush(game):                # a raider in the fringe
			game.voyage["hunter"] = halfway
			game.voyage["raider"] = 1
			Scanner.note_run(game)
		else:
			var sent: String = Peril.radar(game)          # the enemy knows where the ship is
			if sent != "":
				game.voyage["hunter"] = halfway
				if sent == "patrol":
					game.voyage["patrol"] = 1
	game.events.append({"kind": "departed", "to": to, "days": days, "cost": cost})
	Peril.departure(game)
	return ""


# The last day on which the job in hand can still be delivered.
static func last_day(game) -> int:
	return game.job.day + game.data.jobs[game.job.id].days_allowed + game.data.rules.job_grace_days


static func forfeit_cost(data, id: String) -> int:
	return data.rules.faction_forfeit_standing if data.jobs[id].get("faction_job", false) else data.rules.forfeit_standing


# Too late: the job is gone, its cargo is taken off the books, and its faction remembers.
static func expire(game) -> void:
	if game.job.is_empty() or not game.deciding.is_empty() or game.day() <= last_day(game):
		return
	var id: String = game.job.id
	var taken: int = game.job.day
	game.change_standing({game.data.ports[game.data.jobs[id].from_port].faction: -forfeit_cost(game.data, id)})
	game.job = {}
	remember_client(game, game.data.jobs[id].from_port, false)
	game.events.append({"kind": "forfeited", "job": id, "day": taken})


static func intercepting(game, to: String) -> bool:
	if game.job.is_empty() or game.job.has("got"):
		return false
	var entry: Dictionary = game.data.jobs[game.job.id]
	return entry.get("intercept", false) and entry.to_port == to


# The open choice: at the dock on arrival, or aboard a Snared ship.
static func scene(game) -> Dictionary:
	if game.data.jobs[game.job.id].has("boarding"):
		return Boarding.step(game)
	if game.deciding.has("deck"):
		return {"situation": game.data.jobs[game.job.id].deck.situation, "options": []}
	var scene: Dictionary = game.data.jobs[game.job.id].decision.duplicate()
	scene["options"] = Storylets.options(game, game.job.id)
	return scene


# Runs once, when the clock reaches the arrival watch.
static func arrive(game) -> void:
	var data = game.data
	var to: String = game.voyage.to
	var adrift: bool = game.voyage.get("from", "") == "wreck"
	var station: String = game.voyage.get("station", "")
	var dark: bool = game.voyage.get("dark", 0) == 1
	game.voyage = {}
	if station != "":            # the way out to a station ends there, not at a port
		Stations.arrive(game, station)
		return
	if adrift:                   # first docking: nothing has had time to wear or fall due
		game.events.append({"kind": "arrived", "at": to})
		Market.look(game)
		return
	if to == game.port:          # the end of a chosen delay, not of a journey
		return
	game.port = to
	game.visit = game.new_visit()
	game.events.append({"kind": "arrived", "at": to})
	if dark:                       # unseen: the black market deals with the ship for this visit
		game.visit["black"] = 1
		game.events.append({"kind": "black_market", "at": to})
		game.pursue()              # unseen goods and unseen ships still get talked about
	Choir.arrive(game)
	Market.look(game)
	Ship.inspect_and_wear(game)
	_loose_tongues(game)
	if not game.job.is_empty() and data.jobs[game.job.id].to_port == to:
		var entry: Dictionary = data.jobs[game.job.id]
		var late: int = maxi(0, game.day() - game.job.day - entry.days_allowed)
		if game.job.has("lure"):         # the trap: the client never existed, and the ship is boarded as it docks
			game.job = {}
			game.events.append({"kind": "lure_sprung"})
			Scanner.rob(game)
		elif entry.get("hunt", "") != "" and not game.job.has("got"):      # no raider boarded: nothing to show for it
			game.job = {}
			game.events.append({"kind": "hunt_empty"})
		elif entry.has("deck"):
			Deck.start(game, entry, late)
		elif entry.has("decision"):
			game.deciding = {"late": late}
			game.events.append({"kind": "decision", "job": entry.id})
		else:
			_pay(game, game.job.pay, late)
			game.delivered[entry.from_port] = game.delivered.get(entry.from_port, 0) + 1
			if game.delivered[entry.from_port] % 2 == 0:
				game.change_standing({data.ports[entry.from_port].faction: 1})
			game.job = {}
			if entry.has("reveals"):
				Stations.tell(game, entry.reveals, "told")
	Ship.missed_treats(game)
	Ship.accident(game)
	Money.overdue(game)
	Bounty.arrive(game)
	if not Collectors.find(game) and game.ending.is_empty():
		Money.assassin(game)


static func _day_cost(game, place: String) -> int:
	return Money.wage(game) + Money.fuel(game, place)


static func _pay(game, amount: int, late: int) -> void:
	var keep: int = maxi(0, 100 - game.data.rules.late_percent_per_day * late)
	var got: int = amount * keep / 100
	game.cash += got - Career.repay(game, got)
	game.events.append({"kind": "paid", "amount": got, "late": late})
	if late == 0 and not game.job.is_empty():
		remember_client(game, game.data.jobs[game.job.id].from_port, true)


# Delays chosen here cost wages and fuel but no late penalty.
static func decide(game, choice: Variant) -> String:
	if game.deciding.is_empty():
		return "there is nothing to decide"
	if game.deciding.has("deck"):
		return "the cards are on the table"
	if game.data.jobs[game.job.id].has("boarding"):
		return Boarding.decide(game, choice)
	var options: Array = Storylets.options(game, game.job.id)
	if not choice is int or choice < 0 or choice >= options.size():
		return "no such choice"
	var option: Dictionary = options[choice]
	if not Storylets.usable(game, option):
		return "nobody aboard can do that"
	var late: int = game.deciding.late
	var pay: int = scaled(option.pay, game.job.scale)
	Money.pay(game, option.up_front_cost)
	if option.extra_days > 0:      # the delay passes watch by watch, like a journey
		game.lay_up(option.extra_days)
		Money.pay(game, option.extra_days * _day_cost(game, game.port))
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
		game.change_standing(option.standing_pass, true)
	else:
		if option.paid_on_fail:
			_pay(game, pay, late)
		Money.pay(game, option.fail_cost)
		game.change_standing(option.standing_fail, true)
	game.change_morale(option.morale)
	game.job = {}
	game.deciding = {}
	return ""
