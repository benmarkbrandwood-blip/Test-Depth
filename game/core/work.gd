# Part 2's work around the mystery (docs/plan-g65-part-two-longer.md): putting a place right after it has been hurt, and the eleven orders.
# A strand is a list of stages, and a stage is a few steps, each at its own place, done in any order. All of them done opens the next stage.
# A step is played as a choice (days, money, goods, silent running, listening or a fight), a talk with a hole in it, or a lock.
# State: matters.after.work {strand: id or "", stage, done: [steps of this stage], play: {step: {asked, out} or {tries, hint}}, picked: {step key: choice}}.
# Nothing is timed and nothing is lost. A game begun before this existed has no such key, and has no work waiting.
extends RefCounted

const Money = preload("money.gd")
const Rng = preload("rng.gd")

const SIGNS := 6
const LONG := 4


static func state(game) -> Dictionary:
	return game.matters.after.get("work", {})


static func on(game) -> bool:
	return state(game).get("strand", "") != ""


static func strand(game) -> Dictionary:
	return game.data.work.strands[state(game).strand]


static func stage(game) -> Array:
	return strand(game).stages[state(game).stage] if on(game) else []


static func begin(game, id: String) -> void:
	game.matters.after["work"] = {"strand": id, "stage": 0, "done": [], "play": {}, "picked": state(game).get("picked", {})}
	game.events.append({"kind": "after_work_opens", "strand": id})


# The steps still to do: numbers in this stage.
static func left(game) -> Array:
	return range(stage(game).size()).filter(func(n): return not n in state(game).done)


# The step that waits at this place, or -1.
static func here(game) -> int:
	for n in left(game):
		if stage(game)[n].port == game.port:
			return n
	return -1


static func places(game) -> Array:
	return left(game).map(func(n): return {"port": stage(game)[n].port, "title": stage(game)[n].title})


# How far along the strand is, in steps: [done, all].
static func count(game) -> Array:
	var all := 0
	var done: int = state(game).done.size()
	for i in strand(game).stages.size():
		all += strand(game).stages[i].size()
		if i < state(game).stage:
			done += strand(game).stages[i].size()
	return [done, all]


static func play(game, n: int) -> Dictionary:
	return state(game).play.get(str(n), {})


static func _keep(game, n: int, p: Dictionary) -> void:
	state(game).play[str(n)] = p


# ---- What can be done ----

static func may(game, c: Dictionary) -> bool:
	if c.has("good") and game.cargo.get(c.good, 0) < c.crates:
		return false
	return c.get("cash", 0) <= 0 or game.cash >= c.cash


static func moves(game) -> Array:
	var n: int = here(game)
	if n < 0:
		return []
	var s: Dictionary = stage(game)[n]
	var p: Dictionary = play(game, n)
	var out: Array = []
	for i in s.get("choices", []).size():
		if may(game, s.choices[i]):
			out.append({"type": "after_work", "choice": i})
	if s.has("talk"):
		for i in s.talk.asks.size():
			if not i in p.get("asked", []):
				out.append({"type": "after_ask", "ask": i})
		if p.get("asked", []).size() >= mini(4, s.talk.asks.size()):
			for i in p.asked:
				if not i in p.out:
					out.append({"type": "after_doubt", "ask": i})
	if s.has("lock"):
		if p.get("hint", 0) == 0:
			out.append({"type": "after_hint"})
		out.append({"type": "after_try", "code": likely(game, n)[0]})       # any four can be tried; this one could still be right
	return out


# Returns "" when done, or why not.
static func apply(game, action: Dictionary) -> String:
	var n: int = here(game)
	if n < 0:
		return "there's nothing like that to do here"
	if action.type == "after_try":
		if not stage(game)[n].has("lock") or not fair(action.get("code")):
			return "the lock wants four different lamps"
		_try(game, n, action.code)
		return ""
	if not moves(game).has(action):
		return "there's nothing like that to do here"
	match action.type:
		"after_work":
			_choose(game, n, action.choice)
		"after_ask":
			var p: Dictionary = play(game, n)
			if p.is_empty():
				p = {"asked": [], "out": []}
			p.asked.append(action.ask)
			_keep(game, n, p)
			game.events.append(_said(game, n, "after_asked", {"ask": action.ask}))
		"after_doubt":
			if action.ask == stage(game)[n].talk.wrong:
				game.events.append(_said(game, n, "after_owned", {}))
				_done(game, n, {})
			else:
				play(game, n).out.append(action.ask)
				game.events.append(_said(game, n, "after_denied", {}))
				_spend(game, 1)
		"after_hint":
			var p: Dictionary = play(game, n)
			if p.is_empty():
				p = {"tries": [], "hint": 0}
			p.hint = 1
			_keep(game, n, p)
			game.events.append(_said(game, n, "after_hinted", {"lamp": code(game, n)[0]}))
	return ""


# An event that says which step it is about, for the words.
static func _said(game, n: int, kind: String, more: Dictionary) -> Dictionary:
	var e := {"kind": kind, "strand": state(game).strand, "stage": state(game).stage, "step": n}
	e.merge(more)
	return e


# ---- A choice ----

static func _choose(game, n: int, i: int) -> void:
	var c: Dictionary = stage(game)[n].choices[i]
	if c.has("start"):
		state(game)["trying"] = [n, i]
	match c.get("start", ""):
		"under":
			load("res://core/dive.gd").start(game)
			game.events.pop_back()       # it isn't a hunter
			game.dive["after"] = 1
			game.dive.erase("turns")
			game.events.append(_said(game, n, "after_work_under", {}))
			return
		"shadow":
			load("res://core/hunt.gd").shadow(game)
			game.hunt["after"] = 1
			game.events.append(_said(game, n, "after_work_shadow", {}))
			return
		"fight":
			var Bar = load("res://core/bar.gd")
			Bar.muster(game)
			load("res://core/fight.gd").start(game, c.get("map", "bar"), Bar.party(game), c.foes, "after")
			return
	if c.has("good"):
		load("res://core/market.gd").remove(game, c.good, c.crates)
	_chosen(game, n, i)


static func trying(game) -> bool:
	return state(game).has("trying")


# How a dive, a fight or a night's listening came out.
static func tried(game, ok: bool) -> void:
	var t: Array = state(game).trying
	state(game).erase("trying")
	if ok:
		_chosen(game, t[0], t[1])
		return
	game.events.append(_said(game, t[0], "after_work_failed", {"choice": t[1]}))
	if stage(game)[t[0]].choices[t[1]].start != "fight":
		Money.pay(game, game.data.work.fine)


static func _chosen(game, n: int, i: int) -> void:
	var c: Dictionary = stage(game)[n].choices[i]
	game.events.append(_said(game, n, "after_work_done", {"choice": i}))
	if c.has("key"):
		state(game).picked[c.key] = 1
	_done(game, n, c)


# ---- The lock ----

static func fair(c: Variant) -> bool:
	return c is Array and c.size() == LONG and c.all(func(x): return x is int and x >= 0 and x < SIGNS and c.count(x) == 1)


static func code(game, n: int) -> Array:
	return _shuffled(game, "%s:%d:%d" % [state(game).strand, state(game).stage, n]).slice(0, LONG)


static func _shuffled(game, salt: String) -> Array:
	var out: Array = range(SIGNS)
	for i in range(SIGNS - 1, 0, -1):
		var j: int = Rng._fnv1a("%d:lock:%s:%d" % [game.game_seed, salt, i]) % (i + 1)
		var x: int = out[i]
		out[i] = out[j]
		out[j] = x
	return out


# [lamps right and in their place, lamps right but in the wrong place]
static func marks(truth: Array, guess: Array) -> Array:
	var right: int = range(LONG).filter(func(i): return truth[i] == guess[i]).size()
	return [right, guess.filter(func(x): return x in truth).size() - right]


# Every answer that everything said so far allows.
static func likely(game, n: int) -> Array:
	var p: Dictionary = play(game, n)
	var truth: Array = code(game, n)
	var out: Array = []
	for a in SIGNS:
		for b in SIGNS:
			for c in SIGNS:
				for d in SIGNS:
					var g: Array = [a, b, c, d]
					if fair(g) and (p.get("hint", 0) == 0 or a == truth[0]) and p.get("tries", []).all(func(t): return marks(g, t) == marks(truth, t)):
						out.append(g)
	return out


static func _try(game, n: int, guess: Array) -> void:
	var p: Dictionary = play(game, n)
	if p.is_empty():
		p = {"tries": [], "hint": 0}
	p.tries.append(guess.duplicate())
	_keep(game, n, p)
	var m: Array = marks(code(game, n), guess)
	if m[0] == LONG:
		game.events.append(_said(game, n, "after_opened", {}))
		_done(game, n, {})
		return
	game.events.append(_said(game, n, "after_tried", {"right": m[0], "near": m[1]}))
	if p.tries.size() % 5 == 0:
		game.events.append(_said(game, n, "after_lock_rests", {}))
		_spend(game, 1)


# ---- Done ----

static func _spend(game, days: int) -> void:
	if days > 0:
		Money.pay(game, days * Money.wage(game))
		game.lay_up(days)


static func _done(game, n: int, c: Dictionary) -> void:
	var s: Dictionary = stage(game)[n]
	var pay: int = s.get("pay", strand(game).get("pay", game.data.work.pay))
	if pay > 0:
		game.cash += pay
		game.events.append({"kind": "after_work_paid", "amount": pay})
	if c.get("cash", 0) > 0:
		Money.pay(game, c.cash)
	else:
		game.cash -= c.get("cash", 0)
	if c.get("morale", 0) != 0:
		game.change_morale(c.morale)
	if c.has("standing"):
		game.change_standing(c.standing)
	_spend(game, c.get("days", 0))
	var w: Dictionary = state(game)
	w.done.append(n)
	game.matters.after["day"] = game.day()          # the last day anything moved: only comms.gd reads it
	w.play.erase(str(n))
	if w.done.size() < stage(game).size():
		return
	w.stage += 1
	w.done = []
	w.play = {}
	if w.stage < strand(game).stages.size():
		if strand(game).has("turns") and strand(game).turns[w.stage] != "":
			game.events.append({"kind": "after_work_turns", "strand": w.strand, "stage": w.stage})
		return
	var id: String = w.strand
	w.strand = ""
	w.stage = 0
	load("res://core/after.gd").worked(game, id)


# ---- Saves ----

static func good(w: Variant, data) -> bool:
	if not (w is Dictionary and w.get("strand") is String and w.get("stage") is int and w.get("done") is Array and w.get("play") is Dictionary and w.get("picked") is Dictionary):
		return false
	if w.strand == "":
		return w.stage == 0 and w.done.is_empty() and w.play.is_empty()
	if not data.work.strands.has(w.strand) or w.stage < 0 or w.stage >= data.work.strands[w.strand].stages.size():
		return false
	var steps: Array = data.work.strands[w.strand].stages[w.stage]
	var real := func(n): return n is int and n >= 0 and n < steps.size()
	if not w.done.all(real) or not w.picked.values().all(func(v): return v is int):
		return false
	if w.has("trying") and not (w.trying is Array and w.trying.size() == 2 and real.call(w.trying[0]) and w.trying[1] is int and w.trying[1] >= 0 and w.trying[1] < steps[w.trying[0]].get("choices", []).size()):
		return false
	return w.play.keys().all(func(k):
		var p: Variant = w.play[k]
		if not (String(k).is_valid_int() and real.call(int(k)) and p is Dictionary):
			return false
		if steps[int(k)].has("talk"):
			return ["asked", "out"].all(func(f): return p.get(f) is Array and p[f].all(func(i): return i is int and i >= 0 and i < steps[int(k)].talk.asks.size()))
		return steps[int(k)].has("lock") and p.get("hint") in [0, 1] and p.get("tries") is Array and p.tries.all(fair))
