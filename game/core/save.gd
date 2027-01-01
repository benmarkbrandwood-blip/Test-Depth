# Saving and loading. The text is canonical: the same state gives the same bytes.
extends RefCounted

const Hack = preload("hack.gd")
const Blood = preload("blood.gd")
const Game = preload("game.gd")
const Num = preload("num.gd")
const Diary = preload("diary.gd")
const After = preload("after.gd")

const VERSION := 40
const OLDEST := 12      # version 12 has no Haldmark standing (added as 0); versions 12 and 13 have no pods (added as none); versions before 15 have no plant samples (added as none); versions before 16 have no notoriety (added as none); versions before 17 kept plant samples as two counts (they become silverfern); versions before 18 have no trade or war states (added as none); versions before 19 were played at Normal; versions before 20 have no jump duel; versions before 21 have no subspace hunt; versions before 22 have no money ledger (it starts afresh); versions before 23 have no laboratory on payments; versions before 24 have heard nothing in a bar; versions before 25 have no blade fight; versions before 26 have lost nobody and hired no mercenary; versions before 27 have everyone untried; versions before 28 have no warrants; versions before 29 have taken no career; versions before 30 have no worn-out sites, gluts or warrants come round again; versions before 31 follow no ship; versions before 32 remember no prices; versions before 33 have no file on the leaders; versions before 34 have a ship that has not yet spoken; versions before 35 have one bay and no passenger; versions before 36 have heard of no Moon; versions before 37 take the newer difficulty figures from the setting they began at; versions before 38 have no diary (it starts from where they are); versions before 39 followed a courier for Mirror first, and did Hearth before Ledger; versions before 40 had no ore or gas aboard, and could not name anyone at Command
const TABLES := ["standing", "job", "deciding", "voyage", "taken", "pay_percent", "delivered",
	"cargo", "cargo_cost", "bought_day", "bought_n", "debts", "visit", "faults", "looks", "trust", "dive", "seen", "director", "stations"]
const PLAIN := ["at", "gone", "accused", "wrong", "held", "vacancy", "hired", "verdict", "ending", "chapter"]


# `about` is what the player said of a save point (ui/saves.gd): it is kept in the file and plays no part in the game.
static func to_text(game, about := {}) -> String:
	var state := {
		"version": VERSION,
		"seed": game.game_seed,
		"watch": game.watch,
		"port": game.port,
		"cash": game.cash,
		"rng": game.rng.states,
		"history": game.history,
		"morale": game.morale,
		"standing": game.standing,
		"notoriety": game.notoriety,
		"job": game.job,
		"deciding": game.deciding,
		"voyage": game.voyage,
		"taken": game.taken,
		"pay_percent": game.pay_percent,
		"delivered": game.delivered,
		"nerve_until": game.nerve_until,
		"cargo": game.cargo,
		"cargo_cost": game.cargo_cost,
		"bought_day": game.bought_day,
		"bought_n": game.bought_n,
		"debts": game.debts,
		"visit": game.visit,
		"faults": game.faults,
		"director": game.director,
		"stations": game.stations,
		"at": game.at,
		"pods": game.pods,
		"finds": game.finds,
		"surveyed": game.surveyed,
		"expedition": game.expedition,
		"known": game.known,
		"states": game.states,
		"difficulty": game.difficulty,
		"duel": game.duel,
		"fight": game.fight,
		"hunt": game.hunt,
		"ledger": game.ledger,
		"lab_deal": game.lab_deal,
		"heard": game.heard,
		"dead": game.dead,
		"mercs": game.mercs,
		"skill": game.skill,
		"warrant": game.warrant,
		"prisoner": game.prisoner,
		"served": game.served,
		"trace": game.trace,
		"times": game.times,
		"picked": game.picked,
		"glut": game.glut,
		"quotes": game.quotes,
		"career": game.career,
		"dossier": game.dossier,
		"waking": game.waking,
		"passenger": game.passenger,
		"moons": game.moons,
		"matters": game.matters,
		"diary": game.diary,
		"extra_bay": game.extra_bay,
		"states_day": game.states_day,
		"loaned": game.loaned,
		"next_treat": game.next_treat,
		"notes": game.notes,
		"trust": game.trust,
		"gone": game.gone,
		"accused": game.accused,
		"wrong": game.wrong,
		"held": game.held,
		"vacancy": game.vacancy,
		"hired": game.hired,
		"verdict": game.verdict,
		"ending": game.ending,
		"chapter": game.chapter,
		"pursuit": game.pursuit,
		"seen": game.seen,
		"deadline": game.deadline,
		"dive": game.dive,
		"dive_in": game.dive_in,
		"looks": game.looks,
	}
	if not game.told.lines.is_empty():      # an empty Log is not written, so a save from before there was one stays as it is
		state["told"] = game.told
	if not about.is_empty():
		state["about"] = about
	return JSON.stringify(state, "\t", true, true) + "\n"


# Returns {"game": Game or null, "error": String}.
static func from_text(text: String, data) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return _refuse("the save file is damaged")
	var state: Dictionary = Num.whole(json.data)
	if not state.get("version") is int or state.version < OLDEST or state.version > VERSION:
		return _refuse("this save is version %s; this game reads versions %d and %d" % [state.get("version"), OLDEST, VERSION])
	for key in ["seed", "watch", "cash", "morale", "nerve_until", "next_treat", "deadline", "dive_in", "pursuit"]:
		if not state.get(key) is int:
			return _refuse("the save file is damaged: " + key)
	if not data.ports.has(state.get("port")):
		return _refuse("the save file is damaged: port")
	if not state.get("history") is Array or not state.get("rng") is Dictionary:
		return _refuse("the save file is damaged")
	if state.get("fault") is Dictionary and not state.has("faults"):     # before the fault records: only the recycler
		state["faults"] = {"recycler": state.fault}
	if not state.has("stations"):                                      # before the stations: none known
		state["stations"] = {}
	if not state.has("at"):
		state["at"] = ""
	if state.stations is Dictionary:
		for id in data.stations:
			if not state.stations.has(id):
				state.stations[id] = {"known": 0, "claimed": 0, "stock": {}, "cost": {}, "traffic": 0, "last": 0}
	if not state.has("director"):                                       # before the director: it starts from today
		state["director"] = {"asked": 1 + int(state.get("watch", 0)) / 4, "omen": "", "due": 0, "last": 0}
	if state.get("faults") is Dictionary:
		for id in data.faults:                                         # a fault added since the save was made starts out fine
			if not state.faults.has(id):
				state.faults[id] = {"broken": 0, "patched": 0, "in": 0}
	if not state.has("told"):            # before the Log was kept (it was worked out afresh each time, and could go wrong): it starts here
		state["told"] = {"from": state.history.size(), "lines": []}
	if not (state.told is Dictionary and state.told.get("from") is int and state.told.from >= 0 and state.told.get("lines") is Array \
			and state.told.lines.all(func(l): return l is Array and l.size() == 2 and l[0] is int and l[1] is String)):
		return _refuse("the save file is damaged: log")
	for key in TABLES:
		var text_fields: Array = {"job": ["id"], "voyage": ["to", "from", "station", "contact_kind", "prey"], "director": ["omen"], "visit": ["yard_pod", "yard_job"]}.get(key, [])
		if not state.get(key) is Dictionary or not _all_numbers(state[key], text_fields):
			return _refuse("the save file is damaged: " + key)
	if not state.get("notes") is Array or not state.notes.all(func(n): return _good_note(n, data)):
		return _refuse("the save file is damaged: notes")
	if not state.looks.has_all(["day", "n"]):
		return _refuse("the save file is damaged: looks")
	if state.version < 14:
		state["pods"] = []
	if state.version < 16:
		state["notoriety"] = {}      # filled in below, once the game knows its factions
	if state.version < 17:
		var old: Dictionary = state.get("samples", {"raw": 0, "tested": 0})
		state["finds"] = {}
		if old.raw + old.tested > 0:
			state.finds["silverfern"] = {"raw": old.raw, "tested": old.tested}
		state["surveyed"] = state.get("collected", {})
		state["expedition"] = {}
		state["known"] = {}
	if state.version < 18:
		state["states"] = {}
		state["states_day"] = 0
	if not (state.get("states_day") is int and state.get("states") is Dictionary and state.states.keys().all(func(k): return data.systems.has(k) and state.states[k] is Dictionary and state.states[k].get("until") is int and state.states[k].get("id") is String and (state.states[k].id == "" or data.states.has(state.states[k].id)))):
		return _refuse("the save file is damaged: states")
	if state.version < 19:
		state["difficulty"] = {"changed": 0, "preset": "normal"}
		state.difficulty.merge(data.rules.difficulty.presets.normal)
	if state.version < 37 and state.get("difficulty") is Dictionary and state.difficulty.get("cash") is int:
		var began: String = "easy" if state.difficulty.cash > 100 else ("normal" if state.difficulty.cash == 100 else "hard")
		state.difficulty.merge(data.rules.difficulty.presets[began])       # adds only what is missing
	if not (state.get("difficulty") is Dictionary and state.difficulty.get("changed") is int and state.difficulty.get("preset") is String and data.rules.difficulty.order.all(func(k): return state.difficulty.get(k) is int and state.difficulty[k] >= data.rules.difficulty.min and state.difficulty[k] <= data.rules.difficulty.max)):
		return _refuse("the save file is damaged: difficulty")
	if state.version < 20:
		state["duel"] = {}
	if not state.get("duel") is Dictionary or not (state.duel.is_empty() or state.duel.has_all(["turn", "you", "face", "it", "its_face", "heading", "dist", "crippled"]) and state.get("voyage", {}).has("to")):
		return _refuse("the save file is damaged: duel")
	if state.version < 21:
		state["hunt"] = {}
	if not state.get("hunt") is Dictionary or not (state.hunt.is_empty() or state.hunt.has_all(["turn", "you", "it", "heading", "seen", "seen_turn", "way", "alert"]) and (state.hunt.has("quiet") or state.hunt.has("prey") or state.get("voyage", {}).has("to"))):
		return _refuse("the save file is damaged: hunt")
	if state.version < 22:
		state["ledger"] = []
	if not (state.get("ledger") is Array and state.ledger.all(func(r): return r is Array and r.size() == 3 and r.all(func(v): return v is int))):
		return _refuse("the save file is damaged: ledger")
	if state.version < 23:
		state["lab_deal"] = {"visits": {}, "owed": 0}
	if not (state.get("lab_deal") is Dictionary and state.lab_deal.get("owed") is int and state.lab_deal.get("visits") is Dictionary):
		return _refuse("the save file is damaged: lab_deal")
	if state.version < 24:
		state["heard"] = []
	if not (state.get("heard") is Array and state.heard.all(func(id): return id is String and (data.jobs.has(id) or id.begins_with("relic:") and data.ports.has(id.trim_prefix("relic:"))))):
		return _refuse("the save file is damaged: heard")
	if state.version < 26:
		state["dead"] = []
		state["mercs"] = []
	for key in ["dead", "mercs"]:
		if not (state.get(key) is Array and state[key].all(func(id): return id is String)):
			return _refuse("the save file is damaged: " + key)
	if not state.mercs.all(func(id): return data.bar.mercs.any(func(m): return m.id == id)):
		return _refuse("the save file is damaged: mercs")
	if state.version < 32:
		state["quotes"] = {}
	if not (state.get("quotes") is Dictionary and state.quotes.keys().all(func(port): return data.ports.has(port) and state.quotes[port] is Dictionary and state.quotes[port].values().all(func(v): return v is int))):
		return _refuse("the save file is damaged: quotes")
	if state.version < 31:
		state["trace"] = {}
	var trace: Variant = state.get("trace")
	if not (trace is Dictionary and _all_numbers(trace, ["id"]) and (trace.is_empty() or data.tracking.traces.any(func(t): return t.id == trace.get("id")) and trace.has_all(["day", "start", "seen", "heard"]))):
		return _refuse("the save file is damaged: trace")
	if state.version < 30:
		state["times"] = {}
		state["picked"] = {}
		state["glut"] = {}
	for key in ["times", "picked", "glut"]:
		if not (state.get(key) is Dictionary and state[key].values().all(func(v): return v is int)):
			return _refuse("the save file is damaged: " + key)
	if not state.has("matters"):
		state["matters"] = {}
	if not state.get("matters") is Dictionary:
		return _refuse("the save file is damaged: matters")
	if state.matters.has("put_away") and not state.matters.put_away is int:
		return _refuse("the save file is damaged: put_away")
	if not load("res://core/rigs.gd").good(state.matters, data) or state.matters.has("talk") and not state.matters.talk is int:
		return _refuse("the save file is damaged: the rig")
	if state.matters.has("after") and not After.good(state.matters.after, data):
		return _refuse("the save file is damaged: the new world")
	if state.version < 36:
		state["moons"] = {}
	if state.version < 39 and state.get("moons") is Dictionary:
		_older_moons(state.moons)
	_ledgers_proof(state.get("moons"))
	if state.get("moons") is Dictionary:
		Blood.settle(state.moons)
	var moons: Variant = state.get("moons")
	if not (moons is Dictionary and (moons.is_empty() or moons.get("day") is int and moons.get("back") is int and moons.get("heard") is Array and moons.get("met") is Array
			and (not moons.has("proof") or moons.proof is Dictionary and moons.proof.keys().all(func(k): return data.moons.trials.has(k)) and moons.proof.values().all(func(v): return v is int)) and moons.heard.all(func(m): return data.moons.moons.has(m)) and moons.met.all(func(m): return data.moons.moons.has(m))
			and (not moons.has("read") or moons.read is Array and moons.read.all(func(p): return data.moons.archives.has(p)))
			and (not moons.has("shut") or moons.shut is Dictionary and moons.shut.keys().all(func(p): return data.moons.archives.has(p)) and moons.shut.values().all(func(v): return v is int))
			and Blood.good(moons, data) and (not moons.has("doors") or moons.doors is int and moons.doors >= 0 and moons.doors <= 3)
			and (not moons.has("named") or load("res://core/command.gd").good(moons.named, data)) and (not moons.has("cleared") or moons.cleared is int and moons.cleared >= 0 and moons.cleared <= 3 and moons.has("named"))
			and ["case", "sent"].all(func(k): return not moons.has(k) or moons[k] is Array and moons[k].all(func(m): return data.moons.trials.has(m)))
			and (not moons.has("choir") or moons.choir is int) and (not moons.has("recalled") or moons.recalled is int) and (not moons.has("rung") or moons.rung is Array and moons.rung.all(func(p): return p is String and data.ports.has(p))) and (not moons.has("chord") or moons.chord is Dictionary and moons.chord.get("released", []) is Array and moons.chord.get("attention", 0) is int and moons.chord.get("released", []).all(func(p): return data.chord.order.has(p))) and (not moons.has("choir_talk") or moons.choir_talk is int) and (not moons.has("courier") or moons.courier is Dictionary and moons.courier.values().all(func(v): return v is int)) and moons.get("talk") is Dictionary and (moons.talk.is_empty() or moons.talk.get("stage") is int and moons.talk.get("misses") is int and moons.talk.stage >= 0 and moons.talk.stage < data.moons.stages.size()))):
		return _refuse("the save file is damaged: moons")
	if state.version < 35:
		state["passenger"] = {}
		state["extra_bay"] = 0
	if not state.get("extra_bay") is int or not state.extra_bay in [0, 1]:
		return _refuse("the save file is damaged: extra_bay")
	var passenger: Variant = state.get("passenger")
	if not (passenger is Dictionary and (passenger.is_empty() or passenger.get("asked") is int and ["assayed", "fate", "done"].all(func(k): return not passenger.has(k) or passenger[k] is int)
			and (not passenger.has("id") or data.dossier.leaders.has(passenger.id))
			and (not passenger.has("way") or data.passenger.ways.has(passenger.way) and data.dossier.leaders.has(passenger.get("at"))))):
		return _refuse("the save file is damaged: passenger")
	if state.version < 34:
		state["waking"] = {}
	var waking: Variant = state.get("waking")
	if not (waking is Dictionary and (waking.is_empty() or waking.get("day") is int and waking.get("stage") is int and waking.stage >= 0 and waking.stage <= data.waking.stages.size()
			and (waking.stage < data.waking.stages.size() or waking.has("done")) and waking.get("picked") is Array and waking.picked.all(func(v): return v is int))):
		return _refuse("the save file is damaged: waking")
	if state.version < 33:
		state["dossier"] = {}
	var dossier: Variant = state.get("dossier")
	if not (dossier is Dictionary and (dossier.is_empty() or dossier.get("brief") is String and (dossier.brief == "" or data.dossier.leaders.has(dossier.brief))
			and dossier.get("seen") is Array and dossier.seen.all(func(f): return f is Dictionary and (data.dossier.ways.has(f.get("way")) or data.dossier.passive.has(f.get("way"))) and f.get("day") is int and f.get("told", false) is bool and data.dossier.leaders.has(f.get("leader")) and _all_numbers(f, ["leader", "way", "told"])))):
		return _refuse("the save file is damaged: dossier")
	if ["held", "orders", "closed"].any(func(k): return dossier.has(k) and not dossier[k] is int):
		return _refuse("the save file is damaged: dossier")
	if state.version < 29:
		state["career"] = {}
	var career: Variant = state.get("career")
	if not (career is Dictionary and _all_numbers(career, ["id"]) and (career.is_empty() or career.get("id") is String and career.get("owed") is int and career.owed >= 0)):
		return _refuse("the save file is damaged: career")
	if state.version < 28:
		state["warrant"] = {}
		state["prisoner"] = {}
		state["served"] = {}
	for key in ["warrant", "prisoner"]:
		var held: Variant = state.get(key)
		if not (held is Dictionary and _all_numbers(held, ["id"]) and (held.is_empty() or data.bounty.warrants.any(func(w): return w.id == held.get("id")) and held.get("day") is int
				and (key == "prisoner" or held.has_all(["start", "seen_a", "seen_b"])))):
			return _refuse("the save file is damaged: " + key)
	if not (state.get("served") is Dictionary and state.served.values().all(func(v): return v is int)):
		return _refuse("the save file is damaged: served")
	if state.version < 27:
		state["skill"] = {}
	if not (state.get("skill") is Dictionary and state.skill.values().all(func(v): return v is int and v >= 0)):
		return _refuse("the save file is damaged: skill")
	if state.version < 25:
		state["fight"] = {}
	if not _good_fight(state.get("fight"), data):
		return _refuse("the save file is damaged: fight")
	if not _good_finds(state, data):
		return _refuse("the save file is damaged: finds")
	if not state.has("loaned"):
		state["loaned"] = []
	if not state.get("pods") is Array or not state.pods.all(func(p): return p is String and data.pods.has(p)) or state.pods.size() != _unique(state.pods).size():
		return _refuse("the save file is damaged: pods")
	if not state.loaned is Array or not state.loaned.all(func(p): return p in state.pods):
		return _refuse("the save file is damaged: loaned pods")
	var odd := _bad_story(state, data)
	if odd != "":
		return _refuse("the save file is damaged: " + odd)
	var bad := _bad_trade(state, data)
	if bad != "":
		return _refuse("the save file is damaged: " + bad)
	if not state.job.is_empty() and not (state.job.has_all(["id", "day", "pay", "scale"]) and data.jobs.has(state.job.id)):
		return _refuse("the save file is damaged: job")
	if not state.deciding.is_empty() and not (state.deciding.has("late") and (state.deciding.has("moon") and data.moons.archives.has(state.port) and Hack.good(state.deciding, data, data.moons.archives[state.port].size) or not state.job.is_empty() and (data.jobs[state.job.id].has("decision")
			or data.jobs[state.job.id].has("deck") and state.deciding.has("deck") and state.deciding.get("good", -1) >= 0 and state.deciding.get("bad", -1) >= 0
			or data.jobs[state.job.id].has("hack") and Hack.good(state.deciding, data, data.jobs[state.job.id].hack.size)
			or data.jobs[state.job.id].has("boarding") and state.deciding.get("step", -1) >= 0 and state.deciding.step < data.rules.boarding.steps.size()))):
		return _refuse("the save file is damaged: decision")
	if not state.voyage.is_empty() and not (state.voyage.has_all(["to", "arrive"]) and data.ports.has(state.voyage.to) and state.voyage.arrive > state.watch
			and (not state.voyage.has("from") or ((data.ports.has(state.voyage.from) or state.voyage.from == "wreck") and state.voyage.has("left")))):
		return _refuse("the save file is damaged: voyage")
	for key in ["taken", "pay_percent"]:
		if state[key].keys().any(func(id): return not data.jobs.has(id)):
			return _refuse("the save file is damaged: " + key)
	var game = Game.new(data)
	game.new_game(state.seed)
	if state.version == OLDEST and state.standing is Dictionary:
		for faction in game.standing:
			if not state.standing.has(faction) and faction == "haldmark":
				state.standing[faction] = 0
	if state.version < 16:
		for faction in game.standing:
			state.notoriety[faction] = 0
	if not state.get("notoriety") is Dictionary or state.notoriety.keys().any(func(f): return not game.standing.has(f) or not state.notoriety[f] is int or state.notoriety[f] < 0 or state.notoriety[f] > 4) or state.notoriety.size() != game.standing.size():
		return _refuse("the save file is damaged: notoriety")
	if state.standing.keys().any(func(f): return not game.standing.has(f)) or state.standing.size() != game.standing.size():
		return _refuse("the save file is damaged: standing")
	for stream in game.rng.STREAMS:
		if stream in ["director", "world"] and not state.rng.has(stream):          # a save from before the director's own stream
			state.rng[stream] = game.rng.states[stream]
		if not state.rng.get(stream) is int:
			return _refuse("the save file is damaged: random stream " + stream)
		game.rng.states[stream] = state.rng[stream]
	game.watch = state.watch
	game.cash = state.cash
	game.port = state.port
	game.history = state.history
	game.told = state.told
	for key in TABLES + ["morale", "nerve_until", "next_treat", "notes", "deadline", "dive_in", "pursuit", "pods", "loaned", "finds", "surveyed", "expedition", "known", "states", "states_day", "difficulty", "duel", "hunt", "ledger", "lab_deal", "heard", "fight", "notoriety", "dead", "mercs", "skill", "warrant", "prisoner", "served", "career", "times", "picked", "glut", "trace", "quotes", "dossier", "waking", "passenger", "moons", "matters", "extra_bay"] + PLAIN:
		game.set(key, state[key])
	var work: Array = game.history.filter(func(a): return not a.type in ["wait", "patch", "again"])
	if game.kept_in_port() and not work.is_empty() and work[-1].type in ["fit", "unfit", "add_bay"]:      # an older save in a yard: it used to be stored as a journey
		game.visit["yard"] = game.voyage.arrive
		game.voyage = {}
		if work[-1].type == "fit":
			game.visit["yard_pod"] = work[-1].pod
	if state.version < 38:
		Diary.join(game)
	elif Diary.good(state.get("diary"), data):
		game.diary = state.diary
	else:
		return _refuse("the save file is damaged: diary")
	return {"game": game, "error": ""}


# Before version 39 Mirror wanted a courier followed and then three drones, and Hearth came before Ledger. The drones still count, one
# for one, and a Hearth already begun is finished first.
# Ledger's proof is the archives that were read, and Warden's the doors opened: logs and relics from before the case was told don't count.
static func _ledgers_proof(moons: Variant) -> void:
	if moons is Dictionary and moons.get("proof") is Dictionary and moons.proof.get("ledger") is int and moons.get("met") is Array and not "ledger" in moons.met:
		var read: Variant = moons.get("read", [])
		moons.proof["ledger"] = read.size() if read is Array else 0
	if moons is Dictionary and moons.get("proof") is Dictionary and moons.proof.get("warden") is int and moons.get("met") is Array and not "warden" in moons.met:
		moons.proof["warden"] = moons.get("doors") if moons.get("doors") is int else 0


static func _older_moons(moons: Dictionary) -> void:
	var early: Variant = moons.get("early", {})
	moons.erase("early")
	var proof: Variant = moons.get("proof", {})
	if not proof is Dictionary or not early is Dictionary or not moons.get("met", []) is Array:
		return
	if proof.get("mirror") is int:
		proof["mirror"] = clampi(proof.mirror - 1, 0, 3)
	if early.get("mirror") is int and proof.get("mirror", 0) == 0:
		proof["mirror"] = clampi(early.mirror, 0, 3)
		moons["proof"] = proof


# Writes to a temporary file first, so a crash cannot leave half a save.
static func write(game, path: String, about := {}) -> String:
	return put(to_text(game, about), path)


static func put(text: String, path: String) -> String:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return "cannot write " + temp
	file.store_string(text)
	var failed := file.get_error() != OK
	file.close()
	if failed or DirAccess.rename_absolute(temp, path) != OK:
		return "cannot write " + path
	return ""


static func read(path: String, data) -> Dictionary:
	if not FileAccess.file_exists(path):
		return _refuse("no save at " + path)
	return from_text(FileAccess.get_file_as_string(path), data)


# The first field about the case and its ending that makes no sense, or "".
static func _bad_story(state: Dictionary, data) -> String:
	for key in ["gone", "accused", "wrong"]:
		if not state.get(key) is Array or not state[key].all(func(p): return data.crew.has(p)):
			return key
	if not state.get("vacancy") is String or (state.vacancy != "" and not data.crew.has(state.vacancy)):
		return "vacancy"
	if not state.get("verdict") is String or not state.get("hired") is Dictionary:
		return "verdict"
	if not state.get("held") is Dictionary or not (state.held.is_empty() or state.held.has_all(["person", "level"]) and data.crew.has(state.held.person)):
		return "held"
	for key in ["ending", "chapter"]:
		if not state.get(key) is Dictionary or not (state[key].is_empty() or state[key].has_all(["outcome", "spy", "day", "reason", "wrong", "hired", "cash", "owed", "morale"])):
			return key
	if state.trust.keys().any(func(p): return not data.crew.has(p)) or state.trust.size() != data.crew.size():
		return "trust"
	if not state.dive.is_empty() and not (state.dive.has_all(["turn", "search", "heat", "offset", "known"]) and (state.voyage.has("arrive") or state.dive.has("window") or state.dive.has("after"))):
		return "dive"
	return ""


static func _good_finds(state: Dictionary, data) -> bool:
	var ids: Array = []
	for kind in data.expeditions.kinds.values():
		ids.append_array(kind["items"].map(func(e): return e.id))
	if not state.get("finds") is Dictionary or not state.finds.keys().all(func(id): return id in ids and state.finds[id] is Dictionary and state.finds[id].get("raw") is int and state.finds[id].get("tested") is int and state.finds[id].raw >= 0 and state.finds[id].tested >= 0):
		return false
	if not state.get("surveyed") is Dictionary or not state.surveyed.keys().all(func(p): return data.ports.has(p) and state.surveyed[p] is int):
		return false
	if not state.get("known") is Dictionary or not state.known.keys().all(func(id): return id in ids and state.known[id] is String):
		return false
	var out = state.get("expedition")
	return out is Dictionary and (out.is_empty() or (out.get("finds") is Array and out.finds.all(func(id): return id in ids) and out.get("left") is int and out.get("kind") is String and data.expeditions.kinds.has(out.kind)))


static func _good_fight(fight: Variant, data) -> bool:
	if not fight is Dictionary:
		return false
	if fight.is_empty():
		return true
	return data.fight.maps.has(fight.get("map")) and fight.get("turn") is int and fight.get("why") is String and fight.get("units") is Array \
		and not fight.units.is_empty() and (not fight.has("mark") or fight.mark is int and fight.mark >= 0 and fight.mark < fight.units.size()) and fight.units.all(func(u): return u is Dictionary and u.has_all(["id", "side", "style", "hp", "max", "pos", "plan", "gone"]) and data.fight.styles.has(u.style))


static func _good_note(note: Variant, data) -> bool:
	if not note is Dictionary or not note.get("day") is int or not note.has("result"):
		return false
	if not (note.get("type") == "report" and note.get("incident") is int or note.get("type") in Game.Investigate.KINDS):
		return false
	if note.has("person") and not data.crew.has(note.person):
		return false
	if note.get("type") == "ask_about" and not data.crew.has(note.get("who")):
		return false
	if note.has("record") and not data.spy_case.ship_records.has(note.record):
		return false
	return not note.has("room") or data.rooms.has(note.room)


# Whole numbers all the way down, apart from the named text fields.
static func _all_numbers(table: Dictionary, except: Array) -> bool:
	return table.keys().all(func(k): return k in except or table[k] is int \
		or (table[k] is Dictionary and _all_numbers(table[k], [])))


# The first of the trade, debt and ship tables that makes no sense, or "".
static func _bad_trade(state: Dictionary, data) -> String:
	for good in state.cargo:
		if not data.goods.has(good) or not state.cargo[good] is int or state.cargo[good] < 1 or not state.cargo_cost.has(good):
			return "cargo"
	for who in state.debts:
		if not (who in data.rules.sharks or who == "bank") or not state.debts[who] is Dictionary or not state.debts[who].has_all(["owed", "due"]):
			return "debts"
	if not state.visit.has_all(["sold", "borrowed", "repaid", "extra_treat", "rolled"]) or state.visit.has("yard_pod") and not state.visit.yard_pod in state.pods:
		return "visit"
	if not state.at is String or not (state.at == "" or state.stations.has(state.at)) or state.stations.keys().any(func(id): return not data.stations.has(id)) \
			or state.stations.values().any(func(s): return not s.has_all(["known", "claimed", "stock", "cost", "traffic", "last"]) or s.stock.keys().any(func(g): return not data.goods.has(g) or not s.cost.has(g))):
		return "stations"
	if not state.director.has_all(["asked", "omen", "due", "last"]) or not (state.director.omen == "" or data.faults.has(state.director.omen)):
		return "director"
	for id in state.faults:
		if not data.faults.has(id) or not state.faults[id].has_all(["broken", "patched", "in"]):
			return "fault"
	for place in state.seen:
		if not data.ports.has(place) or not state.seen[place] is Dictionary or state.seen[place].keys().any(func(g): return not data.goods.has(g)):
			return "seen"
	for key in state.bought_day:
		if not state.bought_n.has(key):
			return "bought"
	return ""


static func _unique(list: Array) -> Array:
	var out: Array = []
	for item in list:
		if not item in out:
			out.append(item)
	return out


static func _refuse(why: String) -> Dictionary:
	return {"game": null, "error": why}
