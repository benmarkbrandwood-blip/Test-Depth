# Chapter 5, the Moons (docs/design-draft-endgame.md): the cold place is heard of when the host is gone, Hollow is met at its own
# place and leads the Captain, step by step, to see why it went cold and quiet. Code owns every step; nothing a model says moves it.
extends RefCounted

const Choir = preload("choir.gd")


static func begun(game) -> bool:
	return not game.moons.is_empty()


static func met(game, id: String) -> bool:
	return id in game.moons.get("met", [])


static func settle(game) -> void:
	if not game.moons.is_empty() or not game.passenger.has("done") or not game.ending.is_empty():
		return
	game.moons = {"day": game.day(), "heard": ["hollow"], "met": [], "talk": {}, "back": 0}
	game.events.append({"kind": "moon_heard", "moon": "hollow"})


# The day the blockade came back lasts so long, then goes.
static func blockaded(game) -> bool:
	return game.moons.get("back", 0) > 0 and game.day() < game.moons.back + game.data.moons.blockade_days


static func tick(game) -> void:
	_ring(game)
	var back: int = game.moons.get("back", 0)
	if back > 0 and game.day() >= back + game.data.moons.blockade_days:
		game.moons["back"] = -1
		game.events.append({"kind": "blockade_lifted"})


# Hollow has shown the ship how to wind a transducer: every world it docks at after that starts to ring (docs/plan-g85-the-push.md).
static func has_transducer(game) -> bool:
	return met(game, "hollow")


static func ringing(game) -> Array:
	return game.moons.get("rung", [])


static func _ring(game) -> void:
	if not has_transducer(game) or not _docked(game) or not game.ending.is_empty() or game.port in ringing(game):
		return
	var rung: Array = ringing(game).duplicate()
	rung.append(game.port)
	game.moons["rung"] = rung
	if game.port != game.data.moons.moons.hollow.place:      # that one was ringing already
		game.events.append({"kind": "world_rung", "world": game.port, "n": rung.size()})


# The trial being worked on: the first Moon in order that has not yet been satisfied. Only its evidence counts.
static func active(game) -> String:
	if not met(game, "hollow"):
		return ""
	for id in [game.moons.get("ahead", "")] + game.data.moons.order:      # "ahead": an older save was already part way through this one
		if id != "" and not met(game, id):
			return id
	return ""


static func total(game, id: String) -> int:
	var n := 0
	for s in game.data.moons.trials[id].stages:
		n += s.need
	return n


# Warden's proof is the relics in the hold, whenever they were found. Hearth's last piece is somebody alive in the brig: hand them
# over for the money, and there is somebody else to find.
static func proof(game, id: String) -> int:
	var all := total(game, id)
	if game.data.moons.trials[id].stages[-1].get("holds", false):
		return mini(relics_held(game), all)
	var n: int = mini(game.moons.get("proof", {}).get(id, 0), all)
	if game.data.moons.trials[id].get("needs_prisoner", false) and n >= all - 1:      # whoever is in the brig will do, whenever they were taken
		return all if _someone(game) else all - 1
	return n


static func relics_held(game) -> int:
	var n := 0
	for id in Choir.relics(game):
		n += game.finds[id].raw + game.finds[id].tested
	return n


# Is there somebody living under guard? (A contract killing also leaves a claim in `prisoner`, but nobody in the brig.)
static func _someone(game) -> bool:
	var Bounty = load("res://core/bounty.gd")
	return not game.prisoner.is_empty() and Bounty.kind(Bounty.entry(game, game.prisoner.id)) != "mark"


# The one in the brig whom Hearth can help, by name, or "" (the ship hears the parasite in them: moons.json "sign").
static func carrier(game) -> String:
	return load("res://core/bounty.gd").entry(game, game.prisoner.id).name if active(game) == "hearth" and _someone(game) else ""


# Brandt is told about Hollow by message drone, once, when the Captain likes; it is then that the pickets are explained (comms.json "report").
static func can_report(game) -> bool:
	return met(game, "hollow") and not game.moons.has("told") and _docked(game) and game.ending.is_empty() and not game.moons.get("chord", {}).has("freed")


static func report(game) -> String:
	if not can_report(game):
		return "there's nothing to report"
	game.moons["told"] = game.day()
	game.moons["day"] = game.day()
	game.events.append({"kind": "hollow_told"})
	return ""


# Command is kept informed (docs/plan-g89-the-moons-own-work.md): what each Moon made of the case, by message drone, when the Captain
# likes. Only for a Moon whose part was played by these rules ("case"), and after Brandt has heard of Hollow. "" when there is nothing.
static func to_tell(game) -> String:
	if not game.moons.has("told") or not _docked(game) or not game.ending.is_empty() or game.moons.get("chord", {}).has("freed"):
		return ""
	for id in game.moons.get("case", []):
		if not id in game.moons.get("sent", []) and game.data.comms.reports.has(id):
			return id
	return ""


static func tell(game, id: Variant) -> String:
	if not id is String or id == "" or to_tell(game) != id:
		return "there's nothing to report"
	game.moons["sent"] = game.moons.get("sent", []) + [id]
	game.moons["day"] = game.day()
	game.events.append({"kind": "moon_told", "moon": id})
	return ""


# Two relics for Warden, out of the hold.
static func _give_relics(game, n: int) -> void:
	for id in Choir.relics(game):
		for which in ["raw", "tested"]:
			var some: int = mini(n, game.finds[id][which])
			game.finds[id][which] -= some
			n -= some
		if game.finds[id].raw + game.finds[id].tested == 0:
			game.finds.erase(id)


# The kinds of work that count now, for the trial in hand: [] when there is none, or it is complete.
static func wants(game) -> Array:
	var id := active(game)
	if id == "" or complete(game, id):
		return []
	var now := current(game, id)
	return [now.kind] + now.get("also", []).filter(func(w): return w.kind == "deck_end").map(func(w): return w.where.type)


static func helps(job: Dictionary, kinds: Array) -> bool:
	return job.get("type", "") in kinds or job.get("intercept", false) and "captured" in kinds or job.has("boarding") and "boarded" in kinds


# Is this job the kind of work the trial asks for? Such work is always on show, and marked (docs/plan-g88-the-right-work.md).
static func wants_job(game, id: String) -> bool:
	return helps(game.data.jobs[id], wants(game))


# What is in hand already that counts for the trial: a job, a ship to follow or a warrant, by id.
static func work_in_hand(game) -> Array:
	var kinds := wants(game)
	var out: Array = load("res://core/jobs.gd").held(game).filter(func(j): return wants_job(game, j.id)).map(func(j): return j.id)
	if "trace_paid" in kinds and not game.trace.is_empty():
		out.append(game.trace.id)
	if "prisoner_taken" in kinds and not game.warrant.is_empty():
		out.append(game.warrant.id)
	return out


# Where the work that counts for this stage is offered, so that the Captain can be told: places with such a job, or somebody who
# wants a ship followed. The bars' warrants and the relic sites come and go, and are heard of in the bars.
static func work_at(game) -> Array:
	var kinds := wants(game)
	var out: Array = []
	if "trace_paid" in kinds:
		out.append_array(game.data.tracking.traces.map(func(t): return t.from))
	for j in game.data.jobs.values():
		if helps(j, kinds):
			out.append(j.from_port)
	out.append_array(load("res://core/hack.gd").unread(game))
	var once: Array = []
	for p in out:
		if not p in once:
			once.append(p)
	return once


# Which stage the proof so far has reached, and how far into it.
static func stage_of(game, id: String) -> int:
	var left := proof(game, id)
	var stages: Array = game.data.moons.trials[id].stages
	for i in stages.size():
		if left < stages[i].need:
			return i
		left -= stages[i].need
	return stages.size() - 1


static func progress(game, id: String) -> int:
	var left := proof(game, id)
	for s in game.data.moons.trials[id].stages:
		if left < s.need:
			return left
		left -= s.need
	return game.data.moons.trials[id].stages[-1].need


static func current(game, id: String) -> Dictionary:
	return game.data.moons.trials[id].stages[stage_of(game, id)]


static func complete(game, id: String) -> bool:
	return proof(game, id) >= total(game, id)


# What is making the going hard now: "hunters" on every run, "ambush" in every bar.
static func pressure(game, kind: String) -> bool:
	var id := active(game)
	return id != "" and not complete(game, id) and current(game, id).get("pressure", "") == kind


# Evidence, counted as it happens (once Hollow has been met), toward the active trial's current stage only.
static func note(game) -> void:
	var id := active(game)
	if id == "":
		return
	for e in game.events.duplicate():
		if current(game, id).get("holds", false) or complete(game, id) and carrier(game) != "":          # what is in the hold, or who is in the brig, is the proof: only say so
			if _way(game, current(game, id), e) and not e.get("lost", false):
				game.moons["day"] = game.day()
				game.events.append({"kind": "moon_proof", "moon": id, "n": progress(game, id), "need": current(game, id).need, "what": current(game, id).what, "done": 1 if complete(game, id) else 0})
				return
			continue
		if complete(game, id):
			continue
		if not _counts(game, current(game, id), e):
			continue
		var before := stage_of(game, id)
		var now := current(game, id)          # the stage this counts for: when it is the last of it, that is what is told
		var n: int = progress(game, id) + 1
		var proofs: Dictionary = game.moons.get("proof", {})
		proofs[id] = proof(game, id) + 1
		game.moons["proof"] = proofs
		game.moons["day"] = game.day()          # the last day anything moved: only comms.gd reads it
		game.events.append({"kind": "moon_proof", "moon": id, "n": n, "need": now.need, "what": now.what, "done": 1 if complete(game, id) else 0})
		if stage_of(game, id) != before and not complete(game, id):
			var at := stage_of(game, id)
			game.events.append({"kind": "moon_stage", "moon": id, "stage": at})


# A stage's evidence is its own kind of event, or any of its `also` kinds (a way that asks no fighting: a cipher read or a trail walked).
static func _counts(game, t: Dictionary, e: Dictionary) -> bool:
	for way in [t] + t.get("also", []):
		if _way(game, way, e):
			return true
	return false


static func _way(game, t: Dictionary, e: Dictionary) -> bool:
	if e.kind != t.kind:
		return false
	for key in t.get("where", {}):
		if e.get(key) != t.where[key]:
			return false
	return not t.get("relic", false) or game.data.expeditions.kinds.relic.items.any(func(i): return i.id == e.item)


# The Moon whose proof is complete and whose place this is.
static func ready_here(game) -> String:
	var id := active(game)
	if id == "" or not _docked(game) or game.data.moons.moons[id].place != game.port or not complete(game, id):
		return ""
	return id if not game.data.moons.trials[id].get("needs_prisoner", false) or not game.prisoner.is_empty() else ""


static func hand_in(game, id: Variant) -> String:
	if not id is String or ready_here(game) != id:
		return "nothing can be handed over here"
	var t: Dictionary = game.data.moons.trials[id]
	if t.get("needs_prisoner", false):
		load("res://core/bounty.gd")._close(game, game.prisoner.id)      # the same person isn't wanted again next week
		game.prisoner = {}
	if t.stages[-1].get("holds", false):
		_give_relics(game, total(game, id))
	game.moons.met.append(id)
	game.moons["case"] = game.moons.get("case", []) + [id]
	game.moons["day"] = game.day()
	game.lay_up(t.days)
	game.events.append({"kind": "moon_hand", "moon": id})
	if gathered(game):
		game.events.append({"kind": "moons_gathered"})
	return ""


static func gathered(game) -> bool:
	return met(game, "hollow") and game.data.moons.trials.keys().all(func(k): return k in game.moons.met)


static func _docked(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.dive.is_empty() and game.fight.is_empty()


# The Moon whose place this is, if the Captain has heard of it and not yet been through its talk.
static func here(game) -> String:
	if not begun(game) or not _docked(game):
		return ""
	for id in game.moons.heard:
		if game.data.moons.moons[id].place == game.port and not met(game, id):
			return id
	return ""


static func docked_at(game) -> bool:
	return _docked(game) and game.port == game.data.moons.moons.hollow.place


static func talking(game) -> bool:
	return not game.moons.get("talk", {}).is_empty()


static func can_visit(game) -> bool:
	return here(game) == "hollow" and not talking(game)


static func visit(game) -> String:
	if not can_visit(game):
		return "there is nobody here to speak with"
	game.moons["talk"] = {"stage": 0, "misses": 0}
	game.moons["day"] = game.day()
	game.events.append({"kind": "moon_visit", "moon": "hollow"})
	return ""


static func stage(game) -> Dictionary:
	return game.data.moons.stages[game.moons.talk.stage] if talking(game) else {}


# Which of this stage's answers a typed line is closest to: the right one if it has the idea in it, else -1.
static func match_text(game, text: String) -> int:
	var now := stage(game)
	var said := text.to_lower()
	if now.is_empty() or said.strip_edges() == "":
		return -1
	for w in now.words:
		if said.contains(w):
			return now.right
	return -1


static func can_chime(game) -> bool:
	return talking(game) and game.moons.talk.misses >= 2


static func answer(game, choice: Variant) -> String:
	if not talking(game) or not choice is int or choice < -1 or choice >= stage(game).choices.size():
		return "there's nothing to answer"
	var at: int = game.moons.talk.stage
	if choice == stage(game).right:
		game.moons.talk.stage += 1
		game.moons.talk.misses = 0
		game.events.append({"kind": "moon_said", "stage": at, "right": 1})
		_finish(game)
	else:
		game.moons.talk.misses += 1
		game.events.append({"kind": "moon_said", "stage": at, "right": 0})
	game.moons["day"] = game.day()
	return ""


# The others speak instead, and the Captain listens: the stage is passed.
static func chime(game) -> String:
	if not can_chime(game):
		return "nobody else has anything to add yet"
	var at: int = game.moons.talk.stage
	game.moons.talk.stage += 1
	game.moons.talk.misses = 0
	game.events.append({"kind": "moon_chimed", "stage": at})
	game.moons["day"] = game.day()
	_finish(game)
	return ""


static func _finish(game) -> void:
	if game.moons.talk.stage < game.data.moons.stages.size():
		return
	game.moons["talk"] = {}
	game.moons.met.append("hollow")
	for id in game.data.moons.ids:
		if not id in game.moons.heard:
			game.moons.heard.append(id)
	game.moons["back"] = game.day()
	game.events.append({"kind": "moon_met", "moon": "hollow"})
	game.events.append({"kind": "blockade_returned"})
