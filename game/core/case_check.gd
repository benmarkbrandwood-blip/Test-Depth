# Checks a case is fair using only what a player can observe. Returns "" or the first broken rule.
extends RefCounted

const Strength = preload("strength.gd")

const LATE := 30   # a day after everything has happened


static func check(made) -> String:
	var everyone: Array = made.crew
	var open: Array = []
	for i in made.incidents.size():
		var e: Dictionary = made.incidents[i]
		# Which watch of the reported window: the one the door log shows, or the one flagged as altered.
		var watch := -1
		for w in e.window:
			var log: Dictionary = made.door_log(e.room, w, LATE)
			if log.is_empty():
				return "incident %d has no door record" % i
			if log.openings > 0 or log.mismatch:
				if watch != -1:
					return "incident %d: both watches look used" % i
				watch = w
		if watch == -1:
			return "incident %d: no log trace" % i
		if made.inspect(e.room, e.report_day).is_empty():
			return "incident %d: no physical trace" % i
		# Cleared: in the mess or bunk record, or named as seen by someone else.
		var cleared: Dictionary = {}
		for room in made.data.spy_case.logged_rooms:
			for p in made.room_record(room, watch, LATE):
				cleared[p] = true
		var sightings: Array = _sightings(made, watch, LATE)
		for p in everyone:
			for other in made.ask_saw(p, watch, LATE).seen:
				cleared[other] = true
		for p in everyone:          # someone passed in the passage is not accounted for by any record
			if Strength.passed(sightings, p, watch):
				cleared.erase(p)
		open.append(everyone.filter(func(p): return not cleared.has(p)))
		if not made.spy in open[i]:
			return "incident %d: the spy has an alibi" % i
		# The spy's story: nothing disproves it for the first two, something does for the last two.
		var said: String = made.ask_where(made.spy, watch, LATE)
		var logged: bool = said in made.data.spy_case.logged_rooms
		var disproved: bool = (logged and not made.spy in made.room_record(said, watch, LATE)) or Strength.passed(sightings, made.spy, watch)
		for p in everyone:
			if p != made.spy and made.ask_where(p, watch, LATE) == said and not made.spy in made.ask_saw(p, watch, LATE).seen:
				disproved = true
		if i < 2 and disproved:
			return "incident %d: the spy's story can be disproved" % i
		if i >= 2 and not disproved:
			return "incident %d: the spy's story cannot be disproved" % i
	if _meet(open, [0, 1]).size() < 2:
		return "the first two incidents identify the spy"
	if _meet(open, [2, 3]) != [made.spy]:
		return "the last two incidents do not identify the spy"
	for skip in open.size():
		if _meet(open, range(open.size()).filter(func(i): return i != skip)) != [made.spy]:
			return "without incident %d the spy is not identified" % skip
	for p in everyone:
		if p != made.spy and open.all(func(set): return p in set):
			return "an innocent is never cleared"
	var early := check_early(made)
	if early != "":
		return early
	var mine: Array = made.search(made.spy, LATE).filter(func(f): return f.item == made.used_item)
	if mine.size() != 1 or not mine[0].recent:
		return "the spy's trace item is missing"
	var twins := 0
	for p in everyone:
		for f in made.search(p, LATE):
			if p != made.spy and f.item == made.used_item:
				twins += 1
				if f.recent:
					return "a look-alike item looks used"
		if made.confront(p, "secret", "", LATE) == "":
			return "a secret has no explanation"
	if twins != 1:
		return "the trace does not have exactly one other owner"
	return ""


# Rule 7: before the third incident is reported, everything that can be asked, put together,
# must still leave at least two suspects.
static func check_early(made) -> String:
	for today in range(1, made.incidents[2].report_day):
		var suspects: Array = made.crew.duplicate()
		for i in made.incidents.size():
			var e: Dictionary = made.incidents[i]
			if today < e.report_day:
				continue
			var cleared: Dictionary = {}
			for w in e.window:
				var log: Dictionary = made.door_log(e.room, w, today)
				if log.is_empty() or (log.openings == 0 and not log.mismatch):
					continue
				for room in made.data.spy_case.logged_rooms:
					for p in made.room_record(room, w, today):
						cleared[p] = true
				for p in made.crew:
					for other in made.ask_saw(p, w, today).seen:
						cleared[other] = true
				for p in made.crew:
					if Strength.passed(_sightings(made, w, today), p, w):
						cleared.erase(p)
			suspects = suspects.filter(func(p): return not cleared.has(p))
			for found in made.inspect(e.room, today):
				if found.has("trace"):
					suspects = suspects.filter(func(p): return found.trace in made.data.spy_case.crew[p].items)
		var recent: Array = made.crew.filter(func(p): return made.search(p, today).any(func(f): return f.get("recent", false)))
		if not recent.is_empty():
			suspects = suspects.filter(func(p): return p in recent)
		if suspects.size() < 2:
			return "the spy is identified too early (day %d)" % today
		for record in made.data.spy_case.ship_records:
			for w in made.schedule[made.crew[0]].size():
				var line: String = made.ship_record(record, w, today)
				if made.crew.any(func(p): return line.to_lower().contains(p)):
					return "the spy is identified too early (day %d, the %s names someone)" % [today, record]
		# People still under suspicion must answer every confrontation alike.
		var asks: Array = []       # secrets are left out: each is its own, spy or not
		for item in made.data.spy_case.trace_items:
			asks.append(["trace", item])
		for i in made.incidents.size():
			asks.append(["alibi", i])
		for ask in asks:
			var answers: Dictionary = {}
			for p in suspects:
				answers[made.confront(p, ask[0], ask[1], today)] = true
			if answers.size() > 1:
				return "the spy is identified too early (day %d, confronting about %s %s)" % [today, ask[0], ask[1]]
		if today >= 2 and not made.heard.is_empty():
			for p in made.crew:
				for w in made.schedule[p].size():
					if made.ask_saw(p, w, today).get("heard", "") != "":
						return "the spy is identified too early (day %d, a habit overheard)" % today
	return ""


# Everyone's answer about one watch, in the shape of the notes that would record it.
static func _sightings(made, watch: int, today: int) -> Array:
	return made.crew.map(func(p): return {"person": p, "watch": watch, "result": made.ask_saw(p, watch, today)})


static func _meet(open: Array, which: Array) -> Array:
	var out: Array = open[which[0]].duplicate()
	for i in which:
		out = out.filter(func(p): return p in open[i])
	return out
