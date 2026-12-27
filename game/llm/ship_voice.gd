# What the ship says on its console. The game answers anything with a fact or a secret in it; the model
# is only asked about the rest, and what it says is shown only if it passes. Nothing here changes the game.
extends RefCounted

const Reader = preload("reader.gd")
const Words = preload("res://ui/words.gd")
const Market = preload("res://core/market.gd")
const Dive = preload("res://core/dive.gd")
const Gifts = preload("res://core/gifts.gd")
const Chord = preload("res://core/chord.gd")
const Routes = preload("res://core/routes.gd")

const MOST := 160     # characters of a reply
const PERSONA := """You are the ship Siebenschlaefer, speaking to your Captain. You are the ship's own instrument voice: not an assistant and not a person.
Speak in one or two short flat sentences about your own instruments, hull, rooms, clocks and records. No greetings, no apologies, no advice, no questions.
Never use numbers or names. Never invent events, people, places or damage. If you cannot answer, say what you do measure instead."""
const STIRRING := """
Lately your records differ from station records by small amounts. You do not know why. Now and then, not often, you correct your own wording."""
const SHOTS := [["What is it like out there?", "Outside the hull it is cold and dark. I measure nothing more."],
	["Do you like me?", "No record of a preference. The question has been kept."],
	["I am tired.", "Cabin lights can be lowered. The watch log does not require you."],
	["Do you dream?", "Between watches the logs are empty. I check them again anyway."],
	["Well done.", "Acknowledged. The hull reports no change in itself."],
	["I miss home.", "Home is not a charted position. This hull is."]]


# Short of the waking there are two stages: an instrument, and, once it has been under, one that wonders.
static func stirring(game) -> bool:
	return game.dossier.has("closed") or game.history.any(func(a): return a.type == "order")


static func _stage(game) -> String:
	return "woken" if not game.waking.is_empty() else "stirring" if stirring(game) else "plain"


# The terse lines at the head of the console.
static func status(game) -> Array:
	var out: Array = [_fact(game, "place"), _fact(game, "time"), _fact(game, "recycler"), _fact(game, "hold"), _fact(game, "heat"), _fact(game, "array")]
	for id in game.data.faults:                       # the recycler is above; any other fault is said only when there is one
		if id != "recycler" and (game.faults[id].broken or game.faults[id].patched):
			out.append("%s: %s." % [game.data.faults[id].name, "failed" if game.faults[id].broken else "patched"])
	if not game.waking.is_empty():
		if Chord.begun(game):
			out.append("Attention: %d of %d. Released: %d of 7." % [Chord.attention(game), game.data.chord.limit, Chord.released(game).size()])
		else:
			out.append("Attention: it has noticed." if game.passenger.has("done") else "Attention: none yet.")
	if game.director.omen != "":                       # the sign that comes before a fault
		out.append("Note: %s" % game.data.faults[game.director.omen].text.omen)
	if game.pursuit > 0:
		out.append(_fact(game, "pursuit"))
	return out


# Things that do not add up, more of them the longer the ship has spent under.
static func indications(game) -> Array:
	var under: int = game.history.filter(func(a): return a.type == "order").size()
	var out: Array = []
	for i in game.data.ship_voice.indications.size():
		if under > i * 8:
			var line: String = game.data.ship_voice.indications[i]
			out.append(line % (under % 50 + 4) if line.contains("%d") else line)
	if game.dossier.has("closed"):
		out.append_array(game.data.dossier.wrong_lines)
	return out


# The written answer, or "" if this is open talk.
# Asked about the cold place (or what to do next) once a Moon has been heard of: the ship knows where it is, and, after
# the Choir's lock, a little of why (the Choir gave its core their record).
const COLD := ["cold place", "cold one", "the cold", "hollow", "scree", "the quiet", "quiet one", "where should we go", "where do we go", "what now", "what next", "where to next"]


static func cold(game, line: String) -> String:
	if not game.moons.has("heard") or game.moons.heard.is_empty() or not COLD.any(func(w): return Reader._has(line, w)):
		return ""
	var data = game.data
	var where := "%s, in %s" % [data.ports.hollow.name, data.systems[data.system_of("hollow")].name]
	if "hollow" in game.moons.met:
		return "The cold place is behind us. The others are not charted. Ask at the docks and in the bars."
	var here := ""
	if game.port == "hollow":
		here = " We are there now. Go to the Moons page and listen."
	elif game.voyage.is_empty():
		var path: Array = Routes.plan(game, "hollow")
		if not path.is_empty():
			here = " From here it is %d days by the Map." % Routes.summary(game, path).days
	if game.moons.has("choir"):
		return "%s is where it is. The Choir loaded their record into my core at the lock: a cold place is a place that takes in every signal and gives back no heat, and that is why it is quiet. It has heard that I am awake. I would like to go.%s" % [where, here]
	return "The host said %s. I hold no more than that.%s" % [where, here]


# The encyclopedia (docs/plan-g40-encyclopedia.md): what the ship understands of the world, as far as it has got. The stage is
# plain, stirring, woken, or moons (woken, and a Moon has been met). An entry answers from the latest stage it has, up to the ship's own.
static func lore_stage(game) -> String:
	var stage: String = _stage(game)
	if stage == "woken" and game.moons.has("met") and not game.moons.met.is_empty():
		return "moons"
	return stage


static func lore_entry(game, line: String) -> Dictionary:
	for topic in game.data.lore.topics:
		if topic.words.any(func(w): return Reader._has(line, w)):
			return topic
	return {}


static func lore_text(game, topic: Dictionary) -> String:
	var order: Array = game.data.lore.stages
	var at: int = order.find(lore_stage(game))
	while at >= 0:
		if topic.answers.has(order[at]):
			return topic.answers[order[at]]
		at -= 1
	return game.data.lore.unknown


# The subjects the ship will be asked about, for the console's hint line: only those it can say something of by now.
static func lore_subjects(game) -> Array:
	var woken: bool = _stage(game) == "woken"
	return game.data.lore.topics.filter(func(t): return t.get("hinted", true) and (woken or t.listed == "plain")).map(func(t): return t.label)


static func written(game, said: String) -> String:
	var line: String = Reader.plain(said)
	var told := cold(game, line)
	if told != "":
		return told
	var tip := advice(game, line)
	if not tip.is_empty() and game.data.ship_voice.cues.any(func(w): return Reader._has(line, w)):    # "how do I ...": a way to play
		return tip.answer
	var topics: Array = game.data.ship_voice.topics
	if topics[0].words.any(func(w): return Reader._has(line, w)):      # suspicion comes before names
		return _text(game, topics[0].name)
	var lore: Dictionary = lore_entry(game, line)
	if not lore.is_empty():
		return lore_text(game, lore)
	var general := overview(game, line)
	if general != "":
		return general
	for topic in topics:
		if topic.name == "place" and topic.words.any(func(w): return Reader._has(line, w)):
			return _text(game, "place")
	for person in game.data.crew.values():
		if Array(Reader.plain(person.name).split(" ")).any(func(part): return Reader._has(line, part)):
			return _text(game, "crew")
	for topic in topics:
		if topic.words.any(func(w): return Reader._has(line, w)):
			return _text(game, topic.name)
	return tip.get("answer", "")


# The piece of advice the line is most about, from the words in data/ship_voice.json "advice": the more and the longer the
# phrases found, the better. Empty if nothing in it is a word of any.
static func advice(game, line: String) -> Dictionary:
	var best := {}
	var top := 0
	for entry in game.data.ship_voice.advice:
		var score := 0
		for w in entry.words:
			if Reader._has(line, w):
				score += Reader.plain(w).split(" ", false).size()
		if score > top:
			top = score
			best = entry
	return best


# General questions the ship can answer from its own records, in code: the powers (a line each from the encyclopedia), and how the ship is.
static func overview(game, line: String) -> String:
	var about: Dictionary = game.data.lore.overview
	if about.condition_words.any(func(w): return Reader._has(line, w)):
		return condition(game)
	if not about.words.any(func(w): return Reader._has(line, w)):
		return ""
	var lines: Array = []
	for topic in game.data.lore.topics:
		if topic.get("power", false):
			var text: String = lore_text(game, topic)
			if text != game.data.lore.unknown:
				lines.append(text.get_slice(". ", 0).trim_suffix(".") + ".")
	return about.lead + " ".join(lines) + " Ask about any of them by name." if not lines.is_empty() else about.empty


# How the ship is, from its own state: faults, and the crew's morale.
static func condition(game) -> String:
	var broken: Array = game.data.faults.keys().filter(func(id): return game.faults[id].broken).map(func(id): return game.data.faults[id].name.to_lower())
	var worn: Array = game.data.faults.keys().filter(func(id): return not game.faults[id].broken and game.faults[id].patched).map(func(id): return game.data.faults[id].name.to_lower())
	var said := "Failed: %s." % ", ".join(broken) if not broken.is_empty() else "Nothing has failed."
	if not worn.is_empty():
		said += " Patched, and will fail again: %s." % ", ".join(worn)
	return "%s The crew's morale is %d of 5." % [said, game.morale]


# A written line for open talk, when the model has nothing that will do.
static func fallback(game, said: String) -> String:
	var lines: Array = game.data.ship_voice.open[_stage(game)]
	return lines[(Reader.plain(said).length() + game.history.size()) % lines.size()]


static func _text(game, name: String) -> String:
	for topic in game.data.ship_voice.topics:
		if topic.name == name and topic.has("plain"):
			return topic.get(_stage(game), topic.get("stirring", topic.plain) if stirring(game) else topic.plain)
	if name == "status":
		return " ".join(status(game))
	return _fact(game, name)


static func _fact(game, name: String) -> String:
	var data = game.data
	match name:
		"heat":
			return "Heat %d of %d." % [game.dive.heat, Gifts.heat_max(game)] if not game.dive.is_empty() else "Heat nominal."
		"recycler":
			return "Water recycler: %s." % ("failed" if game.faults.recycler.broken else ("patched" if game.faults.recycler.patched else "working"))
		"hold":
			return "Hold: %d of %d crates used." % [Market.used(game), Market.hold(game)]
		"money":
			var owed := 0
			for debt in game.debts.values():
				owed += debt.owed
			return "Funds: %d cr. Owed: %d cr." % [game.cash, owed]
		"job":
			return "No job in hand." if game.job.is_empty() else "Job in hand: %s." % Words.job(data, game.job.id)
		"place":
			if not game.voyage.is_empty() and game.voyage.to != game.port or game.voyage.get("from", "") == "wreck":
				return "%s to %s. Arrival %s." % ["Under" if not game.dive.is_empty() else "In transit", Words.port(data, game.voyage.to), Words.watch(game.voyage.arrive)]
			return "Position: %s." % Words.port(data, game.port)
		"time":
			return "Day %d, watch %d.%s" % [game.day(), game.watch_of_day() + 1, " Station record disagrees." if stirring(game) else ""]
		"pursuit":
			return "Pursuit: %d of %d." % [game.pursuit, data.rules.pursuit_limit]
		"array":
			if game.dive.is_empty():
				return "EAR: idle. Under, it listens to subspace and to real space."
			var post: String = Dive.on_array(game)
			var who: String = Words.holder(game, post)
			return "EAR: manned. %s on station." % who
	return ""


static func prompt(game, said: String) -> String:
	var text: String = PERSONA + (STIRRING if stirring(game) else "")
	text += "\nSTATUS: %s.\n" % ("in transit between ports" if not game.voyage.is_empty() else "docked")
	for shot in SHOTS:
		text += "\nCaptain: %s\nShip: %s" % shot
	return text + "\nCaptain: %s\nShip:" % said.left(200).replace("\n", " ")


# The model's reply made fit to show, or "" if it will not do.
static func checked(game, reply: String) -> String:
	var kept: Array = []
	var corrections := 0
	var whole: String = reply.strip_edges().trim_prefix("\"").trim_suffix("\"")
	for part in whole.split(". ", false):
		var sentence: String = part.strip_edges().trim_suffix(".")
		if sentence.to_lower().begins_with("correction"):
			corrections += 1
			if not stirring(game) or corrections > 1:
				continue
		kept.append(sentence + ".")
		if kept.size() == 2:
			break
	var out: String = " ".join(kept)
	if out.length() < 3 or out.length() > MOST or out.contains("?") or out.contains("*"):
		return ""
	var line: String = Reader.plain(out)
	for c in line:
		if c >= "0" and c <= "9":
			return ""
	var refused: Array = game.data.ship_voice.refused.duplicate()
	for person in game.data.crew.values():
		refused.append_array(Reader.plain(person.name).split(" "))
	if refused.any(func(w): return Reader._has(line, w)):
		return ""
	for place in game.data.ports.values():       # a place is refused only as a name: "Hollow" is out, "hollow" is a word
		if RegEx.create_from_string("\\b%s\\b" % place.name).search(out) != null:
			return ""
	if RegEx.create_from_string("\\b(sea|seas|harbou?r|sail\\w*|boats?|shore\\w*|anchor\\w*|aground|ashore|voyages?|tide\\w*|waves?)\\b").search(out.to_lower()) != null:
		return ""
	return out
