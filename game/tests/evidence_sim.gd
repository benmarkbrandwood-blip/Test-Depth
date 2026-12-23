# How much evidence a thorough Captain can have against the spy by a given day. SPOILS nothing in play; a design check.
# godot --headless --path game -s tests/evidence_sim.gd -- <seeds> <day> <unlimited|budget>
extends SceneTree

const Game = preload("res://core/game.gd")
const Investigate = preload("res://core/investigate.gd")
const Strength = preload("res://core/strength.gd")


func _init() -> void:
	var data = load("res://core/game_data.gd").new()
	data.load_from("res://data")
	var args := OS.get_cmdline_user_args()
	var seeds: int = int(args[0]) if args.size() > 0 else 60
	var day: int = int(args[1]) if args.size() > 1 else 20
	var mode: String = args[2] if args.size() > 2 else "unlimited"
	var by_spy := {}
	var fails: Array = []
	for s in range(1, seeds + 1):
		var game = Game.new(data)
		game.new_game(s)
		game.watch = (day - 1) * game.WATCHES_PER_DAY + 1
		game.chapter = {}
		Investigate.reports(game)
		for d in range(1, day + 1):
			var saved: int = game.watch
			game.watch = (d - 1) * game.WATCHES_PER_DAY + 1
			Investigate.reports(game)
			game.watch = saved
		var first_day := -1
		var wrong_day := -1
		if mode == "budget":
			var result: Array = _budget(game, day)
			first_day = result[0]
			wrong_day = result[1]
		else:
			_look_all(game, mode)
		var spy: String = game.case.spy
		var level: int = Strength.level(game.notes, spy)
		var rivals: Array = game.case.crew.filter(func(p): return p != spy and Strength.level(game.notes, p) >= level)
		var row: Dictionary = by_spy.get(spy, {"n": 0, "enough": 0, "rival": 0, "sum": 0})
		row.n += 1
		row.sum += level
		row.enough += int(level >= 2)
		row.rival += int(not rivals.is_empty())
		if mode == "budget":
			row["right"] = row.get("right", 0) + int(first_day > 0)
			row["days"] = row.get("days", 0) + (first_day if first_day > 0 else 0)
			row["latest"] = maxi(row.get("latest", 0), first_day)
			row["wrong"] = row.get("wrong", 0) + int(wrong_day > 0 and (first_day < 0 or wrong_day <= first_day))
		by_spy[spy] = row
		if level < 2:
			fails.append("seed %d spy %s level %d: %s" % [s, spy, level, Strength.support(game.notes, spy)])
	for spy in by_spy:
		var r: Dictionary = by_spy[spy]
		if mode == "budget":
			print("%-9s games %3d  right accusation open by day %d: %3d (mean day %.1f, latest %d)  a wrong one open first or at the same time: %3d" % [spy, r.n, day, r.get("right", 0), r.get("days", 0) / maxf(1.0, r.get("right", 0)), r.get("latest", 0), r.get("wrong", 0)])
		else:
			print("%-9s games %3d  strong enough %3d  tied or beaten by an innocent %3d  mean level %.2f" % [spy, r.n, r.enough, r.rival, r.sum / float(r.n)])
	for f in fails.slice(0, 12):
		print("  ", f)
	quit()


func _do(game, action: Dictionary) -> void:
	game.looks = {"day": game.day(), "n": 0}
	Investigate.look(game, action)


# Everything a Captain with unlimited looks could ask, asks first (they stop talking after a search or a confrontation).
func _look_all(game, mode: String) -> void:
	var rules: Dictionary = game.data.spy_case
	var last: int = Investigate.last_watch(game)
	var watches: Array = []
	for e in game.case.incidents:
		for w in e.window:
			if w <= last and not w in watches:
				watches.append(w)
	for p in game.case.crew:
		_do(game, {"type": "ask_home", "person": p})
		_do(game, {"type": "ask_attack", "person": p})
	for w in watches:
		for p in game.case.crew:
			_do(game, {"type": "ask_where", "person": p, "watch": w})
			_do(game, {"type": "ask_saw", "person": p, "watch": w})
		for room in rules.door_sensor_rooms:
			_do(game, {"type": "read_door", "room": room, "watch": w})
		for room in rules.logged_rooms:
			_do(game, {"type": "read_record", "room": room, "watch": w})
		for record in rules.ship_records:
			_do(game, {"type": "read_ship", "record": record, "watch": w})
	_do(game, {"type": "read_integrity"})
	for room in game.data.rooms:
		_do(game, {"type": "inspect", "room": room})
	for p in game.case.crew:
		for q in game.case.crew:
			if q != p:
				_do(game, {"type": "ask_about", "person": p, "who": q})
	for p in game.case.crew:
		game.trust[p] = 9
		_do(game, {"type": "search", "person": p})
	for c in Investigate.confrontations(game):
		game.trust[c.person] = 9
		_do(game, c)


# A systematic Captain with the real daily limit, who does not know who the spy is. Returns [first day the spy alone stands at
# level 2 or more (-1 if never), first day an innocent does (-1 if never)].
func _budget(game, until: int) -> Array:
	var rules: Dictionary = game.data.spy_case
	var first_day := -1
	var wrong_day := -1
	game.notes = []
	game.looks = {"day": 0, "n": 0}
	var crew: Array = game.case.crew
	for d in range(2, until + 1):
		game.watch = (d - 1) * game.WATCHES_PER_DAY
		Investigate.reports(game)
		for p in crew:
			if Investigate.will_answer(game, p) and not Investigate.asked_home(game, p):
				Investigate.look(game, {"type": "ask_home", "person": p})
		while Investigate.left_today(game) > 0:
			var next: Dictionary = _next_look(game, rules)
			if next.is_empty():
				break
			if Investigate.look(game, next) != "":
				game.notes.append({"type": "blank", "day": d, "dud": true})   # a refused look still spends the plan's turn
				game.looks = {"day": d, "n": game.looks.n + 1}
		var spy: String = game.case.spy
		var top: Array = crew.filter(func(p): return Strength.level(game.notes, p) >= 2)
		if first_day < 0 and top == [spy]:
			first_day = d
		if wrong_day < 0 and top.any(func(p): return p != spy):
			wrong_day = d
	return [first_day, wrong_day]


func _done(game, type: String, person := "", extra := "") -> bool:
	return game.notes.any(func(n): return n.type == type and n.get("person", "") == person and (extra == "" or str(n.get("watch", n.get("room", n.get("who", n.get("ref", ""))))) == extra))


func _next_look(game, rules: Dictionary) -> Dictionary:
	var last: int = Investigate.last_watch(game)
	var reported: Array = game.notes.filter(func(n): return n.type == "report")
	var watches: Array = []
	var rooms: Array = []
	for r in reported:
		for w in r.result.window:
			if w <= last and not w in watches:
				watches.append(w)
		if not r.result.room in rooms:
			rooms.append(r.result.room)
	for room in rooms:
		if not _done(game, "inspect", "", room):
			return {"type": "inspect", "room": room}
	for r in reported:
		if r.result.room in rules.door_sensor_rooms:
			for w in r.result.window:
				if w <= last and not game.notes.any(func(n): return n.type == "read_door" and n.room == r.result.room and n.watch == w):
					return {"type": "read_door", "room": r.result.room, "watch": w}
	for w in watches:
		for room in rules.logged_rooms:
			if not game.notes.any(func(n): return n.type == "read_record" and n.room == room and n.watch == w):
				return {"type": "read_record", "room": room, "watch": w}
	for w in watches:
		for p in game.case.crew:
			if Investigate.will_answer(game, p) and not game.notes.any(func(n): return n.type == "ask_saw" and n.person == p and n.watch == w):
				return {"type": "ask_saw", "person": p, "watch": w}
	for w in watches:
		for p in game.case.crew:
			if Investigate.will_answer(game, p) and not game.notes.any(func(n): return n.type == "ask_where" and n.person == p and n.watch == w):
				return {"type": "ask_where", "person": p, "watch": w}
	for p in game.case.crew:
		if not p in game.gone and not game.notes.any(func(n): return n.type == "search" and n.person == p):
			return {"type": "search", "person": p}
	for c in Investigate.confrontations(game):
		if not game.notes.any(func(n): return n.type == "confront" and n.person == c.person and n.about == c.about and n.ref == c.ref):
			return c
	for p in game.case.crew:
		for q in game.case.crew:
			if q != p and Investigate.will_answer(game, p) and not game.notes.any(func(n): return n.type == "ask_about" and n.person == p and n.who == q):
				return {"type": "ask_about", "person": p, "who": q}
	if not game.notes.any(func(n): return n.type == "read_integrity"):
		return {"type": "read_integrity"}
	return {}
