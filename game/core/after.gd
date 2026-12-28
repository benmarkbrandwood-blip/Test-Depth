# Part 2, the new world (docs/plan-g64-part-two.md): begun only when the player says yes after the wave.
# Everything it keeps is in game.matters.after. Nothing here is timed and no clue can be lost, and a game that hasn't
# carried on is never touched by any of it.
#   day, case (mystery.gd), terms ("", "command" or "self"), hands {payer, squeezer: id or ""}, struck {payer, squeezer: [ids]},
#   fin (how many steps of the end are done), weapon, friend (what was chosen there), favours {moon: day}, over (day),
#   work: what is being put right just now, or the eleven orders (work.gd); a save from before 0.1.6 has none
#   list: one for each incident opened so far {know: {fact: day}, kind, crossed: [lines], ruled: [ids], named, settled, solved, tell}
# A scene is the same thing everywhere: words, and choices that cost days, money or a risk (data/after.json).
extends RefCounted

const Mystery = preload("mystery.gd")
const Money = preload("money.gd")
const Chord = preload("chord.gd")
const Rng = preload("rng.gd")
const Work = preload("work.gd")

const FORMAT := 2
const YARD := {1: "yard", 3: "shift"}       # what there is to do at Nowhere, after that many steps of the end
const WORK := ["after_work", "after_ask", "after_doubt", "after_hint", "after_try"]


static func on(game) -> bool:
	return game.matters.has("after")


static func state(game) -> Dictionary:
	return game.matters.get("after", {})


static func cfg(game) -> Dictionary:
	return game.data.after


# The wave has gone out and the player hasn't yet said yes.
static func can_ask(game) -> bool:
	return Chord.freed(game) and not on(game) and game.ending.is_empty()


# Yes. It takes no time, and can be said even while the ship is kept at the seventh world.
static func begin(game) -> void:
	game.matters["after"] = {"format": FORMAT, "day": game.day(), "terms": "", "hands": {"payer": "", "squeezer": ""}, "struck": {"payer": [], "squeezer": []},
		"fin": 0, "weapon": "", "friend": "", "favours": {}, "over": 0, "list": [_fresh()], "case": Mystery.make(cfg(game).people.keys(), cfg(game).friends.keys(), game.game_seed, game.passenger.get("id", ""))}
	if not game.moons.has("peace"):
		game.moons["peace"] = game.day()
		game.events.append({"kind": "war_over"})
	for system in game.states.keys():
		var entry: Dictionary = game.states[system]
		if entry.id != "" and game.data.states[entry.id].get("war", false):
			game.states[system] = {"id": "", "until": game.day() + game.data.states[entry.id].cooldown}
	game.pursuit = 0
	if game.moons.get("back", 0) > 0:         # Haldmark's blockade goes home with the rest
		game.moons["back"] = -1
		game.events.append({"kind": "blockade_lifted"})
	game.cash += int(cfg(game).advance)
	game.events.append({"kind": "after_begun"})


static func _fresh() -> Dictionary:
	return {"know": {}, "kind": 0, "crossed": [], "ruled": [], "named": "", "settled": -1, "solved": 0}


# ---- The incident in hand ----

static func at(game) -> int:
	return state(game).list.size() - 1


static func now(game) -> Dictionary:
	return state(game).list[-1]


static func incident(game) -> Dictionary:
	return cfg(game).incidents[at(game)]


# Whoever is behind it. Only for judging a name that the player gives, and for what the clues say: never for a screen.
static func _culprit(game) -> String:
	return state(game).case.order[at(game)]


static func solved_count(game) -> int:
	return state(game).list.filter(func(i): return i.solved > 0).size()


static func all_solved(game) -> bool:
	return on(game) and solved_count(game) == cfg(game).incidents.size()


static func over(game) -> bool:
	return on(game) and state(game).over > 0


static func knows(game, fact: String) -> bool:
	return now(game).know.has(fact)


# What the clues have said so far: {fact: 0 or 1}.
static func known(game) -> Dictionary:
	var out := {}
	for fact in Mystery.FACTS:
		if knows(game, fact):
			out[fact] = state(game).case.facts[_culprit(game)][fact]
	return out


# Which way the money went, once it is known: "willing", "squeezed" or "".
static func way(game) -> String:
	return state(game).case.roles[_culprit(game)] if knows(game, "bank") else ""


static func _docked(game) -> bool:
	return on(game) and game.ending.is_empty() and game.voyage.is_empty() and game.at == "" and game.dive.is_empty() and game.fight.is_empty() and game.expedition.is_empty()


static func searching(game) -> bool:
	return on(game) and now(game).solved == 0 and now(game).named == ""


# The scenes of this incident that still have something to say. The first must be seen before the rest are known of.
static func scenes_left(game) -> Array:
	if not searching(game):
		return []
	var first: Dictionary = incident(game).scenes[0]
	if not knows(game, first.fact):
		return [first]
	return incident(game).scenes.filter(func(s): return not knows(game, s.fact))


# The scene that waits where the ship is: one of the incident's, or a step of the end. {} if none.
static func scene(game) -> Dictionary:
	if not _docked(game):
		return {}
	if finishing(game):
		var step: Dictionary = cfg(game).finale[state(game).fin]
		return step if step.port == game.port else {}
	for s in scenes_left(game):
		if s.port == game.port:
			return s
	return {}


# Both are known, and there is only the yard left to deal with.
static func finishing(game) -> bool:
	return on(game) and not Work.on(game) and state(game).hands.payer != "" and state(game).hands.squeezer != "" and state(game).fin < cfg(game).finale.size()


static func puzzle(game) -> Array:
	var s := scene(game)
	return Mystery.puzzle(s.puzzle, game.game_seed) if s.has("puzzle") else []


# How many secrets have been kept.
static func mercies(game) -> int:
	return state(game).list.filter(func(i): return i.solved > 0 and state(game).case.roles[i.named] == "squeezed" and i.settled == 0).size()


static func may(game, c: Dictionary) -> bool:
	match c.get("needs", ""):
		"kind":
			if now(game).kind == 0:
				return false
		"dark":
			if game.visit.get("black", 0) != 1:
				return false
		"mercy":
			if mercies(game) == 0:
				return false
	return c.get("cash", 0) <= 0 or game.cash >= c.cash


# The person whose place this is, if they are a suspect who can be faced now.
static func suspect_here(game) -> String:
	if not _docked(game) or not searching(game) or not knows(game, "bank") or now(game).know.size() < cfg(game).need:
		return ""
	for id in state(game).case.facts:
		if cfg(game).people[id].port == game.port and not id in now(game).ruled:
			return id
	return ""


# The supper, where one of four friends has to be named, twice.
static func supper(game) -> bool:
	return _docked(game) and all_solved(game) and not Work.on(game) and game.port == cfg(game).hands.port and state(game).hands.values().has("")


static func favour_here(game) -> String:
	if not _docked(game):
		return ""
	for id in cfg(game).favours.order:
		var f: Dictionary = cfg(game).favours.list[id]
		if not state(game).favours.has(id) and f.port == game.port and (f.good == "" or game.cargo.get(f.good, 0) >= f.crates):
			return id
	return ""


static func moves(game) -> Array:
	var out: Array = []
	if not _docked(game):
		return out
	if state(game).terms == "" and not over(game):
		for i in cfg(game).terms.choices.size():
			out.append({"type": "after_terms", "choice": i})
	var s := scene(game)
	for i in s.get("choices", []).size():
		if may(game, s.choices[i]):
			out.append({"type": "after_do", "choice": i})
	for i in puzzle(game).size():
		if not i in now(game).crossed:
			out.append({"type": "after_line", "line": i})
	if suspect_here(game) != "":
		out.append({"type": "after_name", "who": suspect_here(game)})
	if now(game).named != "" and now(game).settled < 0:
		for i in choices(game).size():
			out.append({"type": "after_settle", "choice": i})
	if supper(game):
		for role in ["payer", "squeezer"]:
			if state(game).hands[role] == "":
				for id in cfg(game).friends:
					if not id in state(game).struck[role] and not id in state(game).hands.values():
						out.append({"type": "after_face", "role": role, "who": id})
	if Work.on(game):
		out.append_array(Work.moves(game))
	if favour_here(game) != "":
		out.append({"type": "after_favour", "moon": favour_here(game)})
	return out


# What anyone can look up, or see for themselves. The screens ask here, and never look at the case itself.
static func register(game) -> Dictionary:
	return state(game).case.facts


static func habits_of(game, friend: String) -> Dictionary:
	return state(game).case.habits[friend]


# What was decided about the n-th, once it's settled.
static func settled_label(game, n: int) -> String:
	var i: Dictionary = state(game).list[n]
	return cfg(game).settle[state(game).case.roles[i.named]][i.settled].label


# What can be done about the one who has been named.
static func choices(game) -> Array:
	return cfg(game).settle[state(game).case.roles[now(game).named]]


static func apply(game, action: Dictionary) -> String:
	if action.type in WORK:
		return Work.apply(game, action) if _docked(game) and Work.on(game) else "there's nothing like that to do here"
	if not moves(game).has(action):
		return "there's nothing like that to do here"
	match action.type:
		"after_terms":
			state(game).terms = ["command", "self"][action.choice]
			game.events.append({"kind": "after_terms", "choice": action.choice})
			_effects(game, cfg(game).terms.choices[action.choice])
		"after_do":
			_do(game, action.choice)
		"after_line":
			var s := scene(game)
			if Mystery.is_right(s.puzzle, puzzle(game)[action.line]):
				game.events.append({"kind": "after_line", "at": at(game), "ok": 1})
				_learn(game, "bank")
			else:
				now(game).crossed.append(action.line)
				game.events.append({"kind": "after_line", "at": at(game), "ok": 0})
				_spend(game, 1)
		"after_name":
			_name(game, action.who)
		"after_settle":
			_settle(game, action.choice)
		"after_face":
			_face(game, action.role, action.who)
		"after_favour":
			var f: Dictionary = cfg(game).favours.list[action.moon]
			if f.good != "":
				load("res://core/market.gd").remove(game, f.good, f.crates)
			state(game).favours[action.moon] = game.day()
			game.change_morale(1)
			game.events.append({"kind": "after_favour", "moon": action.moon})
	return ""


# ---- A choice in a scene ----

static func _do(game, i: int) -> void:
	var c: Dictionary = scene(game).choices[i]
	match c.get("start", ""):
		"buoys":                     # a run past people who listen: dive.gd plays it, and dived() tells how it went
			state(game)["trying"] = i
			load("res://core/dive.gd").start(game)
			game.events.pop_back()   # it isn't a hunter
			game.dive["after"] = 1
			game.dive.erase("turns")
			game.events.append({"kind": "after_under", "fin": 1 if finishing(game) else 0})
			return
		"fight":
			state(game)["trying"] = i
			var Bar = load("res://core/bar.gd")
			Bar.muster(game)
			load("res://core/fight.gd").start(game, "home" if finishing(game) else "bar", Bar.party(game), c.foes, "after")
			return
	_done(game, i)


static func dived(game, ok: bool) -> void:
	if Work.trying(game):
		Work.tried(game, ok)
		return
	_tried(game, ok)


static func fought(game, e: Dictionary) -> void:
	load("res://core/bar.gd").after(game, e)
	if game.ending.is_empty() and Work.trying(game):
		Work.tried(game, e.result == "won")
	elif game.ending.is_empty():
		_tried(game, e.result == "won")


# A risk taken: it came off, or it cost something and can be tried again, or done another way.
static func _tried(game, ok: bool) -> void:
	var i: int = state(game).get("trying", 0)
	state(game).erase("trying")
	if ok:
		_done(game, i)
		return
	var where: Array = _where(game)
	game.events.append({"kind": "after_failed", "at": where[0], "scene": where[1], "choice": i})
	if _scene_at(game.data, where).choices[i].start == "buoys":
		Money.pay(game, 200)


# Where a scene is written down: [incident, its number there], or [-1, the step of the end].
static func _where(game) -> Array:
	if finishing(game):
		return [-1, state(game).fin]
	for n in incident(game).scenes.size():
		if incident(game).scenes[n].port == game.port:
			return [at(game), n]
	return [at(game), 0]


static func _scene_at(data, where: Array) -> Dictionary:
	return data.after.finale[where[1]] if where[0] < 0 else data.after.incidents[where[0]].scenes[where[1]]


static func _done(game, i: int) -> void:
	var where: Array = _where(game)
	var s := _scene_at(game.data, where)
	var c: Dictionary = s.choices[i]
	game.events.append({"kind": "after_said", "at": where[0], "scene": where[1], "choice": i, "who": state(game).hands.payer})
	if c.has("kind"):
		now(game).kind = 1
	if where[0] >= 0:
		_learn(game, s.fact)
	else:
		if c.has("key"):
			state(game)["weapon" if state(game).weapon == "" else "friend"] = c.key
		state(game).fin += 1
	_effects(game, c)
	if where[0] < 0 and state(game).fin in YARD:
		Work.begin(game, YARD[state(game).fin])
	if where[0] < 0 and state(game).fin == cfg(game).finale.size():
		state(game).over = game.day()
		game.cash += cfg(game).nowhere_pay
		game.change_morale(2)
		game.events.append({"kind": "after_over", "amount": cfg(game).nowhere_pay})


# What a choice costs and earns. A negative cost is money received.
static func _effects(game, c: Dictionary) -> void:
	if c.get("cash", 0) > 0:
		Money.pay(game, c.cash)
	else:
		game.cash -= c.get("cash", 0)
	if c.get("morale", 0) != 0:
		game.change_morale(c.morale)
	if c.get("haldmark", 0) != 0:
		game.change_standing({"haldmark": c.haldmark})
	if c.has("all"):
		var up := {}
		for f in game.standing:
			up[f] = c.all
		game.change_standing(up)
	_spend(game, c.get("days", 0))


# Days spent off the ship: the crew are paid for them, as they are for any day in dock.
static func _spend(game, days: int) -> void:
	if days > 0:
		Money.pay(game, days * Money.wage(game))
		game.lay_up(days)


static func _learn(game, fact: String) -> void:
	now(game).know[fact] = game.day()
	game.cash += int(cfg(game).expenses)
	game.events.append({"kind": "after_clue", "at": at(game), "fact": fact, "value": known(game)[fact], "way": way(game) if fact == "bank" else ""})


# ---- Giving a name ----

static func _name(game, who: String) -> void:
	var i := now(game)
	if who != _culprit(game):
		i.ruled.append(who)
		game.change_standing({cfg(game).people[who].faction: cfg(game).wrong.standing})
		game.change_morale(cfg(game).wrong.morale)
		game.events.append({"kind": "after_wrong", "suspect": who})
		return
	var c: Dictionary = state(game).case
	i.named = who
	var habit: String = c.tells[who]
	i["tell"] = {"habit": habit, "value": c.habits[c.payer if c.roles[who] == "willing" else c.squeezer][habit]}
	game.events.append({"kind": "after_right", "suspect": who, "role": c.roles[who], "habit": habit, "value": i.tell.value})


static func _settle(game, choice: int) -> void:
	var i := now(game)
	var role: String = state(game).case.roles[i.named]
	var c: Dictionary = choices(game)[choice]
	i.settled = choice
	i.solved = game.day()
	var hired: bool = state(game).terms == "command"
	var haldmark: int = c.haldmark - (1 if hired and role == "squeezed" and choice == 0 else 0)
	var pay: int = c.cash + cfg(game).pay + (cfg(game).terms.each if hired else 0)
	game.cash += pay
	game.change_morale(c.morale)
	if haldmark != 0:
		game.change_standing({"haldmark": haldmark})
	if c.side != 0:
		game.change_standing({cfg(game).people[i.named].faction: c.side})
	game.change_standing({game.data.ports[incident(game).place].faction: 1 if hired else 2})
	game.events.append({"kind": "after_settled", "role": role, "choice": choice, "amount": pay})
	Work.begin(game, "mend%d" % at(game))


# The work in hand is all done: a place is mended, and the next one's trouble comes to light; or nobody is waiting for the yard's goods.
static func worked(game, strand: String) -> void:
	if strand == "orders":
		game.events.append({"kind": "after_way"})
	if not strand.begins_with("mend"):
		return
	game.events.append({"kind": "after_mended", "at": at(game)})
	if at(game) + 1 < cfg(game).incidents.size():
		state(game).list.append(_fresh())
		game.events.append({"kind": "after_opens", "at": at(game)})


# How many places have been put right.
static func mended_count(game) -> int:
	return solved_count(game) - (1 if Work.on(game) and state(game).work.strand.begins_with("mend") else 0)


# What the guilty have said about each of the two: {habit: value}, only from those already settled.
static func heard(game, role: String) -> Dictionary:
	var out := {}
	for i in state(game).list:
		if i.solved > 0 and (state(game).case.roles[i.named] == "willing") == (role == "payer"):
			out[i.tell.habit] = i.tell.value
	return out


static func _face(game, role: String, who: String) -> void:
	if state(game).case[role] != who:
		state(game).struck[role].append(who)
		game.change_morale(cfg(game).hands.morale)
		game.events.append({"kind": "after_face", "role": role, "who": who, "ok": 0})
		return
	state(game).hands[role] = who
	game.events.append({"kind": "after_face", "role": role, "who": who, "ok": 1})
	if not state(game).hands.values().has(""):
		Work.begin(game, "orders")


# ---- On the lanes ----

# Somebody would rather that the Captain stopped: from the third incident until the end, now and then, a hunter that has been paid for.
# Chosen from the game's number and the day alone, so no dice are moved.
static func hunted(game) -> bool:
	return on(game) and not over(game) and solved_count(game) >= cfg(game).hired.from and Rng._fnv1a("%d:part2:hired:%d" % [game.game_seed, game.day()]) % 100 < cfg(game).hired.percent


# A reason to come in dark: somebody there won't show themselves to a ship they can see.
static func watching(game, to: String) -> bool:
	return on(game) and scenes_left(game).any(func(s): return s.port == to and s.has("dark"))


# The places that have something to say: [{port, title}].
static func places(game) -> Array:
	if not on(game) or over(game):
		return []
	if Work.on(game):
		return Work.places(game)
	if finishing(game):
		var step: Dictionary = cfg(game).finale[state(game).fin]
		return [{"port": step.port, "title": step.title.replace("{payer}", game.data.after.friends[state(game).hands.payer].name)}]
	if all_solved(game):
		return [{"port": cfg(game).hands.port, "title": cfg(game).hands.title}]
	return scenes_left(game).map(func(s): return {"port": s.port, "title": s.title})


# ---- Saves ----

static func good(s: Variant, data) -> bool:
	if not (s is Dictionary and s.get("format") == FORMAT and s.has_all(["day", "case", "terms", "hands", "struck", "fin", "weapon", "friend", "favours", "over", "list"])):
		return false
	var people: Array = data.after.people.keys()
	var friends: Array = data.after.friends.keys()
	if s.has("work") and not Work.good(s.work, data):
		return false
	if not Mystery.good(s.case, people, friends) or not ["day", "fin", "over"].all(func(k): return s[k] is int and s[k] >= 0) or s.fin > data.after.finale.size():
		return false
	if not (s.terms in ["", "command", "self"] and s.weapon in ["", "broken", "command", "charter"] and s.friend in ["", "law", "kitchen"] and s.hands is Dictionary and s.struck is Dictionary and s.favours is Dictionary):
		return false
	if not ["payer", "squeezer"].all(func(r): return (s.hands.get(r) == "" or s.hands.get(r) in friends) and s.struck.get(r) is Array and s.struck[r].all(func(id): return id in friends)):
		return false
	if not s.favours.keys().all(func(id): return id in data.after.favours.order and s.favours[id] is int):
		return false
	if not s.list is Array or s.list.is_empty() or s.list.size() > data.after.incidents.size():
		return false
	return s.list.all(func(i): return i is Dictionary and i.has_all(["know", "kind", "crossed", "ruled", "named", "settled", "solved"]) \
		and i.know is Dictionary and i.know.keys().all(func(k): return k in Mystery.FACTS and i.know[k] is int) \
		and i.kind is int and i.settled is int and i.solved is int and i.settled in [-1, 0, 1] and i.solved >= 0 \
		and i.crossed is Array and i.crossed.all(func(n): return n is int) and i.ruled is Array and i.ruled.all(func(id): return s.case.facts.has(id)) \
		and (i.named is String and (i.named == "" and i.solved == 0 or s.case.roles.has(i.named) and i.get("tell") is Dictionary and i.tell.get("habit") in Mystery.HABITS and i.tell.get("value") in [0, 1])))
