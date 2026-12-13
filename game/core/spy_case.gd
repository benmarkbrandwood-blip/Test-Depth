# The spy case: a pure function of the data and the game number, plus what can be observed.
# Watches are counted from 0, four a day. Days count from 1.
extends RefCounted

const Rng = preload("rng.gd")

const PER_DAY := 4
const SLIP_ALIBI := "I must have the watch wrong."
const SLIP_TRACE := "Half the ship uses that."

var data
var spy: String = ""
var crew: Array = []
var schedule: Dictionary = {}   # crew id -> Array of room ids, one per watch
var claims: Dictionary = {}     # watch -> room the spy says they were in
var incidents: Array = []       # {watch, room, window:[first,last], report_day, report, scene, reporter}
var heard: Dictionary = {}      # "crew:watch" -> habit overheard
var used_item: String = ""      # which of the spy's two items left the traces
var _rng = Rng.new()


static func generate(game_data, game_seed: int):
	var made = new()
	made.data = game_data
	made._build(game_seed)
	return made


func _build(game_seed: int) -> void:
	_rng.setup(game_seed & Rng.MASK, "case-")
	var rules: Dictionary = data.spy_case
	crew = data.crew.keys()
	spy = _pick(crew)
	used_item = _pick(rules.crew[spy].items)
	var count: int = rules.incidents
	var watches := (count + 1) * PER_DAY
	for person in crew:
		var days: Array = []
		for w in watches:
			var usual: String = rules.crew[person].routine[w % PER_DAY]
			days.append(usual if _roll(1, 100) <= rules.routine_percent else _pick(data.rooms.keys()))
		schedule[person] = days
	var clear := _clear_sets(count)
	var reporters: Array = crew + ["captain"]
	# Incidents come from one shared pool, so what happens says nothing about who did it.
	var stories: Array = []
	var rooms_used: Array = []
	for story in _shuffled(rules.incident_pool):
		if stories.size() < count and not story.room in rooms_used:
			stories.append(story)
			rooms_used.append(story.room)
	for i in count:
		var story: Dictionary = stories[i]
		var watch := i * PER_DAY + _roll(0, PER_DAY - 1)
		var other := watch + 1 if watch % PER_DAY == 0 else (watch - 1 if watch % PER_DAY == PER_DAY - 1 else watch + (1 if _roll(0, 1) else -1))
		incidents.append({"watch": watch, "room": story.room, "window": [mini(watch, other), maxi(watch, other)],
			"report_day": i + 2, "report": story.report, "scene": story.scene, "reporter": _pick(reporters)})
		_place(watch, story.room, clear[i], i < 2)
		for person in crew:            # nobody else is in the room in the other watch of the window
			if schedule[person][other] == story.room:
				schedule[person][other] = "mess"
	# One innocent with an alibi for the third incident overhears the spy's habit.
	var third: int = incidents[2].watch
	heard["%s:%d" % [_pick(clear[2]), third]] = rules.crew[spy].habit


# Who can be shown to be elsewhere at each incident. Drawn until the fairness rules hold.
func _clear_sets(count: int) -> Array:
	var innocents: Array = crew.filter(func(p): return p != spy)
	var twin: String = other_owner()
	while true:
		var sets: Array = []
		for i in count:
			var shuffled := _shuffled(innocents.filter(func(p): return i >= 2 or p != twin))
			sets.append(shuffled.slice(0, 1 if i < 2 else _roll(1, 2)))
		if _union(sets, [0, 1]).size() > innocents.size() - 1:
			continue       # the first two would identify the spy
		if _union(sets, [2, 3]).size() < innocents.size():
			continue       # the last two would not
		var robust := true
		for skip in count:
			var kept: Array = range(count).filter(func(i): return i != skip)
			robust = robust and _union(sets, kept).size() == innocents.size()
		if robust:
			return sets
	return []


# The one innocent who also owns the item the spy used.
func other_owner() -> String:
	for person in crew:
		if person != spy and used_item in data.spy_case.crew[person].items:
			return person
	return ""


# The day from which the spy's recent use of the item shows.
func tell_day() -> int:
	return incidents[2].report_day


func _union(sets: Array, which: Array) -> Dictionary:
	var out: Dictionary = {}
	for i in which:
		for person in sets[i]:
			out[person] = true
	return out


func _place(watch: int, room: String, clear: Array, early: bool) -> void:
	var rules: Dictionary = data.spy_case
	var taken: Array = [room]
	schedule[spy][watch] = room
	for person in clear:
		schedule[person][watch] = _pick(rules.logged_rooms)
	# Everyone without an alibi is alone in a room with no record of who is there.
	var unlogged: Array = data.rooms.keys().filter(func(r): return not r in rules.logged_rooms)
	for person in crew:
		if person == spy or person in clear:
			continue
		schedule[person][watch] = _own_room(person, unlogged, taken)
		taken.append(schedule[person][watch])
	# The spy's story: an empty room nobody can disprove early on; a logged room, which the log disproves, later.
	claims[watch] = _own_room(spy, unlogged, taken) if early else _pick(rules.logged_rooms)


func _own_room(person: String, unlogged: Array, taken: Array) -> String:
	var home: String = data.spy_case.crew[person].routine[0]
	if home in unlogged and not home in taken:
		return home
	return _pick(unlogged.filter(func(r): return not r in taken))


func _roll(low: int, high: int) -> int:
	return _rng.between("spy", low, high)


func _pick(list: Array):
	return list[_roll(0, list.size() - 1)]


func _shuffled(list: Array) -> Array:
	var out := list.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := _roll(0, i)
		var held = out[i]
		out[i] = out[j]
		out[j] = held
	return out


# ---------- What can be observed. `today` is the day the question is asked. ----------

func _past(watch: int, today: int) -> bool:
	return watch >= 0 and watch < schedule[crew[0]].size() and watch < (today - 1) * PER_DAY


func _tampered(room: String, watch: int, today: int) -> bool:
	if today < incidents[3].report_day:
		return false
	for i in 2:
		if incidents[i].room == room and incidents[i].watch == watch:
			return true
	return false


# Times the door opened during the watch. {} if the record cannot be read.
func door_log(room: String, watch: int, today: int) -> Dictionary:
	if not _past(watch, today) or not room in data.spy_case.door_sensor_rooms:
		return {}
	if _tampered(room, watch, today):
		return {"openings": 0, "mismatch": true}
	var opened := incidents.any(func(e): return e.room == room and e.watch == watch)
	return {"openings": 2 if opened else 0, "mismatch": false}


func _present(room: String, watch: int) -> Array:
	return crew.filter(func(p): return schedule[p][watch] == room)


# Who drew a ration (mess) or lay in a bunk (bunks). null if the record cannot be read.
func room_record(room: String, watch: int, today: int) -> Variant:
	if not _past(watch, today) or not room in data.spy_case.logged_rooms:
		return null
	return _present(room, watch)


func integrity(today: int) -> Dictionary:
	if today < incidents[3].report_day:
		return {"altered": false, "watch": -1, "rooms": []}
	return {"altered": true, "watch": incidents[3].watch, "rooms": [incidents[0].room, incidents[1].room]}


func inspect(room: String, today: int) -> Array:
	var found: Array = []
	for i in incidents.size():
		var e: Dictionary = incidents[i]
		if e.room == room and today >= e.report_day:
			found.append({"incident": i, "text": e.scene})
			if i == 0 or i == 2:
				found.append({"incident": i, "trace": used_item, "text": "There is %s." % data.spy_case.trace_items[used_item].clue})
	return found


# A locker: the person's secret, then their two items. "recent" marks an item used in the last few days,
# which cannot be seen until the third incident has been reported.
func search(person: String, today: int) -> Array:
	var found: Array = [{"item": "secret", "text": data.spy_case.crew[person].secret_item}]
	for item in data.spy_case.crew[person].items:
		found.append({"item": item, "text": data.spy_case.trace_items[item].item,
			"recent": person == spy and item == used_item and today >= tell_day()})
	return found


func ask_where(person: String, watch: int, today: int) -> String:
	if not _past(watch, today):
		return ""
	if person == spy and claims.has(watch):
		return claims[watch]
	return schedule[person][watch]


# {"seen": [crew ids], "heard": habit or ""}
func ask_saw(person: String, watch: int, today: int) -> Dictionary:
	if not _past(watch, today):
		return {}
	var seen: Array = []
	if not (person == spy and claims.has(watch)):
		seen = _present(schedule[person][watch], watch).filter(func(p): return p != person)
	return {"seen": seen, "heard": heard.get("%s:%d" % [person, watch], "")}


# A ship record for one watch. It shows what happened, never who was where.
func ship_record(record: String, watch: int, today: int) -> String:
	if not _past(watch, today):
		return ""
	var entry: Dictionary = data.spy_case.ship_records[record]
	if incidents.any(func(e): return e.watch == watch and e.room == entry.room):
		return entry.incident
	return entry.quiet[watch * 7 % entry.quiet.size()]


# What a person says about each habit, so an overheard one can be matched.
func ask_about(person: String) -> String:
	return data.spy_case.crew[person].habit


# Whether the clue has been left anywhere the player could have found it by `today`.
func _trace_seen(item: String, today: int) -> bool:
	return item == used_item and today >= incidents[0].report_day


# What a person says when shown something:
#   "secret", ""                the thing in their locker
#   "trace", item id            a clue found in a room
#   "alibi", incident number    a record against what they said
# The spy only slips when the player holds evidence that points at them.
func confront(person: String, kind: String, ref, today: int) -> String:
	match kind:
		"secret":
			return data.spy_case.crew[person].secret_answer
		"trace":
			if not ref in data.spy_case.crew[person].items or not _trace_seen(ref, today):
				return "I don't have anything like that. Look, if you want."
			if person == spy and today >= tell_day():
				return SLIP_TRACE
			return "I have one, yes. See for yourself."
		"alibi":
			if person == spy and ref >= 2 and today >= incidents[ref].report_day:
				return SLIP_ALIBI
			return "I told you where I was."
	return "I don't know what you want me to say about that."
