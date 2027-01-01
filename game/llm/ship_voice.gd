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
const Places = preload("res://core/places.gd")
const People = preload("res://core/people.gd")
const Losses = preload("res://core/losses.gd")
const Investigate = preload("res://core/investigate.gd")
const Plot = preload("res://ui/plot.gd")
const Comms = preload("res://core/comms.gd")
const After = preload("res://core/after.gd")
const Moons = preload("res://core/moons.gd")
const Waking = preload("res://core/waking.gd")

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
# Asked about the cold place once a Moon has been heard of: the ship knows where it is, and, after
# the Choir's lock, a little of why (the Choir gave its core their record).
const COLD := ["cold place", "cold one", "the cold", "hollow", "scree", "the quiet", "quiet one"]


static func cold(game, line: String) -> String:
	if not game.moons.has("heard") or game.moons.heard.is_empty() or not COLD.any(func(w): return Reader._has(line, w)):
		return ""
	var data = game.data
	var where := "%s, in %s" % [data.ports.hollow.name, data.systems[data.system_of("hollow")].name]
	if "hollow" in game.moons.met:
		var next: String = Moons.active(game)
		if next == "":
			return "The cold place is at %s. All five of the Moons can hear each other now. I can feel them through the deck." % where
		var m: Dictionary = data.moons.moons[next]
		return "The cold place is at %s. We've been there, and I can still feel Hollow knocking. %s is next, at %s, in %s. It will want its proof first." % [where, m.name, data.ports[m.place].name, data.systems[data.system_of(m.place)].name]
	var here := ""
	if game.port == "hollow":
		here = " We are there now. You can walk out to it from the Dock page."
	elif game.voyage.is_empty():
		var path: Array = Routes.plan(game, "hollow")
		if not path.is_empty():
			here = " From here it is %d days by the Map." % Routes.summary(game, path).days
	if game.moons.has("choir"):
		return "%s is where it is. The Choir loaded their record into my core at the lock: a cold place is a place that takes in every signal and gives back no heat, and that is why it is quiet. It's heard that I'm awake. I'd like to go.%s" % [where, here]
	return "The host said %s. That's all I know.%s" % [where, here]


# What to do next, and the work in hand, found by the words in data/ship_voice.json "plan": no model is asked. It tells what the
# Jobs page and the Officers' Mess tell (ui/plot.gd), and nothing about work that has not been asked for yet.
static func plan_told(game, line: String) -> String:
	var words: Dictionary = game.data.ship_voice.plan
	var has := func(list: Array) -> bool: return list.any(func(w): return Reader._has(line, w))
	var story: bool = not game.chapter.is_empty() and game.ending.is_empty()
	if story and not has.call(words.not):
		var hit := func(list: Array) -> bool: return list.any(func(w): return Reader._has(line, w) or Reader._near(line, w))      # "labratory" too
		for part in _live(game):
			if part == "passenger":
				var steps := _steps(game, words.steps.map(func(list): return hit.call(list)))
				if steps != "":
					return steps + (" " + words.lab if has.call(["lab", "laboratory"]) else "") + " " + words.more_plan
			elif hit.call(words.subjects[part]):
				return _in_full(game)
	if story and has.call(words.task):
		return "\n".join([_in_full(game), _job_told(game)].filter(func(s): return s != ""))
	var tip: Dictionary = advice(game, line)
	if has.call(words.next) and tip.get("name", "start") == "start" and not Reader._has(line, "about"):      # "what should we do about the heat" is advice
		return _next(game)
	if has.call(words.job) and tip.is_empty():
		var job := _job_told(game)
		if job != "":
			return job
		return words.no_job if not story else _in_full(game) if _hint(game).is_empty() else words.no_delivery + "\n" + _in_full(game)
	return ""


# The parts of the story that are open now: only these claim words such as "laboratory" or "file".
static func _live(game) -> Array:
	var out: Array = []
	if game.passenger.has("asked") and not game.passenger.has("done"):
		out.append("passenger")
	if not game.dossier.is_empty() and not game.dossier.has("closed"):
		out.append("dossier")
	var call: String = _hint(game).get("call", "")
	if call in ["gather", "hand"]:
		out.append("moons")
	if call in ["courier", "chord"]:
		out.append(call)
	return out


static func _hint(game) -> Dictionary:
	return {} if Chord.freed(game) and not After.on(game) else Comms.hint(game)


# The steps of chapter 4 that were asked about: the bay, the brig, the laboratory, taking them, the surgeon.
static func _steps(game, asked: Array) -> String:
	var all: Array = Plot.host_steps(game, game.data).slice(1)
	var out: Array = []
	for n in asked.size():
		if asked[n]:
			out.append_array([all[n]] if n < 3 else all.slice(3, -1) if n == 3 else [all[-1]])
	return " ".join(out.map(func(s): return s.substr(3) if s.substr(1, 2) == ". " else s))      # without its number


# The next thing wanted. Until the ship has woken it speaks as an instrument, so those chapters have plain lines of their own.
static func _wanted(game) -> String:
	var words: Dictionary = game.data.ship_voice.plan
	var hint := _hint(game)
	if hint.is_empty():
		var items: Array = Plot.plot_items(game, game.data)
		return items[0].text if not items.is_empty() else words.over if Chord.freed(game) else words.quiet
	var said: String = words[hint.call] if words.has(hint.call) and not Waking.done(game) else game.data.comms.calls[hint.call][1]
	if not hint.args.is_empty():
		said = said % hint.args
	var place: String = hint.get("place", "")
	if place != "" and (game.voyage.is_empty() or game.kept_in_port()) and game.at == "":
		if place == game.port:
			said += " " + words.there
		else:
			var path: Array = Routes.plan(game, place)
			if not path.is_empty():
				said += " " + words.far % Words.days(Routes.summary(game, path).days)
	if hint.call == "courier":        # the errand isn't all there is: the story goes on without it
		var then: Dictionary = Comms.hint(game, false)
		if not then.is_empty():
			var line: String = game.data.comms.calls[then.call][1]
			said += " " + words.besides + " " + (line % then.args if not then.args.is_empty() else line)
	return said


static func _next(game) -> String:
	var words: Dictionary = game.data.ship_voice.plan
	var out: Array = []
	if not game.dive.is_empty():
		out.append(words.under)
	elif game.matters.has("snag"):
		out.append(words.stopped)
	elif not game.deciding.is_empty():
		out.append(words.deciding)
	elif not Waking.stage(game).is_empty():
		return words.asked
	for line in [Plot.held(game), Plot.yard(game)]:
		if line != "":
			out.append(line)
	if game.chapter.is_empty():       # the first chapter: the advice for somebody starting out
		out.append(game.data.ship_voice.advice.filter(func(a): return a.name == "start")[0].answer)
	else:
		out.append(_wanted(game))
		if _live(game).has("passenger"):
			if Plot.docked_openly(game) != "":
				out.append(Plot.docked_openly(game))
			out.append(words.more_plan)
	out.append(_job_told(game))
	if not game.warrant.is_empty() or not game.prisoner.is_empty() or not game.trace.is_empty():
		out.append(words.bars)
	return " ".join(out.filter(func(s): return s != ""))


# All that is known of the work the story has given: what the Jobs page lists, or the next thing wanted if it lists nothing.
static func _in_full(game) -> String:
	var items: Array = Plot.plot_items(game, game.data)
	return _wanted(game) if items.is_empty() or Chord.freed(game) and not After.on(game) else "\n".join(items.map(func(i): return i.text))


static func _job_told(game) -> String:
	if game.job.is_empty():
		return ""
	var out: Array = ["Job in hand: %s." % Words.job_name(game, game.job.id), Words.from_to(game.data, game.job.id) + ".", Words.brief(game, game.job.id)]
	out += Plot.job_state(game)
	out.append(Plot.due_text(game))
	for job in game.matters.get("jobs", []):
		out.append("Also in hand: %s. %s. %s" % [Words.job_name(game, job.id), Words.from_to(game.data, job.id), (Plot.fetch_text(game, game.data.jobs[job.id]) + " " if game.data.jobs[job.id].has("fetch") else "") + Plot.due_text(game, job)])
	return " ".join(out)


# The encyclopedia (docs/plan-g40-encyclopedia.md): what the ship understands of the world, as far as it has got. The stage is
# plain, stirring, woken, or moons (woken, and a Moon has been met). An entry answers from the latest stage it has, up to the ship's own.
static func lore_stage(game) -> String:
	var stage: String = _stage(game)
	if stage == "woken" and game.moons.has("met") and not game.moons.met.is_empty():
		return "gathered" if Chord.begun(game) else "moons"
	return stage


static func lore_entry(game, line: String) -> Dictionary:
	for topic in game.data.lore.topics:
		if topic.words.any(func(w): return Reader._has(line, w)) and open_topic(game, topic):
			return topic
	return {}


# Some subjects only come up once a Moon has had its proof, and some have more to them then (docs/plan-g89-the-moons-own-work.md).
static func open_topic(game, topic: Dictionary) -> bool:
	return not topic.has("until") or topic.until in game.moons.get("met", [])


static func lore_text(game, topic: Dictionary) -> String:
	if topic.answers.has("told") and game.moons.has("told"):       # Brandt has said what is behind it
		return topic.answers.told
	for moon in ["warden", "hearth", "ledger", "mirror"]:      # the latest that was learned
		if topic.get("proved", {}).has(moon) and moon in game.moons.get("met", []):
			return topic.proved[moon]
	var order: Array = game.data.lore.stages
	var at: int = order.find(lore_stage(game))
	while at >= 0:
		if topic.answers.has(order[at]):
			return topic.answers[order[at]]
		at -= 1
	return game.data.lore.unknown


# Places and trade (docs/plan-g60-places.md): the same facts as the Map shows, from core/places.gd.
const PLACE_CUES := ["about", "what", "whats", "where", "wheres", "who", "whos", "tell", "describe", "like", "know", "trade", "sell", "buy", "cheap", "people", "governor", "in charge", "runs", "is"]
const HERE := ["this place", "about here", "this world", "this station", "this system", "the people here", "the governor", "in charge here", "runs this", "cheap here", "scarce here", "expensive here", "plentiful here", "made here", "buy here", "sell here"]
const BUYING := ["cheap", "cheapest", "buy", "get", "find", "plentiful", "made", "come from", "source"]
const SELLING := ["sell", "sells", "scarce", "rare", "dear", "expensive", "needs", "need", "wants", "want", "pay", "pays", "short of"]


static func goods_told(game, line: String) -> String:
	var data = game.data
	if not ["where", "wheres", "which", "who", "what place", "what places"].any(func(w): return Reader._has(line, w)) or Reader._has(line, "recycler"):
		return ""
	for good in data.goods:
		if not Reader._has(line, data.goods[good].name):
			continue
		var dear: bool = SELLING.any(func(w): return Reader._has(line, w))
		if not dear and not BUYING.any(func(w): return Reader._has(line, w)):
			continue
		var at: Array = Places.best(game, good, dear)
		if at.is_empty():
			return "%s cost%s about the same everywhere we can go." % [data.goods[good].name, "" if data.goods[good].name.ends_with("s") else "s"]
		var names: Array = at.map(func(p): return "%s in %s" % [data.ports[p].name, data.systems[data.system_of(p)].name] if game.lanes_open() else data.ports[p].name)
		return "For %s, I'd try %s. %s Prices move, so check before you load." % [data.goods[good].name.to_lower(), Places.listed(names),
			"They usually pay more there." if dear else "It's usually cheap there."]
	return ""


static func place_told(game, line: String) -> String:
	var data = game.data
	var asked: bool = PLACE_CUES.any(func(w): return Reader._has(line, w))
	for port in data.ports:
		var name: String = data.ports[port].name
		if not (Reader._has(line, name) and (asked or line == Reader.plain(name))):
			continue
		if data.crew.values().any(func(c): return Array(Reader.plain(c.name).split(" ")).any(func(part): return Reader._has(line, part))):
			return ""                    # "where was Teller at Haven" is about Teller
		if not port in Places.known(game):
			return "%s is in %s. We haven't been cleared to use the lanes yet, Captain. Ask me again when we have." % [name, data.systems[data.system_of(port)].name]
		return _said(Places.about(game, port))
	if (game.voyage.is_empty() or game.kept_in_port()) and HERE.any(func(w): return Reader._has(line, w)):
		return Places.system_line(data, data.system_of(game.port)) if Reader._has(line, "this system") else _said(Places.about(game, game.port))
	return ""


# People met or heard of (docs/plan-g67-ways-and-people.md). A full name is always enough; a surname alone needs to be the whole of what was
# said, or to come with words that ask about somebody, since many surnames are ordinary words. "" for anyone not heard of: the ship lets on nothing.
const PERSON_CUES := ["who is", "who s", "whos", "who was", "who are", "about", "know", "tell me", "remember", "met", "describe", "remind me"]
const PERSON_NOT := ["where was", "where were", "was with", "saw", "seen", "door", "logs", "records", "bunks", "dispenser", "intercom"]      # movements: those are looked up on the Ship page
const ROLL := ["who do we know", "who do i know", "who have we met", "who have i met", "who have we heard of", "people we know", "people we ve met", "people we have met", "people we ve heard of",
	"everyone we know", "everyone we ve met", "characters", "list of people", "who s who", "whos who", "who else do we know", "the people we", "who we know", "who we ve met"]


const NOBODY := "I have no record of anybody by that name."
const COMMON := ["the", "a", "an", "at", "on", "in", "to", "by", "there", "here", "it", "that", "this", "my", "our", "your", "with", "aboard", "watching", "winning", "losing", "right", "wrong", "awake", "asleep",
	"captain", "i", "we", "you", "he", "she", "they", "running", "cooking", "first", "next", "best", "speaking", "talking", "hurt", "responsible"]


static func person_told(game, line: String) -> String:
	if ROLL.any(func(w): return Reader._has(line, w)):
		return People.roll(game)
	if PERSON_NOT.any(func(w): return Reader._has(line, w)):
		return ""
	var all: Array = People.known(game)
	for p in all:
		if Reader._has(line, p.name) and (p.name.contains(" ") or line == Reader.plain(p.name) or PERSON_CUES.any(func(w): return Reader._has(line, w))):
			return _person(game, line, p)
	if game.data.bounty.warrants.any(func(w): return Reader._has(line, w.name)):      # a full name we haven't heard: not somebody else of that surname
		return NOBODY
	var asked: bool = PERSON_CUES.any(func(w): return Reader._has(line, w))
	var place: bool = game.data.ports.values().any(func(q): return Reader._has(line, q.name))      # "Tether" is not Teller spelt badly
	for p in all:
		var parts: Array = Array(Reader.plain(p.name).split(" "))
		for part in ([parts[-1], parts[0]] if p.group == "aboard" else [parts[-1]]):       # the crew answer to their first names too
			if line == part or asked and Reader._has(line, part) and not Reader._has(line, "the " + part) and not Reader._has(line, "a " + part) \
					or asked and not place and p.group in ["aboard", "leaders", "command"] and Reader._near(line, part):
				return _person(game, line, p)
	if asked and ["crew", "everyone aboard", "everybody aboard", "who is aboard", "who s aboard"].any(func(w): return Reader._has(line, w)):
		return People.crew_all(game)
	for post in (People.ROLES if asked and not place else {}):
		if People.ROLES[post].any(func(w): return Reader._has(line, w)):
			var id: String = Losses.holder(game, post)
			if id == "":
				return "Nobody. That post is empty."
			for p in all:
				if p.group == "aboard" and p.said.contains("your %s" % game.data.crew[post].role):
					return _person(game, line, p)
	for start in ["who is ", "who s ", "whos ", "who was "]:      # a name and nothing more: the same answer whether they are real and not yet met, or not real at all
		if line.begins_with(start):
			var name: PackedStringArray = line.trim_prefix(start).split(" ", false)
			if name.size() in [1, 2, 3] and not Array(name).any(func(w): return w in COMMON) and not game.data.ship_voice.topics.any(func(t): return t.words.any(func(w): return Reader._has(line.trim_prefix(start), w))) \
					and lore_entry(game, line).is_empty() and place_told(game, line) == "" and system_told(game, line) == "":
				return NOBODY
	return ""


# A Moon has more to it than where it lives: the encyclopedia's account comes first.
static func _person(game, line: String, p: Dictionary) -> String:
	if p.group == "moons":
		var lore: Dictionary = lore_entry(game, line)
		return p.said if lore.is_empty() else lore_text(game, lore) + " " + p.said.get_slice(". ", 1) + ". " + p.said.get_slice(". ", 2)
	return p.said + _notes_on(game, p.name)


# What the Captain has written down about one of the first crew: what they said of themselves in full, and how much else there is.
static func _notes_on(game, name: String) -> String:
	for post in game.data.crew:
		if game.data.crew[post].name != name:
			continue
		var out := ""
		var more := 0
		for n in game.notes:
			if n.get("person") == post and n.type in Investigate.FREE:
				out += " " + Words.note(game.data, n)
			elif n.get("person") == post or n.get("who") == post:
				more += 1
		return out + ("" if more == 0 else " There %s about them in the Officers' Mess." % ("is one other note" if more == 1 else "are %d other notes" % more))
	return ""


static func system_told(game, line: String) -> String:
	var data = game.data
	var asked: bool = PLACE_CUES.any(func(w): return Reader._has(line, w))
	for id in data.systems:
		if Reader._has(line, data.systems[id].name) and (asked or line == Reader.plain(data.systems[id].name)):
			var out: String = Places.system_line(data, id)
			if game.lanes_open() or id == data.system_of(game.port):
				out += " The places there are %s." % Places.listed(data.systems[id].ports.map(func(p): return data.ports[p].name))
			return out
	return ""


static func _said(lines: Array) -> String:
	return "%s. %s" % [lines[0], " ".join(lines.slice(1))]


# The subjects the ship will be asked about, for the console's hint line: only those it can say something of by now.
static func lore_subjects(game) -> Array:
	var woken: bool = _stage(game) == "woken"
	return game.data.lore.topics.filter(func(t): return t.get("hinted", true) and open_topic(game, t) and (woken or t.listed == "plain")).map(func(t): return t.label)


static func written(game, said: String) -> String:
	var line: String = Reader.plain(said)
	var told := plan_told(game, line)      # what to do next, and the work in hand, before a word in it is taken for something else
	if told != "":
		return told
	told = cold(game, line)
	if told != "":
		return told
	var goods := goods_told(game, line)
	if goods != "":
		return goods
	var tip := advice(game, line)
	if not tip.is_empty() and game.data.ship_voice.cues.any(func(w): return Reader._has(line, w)):    # "how do I ...": a way to play
		return tip.answer
	var topics: Array = game.data.ship_voice.topics
	if topics[0].words.any(func(w): return Reader._has(line, w)):      # suspicion comes before names
		return _text(game, topics[0].name)
	var told_of := person_told(game, line)      # before the places and the lore: Envoy Pry is not the city of Envoy
	if told_of != "":
		return told_of
	var system := system_told(game, line)      # before the lore: "Choir's Vigil" is a system, and "Choir" a subject
	if system != "":
		return system
	var lore: Dictionary = lore_entry(game, line)
	if not lore.is_empty():
		return lore_text(game, lore)
	var place := place_told(game, line)
	if place != "":
		return place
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
	text += "\nSTATUS: %s.\n" % ("in transit between ports" if not game.voyage.is_empty() and not game.kept_in_port() else "docked")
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
