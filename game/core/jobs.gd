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
const Choir = preload("choir.gd")
const Chord = preload("chord.gd")
const Faults = preload("faults.gd")
const Stations = preload("stations.gd")
const Scanner = preload("scanner.gd")
const Rng = preload("rng.gd")
const Fuel = preload("fuel.gd")
const Storylets = preload("storylets.gd")
const Deck = preload("deck.gd")
const Hack = preload("hack.gd")
const After = preload("after.gd")
const Routes = preload("routes.gd")
const Aboard = preload("aboard.gd")
const Yards = preload("yards.gd")


# Jobs that can be taken now: the candidates that nothing in the way of the hold, the jobs in hand or the clock forbids.
static func offers(game) -> Array:
	return candidates(game).filter(func(o): return refusal(game, o) == "")


# Why this offer cannot be taken now ("" if it can). With a job in hand a second may be taken only if both are plain deliveries,
# the crates fit the hold, and every job can still be delivered on time (G55, docs/plan-g55-more-than-one-job.md).
static func refusal(game, offer: Dictionary) -> String:
	if offer.has("needs") and not Pods.ready(game, offer.needs):
		return "it needs a pod called %s, and the nearest yard that fits one is at %s" % [game.data.pods[offer.needs].name.to_lower(), game.data.ports[Yards.nearest(game, game.data.pods[offer.needs].yards)].name]
	if not game.job.is_empty():
		if not plain(game.data.jobs[offer.id]) or not held_plain(game):
			return "that kind of job is done alone: finish the job in hand first"
		if held(game).size() >= game.data.rules.jobs_held:
			return "the ship has all the jobs it can carry"
		if not fits(game, offer):
			return "it could not be delivered in time with the jobs in hand"
	var free: int = maxi(0, Market.space(game) + Pods.lendable_room(game, offer))      # last, because room is what the Captain can do something about
	if offer.crates > free:
		var short: int = offer.crates - free
		var goods := 0
		for good in game.cargo:
			goods += Market.can_sell(game, good)      # only what this market will still take
		return "there isn't enough room in the hold. It needs %d crate%s, and you have %s free" % [offer.crates, "" if offer.crates == 1 else "s", "none" if free == 0 else str(free)] \
			+ (". If you sell %d crate%s of your own goods, it'll fit" % [short, "" if short == 1 else "s"] if goods >= short else "")
	return ""


# The days a job in hand allows: as agreed when it was taken (a job from an older save has only the listed number).
static func allowed(game, job: Dictionary) -> int:
	return job.get("days", game.data.jobs[job.id].days_allowed)


# How this job differs from its usual self this time (rules.job_turns): a hurry, a harder case, an easier one, better pay. Chosen by
# the game, the job and the week, so another game, or the same job later, is not the same. {} for the usual.
static func turn_of(game, entry: Dictionary) -> Dictionary:
	var cfg: Dictionary = game.data.rules.job_turns
	if cfg.on != 1:
		return {}
	var chancy: bool = entry.has("deck") or entry.get("decision", {}).get("options", []).any(func(o): return o.roll_needed > 0)
	var week: int = game.taken.get(entry.id, 0) + game.day() / cfg.days
	var roll: int = Rng._fnv1a("%d:turn:%s:%d" % [game.game_seed, entry.id, week]) % 100
	var kind: String = Career.setting(game)
	for turn in cfg.kinds:
		roll -= turn.percent[kind]
		if roll < 0:
			if turn.get("chancy", false) and not chancy or turn.get("days", 0) < 0 and entry.days_allowed - _listed_days(game, entry) < 3:
				return {}
			return turn
	return {}


static func _listed_days(game, entry: Dictionary) -> int:
	return _days(game, entry.from_port, entry.to_port, {})


# The jobs in hand, the first taken first. `game.job` is the first; the rest wait in game.matters.jobs.
static func held(game) -> Array:
	return [] if game.job.is_empty() else [game.job] + game.matters.get("jobs", [])


# A plain delivery: nothing happens on the way or on arrival but the pay. Only these may share the ship.
static func plain(entry: Dictionary) -> bool:
	for key in ["boarding", "deck", "hack", "decision", "intercept", "bar", "lends", "reveals"]:
		if entry.get(key, false):
			return false
	return entry.get("hunt", "") == "" and entry.type != "smuggling"


static func held_plain(game) -> bool:
	return held(game).all(func(j): return plain(game.data.jobs[j.id]) and not j.has("lure"))


# Days to sail from one place to another by the quickest route (a large number if there is none).
static func _days(game, from: String, to: String, memo: Dictionary) -> int:
	if from == to:
		return 0
	var key := from + ">" + to
	if not memo.has(key):
		var path: Array = Routes.plan(game, to, from)
		var days := 0
		var at := from
		for place in path:
			days += Fuel.days(game, at, place)
			at = place
		memo[key] = days if not path.is_empty() else 1 << 20
	return memo[key]


# Can the jobs in hand and this one all be delivered by their last days, going to their places in some order from here?
static func fits(game, offer: Dictionary) -> bool:
	var stops: Array = held(game).map(func(j): return {"to": game.data.jobs[j.id].to_port, "due": j.day + allowed(game, j), "via": load("res://core/rigs.gd").source(game, game.data.jobs[j.id])})
	stops.append({"to": offer.to_port, "due": game.day() + offer.days_allowed, "via": load("res://core/rigs.gd").source(game, offer)})
	return _order_ok(game, game.port, game.day(), stops, {})


static func _order_ok(game, at: String, day: int, stops: Array, memo: Dictionary) -> bool:
	if stops.is_empty():
		return true
	var places: Array = []
	for stop in stops:
		if not stop.to in places:
			places.append(stop.to)
	for place in places:
		var arrive: int = day + _days(game, at, place, memo)
		for stop in stops:
			if stop.to == place and stop.via != "":      # an order for ore or gas: it has to be fetched first, three days at most for the trip
				arrive = maxi(arrive, day + _days(game, at, stop.via, memo) + 3 + _days(game, stop.via, place, memo))
		if stops.any(func(s): return s.to == place and arrive > s.due):
			continue            # this place first would make one of its jobs late
		if _order_ok(game, place, arrive, stops.filter(func(s): return s.to != place), memo):
			return true
	return false


# Jobs offered where the ship is, with today's pay, whether or not they can be taken now.
static func candidates(game) -> Array:
	var out: Array = []
	var data = game.data
	var renew: int = data.rules.job_renew_days
	for entry in data.jobs.values():
		if entry.from_port != game.port or _closed(game, entry.from_port) or _closed(game, entry.to_port):
			continue
		if game.taken.has(entry.id) and game.day() - game.taken[entry.id] < renew:
			continue
		if not game.lanes_open() and data.system_of(entry.from_port) != data.system_of(entry.to_port):
			continue
		var shut: bool = World.picketed(game, entry.from_port, entry.to_port)
		if entry.get("blockade", false) != shut and (entry.type != "smuggling" or not shut):
			continue          # nobody will send plain cargo through a blockade; the work of running one is only there while it lasts
		if entry.get("bar", false) and not entry.id in game.heard:
			continue
		if entry.has("hack") and game.chapter.is_empty():      # nobody asks until the spy is off the ship
			continue
		if entry.get("intercept", false) and not knows_drones(game):
			continue
		if Faults.blocks_job(game, entry):
			continue
		var offer: Dictionary = entry.duplicate(true)
		# Today's pay, in ten-thousandths of the listed pay. A choice's pay is scaled by it too.
		var percent: int = game.pay_percent.get(entry.id, 100)
		var low: int = data.rules.low_standing_pay_percent if game.standing[data.ports[entry.from_port].faction] < 0 or game.notoriety[data.ports[entry.from_port].faction] >= data.rules.notoriety_wary else 100
		var memory: int = client_percent(game, entry.from_port)
		var lured: bool = lure(game, entry)
		var turn: Dictionary = turn_of(game, entry)
		offer.turn = turn.get("id", "")
		offer.edge = turn.get("edge", 0)
		offer.days_allowed = entry.days_allowed + turn.get("days", 0)
		offer.scale = percent * low * Money.job_pay(game) / 100 * memory / 100 * turn.get("pay", 100) / 100      # exact at 100
		offer.client = "warm" if memory > 100 else ("cold" if memory < 100 else "")
		offer.pay = scaled(entry.pay, offer.scale * (game.data.rules.lure_pay_percent if lured else 100) / 100)
		offer.lure = lured
		out.append(offer)
	return _on_board(game, out)


# Not everybody with work to offer is about on every visit (rules.job_board): fewer on a hard setting, and never nobody at all.
static func _on_board(game, found: Array) -> Array:
	var cfg: Dictionary = game.data.rules.job_board
	var percent: int = cfg.percent * game.difficulty.offers / 100
	if cfg.on != 1 or percent >= 100 or found.size() < 2:
		return found
	var roll := func(o) -> int: return Rng._fnv1a("%d:board:%s:%d" % [game.game_seed, o.id, game.day() / cfg.days]) % 100
	var kept: Array = found.filter(func(o): return o.get("faction_job", false) or o.get("bar", false) or o.get("blockade", false) or roll.call(o) < percent)
	if kept.is_empty():
		found.sort_custom(func(a, b): return roll.call(a) < roll.call(b))
		return [found[0]]
	return kept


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


# Where work that runs this system's blockade is to be had: at the far ends of its lanes, or inside, if that is where the ship is.
static func blockade_work(game, system: String) -> Array:
	var data = game.data
	var inside: bool = data.system_of(game.port) == system
	var out := {}
	for entry in data.jobs.values():
		if entry.get("blockade", false) and data.system_of(entry.from_port if inside else entry.to_port) == system:
			out[entry.from_port] = true
	return out.keys()


static func _closed(game, place: String) -> bool:
	return game.standing[game.data.ports[place].faction] <= -2


static func accept(game, id: Variant) -> String:
	for offer in offers(game):
		if offer.id == id:
			var taken_job := {"id": offer.id, "day": game.day(), "pay": offer.pay, "scale": offer.scale, "days": offer.days_allowed}
			if offer.edge != 0:
				taken_job["edge"] = offer.edge
			if offer.get("lure", false):
				taken_job["lure"] = 1
			if game.job.is_empty():
				game.job = taken_job
			else:
				game.matters["jobs"] = game.matters.get("jobs", []) + [taken_job]
			game.taken[offer.id] = game.day()
			var percents: Array = game.data.rules.job_renew_pay_percents
			game.pay_percent[offer.id] = percents[game.rng.between("market", 0, percents.size() - 1)]
			game.events.append({"kind": "accepted", "job": offer.id, "pay": offer.pay, "day": game.day()})
			Pods.lend(game, offer)
			return ""
	return "that job isn't on offer here"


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
	if World.picketed(game, game.port, to):
		return "blockade"
	if Choir.law(game, to) and Choir.carrying(game):
		return "choir"
	if Chord.world(game, to):
		return "window"
	if Passenger.waiting_at(game, to) != "":
		return "taking"
	if After.watching(game, to):
		return "watching"
	if game.cargo.keys().any(func(g): return game.data.goods[g].legal != "legal"):
		return "contraband"
	return ""


# A silent run there is no other way to do: through a blockade, to take somebody, to watch from hiding, or past the Choir with a relic.
static func must_hide(game) -> bool:
	var v: Dictionary = game.voyage
	if v.get("dark", 0) != 1 or not v.has("to"):
		return false
	return v.has("blockade") or World.picketed(game, game.port, v.to) or Passenger.waiting_at(game, v.to) != "" or After.watching(game, v.to) or Choir.law(game, v.to) and Choir.carrying(game)


# Who speaks for the helm: whoever holds the navigator's post now, else the first officer aboard. Nobody under guard.
static func navigator(game) -> String:
	for post in ["kovac", "rauth", "okoye", "teller", "lindqvist", "vass", "marsh"]:
		var who: String = Losses.holder(game, post)
		if who != "" and who != game.held.get("person", ""):
			return who
	return ""


static func travel(game, to: Variant, dark := false) -> String:
	var data = game.data
	if not to is String or not data.ports.has(to) or not game.can_sail(game.port, to, dark):
		return "no such journey"
	if game.yard_busy():
		return "the yard is still working on the ship"
	if dark and not can_run_dark(game, to):
		return "the ship can't run silent on this run"
	var days: int = Fuel.days(game, game.port, to)
	var peace: bool = After.on(game)         # Part 2: the war's hunters and warships have gone home; raiders have not
	if not peace and (Chord.tight(game) or game.notoriety.get(data.ports[to].faction, 0) >= data.rules.notoriety_wary) and game.dive_in > 1:
		game.dive_in = 1          # a Moon's trial: they know what the ship is listening for
	var cost: int = days * _day_cost(game, game.port) + Money.mooring(game, to)
	Money.pay(game, cost)
	if dark:
		Aboard.saw(game)
	game.voyage = {"to": to, "arrive": game.watch + days * game.WATCHES_PER_DAY, "from": game.port, "left": game.watch}
	var halfway: int = game.watch + days * game.WATCHES_PER_DAY / 2
	if game.dive_in > 0 and not peace:
		game.dive_in -= 1
		if game.dive_in == 0:      # halfway there
			game.voyage["hunter"] = halfway
	if dark:                       # the dark approach is a dive; a hunter due on this run is the same one
		var reason := dark_reason(game, to)
		if World.picketed(game, game.port, to):
			var speaker: String = navigator(game)
			game.events.append({"kind": "blockade_run" if World.cordon(game, game.port, to) else "blockade_slipped", "to": to, "who": speaker})
			game.voyage["blockade"] = 1          # its warships wait a ship out (Peril.lingers)
			if not peace and Peril.blockader(game):
				game.voyage["patrol"] = 1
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
	load("res://core/mail.gd").plan(game)      # an order for Mirror, going by
	if not dark and not ["hunter", "deep", "board", "mail"].any(func(k): return game.voyage.has(k)):
		if not peace and Scanner.patrol(game):                  # robbed too often: a warship comes
			game.voyage["hunter"] = halfway
			game.voyage["patrol"] = 1
		elif Scanner.ambush(game):                # a raider in the fringe
			game.voyage["hunter"] = halfway
			game.voyage["raider"] = 1
			Scanner.note_run(game)
		elif After.hunted(game):                  # Part 2: somebody has paid for this one
			game.voyage["hunter"] = halfway
			game.voyage["hired"] = 1
		elif Aboard.hunted(game):                 # passengers who saw too much have been talking
			game.voyage["hunter"] = halfway
		elif not peace:
			var sent: String = Peril.radar(game)          # the enemy knows where the ship is
			if sent != "":
				game.voyage["hunter"] = halfway
				if sent == "patrol":
					game.voyage["patrol"] = 1
	load("res://core/chances.gd").plan(game)
	game.events.append({"kind": "departed", "to": to, "days": days, "cost": cost})
	Peril.departure(game)
	if Scanner.can_scan_hunters(game) and not game.matters.has("scan_tip") and navigator(game) != "":      # said once
		game.matters["scan_tip"] = 1
		game.events.append({"kind": "scan_tip", "who": navigator(game)})
	return ""


# Up because of a hunter, and rid of it: the ship may go back under for the rest of the way, if there is still a reason to
# arrive unseen (docs/plan-g78-back-under.md). A ship held where it lies has a voyage too, but not from anywhere.
static func can_go_under(game) -> bool:
	var v: Dictionary = game.voyage
	return v.has("from") and game.at == "" and not v.has("station") and not v.has("beaten") and v.get("dark", 0) != 1 and v.arrive > game.watch and not Money.busy(game) \
		and not ["deep", "board", "mail", "mail_near"].any(func(k): return v.has(k)) and can_run_dark(game, v.to) and dark_reason(game, v.to) != ""


# With a signals jammer, a hunter can't call another.
static func jammed(game) -> bool:
	return "signals_jammer" in game.matters.get("upgrades", [])


static func go_under_cost(game) -> int:
	return game.data.rules.go_under.watches * _day_cost(game, game.port) / game.WATCHES_PER_DAY


# The ship cools down first, which takes time; the noise of it can bring another hunter.
static func go_under(game) -> String:
	if not can_go_under(game):
		return "there's no need to go back under now"
	var rules: Dictionary = game.data.rules.go_under
	Money.pay(game, go_under_cost(game))
	Aboard.saw(game)
	var v: Dictionary = game.voyage
	var met: bool = v.has("surfaced")     # a hunter has come and gone; if not, one comes, as on any silent run
	v.erase("surfaced")
	v.erase("past")                       # there may be another, and it can be listened for
	v.erase("snag")                       # as on any silent run (chances.gd)
	if not After.on(game):                # the next to come is an ordinary hunter; in Part 2, the same sort as before
		for k in ["raider", "hired"] + ([] if v.has("blockade") else ["patrol"]):
			v.erase(k)
	v["dark"] = 1
	v.arrive += rules.watches
	if not met or not jammed(game) and game.rng.between("events", 1, 6) <= rules.another_in_6:
		v["hunter"] = game.watch + (v.arrive - game.watch + 1) / 2
	game.events.append({"kind": "back_under", "to": v.to})
	return ""


# The last day on which the job in hand can still be delivered.
static func last_day(game, job := {}) -> int:
	var of: Dictionary = job if not job.is_empty() else game.job
	return of.day + allowed(game, of) + game.data.rules.job_grace_days


static func forfeit_cost(data, id: String) -> int:
	return data.rules.faction_forfeit_standing if data.jobs[id].get("faction_job", false) else data.rules.forfeit_standing


# Too late: the job is gone, its cargo is taken off the books, and its faction remembers.
static func expire(game) -> void:
	var more: Array = game.matters.get("jobs", [])
	for job in more.duplicate():             # the jobs waiting behind the first are lost on their own
		if game.day() > last_day(game, job):
			more.erase(job)
			Aboard.ashore(game, job)
			var left: String = job.id
			game.change_standing({game.data.ports[game.data.jobs[left].from_port].faction: -forfeit_cost(game.data, left)})
			remember_client(game, game.data.jobs[left].from_port, false)
			game.events.append({"kind": "forfeited", "job": left, "day": job.day})
	if more.is_empty():
		game.matters.erase("jobs")
	if game.job.is_empty() or not game.deciding.is_empty() or game.day() <= last_day(game):
		promote(game)
		return
	var id: String = game.job.id
	var taken: int = game.job.day
	Aboard.ashore(game, game.job)
	game.change_standing({game.data.ports[game.data.jobs[id].from_port].faction: -forfeit_cost(game.data, id)})
	game.job = {}
	remember_client(game, game.data.jobs[id].from_port, false)
	game.events.append({"kind": "forfeited", "job": id, "day": taken})
	promote(game)


# When the first job is gone, the next one held becomes the job in hand.
static func promote(game) -> void:
	var more: Array = game.matters.get("jobs", [])
	if game.job.is_empty() and not more.is_empty():
		game.job = more.pop_front()
		if more.is_empty():
			game.matters.erase("jobs")


static func intercepting(game, to: String) -> bool:
	if game.job.is_empty() or game.job.has("got"):
		return false
	var entry: Dictionary = game.data.jobs[game.job.id]
	return entry.get("intercept", false) and entry.to_port == to


# The open choice: at the dock on arrival, or aboard a Snared ship.
static func scene(game) -> Dictionary:
	if game.deciding.has("hack"):
		return {"situation": Hack.entry(game).situation, "options": []}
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
	_deliver_more(game, to)
	if not game.job.is_empty() and data.jobs[game.job.id].to_port == to:
		var entry: Dictionary = data.jobs[game.job.id]
		Aboard.ashore(game, game.job)
		var late: int = maxi(0, game.day() - game.job.day - allowed(game, game.job))
		if game.job.has("lure"):         # the trap: the client never existed, and the ship is boarded as it docks
			game.job = {}
			game.events.append({"kind": "lure_sprung"})
			Scanner.rob(game)
		elif entry.has("fetch") and not _handed(game, entry):      # not enough of it yet: the job stays open until its last day
			pass
		elif entry.get("hunt", "") != "" and not game.job.has("got"):      # no raider boarded: nothing to show for it
			game.job = {}
			game.events.append({"kind": "hunt_empty"})
		elif entry.has("deck"):
			Deck.start(game, entry, late)
		elif entry.has("hack"):
			Hack.begin(game, entry, late)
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
	promote(game)
	Ship.missed_treats(game)
	Ship.accident(game)
	Money.overdue(game)
	Bounty.arrive(game)
	if not Collectors.find(game) and game.ending.is_empty():
		Money.assassin(game)


# The jobs held behind the first that go to this place are delivered and paid, each on its own.
static func _deliver_more(game, to: String) -> void:
	var more: Array = game.matters.get("jobs", [])
	for job in more.duplicate():
		var entry: Dictionary = game.data.jobs[job.id]
		if entry.to_port != to or entry.has("fetch") and not _handed(game, entry):
			continue
		Aboard.ashore(game, job)
		more.erase(job)
		_pay(game, job.pay, maxi(0, game.day() - job.day - allowed(game, job)), job.id)
		game.delivered[entry.from_port] = game.delivered.get(entry.from_port, 0) + 1
		if game.delivered[entry.from_port] % 2 == 0:
			game.change_standing({game.data.ports[entry.from_port].faction: 1})
	if more.is_empty():
		game.matters.erase("jobs")


# A contract for ore or gas: what was asked for comes out of the hold. False, and told, when there isn't enough.
static func _handed(game, entry: Dictionary) -> bool:
	var Rigs = load("res://core/rigs.gd")
	if Rigs.hand_over(game, entry.fetch):
		return true
	game.events.append({"kind": "fetch_short", "job": entry.id, "have": Rigs.held_for(game, entry.fetch)})
	return false


static func _day_cost(game, place: String) -> int:
	return Money.wage(game) + Money.fuel(game, place)


static func _pay(game, amount: int, late: int, job_id := "") -> void:
	var keep: int = maxi(0, 100 - game.data.rules.late_percent_per_day * late)
	var got: int = amount * keep / 100
	game.cash += got - Career.repay(game, got)
	game.events.append({"kind": "paid", "amount": got, "late": late})
	var id: String = job_id if job_id != "" else game.job.get("id", "")
	if late == 0 and id != "":
		remember_client(game, game.data.jobs[id].from_port, true)


# Delays chosen here cost wages and fuel but no late penalty.
static func decide(game, choice: Variant) -> String:
	if game.deciding.is_empty():
		return "there's nothing to decide"
	if game.deciding.has("hack"):
		return "the ship is in somebody's computer"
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
		if game.data.jobs[game.job.id].type == "smuggling" and Pods.ready(game, "void_liner"):      # it's behind the lining
			bonus += 1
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
