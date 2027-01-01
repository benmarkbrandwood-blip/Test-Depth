# The hacking game (docs/plan-g89-the-moons-own-work.md): the ship goes into somebody else's computer, and the Captain guides it.
# A map of rooms joined by lines. Each turn is one thing: go to the next room, listen, copy what's there, or leave a false trail; then
# the watchman takes a step on its round. The record is in a locked room, and the word for the lock is somewhere else on the map.
# Out again by the way in, with what was wanted. Every map that's offered can be done: it has been solved first (`way`).
# Kept flat in game.deciding, as the deck is (a save holds whole numbers only).
extends RefCounted

const Jobs = preload("jobs.gd")
const Money = preload("money.gd")
const Rng = preload("rng.gd")
const Losses = preload("losses.gd")
const Moons = preload("moons.gd")


static func cfg(game) -> Dictionary:
	return game.data.hack


static func active(game) -> bool:
	return game.deciding.has("hack")


static func entry(game) -> Dictionary:
	if not active(game):
		return {}
	if not game.deciding.has("moon"):
		return game.data.jobs[game.job.id].hack
	var a: Dictionary = game.data.moons.archives[game.port]
	return a if not a.has("doors") else a.merged(a.doors[mini(game.moons.get("doors", 0), a.doors.size() - 1)], true)


# What is where: the shape of the map, and which room holds what. {rooms, lines, round, way_in, record, word, more}
static func plan(game) -> Dictionary:
	return laid(game, entry(game).size, game.deciding.hack)


static func laid(game, size: String, n: int) -> Dictionary:
	var shapes: Array = cfg(game).sizes[size].shapes
	var out: Dictionary = shapes[n % shapes.size()].duplicate()
	var free: Array = range(1, out.rooms.size()).filter(func(r): return not r in out.near)      # nothing is right beside the way in
	var roll: int = n / shapes.size()
	for what in ["record", "word", "more"]:
		out[what] = free[roll % free.size()]
		roll /= free.size()
		free.erase(out[what])
	out["way_in"] = 0
	return out


static func next_to(map: Dictionary, room: int) -> Array:
	var out: Array = []
	for l in map.lines:
		if room in l:
			out.append(l[1] if l[0] == room else l[0])
	return out


static func watchman(map: Dictionary, step: int) -> int:
	return map.round[step % map.round.size()]


# The quickest way to fetch the record and carry it out without ever meeting the watchman, as the moves to make, or [] if there is
# none. False trails are left out: they are there to help, and are never needed.
static func way(map: Dictionary, from := {}) -> Array:
	var all: int = map.round.size()
	var d: Dictionary = {"at": 0, "beat": 0, "word": 0, "got": 0, "held": 0}.merged(from, true)
	var seen := {}
	var edge: Array = [[d.at, d.beat % all, d.word, d.got, d.held, []]]
	for turn in 60:
		var next: Array = []
		for s in edge:
			if s[0] == 0 and s[3] == 1:
				return s[5] + [{"type": "hack", "do": "leave"}]
			var ways: Array = [[s[0], s[2], s[3], {"type": "hack", "do": "listen"}]]
			if s[0] == map.word and s[2] == 0:
				ways.append([s[0], 1, s[3], {"type": "hack", "do": "copy"}])
			if s[0] == map.record and s[3] == 0:
				ways.append([s[0], s[2], 1, {"type": "hack", "do": "copy"}])
			for to in next_to(map, s[0]):
				if to != map.record or s[2] == 1:
					ways.append([to, s[2], s[3], {"type": "hack", "do": "go", "room": to}])
			var then: int = s[1] if s[4] > 0 else (s[1] + 1) % all
			for w in ways:
				if w[0] == watchman(map, s[1]) or w[0] == watchman(map, then):
					continue
				var at: Array = [w[0], then, w[1], w[2], maxi(0, s[4] - 1)]
				if not seen.has(at):
					seen[at] = 1
					next.append(at + [s[5] + [w[3]]])
		if next.is_empty():
			break
		edge = next
	return []


# A map that can be done, and isn't too easy: chosen by the game, the job and the day, so another try is another map.
static func pick(game, size: String, key: String) -> Dictionary:
	var c: Dictionary = cfg(game).sizes[size]
	for n in 400:
		var roll: int = Rng._fnv1a("%d:hack:%s:%d:%d" % [game.game_seed, key, game.day(), n])
		var which: int = roll % 100000
		var step: int = (roll / 100000) % 12
		var turns: int = way(laid(game, size, which), {"beat": step}).size()
		if turns >= c.least and turns <= c.most:
			return {"hack": which, "beat": step}
	return {"hack": 0, "beat": 0}


static func begin(game, job: Dictionary, late: int) -> void:
	_lay(game, job.hack.size, job.id, late)
	game.events.append({"kind": "decision", "job": job.id})


static func _lay(game, size: String, key: String, late: int) -> void:
	game.deciding = {"late": late, "at": 0, "turn": 0, "known": 0, "held": 0, "word": 0, "got": 0, "more": 0, "trails": cfg(game).trails}
	game.deciding.merge(pick(game, size, key))


# ---- The archives that a Moon wants read (moons.json "archives"): nobody's job, and nobody pays ----

# The places still to be read, for the trial in hand.
static func unread(game) -> Array:
	var all: Dictionary = game.data.moons.archives
	if "records_read" in Moons.wants(game):      # the one with three doors, for Warden
		return all.keys().filter(func(p): return all[p].has("doors"))
	return all.keys().filter(func(p): return not all[p].has("doors") and not p in game.moons.get("read", [])) if "archive_read" in Moons.wants(game) else []


# After a break-in that went wrong, the day on which it can be tried again there, or 0.
static func shut_until(game, port: String) -> int:
	var day: int = game.moons.get("shut", {}).get(port, 0)
	return day if day > game.day() else 0


static func can_break_in(game) -> bool:
	return game.port in unread(game) and shut_until(game, game.port) == 0 and Moons._docked(game) and game.deciding.is_empty() and game.expedition.is_empty()


static func break_in(game) -> String:
	if not can_break_in(game):
		return "there's nothing to break into here"
	var a: Dictionary = game.data.moons.archives[game.port]
	_lay(game, a.size, "archive:%s:%d" % [game.port, game.moons.get("doors", 0)] if a.has("doors") else "archive:" + game.port, 0)
	game.deciding["moon"] = 1
	if a.has("doors"):
		game.deciding.more = 1      # nothing else here is worth having
	game.events.append({"kind": "archive_open"})
	return ""


static func _archive_end(game, won: bool, how: String) -> void:
	var more: bool = won and game.deciding.more == 1
	var doors: bool = game.data.moons.archives[game.port].has("doors")
	game.deciding = {}
	if won and doors:
		game.moons["doors"] = game.moons.get("doors", 0) + 1
		game.events.append({"kind": "records_read", "n": game.moons.doors - 1, "at": game.port})
	elif won:
		game.moons["read"] = game.moons.get("read", []) + [game.port]
		if more:
			game.cash += cfg(game).archive_extra
		game.events.append({"kind": "archive_read", "n": mini(Moons.progress(game, Moons.active(game)), 1), "more": more})
	else:
		var shut: Dictionary = game.moons.get("shut", {})
		var days: int = cfg(game).records_shut if doors else cfg(game).archive_shut
		shut[game.port] = game.day() + days
		game.moons["shut"] = shut
		game.events.append({"kind": "archive_lost", "how": how, "days": days})


static func moves(game) -> Array:
	var d: Dictionary = game.deciding
	var map := plan(game)
	var out: Array = [{"type": "hack", "do": "listen"}]
	for to in next_to(map, d.at):
		if to != map.record or d.word == 1:
			out.append({"type": "hack", "do": "go", "room": to})
	if can_copy(d, map):
		out.append({"type": "hack", "do": "copy"})
	if d.trails > 0 and d.at != 0 and d.held == 0:
		out.append({"type": "hack", "do": "trail"})
	if d.at == 0:
		out.append({"type": "hack", "do": "leave"})
	if d.turn == 0:
		out.append({"type": "hack", "do": "alone"})
	return out


static func can_copy(d: Dictionary, map: Dictionary) -> bool:
	return d.at == map.word and d.word == 0 or d.at == map.record and d.got == 0 or d.at == map.more and d.more == 0


# In a hundred, how likely the ship is to manage it by itself.
static func chance(game) -> int:
	var c: Dictionary = cfg(game)
	return mini(95, c.sizes[entry(game).size].alone + (c.alone_core if "decryption" in game.pods else 0) + (c.alone_post if not game.chapter.is_empty() and Losses.holder(game, c.post) != "" else 0))


static func act(game, what: Variant, room: Variant = -1) -> String:
	if not active(game):
		return "the ship isn't in anybody's computer"
	var move := {"type": "hack", "do": what}
	if what is String and what == "go":
		move["room"] = room
	if not moves(game).has(move):
		return "the ship can't do that now"
	var d: Dictionary = game.deciding
	var map := plan(game)
	match what:
		"leave":
			_end(game, d.got == 1, "left")
			return ""
		"alone":
			_end(game, game.rng.between("dice", 1, 100) <= chance(game), "alone")
			return ""
		"go":
			d.at = room
		"copy":
			var found: String = "word" if d.at == map.word else ("record" if d.at == map.record else "more")
			d["got" if found == "record" else found] = 1
			game.events.append({"kind": "hack_found", "what": found})
			if found == "word" and entry(game).has("answer"):
				game.events[-1]["door"] = game.moons.get("doors", 0)
				game.events[-1]["at"] = game.port
		"trail":
			d.trails -= 1
			d.held = cfg(game).held
			game.events.append({"kind": "hack_trail"})
		"listen":
			d.known = cfg(game).known + 1
			game.events.append({"kind": "hack_heard"})
	d.turn += 1
	if d.at != 0 and d.at == watchman(map, d.beat):
		_end(game, false, "caught")
		return ""
	if d.held > 0:
		d.held -= 1
	else:
		d.beat = (d.beat + 1) % map.round.size()
	if d.at != 0 and d.at == watchman(map, d.beat):
		_end(game, false, "caught")
		return ""
	d.known = maxi(0, d.known - 1)
	return ""


# Where the watchman is and where it goes next, while that is known: [now, next, next but one], or [].
static func heard(game) -> Array:
	var d: Dictionary = game.deciding
	if d.known <= 0:
		return []
	var map := plan(game)
	var out: Array = []
	for i in cfg(game).known:
		out.append(watchman(map, d.beat + maxi(0, i - d.held)))
	return out


static func _end(game, won: bool, how: String) -> void:
	if game.deciding.has("moon"):
		_archive_end(game, won, how)
		return
	var job: Dictionary = game.data.jobs[game.job.id]
	var late: int = game.deciding.late
	var more: bool = won and game.deciding.more == 1
	if won:
		Jobs._pay(game, Jobs.scaled(job.pay, game.job.scale) * (100 + (cfg(game).more_percent if more else 0)) / 100, late)
		game.change_standing(job.hack.standing, true)
	else:
		Money.pay(game, job.hack.fail_cost)
		game.change_standing(job.hack.standing_fail, true)
	if won and job.hack.has("turning"):      # a line in it that made no sense: remembered when Mirror's orders name the same calendar
		game.matters["turning"] = 1
	game.events.append({"kind": "hack_end", "won": won, "how": how, "more": more, "job": job.id})
	game.job = {}
	game.deciding = {}


# A saved break-in that makes sense.
static func good(d: Dictionary, data, size: String) -> bool:
	return ["hack", "beat", "at", "turn", "known", "held", "word", "got", "more", "trails"].all(func(k): return d.get(k) is int and d[k] >= 0) \
		and d.at < data.hack.sizes[size].shapes[d.hack % data.hack.sizes[size].shapes.size()].rooms.size()


static func room_name(game, room: int) -> String:
	return cfg(game).rooms[entry(game).place][room]
