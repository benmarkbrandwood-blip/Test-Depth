# Questioning and inspecting. Each result is kept as a note: the evidence board shows notes and nothing else.
extends RefCounted

const Strength = preload("strength.gd")
const KINDS := ["read_ship", "ask_where", "ask_saw", "ask_about", "ask_home", "ask_attack", "read_door", "read_record", "read_integrity", "inspect", "search", "confront"]

const FREE := ["ask_home", "ask_attack"]     # getting to know someone takes none of the questions


# Is there an inquiry running? Only while the spy chapter is open. A later chapter (another spy, a virus
# aboard) turns the questions back on by making this true again.
static func open(game) -> bool:
	return game.chapter.is_empty()


static func left_today(game) -> int:
	var used: int = game.looks.n if game.looks.day == game.day() else 0
	return game.data.rules.looks_per_day - used


# The latest watch that can be asked about, or -1 on the first day.
static func last_watch(game) -> int:
	return mini((game.day() - 1) * game.WATCHES_PER_DAY, game.case.schedule[game.case.crew[0]].size()) - 1


# The confrontations open to the player now, from what the notes hold.
static func confrontations(game) -> Array:
	var out: Array = []
	var traces: Dictionary = {}
	var searched: Dictionary = {}
	var said: Array = []
	var records: Array = []
	var sightings: Array = []
	for note in game.notes:
		match note.type:
			"inspect":
				for found in note.result:
					if found.has("trace"):
						traces[found.trace] = true
			"search":
				searched[note.person] = true
			"ask_where":
				said.append(note)
			"read_record":
				records.append(note)
			"ask_saw":
				sightings.append(note)
	for person in game.data.crew:
		if person in game.gone:
			continue
		if searched.has(person):
			out.append({"type": "confront", "person": person, "about": "secret", "ref": ""})
		for item in traces:
			out.append({"type": "confront", "person": person, "about": "trace", "ref": item})
	# An alibi: what they said of an incident's watch, against a record read for the same place and time.
	for claim in said:
		if claim.person in game.gone:
			continue
		if records.any(func(r): return Strength.contradicts(claim, r)) or Strength.passed(sightings, claim.person, claim.watch):
			for note in game.notes:
				if note.type == "report" and game.case.incidents[note.incident].watch == claim.watch:
					var ask := {"type": "confront", "person": claim.person, "about": "alibi", "ref": note.incident}
					if not ask in out:
						out.append(ask)
	return out


# Whether this person is aboard and will still answer.
static func will_answer(game, person: String) -> bool:
	return not person in game.gone and game.trust[person] > 0


# One example of each kind that is possible now. The screens offer every person, room and watch.
static func examples(game) -> Array:
	var out: Array = []
	if not open(game):
		return out
	var rules: Dictionary = game.data.spy_case
	var talkers: Array = game.case.crew.filter(func(p): return will_answer(game, p))
	var strangers: Array = talkers.filter(func(p): return not asked_home(game, p))
	if not strangers.is_empty():       # getting to know someone takes none of the day's questions
		out.append({"type": "ask_home", "person": strangers[0]})
	var quiet: Array = talkers.filter(func(p): return not asked(game, "ask_attack", p))
	if attack_talk(game) and not quiet.is_empty():
		out.append({"type": "ask_attack", "person": quiet[0]})
	if left_today(game) <= 0:
		return out
	var aboard: Array = game.case.crew.filter(func(p): return not p in game.gone)
	var watch := last_watch(game)
	if watch >= 0:
		if not talkers.is_empty():
			out.append({"type": "ask_where", "person": talkers[0], "watch": watch})
			out.append({"type": "ask_saw", "person": talkers[0], "watch": watch})
		out.append({"type": "read_door", "room": rules.door_sensor_rooms[0], "watch": watch})
		out.append({"type": "read_record", "room": rules.logged_rooms[0], "watch": watch})
		out.append({"type": "read_ship", "record": rules.ship_records.keys()[0], "watch": watch})
	if not talkers.is_empty():
		out.append({"type": "ask_about", "person": talkers[0], "who": game.case.crew.filter(func(p): return p != talkers[0])[0]})
	out.append({"type": "read_integrity"})
	out.append({"type": "inspect", "room": game.data.rooms.keys()[0]})
	if not aboard.is_empty():
		out.append({"type": "search", "person": aboard[0]})
	out.append_array(confrontations(game))
	return out


static func asked(game, type: String, person: String) -> bool:
	return game.notes.any(func(n): return n.type == type and n.person == person)


static func asked_home(game, person: String) -> bool:
	return asked(game, "ask_home", person)


# The crew will not speak of the attack on the first day.
static func attack_talk(game) -> bool:
	return game.day() >= 2


static func look(game, action: Dictionary) -> String:
	if not action.type in FREE and left_today(game) <= 0:
		return "there is no more time for that today"
	var type: String = action.type
	var rules: Dictionary = game.data.spy_case
	var note := {"type": type, "day": game.day()}
	if type in ["ask_where", "ask_saw", "ask_about", "ask_home", "ask_attack", "search", "confront"]:
		if not action.get("person") in game.case.crew:
			return "no such person"
		if action.person in game.gone:
			return "they are no longer aboard"
		if type.begins_with("ask_") and game.trust[action.person] <= 0:
			return "they will not speak to you"
		note.person = action.person
	if type == "ask_about":
		if not action.get("who") in game.case.crew or action.who == action.person:
			return "ask them about someone else"
		note.who = action.who
	if type in FREE and asked(game, type, action.person):
		return "they have told you"
	if type == "ask_attack" and not attack_talk(game):
		return "it is too soon for them to speak of it"
	if type in ["read_door", "read_record", "inspect"]:
		var rooms: Array = game.data.rooms.keys()
		if type == "read_door":
			rooms = rules.door_sensor_rooms
		elif type == "read_record":
			rooms = rules.logged_rooms
		if not action.get("room") in rooms:
			return "there is nothing of that kind there"
		note.room = action.room
	if type == "read_ship":
		if not action.get("record") in rules.ship_records:
			return "there is no such record"
		note.record = action.record
	if type in ["ask_where", "ask_saw", "read_door", "read_record", "read_ship"]:
		var watch: Variant = action.get("watch")
		if not watch is int or watch < 0 or watch > last_watch(game):
			return "no record of that watch yet"
		note.watch = watch
	var today: int = game.day()
	match type:
		"ask_where":
			note.result = game.case.ask_where(note.person, note.watch, today)
		"ask_saw":
			note.result = game.case.ask_saw(note.person, note.watch, today)
		"ask_about":
			note.result = game.case.ask_about(note.who)
		"ask_home":
			note.result = game.case.ask_home(note.person)
		"ask_attack":
			note.result = game.case.ask_attack(note.person)
		"read_door":
			note.result = game.case.door_log(note.room, note.watch, today)
		"read_ship":
			note.result = game.case.ship_record(note.record, note.watch, today)
		"read_record":
			note.result = game.case.room_record(note.room, note.watch, today)
		"read_integrity":
			note.result = game.case.integrity(today)
		"inspect":
			note.result = game.case.inspect(note.room, today)
		"search":
			note.result = game.case.search(note.person, today)
			game.change_trust(note.person, -game.data.rules.trust_search_cost)
		"confront":
			var ask := {"type": type, "person": action.get("person"), "about": action.get("about"), "ref": action.get("ref")}
			if not ask in confrontations(game):
				return "you have nothing to put to them about that"
			note.about = ask.about
			note.ref = ask.ref
			note.result = game.case.confront(note.person, note.about, note.ref, today)
			game.change_trust(note.person, -game.data.rules.trust_confront_cost)
	if not type in FREE:
		game.looks = {"day": today, "n": game.data.rules.looks_per_day - left_today(game) + 1}
	game.notes.append(note)
	return ""


# What the crew bring to the Captain each morning. Free.
static func reports(game) -> void:
	for i in game.case.incidents.size():
		var incident: Dictionary = game.case.incidents[i]
		if game.day() >= incident.report_day and not game.notes.any(func(n): return n.type == "report" and n.incident == i):
			game.notes.append({"type": "report", "day": incident.report_day, "incident": i, "result": {"room": incident.room,
				"text": incident.report, "window": incident.window.duplicate(), "reporter": incident.reporter}})
			game.events.append({"kind": "report", "incident": i})
