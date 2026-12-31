# The Captain's diary (docs/plan-g63-captains-diary.md): what the Captain made of the day, one page at most, in words written by hand
# (docs/diary/entries.txt, made into data/diary.json by tools/diary/build.py). It changes nothing in the game and never touches the
# dice. It reads only what the player has been told: never game.case. Names are filled in when a page is written, so old pages keep them.
# State: game.diary = {pages, used: {id: [lines]}, best: today's page so far, ask: an open choice, due: look-backs to come,
#   tones, last_tail, day, way, been, record}
extends RefCounted

const Rng = preload("rng.gd")
const Losses = preload("losses.gd")
const Expedition = preload("expedition.gd")
const Chord = preload("chord.gd")
const After = preload("after.gd")
const Bounty = preload("bounty.gd")

const POSTS := {"first_officer": "rauth", "engineer": "teller", "navigator": "kovac", "security": "okoye"}


static func cfg(game) -> Dictionary:
	return game.data.rules.diary


static func blank(game) -> Dictionary:
	return {"pages": [], "used": {}, "best": {}, "ask": {}, "due": [], "tones": {"warm": 0, "hard": 0, "wry": 0}, "last_tail": 0,
		"day": game.day(), "way": 1 if _way(game) else 0, "port": game.port, "to": game.voyage.get("to", "") if _way(game) else "", "been": [game.data.rules.start_port], "record": 0}


# A new game: the first page, and the look-backs that hang on the calendar.
static func begin(game) -> void:
	game.diary = blank(game)
	if cfg(game).on != 1:
		return
	_consider(game, {"kind": "start"}, "")
	_look_back(game, "start", {}, game.day() - 1)


# A game from before the diary: it starts from here, and knows what can no longer be a first.
static func join(game) -> void:
	game.diary = blank(game)
	var d: Dictionary = game.diary
	d.record = cfg(game).big_pay
	d.been = game.quotes.keys().filter(func(p): return game.data.ports.has(p))
	if not game.port in d.been:
		d.been.append(game.port)
	for old in [["first_page", true], ["death_first", not game.dead.is_empty() or not game.hired.is_empty()], ["loan_first", not game.debts.is_empty() or game.ledger.any(func(r): return r[2] > 0)],
			["killed_mark_first", not game.served.is_empty()], ["bomb_first", game.matters.has("peril")]]:
		if old[1]:
			d.used[old[0]] = [0]
	_look_back(game, "start", {}, 0)
	d.due = d.due.filter(func(e): return e.day > game.day())


# After every action: the day before is closed if it's over, and what has just happened is weighed for today's page.
static func tick(game, action: Dictionary) -> void:
	game.thought = ""
	if cfg(game).on != 1 or not game.ending.is_empty():
		return
	var d: Dictionary = game.diary
	if game.day() > d.day:
		_close(game)
		if game.day() - d.day >= 4:           # a long wait or journey is one action: a day in the middle of it may have a page too
			d.day += (game.day() - d.day) / 2
			_close(game)
		d.day = game.day()
	var type: String = action.get("type", "")
	if type == "confront":
		_consider(game, {"kind": "confronted", "person": action.person, "about": action.get("about", "")}, type)
	for e in game.events:
		_consider(game, e, type)
	for e in game.events:
		if e.kind == "arrived" and not e.at in d.been:
			d.been.append(e.at)
		elif e.kind == "paid":
			d.record = maxi(d.record, e.amount)
	_where(game)


# Where the day ends: at a dock, or on the way to one.
static func _where(game) -> void:
	game.diary.way = 1 if _way(game) else 0
	game.diary.port = game.port
	game.diary.to = game.voyage.get("to", "") if _way(game) else ""


static func _way(game) -> bool:
	return not game.voyage.is_empty() and not game.kept_in_port()


# ---- Choosing the entry ----

# One thing that happened gets one entry at most: the heaviest, and of equals the one that is most particular about when it fits.
static func _consider(game, e: Dictionary, type: String) -> void:
	var d: Dictionary = game.diary
	var got := {}
	var line := -1
	var most := 0
	var slots := {}
	for entry in game.data.diary_on.get(e.kind, []):
		if entry.weight <= 2 and not _sight(entry) and game.day() - _last_day(d) < cfg(game).common_after[entry.weight - 1]:      # everyday things don't fill the book
			continue
		if not _fits(game, entry, e, type):
			continue
		if slots.is_empty():
			slots = _slots(game, e)
		if entry.has("ask"):
			if (d.ask.is_empty() or d.ask.day < game.day()) and not d.used.has(entry.id) and _filled(game, entry.ask, slots) != "" and entry.lines.all(func(l): return _filled(game, l.text, slots) != ""):
				d.ask = {"id": entry.id, "day": game.day(), "slots": slots, "port": game.port, "to": game.voyage.get("to", "") if _way(game) else ""}
			continue
		var worth: int = entry.weight * 10 + entry.get("if", {}).size() + entry.get("needs", []).size() + (1 if entry.has("once") else 0)
		if worth > most or worth == most and _pick(game, entry.id) % 2 == 0:       # of equals, a different one in each game
			var n: int = _line(game, entry, slots)
			if n >= 0:
				got = entry
				line = n
				most = worth
	if not got.is_empty():
		_offer(game, got, line, slots)


# Does it take today's page? What has been shown on the screen always stays; a second such thing is a paragraph of its own.
static func _offer(game, entry: Dictionary, n: int, slots: Dictionary) -> void:
	var d: Dictionary = game.diary
	var text: String = _filled(game, _words(entry.lines[n]), slots)
	var shown: bool = d.best.get("flash", 0) == 1
	if shown and (not entry.has("flash") or d.best.ids.size() > 1 or entry.id in d.best.ids):
		return
	if shown:
		d.best.text += "\n\n" + text
		d.best.ids.append(entry.id)
		_use(d, entry.id, n)
		_look_back(game, entry.id, slots, game.day())
		game.thought += ("\n\n" if game.thought != "" else "") + text
		return
	var sight: Dictionary = d.best.get("sight", {"id": d.best.ids[0], "line": d.best.line, "text": d.best.text} if not d.best.is_empty() and _sight(game.data.diary_ids[d.best.ids[0]]) else {})
	if not entry.has("flash") and entry.weight <= d.best.get("w", 0):
		if _sight(entry) and sight.is_empty():        # what happened keeps the page, and the new place goes underneath
			d.best["sight"] = {"id": entry.id, "line": n, "text": text}
		return
	if entry.has("flash"):
		game.thought = text
	d.best = {"ids": [entry.id], "line": n, "text": text, "w": entry.weight, "slots": slots, "flash": 1 if entry.has("flash") else 0}
	if not sight.is_empty():
		d.best["sight"] = sight


# The first sight of a place.
static func _sight(entry: Dictionary) -> bool:
	return "first_visit" in entry.get("needs", [])


static func _fits(game, entry: Dictionary, e: Dictionary, type: String) -> bool:
	if entry.has("once") and game.diary.used.has(entry.id) or entry.has("thread") and not entry.thread in threads(game):
		return false
	var wants: Dictionary = entry.get("if", {})
	for key in wants:
		if not e.has(key) or typeof(e[key]) != typeof(wants[key]) or e[key] != wants[key]:
			return false
	return entry.get("needs", []).all(func(n): return holds(game, n, e, type))


# The conditions an entry can ask for (the table in the plan).
static func holds(game, need: String, e: Dictionary, type: String) -> bool:
	var c: Dictionary = cfg(game)
	if ":" in need:
		return _holds_one_of(game, need.get_slice(":", 0), need.get_slice(":", 1).split("/"))
	match need:
		"spy_open": return game.chapter.is_empty() and game.verdict == ""
		"deadline_near": return game.chapter.is_empty() and game.verdict == "" and game.deadline - game.day() <= c.deadline_near
		"job_decision": return type == "decide"
		"paid_late": return e.get("late", 0) > 0
		"pay_record": return e.get("amount", 0) > game.diary.record and e.get("amount", 0) >= c.big_pay
		"dig_botanical", "dig_relic": return _dig(game, e) == need.trim_prefix("dig_")
		"snag_risky": return game.data.chances.snags.any(func(s): return s.id == e.get("snag", "") and s.push.need > 0)
		"travelling": return game.diary.way == 1
		"first_visit": return not e.get("at", "") in game.diary.been
		"known_here": return game.day() >= c.known_here
		"broke": return game.cash < c.broke
		"rich": return game.cash > c.rich
		"in_debt": return not game.debts.is_empty()
		"customs": return e.has("goods")
		"big_profit": return e.get("profit", 0) >= c.big_profit
		"crew_post": return e.get("post", "") != ""
		"mercenary": return e.get("post", "x") == ""
		"crew_hurt": return game.data.crew.has(e.get("hurt", "")) and e.share < 50 and Losses.holder(game, e.hurt) != ""
		"morale_low": return game.morale <= c.morale_low
		"morale_high": return game.morale >= c.morale_high
		"docked": return game.diary.way == 0
		"returned": return game.diary.way == 0 and game.diary.pages.any(func(p): return p.port == game.diary.port and p.to == "" and p.day < game.diary.day - 5)
		"morale_fair": return game.morale >= 3
		"morale_poor": return game.morale <= 2
		"debt_heavy": return game.debts.values().reduce(func(sum, x): return sum + x.owed, 0) >= c.debt_heavy
		"broken": return game.faults.values().any(func(f): return f.get("broken", 0) != 0)
		"wanted": return game.notoriety.values().any(func(n): return n >= 3)
		"tailing": return not game.trace.is_empty()
		"spy_closed": return not game.chapter.is_empty() and game.chapter.day < game.diary.day
		"spy_just_gone": return not game.chapter.is_empty() and game.chapter.day < game.diary.day and game.chapter.day >= game.diary.day - c.spy_recent
		"brandt_known": return not game.chapter.is_empty() and not game.career.is_empty() and not After.on(game)
		"file_open": return not game.dossier.is_empty() and not game.dossier.has("closed")
		"ship_odd": return game.dossier.has("closed") and game.waking.is_empty()
		"ship_secret": return not game.waking.is_empty() and game.waking.stage <= 2 and not game.waking.has("done")
		"ship_known": return not game.waking.is_empty() and (game.waking.stage > 2 or game.waking.has("done"))
		"moon_met": return not game.moons.get("met", []).is_empty()
		"moons_far": return game.waking.is_empty() and game.moons.is_empty()
		"war_on": return not game.moons.has("peace")
		"mourning": return _recent(game, ["death_first", "death", "death_merc"], c.mourning)
		"six_released": return Chord.released(game).size() == 6
		"part_two_open": return After.on(game) and not After.over(game)
		"part_two_done": return After.over(game)
		"war_over": return game.moons.has("peace") and game.moons.peace <= game.diary.day      # the day the page is about, not the morning after
	return false


# A condition with a choice of values after it: "at:haven/rafe" is true at either.
static func _holds_one_of(game, need: String, any: Array) -> bool:
	var d: Dictionary = game.diary
	match need:
		"at": return d.way == 0 and d.port in any
		"to": return d.way == 1 and d.to in any
		"faction": return d.way == 0 and game.data.ports[d.port].faction in any
		"state": return d.way == 0 and game.states.get(game.data.system_of(d.port), {}).get("id", "") in any
		"job": return d.way == 1 and not game.job.is_empty() and game.data.jobs[game.job.id].to_port == d.to and game.data.jobs[game.job.id].type in any
		"career": return game.career.get("id", "") in any
		"hunting": return not game.warrant.is_empty() and game.day() - game.warrant.day >= 4 and [Bounty.kind(Bounty.entry(game, game.warrant.id)), "warrant"].filter(func(k): return k != "")[0] in any
		"aboard": return any.any(func(id): return id in game.hired.values())
		"recent": return _recent(game, any, cfg(game).recent_days)
		"since": return d.day >= int(any[0])
		"until": return d.day <= int(any[0])
	return false


static func _recent(game, ids: Array, days: int) -> bool:
	return game.diary.pages.any(func(p): return p.id in ids and p.day < game.diary.day and p.day >= game.diary.day - days)


# The small stories that run through this game's book: a few of them, a different few in each game.
static func threads(game) -> Array:
	var all: Array = game.data.diary_threads.duplicate()
	all.sort_custom(func(a, b): return _thread_rank(game, a) < _thread_rank(game, b))
	return all.slice(0, cfg(game).threads)


static func _thread_rank(game, id: String) -> int:
	return Rng._fnv1a("%d:thread:%s" % [game.game_seed, id])


static func _dig(game, e: Dictionary) -> String:
	if e.has("item"):
		return Expedition.kind_of_item(game.data, e.item)
	return game.expedition.get("kind", "")


# ---- The words ----

static func _words(line: Variant) -> String:
	return line.text if line is Dictionary else line


# The next line to use of those not yet used that can be said today: -1 when there is none.
static func _line(game, entry: Dictionary, slots: Dictionary) -> int:
	var used: Array = game.diary.used.get(entry.id, [])
	var open: Array = range(entry.lines.size()).filter(func(n): return not n in used and (not entry.lines[n] is Dictionary or not entry.lines[n].has("original") or _original(game, entry.lines[n].text)) \
		and _filled(game, _words(entry.lines[n]), slots) != "")
	return -1 if open.is_empty() else open[_pick(game, entry.id) % open.size()]


static func _pick(game, salt: String) -> int:
	return Rng._fnv1a("%d:diary:%s:%d" % [game.game_seed, salt, game.day()]) & 0x7fffffff


# A line that leans on who somebody is: only while the crew it names are the ones who began the game.
static func _original(game, text: String) -> bool:
	return POSTS.keys().all(func(s): return not ("{%s}" % s) in text or not (game.hired.has(POSTS[s]) or POSTS[s] in game.gone))


# The text with its names in, or "" when one of them can't be given.
static func _filled(game, text: String, slots: Dictionary) -> String:
	for s in POSTS:
		if ("{%s}" % s) in text:
			var who: String = Losses.holder(game, POSTS[s])
			if who == "":
				return ""
			text = text.replace("{%s}" % s, person(game.data, who))
	if "{anyone}" in text:
		var there: Array = POSTS.values().map(func(p): return Losses.holder(game, p)).filter(func(w): return w != "")
		if there.is_empty():
			return ""
		text = text.replace("{anyone}", person(game.data, there[_pick(game, "anyone") % there.size()]))
	for s in slots:
		if str(slots[s]) != "":
			text = text.replace("{%s}" % s, str(slots[s]))
	return "" if "{" in text else text


# What a page about no particular event can name: where the ship is, or is going, and who the Captain is after.
static func _about(game) -> Dictionary:
	var d: Dictionary = game.diary
	var out := {}
	if d.way == 0:
		out["here"] = game.data.ports[d.port].name
	elif game.data.ports.has(d.to):
		out["ahead"] = game.data.ports[d.to].name
	if not game.warrant.is_empty():
		out["target"] = Bounty.entry(game, game.warrant.id).name
		var tried := []
		for p in d.pages:
			if p.day > game.warrant.day and p.to == "" and not p.port in tried:
				tried.append(p.port)
		if tried.size() > 1:
			out["tried"] = game.data.ports[tried[-2]].name
			out["tried_last"] = game.data.ports[tried[-1]].name
	return out


static func _slots(game, e: Dictionary) -> Dictionary:
	var out := {}
	var data = game.data
	for key in ["amount", "cash", "n"]:
		if e.has(key):
			out[key] = e[key]
	if e.has("name"):
		out["name"] = e.name
	if e.has("suspect"):
		out["name"] = data.after.people[e.suspect].name
	elif e.kind == "after_face":
		out["name"] = data.after.friends[e.who].name
	if e.kind == "hired":
		out["name"] = person(data, e.candidate)
	elif e.kind == "signed":
		out["name"] = person(data, e.who)
	if e.kind == "fight_end":
		if data.crew.has(e.hurt) and Losses.holder(game, e.hurt) != "":
			out["who"] = person(data, Losses.holder(game, e.hurt))
	elif e.has("matter") and e.has("post") or e.kind == "matter_calmed":
		out["who"] = person(data, Losses.holder(game, e.post))
		out["with"] = person(data, Losses.holder(game, e.with)) if e.get("with", "") != "" else ""
	elif e.has("who") and e.who is String and e.who != "captain":
		out["who"] = person(data, e.who)
	if e.has("person"):
		out["person"] = person(data, e.person)
	if e.get("leader", "") is String and data.dossier.leaders.has(e.get("leader", "")):
		out["leader"] = data.dossier.leaders[e.leader].name
	if data.moons.moons.has(e.get("moon", "")):
		out["moon"] = data.moons.moons[e.moon].name
	if data.ports.has(e.get("at", "")):
		out["at"] = data.ports[e.at].name
	if data.systems.has(e.get("system", "")):
		out["system"] = data.systems[e.system].name
	if data.goods.has(e.get("good", "")):
		out["good"] = data.goods[e.good].name.to_lower()
	return out


# A surname, as the crew are called: one of the crew, a replacement or a hired hand.
static func person(data, id: String) -> String:
	if data.crew.has(id):
		return data.crew[id].name.split(" ")[-1]
	for post in data.replacements:
		for c in data.replacements[post].candidates:
			if c.id == id:
				return c.name.split(" ")[-1]
	return Losses.merc(data, id).get("name", "").split(" ")[-1]


# ---- The page ----

static func _last_day(d: Dictionary) -> int:
	return -1000 if d.pages.is_empty() else d.pages[-1].day


static func _use(d: Dictionary, id: String, n: int) -> void:
	if not d.used.has(id):
		d.used[id] = []
	d.used[id].append(n)


# The day is over: what goes in the book is the heaviest of what happened, a look-back that has come due, or a quiet day's thought.
static func _close(game) -> void:
	var d: Dictionary = game.diary
	var best: Dictionary = d.best
	d.best = {}
	var late: Array = []
	var chosen := {}
	for due in d.due:
		if due.day > d.day:
			late.append(due)
			continue
		var entry: Dictionary = game.data.diary_ids[due.id]
		var n: int = _line(game, entry, due.slots) if entry.get("needs", []).all(func(x): return holds(game, x, {}, "")) else -1
		if n >= 0 and chosen.is_empty() and (not entry.has("thread") or not holds(game, "mourning", {}, "")) and entry.weight >= best.get("w", 0) and best.get("flash", 0) == 0:
			chosen = {"ids": [due.id], "line": n, "text": _filled(game, _words(entry.lines[n]), due.slots), "w": entry.weight, "slots": due.slots}
		elif entry.has("thread") or d.day - due.day < cfg(game).due_days:       # not tonight: it can wait a little, and a story waits until it's told
			late.append(due)
	d.due = late
	if not chosen.is_empty():
		best = chosen
	if best.is_empty():
		best = _quiet(game)
	var added: String = d.ask.get("text", "") if d.ask.get("day", -1) == d.day else ""
	if best.is_empty() and added == "":
		return
	var text: String = best.get("text", "")
	if best.is_empty():
		text = added
	else:
		_use(d, best.ids[0], best.line)
		_look_back(game, best.ids[0], best.slots, d.day)
		if added != "":
			text += "\n\n" + added
		else:
			var tail := _tail(game)
			text += tail if tail != "" else _aside(game, best)
	var page := {"day": d.day, "port": d.port, "to": d.to, "id": best.ids[0] if not best.is_empty() else d.ask.id, "text": text}
	d.pages.append(page)
	if not d.ask.is_empty() and (d.ask.day < d.day or added != ""):      # left alone until the next page: never written
		d.ask = {}


# Look-backs that follow from an entry: each on a day of its own.
static func _look_back(game, id: String, slots: Dictionary, from: int) -> void:
	for entry in game.data.diary_after.get(id, []):
		if entry.has("once") and (game.diary.used.has(entry.id) or game.diary.due.any(func(x): return x.id == entry.id)):
			continue
		var span: int = entry.days[1] - entry.days[0] + 1
		game.diary.due.append({"id": entry.id, "day": from + entry.days[0] + _pick(game, "due:" + entry.id) % span, "slots": slots.duplicate()})


# After the day's news, sometimes, whatever else was on the Captain's mind. Never after something grave.
static func _aside(game, best: Dictionary) -> String:
	var d: Dictionary = game.diary
	var entry: Dictionary = game.data.diary_ids[best.ids[0]]
	var grave: bool = best.get("flash", 0) == 1 or best.ids[0] in cfg(game).grave or holds(game, "mourning", {}, "")
	if best.has("sight") and not grave and best.w <= 4:
		_use(d, best.sight.id, best.sight.line)
		return "\n\n" + best.sight.text
	if best.w > 3 or grave or "quiet" in entry.get("on", []) or entry.has("after") or _pick(game, "aside") % 100 >= cfg(game).aside_percent:
		return ""
	for due in d.due:                         # the next piece of a small story, if one has come due
		var next: Dictionary = game.data.diary_ids[due.id]
		if next.has("thread") and due.day <= d.day and _fits(game, next, {}, ""):
			var n: int = _line(game, next, {})
			if n >= 0:
				d.due.erase(due)
				_use(d, next.id, n)
				_look_back(game, next.id, {}, d.day)
				return "\n\n" + _filled(game, _words(next.lines[n]), {})
	var got := _draw(game, _open(game, "aside"))
	if got.is_empty():
		return ""
	_use(game.diary, got[0].id, got[1])
	_look_back(game, got[0].id, {}, game.diary.day)
	return "\n\n" + _filled(game, _words(got[0].lines[got[1]]), _about(game))


# The entries of a kind that could be written tonight, each with the line it would use.
static func _open(game, kind: String) -> Array:
	var open: Array = []
	var about := _about(game)
	for entry in game.data.diary_on.get(kind, []):
		if _fits(game, entry, {"kind": kind}, ""):
			var n: int = _line(game, entry, about)
			if n >= 0:
				open.append([entry, n])
	return open


# One of them, the weightier the likelier.
static func _draw(game, open: Array) -> Array:
	var total := 0
	for o in open:
		total += o[0].weight
	if total == 0:
		return []
	var at: int = _pick(game, "which") % total
	for o in open:
		at -= o[0].weight
		if at < 0:
			return o
	return open[0]


static func _quiet(game) -> Dictionary:
	var d: Dictionary = game.diary
	var open := _open(game, "quiet")
	if holds(game, "mourning", {}, ""):         # nobody writes about cheese the day after a funeral
		open = open.filter(func(o): return o[0].weight >= 4 or "mourning" in o[0].get("needs", []))
	var heavy: Array = open.filter(func(o): return o[0].weight >= 4)
	if heavy.is_empty() and (d.day - _last_day(d) < cfg(game).quiet_after or _pick(game, "quiet") % 100 >= cfg(game).quiet_percent):
		return {}
	var stories: Array = open.filter(func(o): return o[0].has("thread"))
	if not stories.is_empty() and _pick(game, "story") % 100 < cfg(game).story_percent:
		open = stories
	var got: Array = heavy[0] if not heavy.is_empty() else _draw(game, open)
	if got.is_empty():
		return {}
	var about := _about(game)
	return {"ids": [got[0].id], "line": got[1], "text": _filled(game, _words(got[0].lines[got[1]]), about), "w": got[0].weight, "slots": about}


# A closing line in the manner the player has mostly chosen.
static func _tail(game) -> String:
	var d: Dictionary = game.diary
	var tones: Array = d.tones.keys()
	tones.sort_custom(func(a, b): return d.tones[a] > d.tones[b])
	if d.tones[tones[0]] - d.tones[tones[1]] < 2 or d.last_tail > 0 and d.day - d.last_tail < cfg(game).tail_days:
		return ""
	for entry in game.data.diary_on.get("tail", []):
		if entry.tone == tones[0]:
			var n: int = _line(game, entry, {})
			if n >= 0:
				_use(d, entry.id, n)
				d.last_tail = d.day
				return "\n\n" + _filled(game, _words(entry.lines[n]), {})
	return ""


# ---- The open page ----

# The question on the open page and its three answers, or {}.
static func asking(game) -> Dictionary:
	var a: Dictionary = game.diary.get("ask", {})
	if a.is_empty() or a.has("text") or not game.ending.is_empty():
		return {}
	var entry: Dictionary = game.data.diary_ids[a.id]
	return {"ask": _filled(game, entry.ask, a.slots), "lines": entry.lines.map(func(l): return {"tone": l.tone, "text": _filled(game, l.text, a.slots)})}


static func choose(game, n: Variant) -> String:
	var open := asking(game)
	if open.is_empty() or not n is int or n < 0 or n >= open.lines.size():
		return "there's nothing to finish in the diary"
	var d: Dictionary = game.diary
	d.tones[open.lines[n].tone] += 1
	_use(d, d.ask.id, n)
	if d.ask.day == d.day:           # today's page isn't written yet: it goes in with it
		d.ask["text"] = open.lines[n].text
		return ""
	var on: Array = d.pages.filter(func(page): return page.day == d.ask.day)
	if on.is_empty():                # that day had nothing else to say: the words are its page
		d.pages.append({"day": d.ask.day, "port": d.ask.get("port", d.port), "to": d.ask.get("to", ""), "id": d.ask.id, "text": open.lines[n].text})
	else:
		on[0].text += "\n\n" + open.lines[n].text
	d.ask = {}
	return ""


# Today's page as far as it has got, once the Captain has finished it: shown at once, and put in the book when the day ends.
static func today(game) -> Dictionary:
	var d: Dictionary = game.diary
	if not d.ask.has("text"):
		return {}
	var text: String = d.best.text + "\n\n" if d.best.get("flash", 0) == 1 else ""      # only what is sure to stay
	return {"day": d.day, "port": d.port, "to": d.to, "text": text + d.ask.text}


# Is the diary in a save whole? Anything odd is refused, like the rest of the save.
static func good(d: Variant, data) -> bool:
	if not (d is Dictionary and d.has_all(["pages", "used", "best", "ask", "due", "tones", "last_tail", "day", "way", "port", "to", "been", "record"])):
		return false
	return d.pages is Array and d.pages.all(func(p): return p is Dictionary and p.has_all(["day", "port", "to", "id", "text"]) and p.text is String and p.day is int and data.ports.has(p.port) and (p.to == "" or data.ports.has(p.to))) and data.ports.has(d.port) and d.to is String \
		and d.used is Dictionary and d.used.values().all(func(v): return v is Array) and d.been is Array and d.best is Dictionary and (d.best.is_empty() or d.best.has_all(["ids", "line", "text", "w", "slots"]) and data.diary_ids.has(d.best.ids[0])) \
		and d.ask is Dictionary and (d.ask.is_empty() or d.ask.has_all(["id", "day", "slots"]) and data.diary_ids.has(d.ask.id)) \
		and d.due is Array and d.due.all(func(x): return x is Dictionary and x.has_all(["id", "day", "slots"]) and data.diary_ids.has(x.id)) \
		and d.tones is Dictionary and ["warm", "hard", "wry"].all(func(t): return d.tones.get(t) is int) and ["last_tail", "day", "way", "record"].all(func(k): return d[k] is int)
