# What the Captain has been asked to do and how far it has got, in words: for the Dock, the Jobs page, the Officers' Mess and
# the ship's console, so that they all say the same (docs/plan-g75-the-ship-knows-the-plan.md). Nothing here changes the game.
extends RefCounted

const Words = preload("words.gd")
const Jobs = preload("res://core/jobs.gd")
const Faults = preload("res://core/faults.gd")
const Dossier = preload("res://core/dossier.gd")
const Passenger = preload("res://core/passenger.gd")
const Choir = preload("res://core/choir.gd")
const Moons = preload("res://core/moons.gd")
const Tracking = preload("res://core/tracking.gd")
const Bounty = preload("res://core/bounty.gd")
const Chord = preload("res://core/chord.gd")
const After = preload("res://core/after.gd")
const Pods = preload("res://core/pods.gd")
const Yards = preload("res://core/yards.gd")
const Routes = preload("res://core/routes.gd")
const Places = preload("res://core/places.gd")
const World = preload("res://core/world.gd")
const Hack = preload("res://core/hack.gd")
const Bar = preload("res://core/bar.gd")
const Expedition = preload("res://core/expedition.gd")


# Command's and the Moons' work once taken on, with where it is to be done, so that it is not forgotten.
# The work of the story in hand, each with the place it is to be done (or "").
static func plot_items(game, data) -> Array:
	var items: Array = []
	for p in After.places(game):
		items.append({"title": p.title, "text": "There's something to look into at %s, in %s. The New World page has what you know so far." % [Words.port(data, p.port), data.systems[data.system_of(p.port)].name], "port": p.port})
	if not Choir.courier(game).is_empty() and not Choir.courier(game).has("done"):
		items.append({"title": "Command's package for Cantor", "text": "Take it to Cantor, in Choir's Vigil. If you arrive openly, you'll meet the Choir, and they'll take it at the lock. If you run silent, you can deliver it quietly. You'll be paid %d cr, and the Choir will tell you something that Command wants to know." % data.choir.pay, "port": data.choir.place})
	if game.passenger.has("asked") and not Passenger.done(game):
		items.append({"title": "One of them, alive", "text": "\n".join(host_steps(game, data)), "port": host_next(game, data)})
	if Moons.begun(game) and not Moons.met(game, "hollow"):
		items.append({"title": "The cold place", "text": "Something at Scree, in Ashfall, will talk to a ship that listens. Go there, and walk out over the ice to the old relay. The ship thinks it knows how to make the parasites let go.", "port": data.moons.moons.hollow.place})
	var on: String = Moons.active(game)
	if on != "":
		var m: Dictionary = data.moons.moons[on]
		if Moons.complete(game, on):
			items.append({"title": "%s is waiting" % m.name, "text": "You have what it asked for. Take it to %s." % Words.port(data, m.place), "port": m.place})
		else:
			var now: Dictionary = Moons.current(game, on)
			items.append({"title": "%s's trial" % m.name, "text": "%s%s, %d of %d. %s" % [now.what.left(1).to_upper(), now.what.substr(1), Moons.progress(game, on), now.need, now.ask] + (" " + work_places(game, data) if work_places(game, data) != "" else "") + " When you have everything it wants, go to %s, in %s." % [Words.port(data, m.place), data.systems[data.system_of(m.place)].name], "port": Hack.unread(game)[0] if not Hack.unread(game).is_empty() else "", "moon": 1})
	if Moons.met(game, "hollow") and not game.moons.has("told") and not Chord.freed(game):
		items.append({"title": "A report for Brandt", "text": "Brandt doesn't know yet what you found at Scree. You can send a few lines by message drone, from the Dock page, wherever you're docked.", "port": ""})
	if Moons.to_tell(game) != "":
		items.append({"title": "A report for Brandt", "text": data.comms.reports[Moons.to_tell(game)].ask + " You can send it by message drone, from the Dock page, wherever you're docked.", "port": ""})
	var world: String = Chord.next(game)
	if world != "":
		items.append({"title": "The seven worlds", "text": "Released %d of 7. The next is %s, in %s, but you can do them in any order: the Dock page lists them. Come in by running silent, with %d cr to charge the core, and hold still under the hunter until the note is out.%s" % [Chord.released(game).size(), Words.port(data, world), data.systems[data.system_of(world)].name, data.chord.cost, " " + data.chord.last.ahead if Chord.final(game) else ""], "port": world})
	return items


# One of the crew says which work here, or in hand, would do for the Moon's trial, by name, or else where to go for some.
static func work_here(game, data) -> String:
	var kinds: Array = Moons.wants(game)
	if kinds.is_empty():
		return ""
	var moon: String = data.moons.moons[Moons.active(game)].name
	var who: String = Jobs.navigator(game)
	var said := ""
	var hand: Array = Jobs.held(game).filter(func(j): return Moons.wants_job(game, j.id))
	var offers: Array = Jobs.candidates(game).filter(func(o): return Moons.wants_job(game, o.id)) if game.voyage.is_empty() and game.at == "" else []
	if "trace_paid" in kinds and not game.trace.is_empty() and game.trace.heard == 1:
		var t: Dictionary = Tracking.entry(game, game.trace.id)
		said = "We've got what %s asked for, Captain: we know where the %s goes, and what it says. It only counts once we've reported it. %s Or we can send it to Command, from any dock." % [moon, t.ship, "Your client's in the bar here." if t.from == game.port else "Your client's in the bar at %s." % Words.port(data, t.from)]
	elif "trace_paid" in kinds and not game.trace.is_empty():
		said = "Following the %s will do for %s, Captain. It'll count once we've reported what we heard." % [Tracking.entry(game, game.trace.id).ship, moon]
	elif not hand.is_empty():
		said = "The job we've got in hand will do for %s, Captain: %s." % [moon, Words.job_name(game, hand[0].id)]
	elif "trace_paid" in kinds and not Tracking.offered(game).is_empty():
		said = "Somebody in the bar here wants a ship followed, Captain: the %s. That's just what %s asked for. It's in the bar, not with the other jobs." % [Tracking.offered(game).ship, moon]
	elif "prisoner_taken" in kinds and not game.warrant.is_empty() and Bounty.kind(Bounty.entry(game, game.warrant.id)) == "":
		said = "We're after %s already, Captain. Take them alive and keep them aboard, and that's what %s asked for." % [Bounty.entry(game, game.warrant.id).name, moon]
	elif "prisoner_taken" in kinds and not Bounty.offered(game).is_empty():
		said = "There's a warrant in the bar here, Captain, for %s. Bring them back alive, and that's what %s asked for." % [Bounty.offered(game).name, moon]
	elif not offers.is_empty():
		var job: String = Words.job_name(game, offers[0].id)
		var to: String = Words.port(data, offers[0].to_port)
		said = "There's a job here that would do for %s, Captain: %s%s." % [moon, job, "" if job.contains(to) else ", to " + to]
	elif "took" in kinds and _docked(game) and Expedition.kind_of(game) == "relic" and Expedition.why_not_survey(game) == "":
		said = "There may be a relic here, Captain, and %s wants one. We could send a landing party." % moon
	else:
		said = _go_on(game, data, moon)
	return "" if said == "" else "%s: \"%s\"" % [Words.person(data, who) if who != "" else "The Navigator", said]


# Where the ship should go in, or when it can try here again.
static func _archives(game, data) -> String:
	if not _docked(game):
		return ""
	if Hack.can_break_in(game):
		return "This is one of the places, Captain. The ship can go in as soon as you say so."
	var next := next_work(game)
	if next.is_empty():
		return ""
	if next.port == game.port:
		return "They're watching for us here now, Captain. We could try again in %s." % Words.days(next.days)
	return "The next archive is at %s, in %s, Captain. We could go in there in %s." % [Words.port(data, next.port), data.systems[data.system_of(next.port)].name, Words.days(next.days)]


static func _docked(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.dive.is_empty() and game.fight.is_empty()


# Nothing here will do for the Moon: wait, if such work comes round here sooner than the ship could be anywhere else that has it, or
# go to the nearest place that will have some when the ship gets there.
static func _go_on(game, data, moon: String) -> String:
	if "orders_caught" in Moons.wants(game):
		if not _docked(game):
			return ""
		var to: String = data.moons.moons[Moons.active(game)].place
		return "We don't need to look for a job, Captain. The drones will come to us, between one world and the next. %s" % ("Any trip will do." if game.port == to else "I'd set off for %s, and keep listening on the way." % Words.port(data, to))
	if "archive_read" in Moons.wants(game):
		return _archives(game, data)
	var next := next_work(game)
	if next.is_empty():
		return "Nobody's told us yet where relics have been found, Captain, and %s wants them. Somebody in a bar may know." % moon if "took" in Moons.wants(game) and _docked(game) else ""
	if next.days == 0:
		return ""
	if next.port == game.port:
		return "There's nothing here for %s today, Captain, but there will be if we wait %s." % [moon, Words.days(next.days)]
	return "There's nothing here that will do for %s, Captain. The nearest place that has something is %s, in %s, %s away." % [moon, Words.port(data, next.port), data.systems[data.system_of(next.port)].name, Words.days(next.days)] \
		+ (" Somebody in a bar may know of a nearer one." if "took" in Moons.wants(game) and not Bar.unfound(game).is_empty() else "")


# The same, in a few words, for the ship to say on any page.
static func next_short(game, data) -> String:
	if Moons.wants(game).is_empty() or not Moons.work_in_hand(game).is_empty():
		return ""
	var next := next_work(game)
	if next.is_empty() or next.days == 0:
		return ""
	return " There'll be work for it here in %s." % Words.days(next.days) if next.port == game.port else " The nearest work for it is at %s, %s away." % [Words.port(data, next.port), Words.days(next.days)]


# Where the ship could soonest have work that counts for the trial: {port, days}, with `days` 0 when it is here now. {} if nowhere is known.
static func next_work(game) -> Dictionary:
	if not _docked(game):
		return {}
	var from := work_from(game)
	var best := {}
	var ways: Dictionary = Routes.ways(game)
	ways[game.port] = []
	for place in from:
		if not ways.has(place):
			continue
		var days: int = maxi(Routes.summary(game, ways[place]).days, from[place] - game.day())
		if best.is_empty() or days < best.days or days == best.days and place == game.port:
			best = {"port": place, "days": days}
	return best


# {place: the first day on which it has work that counts}: jobs, ships to follow, warrants, and relic sites that have been heard of.
static func work_from(game) -> Dictionary:
	var data = game.data
	var kinds: Array = Moons.wants(game)
	var out := {}
	var add := func(place: String, day: int) -> void:
		out[place] = mini(out.get(place, 1 << 30), maxi(day, game.day()))
	for j in data.jobs.values():
		if Moons.helps(j, kinds) and not Jobs._closed(game, j.from_port) and not Jobs._closed(game, j.to_port) and not Faults.blocks_job(game, j) \
				and (not j.get("bar", false) or j.id in game.heard) and (not j.get("intercept", false) or Jobs.knows_drones(game)) and World.picketed(game, j.from_port, j.to_port) == j.get("blockade", false):
			add.call(j.from_port, game.taken.get(j.id, -1000) + data.rules.job_renew_days)
	for p in Hack.unread(game):
		add.call(p, Hack.shut_until(game, p))
	if "trace_paid" in kinds:
		for t in data.tracking.traces:
			add.call(t.from, game.served.get(t.id, -1000) + data.tracking.again)
	if "prisoner_taken" in kinds:
		for w in data.bounty.warrants:
			if Bounty.kind(w) == "" and Bounty.can_hold(game, w):
				add.call(w.from, game.served.get(w.id, -1000) + w.again)
	if "took" in kinds:
		for place in data.expeditions.kinds.relic.places:
			if Expedition.heard_of(game, place):
				add.call(place, game.surveyed.get(place, -1000) + data.expeditions.regrow_days)
	return out


# The nearest places that offer the kind of work a Moon is asking for, or "".
static func work_places(game, data) -> String:
	var far := {}
	for p in Moons.work_at(game):
		var path: Array = [] if p == game.port else Routes.plan(game, p)
		if p == game.port or not path.is_empty():
			far[p] = 0 if p == game.port else Routes.summary(game, path).days
	var near: Array = far.keys()
	near.sort_custom(func(a, b): return far[a] < far[b] or far[a] == far[b] and a < b)
	return "" if near.is_empty() else ("Still to be read: %s." if "archive_read" in Moons.wants(game) else "The nearest places where work like that comes up: %s.") % Places.listed(near.slice(0, 4).map(func(p): return "%s in %s" % [Words.port(data, p), data.systems[data.system_of(p)].name]))


# Chapter 4 in order: what is done, what is still to do, and where.
static func host_steps(game, data) -> Array:
	var yard: String = Words.port(data, Yards.nearest(game, data.rules.full_yards))
	var out: Array = ["Brandt wants one of the leaders alive, one whose file holds."]
	var doing := func(is_done: bool) -> String: return "fitted" if is_done else "the yard is on it now, until %s" % Words.watch(game.visit.get("yard", game.watch))
	out.append("1. A second bay: %s." % ("done" if not (game.yard_busy() and game.visit.get("yard_job", "") == "bay") else doing.call(false)) if game.extra_bay > 0 else "1. Open a second bay at the yard at %s (%d cr)." % [yard, data.passenger.bay.cost])
	out.append("2. The %s: %s." % [data.pods.brig.name.to_lower(), doing.call(Pods.ready(game, "brig"))] if "brig" in game.pods else "2. Fit the %s at %s (%d cr). You need it before you can take anyone." % [data.pods.brig.name.to_lower(), yard, data.pods.brig.cost])
	out.append("3. The %s: %s." % [data.pods.lab.name.to_lower(), doing.call(Pods.ready(game, "lab"))] if "lab" in game.pods else "3. Fit the %s at %s (%d cr). It isn't done at the leader's place, and the %s won't do instead. You can fit it before you take someone or after, but the surgeon can't examine them without it." % [data.pods.lab.name.to_lower(), yard, data.pods.lab.cost, data.pods.medibay.name.to_lower()])
	if game.passenger.has("id"):
		out.append("4. Take one of them: done. %s is in the brig." % data.dossier.leaders[game.passenger.id].name)
		out.append("5. Have the surgeon examine them, at any dock. It takes a day%s." % ("" if Pods.ready(game, "lab") else ", and it can't be done until the laboratory is fitted"))
		return out
	var held: Array = data.dossier.leaders.keys().filter(func(id): return Dossier.holds(game, id))
	if held.is_empty():
		out.append("4. Take one of them. No file holds yet.")
	else:
		out.append("4. Take one of these: %s. Run silent to get there, and fight your way through the guard." % ", ".join(held.map(func(id): return "%s at %s" % [data.dossier.leaders[id].name, Words.port(data, data.dossier.leaders[id].port)])))
		if docked_openly(game) != "":
			out.append(docked_openly(game))
	out.append("5. Have the surgeon examine them, at any dock.")
	return out


# Why the leader at this place can't be taken now, or "".
static func docked_openly(game) -> String:
	if game.passenger.has("id") or Passenger.here(game) == "" or not game.voyage.is_empty() or not "brig" in game.pods or game.visit.get("black", 0) == 1:
		return ""
	return "You docked here openly, so you can't take %s on this visit. Leave, and come back by running silent." % game.data.dossier.leaders[Passenger.here(game)].name


# Where the next of those steps is: the yard while something has to be fitted, then the leader's place.
static func host_next(game, data) -> String:
	if game.extra_bay == 0 or not "brig" in game.pods or not "lab" in game.pods:
		return Yards.nearest(game, data.rules.full_yards)
	if game.passenger.has("id"):        # any dock will do
		return ""
	for id in data.dossier.leaders:
		if Dossier.holds(game, id):
			return data.dossier.leaders[id].port
	return ""


# When the job in hand falls due, and when it is lost.
static func due_text(game, job := {}) -> String:
	var of: Dictionary = job if not job.is_empty() else game.job
	var due: int = of.day + Jobs.allowed(game, of)
	var left: int = Jobs.last_day(game, of) - game.day()
	var lost: String = "lost after today" if left == 0 else "lost after day %d (%s left)" % [Jobs.last_day(game, of), Words.days(left)]
	return "Due by day %d. You'll be paid less for each day you're late; %s." % [due, lost]


# Why a docked ship is being kept where it is, and until when, or "". Kept in port isn't travelling: no page may say it is.
static func held(game) -> String:
	return "The ship is being held at %s until %s." % [Words.port(game.data, game.port), Words.watch(game.voyage.arrive)] if game.kept_in_port() else ""


# What the yard is doing with the ship, and until when, or "".
static func yard(game) -> String:
	if not game.yard_busy():
		return ""
	var pod: String = game.visit.get("yard_pod", "")
	return "The yard is %s, and will be done by %s." % ["fitting the %s" % game.data.pods[pod].name.to_lower() if pod != "" else "still working on the ship", Words.watch(game.visit.yard)]


# What the job in hand still needs.
static func job_state(game) -> Array:
	var entry: Dictionary = game.data.jobs[game.job.id]
	var lines: Array = []
	if entry.has("boarding"):
		if game.job.has("got"):
			lines.append("You've boarded the ship. All you have to do now is deliver.")
		elif game.deciding.has("step"):
			lines.append("You're alongside the ship you stopped.")
		else:
			lines.append("Halfway there, your Navigator will jump across the path of %s. After that, it's up to you." % entry.boarding.target)
	elif entry.get("hunt", "") != "":
		lines.append("You've boarded a raider. Now deliver the proof." if game.job.has("got") else "You haven't boarded a raider yet. Find one on the scanner, or let one find you.")
		if not game.job.has("got") and Faults.has_effect(game, "scanner_out"):
			lines.append("The scanner is burned out, so you'll have to wait for the raiders to find you. A shipyard can mend it, and so can a good mechanic in a bar.")
	elif entry.get("intercept", false):
		lines.append("Halfway there, you'll go under and wait for the messenger drone. If you miss it, you lose the job." if not game.job.has("got") else "You have the drone's report.")
	elif entry.has("hack"):
		lines.append("On arrival: %s" % entry.hack.situation)
	elif entry.has("deck"):
		lines.append("On arrival: %s" % entry.deck.situation)
	elif entry.has("decision"):
		lines.append("On arrival: %s" % entry.decision.situation)
	else:
		lines.append("Deliver it, and you'll be paid when you arrive.")
	return lines
