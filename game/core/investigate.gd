# Questioning and inspecting. Each result is kept as a note: the evidence board shows notes and nothing else.
extends RefCounted

const KINDS := ["ask_where", "ask_saw", "ask_about", "read_door", "read_record", "read_integrity", "inspect", "search", "confront"]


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
	for person in game.data.crew:
		if searched.has(person):
			out.append({"type": "confront", "person": person, "about": "secret", "ref": ""})
		for item in traces:
			out.append({"type": "confront", "person": person, "about": "trace", "ref": item})
	# An alibi: what they said of an incident's watch, against a record read for the same place and time.
	for claim in said:
		for record in records:
			if record.watch != claim.watch or record.room != claim.result or claim.person in record.result:
				continue
			for note in game.notes:
				if note.type == "report" and game.case.incidents[note.incident].watch == claim.watch:
					var ask := {"type": "confront", "person": claim.person, "about": "alibi", "ref": note.incident}
					if not ask in out:
						out.append(ask)
	return out


# One example of each kind that is possible now. The screens offer every person, room and watch.
static func examples(game) -> Array:
	var out: Array = []
	if left_today(game) <= 0:
		return out
	var rules: Dictionary = game.data.spy_case
	var person: String = game.case.crew[0]
	var watch := last_watch(game)
	if watch >= 0:
		out.append({"type": "ask_where", "person": person, "watch": watch})
		out.append({"type": "ask_saw", "person": person, "watch": watch})
		out.append({"type": "read_door", "room": rules.door_sensor_rooms[0], "watch": watch})
		out.append({"type": "read_record", "room": rules.logged_rooms[0], "watch": watch})
	out.append({"type": "ask_about", "person": person})
	out.append({"type": "read_integrity"})
	out.append({"type": "inspect", "room": game.data.rooms.keys()[0]})
	out.append({"type": "search", "person": person})
	out.append_array(confrontations(game))
	return out


static func look(game, action: Dictionary) -> String:
	if left_today(game) <= 0:
		return "there is no more time for that today"
	var type: String = action.type
	var rules: Dictionary = game.data.spy_case
	var note := {"type": type, "day": game.day()}
	if type in ["ask_where", "ask_saw", "ask_about", "search", "confront"]:
		if not action.get("person") in game.case.crew:
			return "no such person"
		note.person = action.person
	if type in ["read_door", "read_record", "inspect"]:
		var rooms: Array = game.data.rooms.keys()
		if type == "read_door":
			rooms = rules.door_sensor_rooms
		elif type == "read_record":
			rooms = rules.logged_rooms
		if not action.get("room") in rooms:
			return "there is nothing of that kind there"
		note.room = action.room
	if type in ["ask_where", "ask_saw", "read_door", "read_record"]:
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
			note.result = game.case.ask_about(note.person)
		"read_door":
			note.result = game.case.door_log(note.room, note.watch, today)
		"read_record":
			note.result = game.case.room_record(note.room, note.watch, today)
		"read_integrity":
			note.result = game.case.integrity(today)
		"inspect":
			note.result = game.case.inspect(note.room, today)
		"search":
			note.result = game.case.search(note.person, today)
		"confront":
			var ask := {"type": type, "person": action.get("person"), "about": action.get("about"), "ref": action.get("ref")}
			if not ask in confrontations(game):
				return "you have nothing to put to them about that"
			note.about = ask.about
			note.ref = ask.ref
			note.result = game.case.confront(note.person, note.about, note.ref, today)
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
