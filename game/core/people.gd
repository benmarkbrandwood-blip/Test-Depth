# Who the Captain has met or heard of, and what is known of them (docs/plan-g67-ways-and-people.md): told by the ship on its console.
# Pure reading, and only of what the player has already been told. It never looks at the spy case, at where a wanted person really
# is, or at who is behind the attacks in Part 2.
extends RefCounted

const Places = preload("places.gd")
const Bounty = preload("bounty.gd")
const Bar = preload("bar.gd")
const Losses = preload("losses.gd")
const Dossier = preload("dossier.gd")
const Moons = preload("moons.gd")
const After = preload("after.gd")
const Mystery = preload("mystery.gd")
const Work = preload("work.gd")

const TRUST := ["Won't speak to you.", "Barely civil with you.", "Wary of you.", "Speaks freely to you."]
const LENDERS := {"vell": "Mother Vell", "dace": "Dace"}
const GROUPS := ["aboard", "command", "leaders", "moons", "after", "bars", "lenders", "charge", "gone"]
const GROUP_NAMES := {"aboard": "Aboard", "command": "From Command", "leaders": "The enemy's leaders", "moons": "The Moons", "after": "From the work since the war",
	"bars": "From the bars", "lenders": "Lenders", "charge": "In charge at places we've docked", "gone": "No longer with us"}


# Everyone who can be spoken of: [{name, group, said}], those nearest the Captain first.
static func known(game) -> Array:
	var out: Array = []
	_crew(game, out)
	_command(game, out)
	_leaders(game, out)
	_moons(game, out)
	if After.on(game):
		_after(game, out)
	_bars(game, out)
	for id in LENDERS:
		_add(out, LENDERS[id], "lenders", _lender(game, id))
	_in_charge(game, out)
	return out


static func _add(out: Array, name: String, group: String, said: String) -> void:
	if not out.any(func(p): return p.name == name):        # somebody known in two ways is told in the first
		out.append({"name": name, "group": group, "said": said})


static func _crew(game, out: Array) -> void:
	var data = game.data
	for post in data.crew:
		var role: String = data.crew[post].role
		var now: String = Losses.holder(game, post)
		if now == post:
			_add(out, data.crew[post].name, "aboard", "%s, your %s. %s" % [data.crew[post].name, role, TRUST[game.trust[post]]])
		else:
			_add(out, data.crew[post].name, "gone", "%s was your %s, and isn't aboard any more. %s" % [data.crew[post].name, role, _left(game, post)])
		if now != post and now != "":
			var c := _hired(data, post, now)
			_add(out, c.name, "aboard", "%s, your %s now. %s" % [c.name, role, c.about])
	for id in game.mercs:
		var m: Dictionary = Losses.merc(data, id)
		_add(out, m.name, "aboard", "%s, a mercenary, and aboard. %s" % [m.name, m.about])
	for id in game.dead:
		for post in data.crew:
			var c := _hired(data, post, id)
			if not c.is_empty():
				_add(out, c.name, "gone", "%s is dead. %s" % [c.name, c.about])


static func _hired(data, post: String, id: String) -> Dictionary:
	for c in data.replacements[post].candidates + data.bar.mercs:
		if c.id == id:
			return c
	return {}


# Why one of the first crew is not here: only what the Captain has been told.
static func _left(game, post: String) -> String:
	if post in game.dead:
		return "Killed in a fight."
	if game.chapter.get("spy", "") == post and game.chapter.outcome in ["exposed", "removed"]:
		return "This was the spy."
	return "You put them under arrest, and they weren't the spy. They left." if post in game.wrong else ""


static func _command(game, out: Array) -> void:
	if game.chapter.is_empty():
		return
	var said := "Orla Brandt, of Command's Deep Office. Sends you Command's orders by message drone, and wants to hear what you find out."
	var who: Dictionary = Dossier.leader(game)
	if not who.is_empty():
		said += " You've been asked to watch %s." % who.name
	elif not Dossier.untold(game).is_empty():
		said += " You've something to report. You can send it from any dock."
	_add(out, "Orla Brandt", "command", said)


static func _leaders(game, out: Array) -> void:
	var data = game.data
	if game.dossier.is_empty():
		return
	for id in data.dossier.leaders:
		var who: Dictionary = data.dossier.leaders[id]
		var seen: Array = game.dossier.seen.filter(func(f): return f.leader == id)
		if seen.is_empty() and not Dossier.open(game, id):
			continue
		var said := "%s, at %s in %s." % [who.name, data.ports[who.port].name, data.systems[data.system_of(who.port)].name]
		if After.on(game):
			said += " %s" % data.after.people[id].about
		if game.passenger.get("id", "") == id:
			said += " You took them, and they've been through our brig." if game.passenger.has("done") else " They're in our brig."
		if seen.is_empty() and game.passenger.get("id", "") != id:
			said += " You haven't anything on them yet."
		elif not seen.is_empty():
			said += " What you've got: " + " ".join(seen.map(func(f): return "(Day %d) %s" % [f.day, data.dossier.facts[id][f.way]]))
			if Dossier.holds(game, id):
				said += " That file holds."
		_add(out, who.name, "leaders", said)


static func _moons(game, out: Array) -> void:
	for id in game.moons.get("heard", []):
		var m: Dictionary = game.data.moons.moons[id]
		if id == "hollow" and not Moons.met(game, id):
			continue                     # not yet named: the ship tells of "the cold place" (ship_voice.gd)
		_add(out, m.name, "moons", "%s is one of the Moons. It keeps to %s, in %s. %s" % [m.name, game.data.ports[m.place].name, game.data.systems[game.data.system_of(m.place)].name,
			"You've met it." if id == "hollow" and Moons.met(game, id) else "It's gone cold, to join Hollow." if Moons.met(game, id) else "You haven't met it yet."])


# Part 2: the eight in the open register, the four from the Fund once the page shows them, and people met in the work.
static func _after(game, out: Array) -> void:
	var a: Dictionary = game.data.after
	var s: Dictionary = After.state(game)
	for id in (After.register(game) if not s.list[0].know.is_empty() else {}):
		var p: Dictionary = a.people[id]
		var said := "%s, at %s. %s" % [p.name, game.data.ports[p.port].name, p.about]
		said += " In the open register: " + "; ".join(Mystery.FACTS.map(func(f): return "%s, %s" % [a.facts[f].name.to_lower(), a.facts[f].values[After.register(game)[id][f]]])) + "."
		for n in s.list.size():
			if s.list[n].named == id:
				said += " This was who was behind %s." % a.incidents[n].title
		if id in After.now(game).ruled:
			said += " It wasn't them this time."
		out.assign(out.filter(func(q): return q.name != p.name))         # the newer account of a leader stands in place of the file
		_add(out, p.name, "after", said)
	if not s.list[0].know.is_empty():
		for id in a.friends:
			var said: String = "%s, from the Mending Fund. %s %s" % [a.friends[id].name, a.friends[id].about, " ".join(Mystery.HABITS.map(func(h): return a.habits[h].values[After.habits_of(game, id)[h]]))]
			for role in s.hands:
				if s.hands[role] == id:
					said += " This was %s." % a.hands.roles[role]
			_add(out, a.friends[id].name, "after", said)
	var done: Array = _steps_done(game)
	for pair in game.data.work.names:
		var last: String = pair[0].get_slice(" ", pair[0].get_slice_count(" ") - 1)
		if game.data.work.names.filter(func(q): return q[0].ends_with(last)).size() > 1:       # two of one family
			last = pair[0] if pair[0].begins_with("Mrs ") else pair[0].get_slice(" ", 0)
		for step in done:
			if JSON.stringify(step).contains(last):
				_add(out, pair[0], "after", "%s: %s. You came across them over \"%s\"." % [pair[0], pair[1], step.title])
				break


# The steps of the work that have been done so far, in the order of the story.
static func _steps_done(game) -> Array:
	var s: Dictionary = After.state(game)
	if not s.has("work"):
		return []
	var all: Dictionary = game.data.work.strands
	var over: Array = range(After.solved_count(game)).map(func(n): return "mend%d" % n)
	if not s.hands.values().has(""):
		over.append("orders")
	for step in After.YARD:
		if s.fin >= step:
			over.append(After.YARD[step])
	var out: Array = []
	for id in over:
		for n in all[id].stages.size():
			var here: bool = Work.on(game) and s.work.strand == id
			if here and n > s.work.stage:
				break
			for i in all[id].stages[n].size():
				if not here or n < s.work.stage or i in s.work.done:
					out.append(all[id].stages[n][i])
	return out


static func _bars(game, out: Array) -> void:
	var data = game.data
	var place := func(p): return data.ports[p].name
	if not game.warrant.is_empty():
		var w: Dictionary = Bounty.entry(game, game.warrant.id)
		var seen: Array = [game.warrant.seen_a] if game.warrant.seen_a == game.warrant.seen_b else [game.warrant.seen_a, game.warrant.seen_b]
		_add(out, w.name, "bars", "%s, who %s. You've taken the job of finding them for somebody at %s. Last heard of at %s." % [w.name, w.crime, place.call(w.from), " or ".join(seen.map(func(i): return place.call(w.hides[i])))])
	if not game.prisoner.is_empty():
		var w: Dictionary = Bounty.entry(game, game.prisoner.id)
		_add(out, w.name, "bars", "%s, who %s. %s" % [w.name, w.crime, ("Dead. You can claim the money at %s." if Bounty.kind(w) == "mark" else "Under guard aboard, to be handed over at %s.") % place.call(w.from)])
	for kind in (Bounty.KINDS if Bar.here(game) else []):
		var w: Dictionary = Bounty.offered(game, kind)
		if not w.is_empty():
			_add(out, w.name, "bars", "%s, who %s. Somebody in the bar here is paying to have them found." % [w.name, w.crime])
	for id in game.times:
		for h in data.bounty.warrants.size():
			var w: Dictionary = data.bounty.warrants[h]
			if w.id == id:
				for n in int(game.times[id]):
					var then: Dictionary = w if n == 0 else Bounty._next(game, w, h, n)
					_add(out, then.name, "bars", "%s, who %s. That was a job from %s, and it's closed." % [then.name, then.crime, place.call(w.from)])
	var hand: String = Losses.for_hire(game) if Bar.here(game) and Bar.venue(game) == "bar" else ""
	if hand != "":
		var m: Dictionary = Losses.merc(data, hand)
		_add(out, m.name, "bars", "%s, a mercenary looking for work here. %s" % [m.name, m.about])


static func _lender(game, id: String) -> String:
	var said := "%s lends money, and takes it back at %s." % [LENDERS[id], Places.listed(game.data.rules.repay_at[id].map(func(p): return game.data.ports[p].name))]
	if game.debts.has(id):
		return said + " We owe %d cr, due by day %d." % [game.debts[id].owed, game.debts[id].due]
	return said + " We don't owe anything there."


# Whoever is in charge of each place the ship can speak of. Where the ship has docked they come up in the list; the rest are told if asked for by name.
static func _in_charge(game, out: Array) -> void:
	var been := visited(game)
	for p in Places.known(game):
		var told: Dictionary = game.data.places.places[p]
		if told.has("who"):
			_add(out, told.who, "charge" if p in been else "", "At %s, in %s: %s" % [game.data.ports[p].name, game.data.systems[game.data.system_of(p)].name, told.ruler])


static func visited(game) -> Array:
	var out: Array = [game.port]
	for a in game.history:
		if a.type == "travel" and not a.to in out and (game.voyage.is_empty() or a.to != game.voyage.to):
			out.append(a.to)
	return out


# What each post is called when somebody asks for "the engineer".
const ROLES := {"rauth": ["first officer"], "teller": ["chief engineer", "engineer"], "kovac": ["navigator"], "okoye": ["security", "security officer"]}


static func crew_all(game) -> String:
	return "\n".join(known(game).filter(func(p): return p.group == "aboard").map(func(p): return p.said))


# "Who do we know?": the names, by how they are known.
static func roll(game) -> String:
	var all := known(game)
	var out := PackedStringArray()
	for g in GROUPS:
		var names: Array = all.filter(func(p): return p.group == g).map(func(p): return p.name)
		if not names.is_empty():
			out.append("%s: %s." % [GROUP_NAMES[g], ", ".join(names)])
	return "\n".join(out) + "\nAsk me about any of them by name."
