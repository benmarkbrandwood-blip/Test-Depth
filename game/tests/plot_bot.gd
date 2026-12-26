# Plays the story from chapter 4 through Command's errand to Cantor and Hollow's conversation, with real actions and real travel.
#   godot --headless --path game -s tests/plot_bot.gd -- from=1 count=20
# Prints one line per game of the milestones reached, then a summary. Not part of tests/run.sh.
extends "res://tests/bot.gd"

var marks: Dictionary = {}       # milestone -> games that reached it
var trouble: Array = []
var misses := 0
var plain := false       # odd seeds walk into Choir's Vigil in the light


func _init() -> void:
	data.load_from("res://data")
	load("res://core/career.gd").quick = true
	data.rules.start_adrift = false
	var from := 1
	var count := 20
	for arg in OS.get_cmdline_user_args():
		var kv: PackedStringArray = arg.split("=")
		match kv[0]:
			"from": from = int(kv[1])
			"count": count = int(kv[1])
	for s in range(from, from + count):
		play_plot(s)
	print("PLOT ", JSON.stringify({"games": count, "reached": marks, "retreats": misses, "trouble": trouble}))
	quit()


func play_plot(s: int) -> void:
	var game = full_game(s)
	plain = s % 2 == 1
	game.deadline = 9999
	game.chapter = _closed()
	game.watch = 70 * game.WATCHES_PER_DAY
	game.dossier = {"brief": "", "closed": 60, "orders": 0, "held": 0, "seen": [{"leader": "vant", "way": "bar", "day": 50, "told": true}, {"leader": "vant", "way": "dispatch", "day": 51, "told": true}]}
	game.waking = {"day": 40, "stage": data.waking.stages.size(), "picked": [0, 0, 0, 0], "done": 42}
	game.passenger = {"asked": 69}
	game.cash = 60000
	game.port = "haven"
	game.voyage = {}
	game.visit = game.new_visit()
	var pick := Rng.new()
	pick.setup(s + 7000000)
	var reached: Dictionary = {}
	var steps := 0
	var last_progress := 0
	while game.ending.is_empty() and steps < 5000 and game.day() < 400:
		steps += 1
		var legal: Array = game.legal_actions()
		if legal.is_empty():
			trouble.append("seed %d: no legal action, day %d at %s" % [s, game.day(), game.port])
			break
		var action: Dictionary = move(game, legal, pick)
		var why: String = game.apply(action)
		if why != "":
			trouble.append("seed %d: refused %s: %s" % [s, JSON.stringify(action), why])
			break
		for e in game.events:
			var key: String = e.kind + (":%d" % e.seen if e.kind == "courier_done" else "")
			if e.kind in ["bay_added", "fitted", "host_taken", "host_missed", "assayed", "host_gone", "passenger_closed", "courier_taken", "courier_done", "relics_seized", "moon_visit", "moon_met", "blockade_returned", "blockade_lifted", "fight_end", "moon_heard", "choir_closed", "chord_released", "chord_failed", "chord_free"]:
				if not reached.has(key):
					reached[key] = game.day()
					last_progress = steps
		if reached.has("moon_met") and reached.has("choir_closed") and not game.moons.get("met", []).has("warden"):
			game.moons.met = ["hollow", "mirror", "hearth", "ledger", "warden"]       # the four trials are covered by fixed tests
			reached["trials_skipped"] = game.day()
		if reached.has("chord_free") or not game.ending.is_empty():
			break
		if steps - last_progress > 1500:
			trouble.append("seed %d: no progress for 1500 steps, day %d at %s, passenger %s" % [s, game.day(), game.port, game.passenger])
			break
	for key in reached:
		marks[key] = marks.get(key, 0) + 1
	print("seed %d: day %d %s" % [s, game.day(), JSON.stringify(reached)])


# Where the story wants the ship, then what to do there.
func move(game, legal: Array, pick) -> Dictionary:
	if not game.fight.is_empty():
		return fight_move(game, legal, pick)
	if not game.hunt.is_empty():
		return hunt_move(game, legal, pick)
	if not game.duel.is_empty():
		return duel_move(game, legal, pick)
	if not game.dive.is_empty():
		return dive_order(game, legal)
	if game.vacancy != "":
		return legal[0]
	if not game.expedition.is_empty():
		return pick_find(game, legal)
	if not game.deciding.is_empty():
		return choose_decision(game, legal, pick)
	if not game.voyage.is_empty():
		return wait_to_arrival(game)
	if game.at != "":
		return at_station(game, legal)
	for kind in ["moon_pick"]:
		if has(legal, kind):
			var right: int = data.moons.stages[game.moons.talk.stage].right
			return {"type": "moon_pick", "choice": right}
	for kind in ["visit_moon", "assay", "host_fate", "take_courier", "choir_say", "last_word"]:
		if has(legal, kind):
			if kind == "host_fate":
				return {"type": "host_fate", "choice": 1}
			return first_of(legal, kind)
	var p: Dictionary = game.passenger
	if p.has("asked") and not p.has("done"):
		if not p.has("id"):
			if game.extra_bay == 0:
				return go(game, legal, "kilnholm", "add_bay")
			for pod in ["brig", "lab"]:
				if not pod in game.pods:
					return go(game, legal, "kilnholm", "fit", {"pod": pod})
			if has(legal, "take_host"):
				var ways: Array = legal.filter(func(a): return a.type == "take_host")
				ways.sort_custom(func(a, b): return data.passenger.ways[a.way].guards < data.passenger.ways[b.way].guards)
				return ways[0]
			if game.port == "citadel":      # the way in is shut for this visit: step out and come back unseen
				misses += 1
				var away: Array = legal.filter(func(a): return a.type == "travel" and not a.get("dark", false) and data.system_of(a.to) == data.system_of("citadel") and a.to != "citadel")
				return away[0] if not away.is_empty() else {"type": "wait", "watches": 4}
			return go(game, legal, "citadel", "", {}, true)
		return {"type": "wait", "watches": 1}
	if game.moons.get("met", []).has("warden"):
		var world: String = game.data.chord.order.filter(func(p): return not p in game.moons.get("chord", {}).get("released", []))[0]
		if game.port == world and has(legal, "release"):
			return first_of(legal, "release")
		if game.port == world and game.visit.get("black", 0) != 1:
			var away: Array = legal.filter(func(a): return a.type == "travel" and not a.get("dark", false))
			return away[0] if not away.is_empty() else {"type": "wait", "watches": 4}
		return go(game, legal, world, "", {}, true)
	if game.moons.has("courier") and not game.moons.courier.has("done"):
		return go(game, legal, "cantor", "")
	if game.moons.has("heard") and not game.moons.has("courier"):
		return {"type": "wait", "watches": 1}
	if game.moons.has("heard") and not "hollow" in game.moons.met:
		return go(game, legal, "hollow", "")
	return {"type": "wait", "watches": 1}


# At `place` do the action if it is legal; otherwise take the next leg toward it (the last leg dark if asked).
func go(game, legal: Array, place: String, type: String, extra := {}, dark := false) -> Dictionary:
	if game.port == place:
		if type != "":
			var want: Dictionary = {"type": type}
			want.merge(extra)
			if legal.has(want):
				return want
			for a in legal:
				if a.type == type:
					return a
		return {"type": "wait", "watches": 4}
	var path: Array = Routes.plan(game, place)
	if path.is_empty():
		var dark_in := {"type": "travel", "to": place, "dark": true}
		if legal.has(dark_in):
			return dark_in
		return {"type": "wait", "watches": 4}
	var hop: String = path[0]
	var dark_hop := {"type": "travel", "to": hop, "dark": true}
	var forced: Array = ["blockade"] if plain else ["blockade", "choir"]
	if (dark or Jobs.dark_reason(game, hop) in forced) and legal.has(dark_hop) and (path.size() == 1 or Jobs.dark_reason(game, hop) in forced):
		return dark_hop
	return {"type": "travel", "to": hop}
