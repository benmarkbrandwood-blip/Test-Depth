# Plays the whole game, from an ordinary first day to the end of the war: names the spy, takes up a career, fills the file on the
# leaders, hears the ship wake, takes a host, finds the Moons and satisfies them, and makes the seven releases. Nothing is given or
# skipped. It plays each stretch of days several ways from the same save and keeps the best, like a player who reloads a great deal:
# so it shows that the game can be finished, not how often a player would.
#   godot --headless --path game -s tests/story_bot.gd -- from=1 count=2 preset=normal tries=8 span=10 days=600
# Prints one line per game with the day each chapter was reached. Not part of tests/run.sh.
extends "res://tests/bot.gd"

const Moon = preload("res://core/moons.gd")
const Chord = preload("res://core/chord.gd")
const Dives = preload("res://core/dive.gd")

var talks := false
var trades := ["tracker", "pirate", "bounty", "jobber"]      # tried in turn when one way of living keeps ending badly
var turn := 0
var earning := false       # this try looks to its money, not to the story
var tries := 8
var span := 10
var limit := 600
var been := {}
var keep := ""             # keep=PATH: writes the save there after every stretch kept
var begin := ""            # begin=PATH: goes on from such a save
const CHAPTERS := ["chapter", "career", "brief_taken", "conduct_closed", "waking", "waking_closed", "passenger_asked", "bay_added", "host_taken", "host_missed", "passenger_closed", "courier_taken", "choir_closed", "moon_met",
	"moon_hand", "moons_gathered", "chord_released", "chord_failed", "chord_consent", "chord_free", "war_over"]


func _init() -> void:
	data.load_from("res://data")
	mode = "story"
	repays = true
	shops = false          # the bays are wanted for the story
	var from := 1
	var count := 1
	cap_days = 600
	for arg in OS.get_cmdline_user_args():
		var kv: PackedStringArray = arg.split("=")
		match kv[0]:
			"from": from = int(kv[1])
			"count": count = int(kv[1])
			"preset": preset = kv[1]
			"tries": tries = int(kv[1])
			"span": span = int(kv[1])
			"limit": limit = int(kv[1])
			"keep": keep = kv[1]
			"begin": begin = kv[1]
			"days": cap_days = int(kv[1])
			"talk": talks = kv[1] == "1"
	for s in range(from, from + count):
		_whole(s)
	quit()


# Tries the next days several ways from the same save, and goes on from the one that turned out best: a player who reloads a great deal.
func _whole(s: int) -> void:
	var game = full_game(s)
	game.new_game(s, data.rules.difficulty.presets[preset])
	var trail: Array = [{"text": Save.to_text(game), "reached": {}, "day": 1}]
	if begin != "":
		trail = [JSON.parse_string(FileAccess.get_file_as_string(begin))]
	var deaths := {}
	var odd := {}
	var played := 0
	var far := 0
	var back := 0        # rounds in a row in which every try ended the game
	while trail[-1].day <= cap_days and not trail[-1].reached.has("war_over") and played < limit:
		var best := {}
		for n in tries:
			var got: Dictionary = _days(trail[-1], s * 1000 + played, n, odd)
			played += 1
			if got.has("dead"):
				deaths[got.dead] = deaths.get(got.dead, 0) + 1
			elif got.worth < mini(-3000, trail[-1].get("worth", 0) - 1500):      # sinking into debt: as good as over
				deaths["in debt"] = deaths.get("in debt", 0) + 1
			elif best.is_empty() or got.score > best.score:
				best = got
		if best.is_empty():
			back += 1
			for n in back:
				if trail.size() > 1:
					trail.pop_back()
			continue
		if best.day > far:         # past the place where it kept ending
			far = best.day
			back = 0
		trail.append(best)
		if keep != "":
			FileAccess.open(keep + "-" + String(best.reached.keys()[-1] if not best.reached.is_empty() else "start").replace(":", "-") + ".json", FileAccess.WRITE).store_string(JSON.stringify(best))
		if talks:
			print("day %d %s: %s, worth %d, %s %s" % [best.day, best.port, best.way, best.worth, best.reached.keys()[-1] if not best.reached.is_empty() else "", best.pods])
	var last: Dictionary = trail[-1]
	print("STORY %s seed %d: %s, day %d, worth %d, stretches played %d of which kept %d, ended early %s, odd %s\n  %s" % [preset, s, "FINISHED" if last.reached.has("war_over") else ("the wave" if last.reached.has("chord_free") else "not finished"),
		last.day, last.get("worth", 0), played, trail.size(), JSON.stringify(deaths), JSON.stringify(odd), JSON.stringify(last.reached)])


# Never straight back to a place just left with nothing in it.
func head_for(game, legal: Array, goal: Array) -> Dictionary:
	been[game.port] = game.day()
	var fresh_ones: Array = goal.filter(func(p): return game.day() - been.get(p, -100) > 14)
	return super(game, legal, fresh_ones if game.prisoner.is_empty() and game.warrant.is_empty() and game.trace.is_empty() and not fresh_ones.is_empty() else goal)


func _days(from: Dictionary, roll: int, n: int, odd: Dictionary) -> Dictionary:
	var game = Save.from_text(from.text, data).game
	turn = from.get("turn", 0) if n < tries * 5 / 8 else from.get("turn", 0) + n      # mostly the same living as before: changing it costs the job in hand
	earning = n % 3 == 2 if from.get("worth", 0) > 2500 else n % 2 == 1
	var reached: Dictionary = from.reached.duplicate()
	been = {}
	var pick := Rng.new()
	pick.setup(roll)
	seen_pick = pick
	shop_day = -1000
	var stop: int = game.day() + span
	for step in 2500:
		if not game.ending.is_empty():
			return {"dead": game.ending.outcome}
		if game.day() >= stop and _free(game) or reached.has("war_over"):
			break
		var legal: Array = game.legal_actions()
		if legal.is_empty():
			odd["no legal action"] = "day %d %s" % [game.day(), game.port]
			return {"dead": "stuck"}
		var action: Dictionary = choose(game, legal, pick)
		if talks and limit <= tries:
			print("  %d.%d %s cr %d %s%s %s" % [n, game.day(), game.port, game.cash, "earn " if earning else "", style, JSON.stringify(action)])
		var why: String = game.apply(action)
		if why != "":
			odd[action.type + ": " + why] = odd.get(action.type + ": " + why, 0) + 1
			if game.apply(legal[pick.between("events", 0, legal.size() - 1)]) != "" and game.apply({"type": "wait", "watches": 1}) != "":
				odd["stuck"] = "day %d %s %s" % [game.day(), game.port, JSON.stringify(action)]
				return {"dead": "stuck"}
		if talks and limit <= tries:
			print("      ", " ".join(game.events.map(func(e): return e.kind + (":" + String(e.outcome) if e.has("outcome") else ""))))
		for e in game.events:
			if e.kind in CHAPTERS:
				var key: String = e.kind
				if e.kind == "moon_hand":
					key += ":" + String(e.moon)
				elif e.kind == "chord_released":
					key += ":%d" % e.n
				if not reached.has(key):
					reached[key] = game.day()
	if not game.voyage.is_empty() and not reached.has("war_over"):
		return {"dead": "stuck"}
	var worth: int = game.cash + game.matters.get("savings", 0)
	for d in game.debts.values():
		worth -= d.owed
	var score: int = worth + reached.size() * 3000 + (0 if earning or from.get("worth", 0) < 2500 else 4000) + game.dossier.get("seen", []).size() * 800 + game.pods.size() * 700 + game.morale * 200
	if game.passenger.has("asked") and not game.passenger.has("done"):
		score += 3000 * ["brig", "lab"].filter(func(x): return x in game.pods).size()
	for id in game.moons.get("proof", {}):
		score += game.moons.proof[id] * 2500
	return {"text": Save.to_text(game), "reached": reached, "day": game.day(), "score": score, "worth": worth, "turn": turn, "way": ("earning " if earning else "") + style, "port": game.port, "pods": game.pods}


func choose(game, legal: Array, pick) -> Dictionary:
	style = _work(game)
	if legal.has({"type": "catch_orders"}):
		return {"type": "catch_orders"}
	if legal.has({"type": "go_under"}):
		return {"type": "go_under"}
	if _free(game):
		var step: Dictionary = _story(game, legal)
		if not step.is_empty():
			return step
	return super(game, legal, pick)


# In dock with nothing pressing.
func _free(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.fight.is_empty() and game.hunt.is_empty() and game.duel.is_empty() and game.dive.is_empty() and game.vacancy == "" and game.deciding.is_empty() and game.expedition.is_empty() and not Verdict.asking(game)


# The work to live by, which is also the work the story wants just now.
func _work(game) -> String:
	if not game.prisoner.is_empty():
		return "bounty"
	if not game.trace.is_empty():
		return "tracker"
	if not game.warrant.is_empty():
		return "bounty"
	var id := Moon.active(game)
	if id != "" and not Moon.complete(game, id):
		match Moon.current(game, id).kind:
			"trace_paid": return "tracker"
			"prisoner_taken": return "bounty"
			"took": return "relic"
	return trades[turn % trades.size()] if not game.chapter.is_empty() else "jobber"


func _story(game, legal: Array) -> Dictionary:
	if Moon.talking(game) and has(legal, "moon_pick"):
		return {"type": "moon_pick", "choice": data.moons.stages[game.moons.talk.stage].right}
	if has(legal, "last_word"):
		return {"type": "last_word", "choice": 0}
	for a in legal:
		if a.type == "take_career" and a.career == "tracking":
			return a
	for kind in ["embed", "take_brief", "tell_brandt", "waking", "assay", "take_courier", "choir_say", "visit_moon", "moon_hand", "release"]:
		if has(legal, kind):
			return first_of(legal, kind)
	if has(legal, "watch_leader"):
		for a in legal:
			if a.type == "watch_leader" and a.way == "seen":
				return a
	if game.passenger.has("done") and not "antenna" in game.pods and game.cash >= 1700:      # the laboratory has done its work; a rig earns
		if legal.has({"type": "unfit", "pod": "lab"}):
			return {"type": "unfit", "pod": "lab"}
		if not "lab" in game.pods:
			var rig: Dictionary = _buy(game, legal, {"type": "fit", "pod": "antenna"}, data.pods.antenna.cost)
			if not rig.is_empty() and game.job.is_empty() and game.trace.is_empty() and game.warrant.is_empty() and game.prisoner.is_empty():
				return rig
	if earning or game.chapter.is_empty() or Peril.tired(game) or not game.job.is_empty() or Peril.urgent(game) and not Faults.broken_ids(game).is_empty():
		return {}
	var p: Dictionary = game.passenger
	if p.has("asked") and not p.has("done"):
		return _host(game, legal)
	if game.cash < 900:
		return {}
	if not game.dossier.is_empty() and not Dossier.closed(game):
		return _file(game, legal)
	if game.moons.get("heard", []).has("hollow") and not Moon.met(game, "hollow"):
		if game.moons.has("courier") and not game.moons.courier.has("done"):
			return _to(game, legal, "cantor")
		return _to(game, legal, "hollow")
	var id := Moon.active(game)
	if id != "":
		return _trial(game, legal, id)
	if Chord.begun(game) and not Chord.freed(game):
		if game.cash < data.chord.cost + 700:
			return {}
		var worlds: Array = Chord.left(game)
		if game.port in worlds:       # in the light: step out, and come back unseen
			return _out(game, legal)
		return _to(game, legal, worlds[0], true)
	return {}


# Two kinds of proof on each of the four: watch each once, then ask in the bars near them.
func _file(game, legal: Array) -> Dictionary:
	var left: Array = Dossier.remaining(game)
	for id in left:
		if Dossier.open(game, id):
			return _to(game, legal, data.dossier.leaders[id].port)
	if has(legal, "bar_round") and left.any(func(id): return game.port in data.dossier.leaders[id].near and not Dossier._has(game, id, ["bar"])):
		return first_of(legal, "bar_round")
	for id in left:
		if not Dossier._has(game, id, ["bar"]):
			for place in data.dossier.leaders[id].near:
				if data.ports[place].kind in data.bar.kinds and place != game.port:
					return _to(game, legal, place)
	return {}


func _host(game, legal: Array) -> Dictionary:
	if game.passenger.has("id") or not game.prisoner.is_empty() or not game.warrant.is_empty():
		return {}
	if game.extra_bay == 0:
		return _buy(game, legal, {"type": "add_bay"}, data.passenger.bay.cost)
	for pod in ["brig", "lab"]:
		if not pod in game.pods:
			if Pods.bays_used(game) + data.pods[pod].bays > data.rules.bays + game.extra_bay:
				for a in legal:
					if a.type == "unfit" and not a.pod in ["brig", "lab"]:
						return a
			return _buy(game, legal, {"type": "fit", "pod": pod}, data.pods[pod].cost)
	if has(legal, "hire_merc") and game.cash > 2500 and game.mercs.size() < 2:
		return first_of(legal, "hire_merc")
	if has(legal, "take_host"):
		for a in legal:
			if a.type == "bring" and Bar.party(game).size() < Bar.limit(game) and not a.who in Bar.party(game):
				return a
		var ways: Array = legal.filter(func(a): return a.type == "take_host")
		ways.sort_custom(func(a, b): return data.passenger.ways[a.way].guards < data.passenger.ways[b.way].guards)
		return ways[0]
	if game.cash < 900:
		return {}
	var seat: String = "tollhouse"
	return _out(game, legal) if game.port == seat else _to(game, legal, seat, true)


func _buy(game, legal: Array, want: Dictionary, cost: int) -> Dictionary:
	if game.cash < cost + 700:
		return {}
	if legal.has(want):
		return want
	var yards: Array = data.pods[want.pod].yards.duplicate() if want.has("pod") else data.rules.full_yards.duplicate()
	yards.sort_custom(func(a, b): return route_days(game, a) < route_days(game, b))
	return _to(game, legal, yards[0]) if not game.port in yards else {}


func _trial(game, legal: Array, id: String) -> Dictionary:
	if Moon.complete(game, id):
		if data.moons.trials[id].get("needs_prisoner", false) and game.prisoner.is_empty():
			return {}
		return _to(game, legal, data.moons.moons[id].place)
	var now: Dictionary = Moon.current(game, id)
	if now.kind == "orders_caught":              # the drones come to the ship, on any trip: set off for Mirror
		return _out(game, legal) if game.port == data.moons.moons[id].place else _to(game, legal, data.moons.moons[id].place)
	if now.kind == "archive_read":
		if has(legal, "break_in"):
			return first_of(legal, "break_in")
		var left: Array = Hack.unread(game).filter(func(p): return p != game.port)
		left.sort_custom(func(a, b): return route_days(game, a) < route_days(game, b))
		return _to(game, legal, left[0]) if not left.is_empty() else (_out(game, legal))
	if now.kind == "prisoner_taken" and not "brig" in game.pods:
		return _buy(game, legal, {"type": "fit", "pod": "brig"}, data.pods.brig.cost)
	if now.kind == "took":       # where to dig is learned in bars
		if has(legal, "survey"):
			return first_of(legal, "survey")
		var due := func(p): return Expedition.heard_of(game, p) and game.day() + 2 - game.surveyed.get(p, -1000) >= data.expeditions.regrow_days
		var sites: Array = data.expeditions.kinds.relic.places.filter(func(p): return p != game.port and due.call(p))
		if sites.is_empty() and has(legal, "bar_round"):
			return first_of(legal, "bar_round")
		if sites.is_empty():
			sites = data.ports.keys().filter(func(p): return data.ports[p].kind in data.bar.kinds and p != game.port and game.day() - been.get(p, -100) > 14)
		been[game.port] = game.day()
		sites = sites.filter(func(p): return route_days(game, p) > 0)
		sites.sort_custom(func(a, b): return route_days(game, a) < route_days(game, b))
		return _to(game, legal, sites[0]) if not sites.is_empty() else {}
	if now.kind in ["captured", "boarded"]:       # the jobs that bring it: a drone's report or a cipher; a ship boarded or a cipher
		for a in legal:
			if a.type == "accept" and _proves(now.kind, data.jobs[a.job]):
				return a
		var places: Array = []
		for j in data.jobs.values():
			if _proves(now.kind, j) and j.from_port != game.port and not j.from_port in places:
				places.append(j.from_port)
		var near: Array = places.filter(func(q): return route_days(game, q) > 0)
		near.sort_custom(func(a, b): return route_days(game, a) < route_days(game, b))
		return _to(game, legal, near[game.day() / 12 % mini(3, near.size())]) if not near.is_empty() else {}
	return {}


func _proves(kind: String, job: Dictionary) -> bool:
	return job.get("deck", {}).get("type", "") == "decrypt" or (job.get("intercept", false) if kind == "captured" else job.has("boarding"))


# Out of a place where the ship has been seen, so as to come back in the dark.
func _out(game, legal: Array) -> Dictionary:
	for a in legal:
		if a.type == "travel" and not a.get("dark", false):
			return a
	return {}


# The next leg toward `place`; the last one dark if asked, and dark wherever that is the only way in.
func _to(game, legal: Array, place: String, dark := false) -> Dictionary:
	if game.port == place:
		return {}
	var path: Array = Routes.plan(game, place)
	var hop: String = place if path.is_empty() else path[0]
	var unseen := {"type": "travel", "to": hop, "dark": true}
	if legal.has(unseen) and (path.is_empty() or dark and path.size() == 1 or Jobs.dark_reason(game, hop) in ["blockade", "choir"]):
		return unseen
	for a in legal:
		if a.type == "travel" and a.to == hop and not a.get("dark", false):
			return a
	return {}


# Under a hunter as a careful player goes about it: find the rhythm of the sweep, then vent and drift only between sweeps.
func dive_order(game, legal: Array) -> Dictionary:
	var names: Array = legal.filter(func(a): return a.type == "order").map(func(a): return a.order)
	if "capture" in names and (not game.dive.has("drone") or game.dive.turn == game.dive.drone):
		return {"type": "order", "order": "capture"}
	var most: int = load("res://core/gifts.gd").heat_max(game)
	if game.dive.known == 0:
		return {"type": "order", "order": "vent" if game.dive.heat >= most - 2 else ("listen" if "listen" in names and not game.dive.has("sun") else "quiet")}
	if Dives.sweeping(game):
		return {"type": "order", "order": "vent" if game.dive.heat >= most - 1 else "quiet"}
	if game.dive.heat >= 4:
		return {"type": "order", "order": "vent"}
	return super(game, legal) if has(legal, "order") and "send" in names else {"type": "order", "order": "drift" if game.dive.search > 0 else "quiet"}
