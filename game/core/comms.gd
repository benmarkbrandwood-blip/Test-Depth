# The ship's calls and Command's (docs/design-draft-endgame.md §6 and §7). Nothing here is saved: what to say next is read
# from the game, and what happened lately is kept by the screen for the session.
extends RefCounted

const Dossier = preload("dossier.gd")
const Passenger = preload("passenger.gd")
const Pods = preload("pods.gd")
const Yards = preload("yards.gd")
const Chord = preload("chord.gd")
const Moons = preload("moons.gd")
const Choir = preload("choir.gd")
const After = preload("after.gd")
const Places = preload("places.gd")


# The ship's own words for the things that happened in one action.
static func from_events(data, events: Array) -> Array:
	var out: Array = []
	for e in events:
		if data.comms.events.has(e.kind) and not data.comms.events[e.kind] in out:
			out.append(data.comms.events[e.kind])
	return out


# The last day anything moved on the live chapter.
static func last_progress(game) -> int:
	var days: Array = [game.chapter.get("day", 0), game.waking.get("day", 0), game.passenger.get("asked", 0), game.passenger.get("assayed", 0), game.passenger.get("done", 0), game.moons.get("day", 0)]
	for f in game.dossier.get("seen", []):
		days.append(f.day)
	days += [game.moons.get("choir", 0), Choir.courier(game).get("day", 0)]
	if After.on(game):
		var s: Dictionary = After.state(game)
		days += [s.day, s.over] + s.favours.values()
		for i in s.list:
			days += i.know.values() + [i.solved]
	return days.max()


static func quiet_days(game) -> int:
	return game.day() - last_progress(game)


# Is there a live chapter, and has the Captain let it lie?
static func overdue(game) -> bool:
	if Chord.freed(game) and not After.on(game):        # the war is won, and nobody is waiting for anything
		return false
	return not game.chapter.is_empty() and game.ending.is_empty() and not game.dossier.is_empty() and not hint(game).is_empty() \
		and quiet_days(game) >= game.data.comms.overdue_days


# The Captain has put the message away: nobody asks again for as long as it takes to fall overdue (kept in game.matters, day put away).
static func put_away(game) -> bool:
	return game.matters.has("put_away") and game.day() - game.matters.put_away < game.data.comms.overdue_days


static func clear(game) -> String:
	if put_away(game):
		return "there's no message to clear"
	game.matters["put_away"] = game.day()
	return ""


# A message buoy waits for a ship that has let the story lie, wherever it docks (the Dock and the bar): {from, lines, place},
# or {}. It says how long it has been, what is wanted and where to go. The Choir send their own about the cold place, once they have
# told the Captain about it. Read from the game like the rest: nothing is saved.
static func buoy(game) -> Dictionary:
	if put_away(game) or not overdue(game) or game.at != "" or not game.voyage.is_empty() or not game.dive.is_empty() or not game.fight.is_empty():
		return {}
	var h := hint(game)
	if h.get("place", "") == game.port:        # already there: the page itself says what to do
		return {}
	var words: Dictionary = game.data.comms.buoy
	var from := "choir" if h.call == "hollow" and Choir.courier(game).has("done") else ("friend" if After.on(game) else "command")
	var quiet := quiet_days(game)
	var n := 0                                 # the longer it has been, the plainer it gets
	while n + 1 < words.after.size() and quiet >= words.after[n + 1]:
		n += 1
	var lines: Array = [words.found[from]]
	lines.append(words[from][n] % quiet if words[from][n].contains("%d") else words[from][n])
	if from == "choir":
		lines.append(words.choir_where)
	elif from == "command" and Moons.can_report(game):       # Brandt can't ask after the Moons before hearing of them
		return {"from": from, "lines": [words.found[from], words.untold], "place": ""}
	else:
		var line: String = game.data.comms.calls[h.call][0]
		lines.append(line % h.args if h.args.size() > 0 else line)
	return {"from": from, "lines": lines, "place": h.get("place", "")}


# The next thing that is wanted, as {call, args, place} or {} when there is nothing to say.
# `errand` false leaves out Command's package, for what comes after it.
static func hint(game, errand := true) -> Dictionary:
	var data = game.data
	if game.chapter.is_empty() or game.ending.is_empty() == false:
		return {}
	if After.on(game):
		var to: Array = After.places(game)
		return {} if to.is_empty() or to.any(func(p): return p.port == game.port) else {"call": "after", "args": [data.ports[to[0].port].name, data.systems[data.system_of(to[0].port)].name], "place": to[0].port}
	if game.dossier.is_empty():
		return {"call": "brief", "args": []} if Dossier.offered(game) else {}
	if not game.dossier.has("closed"):
		var lead: Dictionary = Dossier.leader(game)
		if lead.is_empty():
			return _more(game)
		return {"call": "watch", "args": [lead.name, data.ports[lead.port].name, data.systems[data.system_of(lead.port)].name], "place": lead.port}
	if Passenger.done(game):
		if game.moons.is_empty():
			return {}
		if errand and not Choir.courier(game).is_empty() and not Choir.courier(game).has("done"):
			return {"call": "courier", "args": [], "place": data.choir.place}
		if Moons.met(game, "hollow"):
			var id := Moons.active(game)
			if id == "":
				var world: String = Chord.next(game)
				if world != "":
					return {"call": "chord", "args": [data.ports[world].name, data.systems[data.system_of(world)].name, Chord.released(game).size()], "place": world}
				return {"call": "allmoons", "args": []}
			var m: Dictionary = data.moons.moons[id]
			if Moons.complete(game, id):
				return {"call": "hand", "args": [m.name, data.ports[m.place].name, data.systems[data.system_of(m.place)].name], "place": m.place}
			var now := Moons.current(game, id)
			return {"call": "gather", "args": [m.name, now.what, Moons.progress(game, id), now.need]}
		if not game.moons.met.is_empty():
			return {"call": "others", "args": []}
		var m: Dictionary = data.moons.moons.hollow
		return {"call": "hollow", "args": [], "place": m.place}
	if not game.waking.has("done") or game.passenger.is_empty():
		return {}
	if game.passenger.has("id"):
		return _pods(game) if not "lab" in game.pods else {"call": "assay", "args": []}
	var yard: String = Yards.nearest(game, data.rules.full_yards)
	if game.extra_bay == 0:
		return {"call": "bay", "args": [data.ports[yard].name], "place": yard}
	if not ("brig" in game.pods and "lab" in game.pods):
		return _pods(game)
	for id in data.dossier.leaders:
		if Dossier.holds(game, id):
			var lead: Dictionary = data.dossier.leaders[id]
			return {"call": "take", "args": [lead.name, data.ports[lead.port].name, data.systems[data.system_of(lead.port)].name], "place": lead.port}
	return _more(game)


# The leaders whose files don't hold yet, by name and place.
static func _more(game) -> Dictionary:
	var data = game.data
	var left: Array = Dossier.remaining(game).map(func(id): return "%s at %s" % [data.dossier.leaders[id].name, data.ports[data.dossier.leaders[id].port].name])
	return {"call": "more", "args": [Places.listed(left)]} if not left.is_empty() else {}


# The pods still to be fitted for the one in the brig, and the yard that fits them.
static func _pods(game) -> Dictionary:
	var data = game.data
	var yard: String = Yards.nearest(game, data.rules.full_yards)
	var want: Array = ["brig", "lab"].filter(func(id): return not id in game.pods).map(func(id): return "the " + data.pods[id].name.to_lower())
	return {"call": "pods", "args": [" and ".join(want), data.ports[yard].name], "place": yard}


# Who calls: Command's liaison (0) until the first Moon has been met, then the ship (1), which has taken over.
static func speaker(game) -> int:
	return 1 if not game.moons.get("met", []).is_empty() else 0


# who: 0 Command's liaison, 1 the ship.
static func say(game, who: int) -> String:
	var h := hint(game)
	if h.is_empty():
		return ""
	var line: String = game.data.comms.calls[h.call][who]
	var lead: String = (game.data.comms.overdue_line if who == 0 else game.data.comms.ship_overdue) % quiet_days(game) if overdue(game) else ""
	return lead + (line % h.args if h.args.size() > 0 else line)
