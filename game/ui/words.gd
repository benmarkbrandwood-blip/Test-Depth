# Turns ids, events and notes into sentences. Reads the data, never the spy case.
extends RefCounted

const Moons = preload("res://core/moons.gd")
const Gifts = preload("res://core/gifts.gd")
const Chord = preload("res://core/chord.gd")
const Matters = preload("res://core/matters.gd")
const Choir = preload("res://core/choir.gd")
const Routes = preload("res://core/routes.gd")
const Dossier = preload("res://core/dossier.gd")
const Passenger = preload("res://core/passenger.gd")
const Pods = preload("res://core/pods.gd")
const Rng = preload("res://core/rng.gd")
const Faults = preload("res://core/faults.gd")

const Bounty = preload("res://core/bounty.gd")
const Tracking = preload("res://core/tracking.gd")
const Jobs = preload("res://core/jobs.gd")
const Storylets = preload("res://core/storylets.gd")
const Scanner = preload("res://core/scanner.gd")
const Expedition = preload("res://core/expedition.gd")

const SHARKS := {"vell": "Mother Vell", "dace": "Dace", "bank": "Quillon Bank"}


# Where the crew would have the ship put right for good: the yard, and how far it is.
static func repair_advice(game) -> String:
	var said := _yard_advice(game)
	if Faults.active_ids(game).any(func(id): return game.data.faults[id].has("bar_repair")):
		said += "\n" + "The crew: \"For the scanner, the array or the food dispenser, a mechanic in a bar will often do it for less. Try the Bar tab wherever there is one.\""
	return said


static func _yard_advice(game) -> String:
	var yard: String = game.data.rules.repair_port
	if game.port == yard and game.voyage.is_empty():
		return "The crew: \"The yard here can put it right for good. It is on the Shipyard tab.\""
	var name: String = port(game.data, yard)
	var path: Array = [yard] if game.data.linked(game.port, yard) else Routes.plan(game, yard)
	if path.is_empty():
		return "The crew: \"A full repair needs the yard at %s, when we can get there.\"" % name
	var days: int = Routes.summary(game, path).days
	var way: String = "" if path.size() == 1 else ", by way of %s" % port(game.data, path[0])
	return "The crew: \"A full repair needs the yard at %s, %d day%s from %s%s.\"" % [name, days, "" if days == 1 else "s", port(game.data, game.port), way]


static func days(n: int) -> String:
	return "1 day" if n == 1 else "%d days" % n


static func places(data, ids: Array) -> String:
	var names: Array = ids.map(func(p): return data.ports[p].name)
	return names[0] if names.size() == 1 else "%s or %s" % [", ".join(names.slice(0, -1)), names[-1]]


static func crew(data, id: String) -> String:
	return "the Captain" if id == "captain" else data.crew[id].name.get_slice(" ", 1)


static func fighter(data, id: String) -> String:
	return "one of theirs (%s)" % id.trim_prefix("foe") if id.begins_with("foe") else person(data, id)


static func room(data, id: String) -> String:
	return data.rooms[id].name


static func port(data, id: String) -> String:
	return data.ports[id].name


static func good(data, id: String) -> String:
	return data.goods[id].name


static func faction(id: String) -> String:
	return id.capitalize()


# What a faction makes of the Captain: good deeds and bad deeds are weighed apart.
static func repute(standing: int, notoriety: int) -> String:
	if notoriety >= 3:
		return "Known and distrusted" if standing <= 0 else "Respected Troublemaker"
	if notoriety >= 1:
		return "Watched" if standing <= 0 else "Respected, with a few marks"
	return "Unknown" if standing == 0 else ("Trusted" if standing > 0 else "Out of favour")


static func shark(id: String) -> String:
	return SHARKS.get(id, id.capitalize())


static func watch(w: int) -> String:
	if w < 0:
		return "no watch on record"
	return "day %d watch %d" % [1 + w / 4, w % 4 + 1]


# A job's name: one of several for its kind, chosen from the job and the renewal period, so a job that comes back reads differently.
static func job(data, id: String, period := 0) -> String:
	var entry: Dictionary = data.jobs[id]
	var titles: Array = data.flavour.titles.get(entry.type, [])
	if titles.is_empty():
		return "%s from %s to %s" % [entry.type.capitalize(), port(data, entry.from_port), port(data, entry.to_port)]
	var pick: String = titles[Rng._fnv1a("%s:title:%d" % [id, period]) % titles.size()]
	return pick.replace("{from}", port(data, entry.from_port)).replace("{to}", port(data, entry.to_port))


# The same, for a job the Captain is looking at today, or has in hand since the day it was taken.
static func job_name(game, id: String) -> String:
	return job(game.data, id, _period(game, id))


static func _period(game, id: String) -> int:
	var day: int = game.job.day if not game.job.is_empty() and game.job.id == id else game.day()
	return day / game.data.rules.job_renew_days


# What the job is, in plain words (written for the job, if it is more than a plain delivery), then a touch of colour chosen the same way.
static func brief(game, id: String) -> String:
	var lines: Array = game.data.flavour.briefs.get(game.data.jobs[id].type, [])
	if game.data.jobs[id].type == "cargo":        # a plain delivery: some of the lines are the client's own, in the way people talk there
		lines = lines + game.data.flavour.cargo_voices.get(game.data.ports[game.data.jobs[id].from_port].faction, [])
	var line: String = "" if lines.is_empty() else lines[Rng._fnv1a("%s:brief:%d" % [id, _period(game, id)]) % lines.size()]
	if game.job.is_empty() and Jobs.lure(game, game.data.jobs[id]):
		line = game.data.flavour.lure + " " + line
	return (game.data.jobs[id].get("about", "") + " " + line).strip_edges()


static func _names(data, ids: Array) -> String:
	return "nobody" if ids.is_empty() else ", ".join(ids.map(func(p): return crew(data, p)))


static func note(data, n: Dictionary) -> String:
	var r: Variant = n.result
	match n.type:
		"report":
			var by: String = "You notice" if r.reporter == "captain" else crew(data, r.reporter) + " reports"
			return "Day %d. %s: %s, in the %s, between %s and %s." % [n.day, by, r.text, room(data, r.room), watch(r.window[0]), watch(r.window[1])]
		"ask_where":
			return "%s says they were in the %s on %s." % [crew(data, n.person), room(data, r), watch(n.watch)]
		"ask_saw":
			var heard: String = " They also heard %s." % r.heard if r.heard != "" else ""
			var passed: String = "" if r.passage.is_empty() else " They passed %s in the central passage." % _names(data, r.passage)
			return "%s says they saw %s on %s.%s%s" % [crew(data, n.person), _names(data, r.seen), watch(n.watch), heard, passed]
		"read_ship":
			return "%s, %s: %s" % [data.spy_case.ship_records[n.record].name, watch(n.watch), r]
		"ask_about":
			return "%s says you would know %s by this: %s." % [crew(data, n.person), crew(data, n.who), r]
		"ask_attack":
			return "%s, on the attack: \"%s\"" % [crew(data, n.person), r]
		"ask_home":
			return "%s, on where they are from: \"%s\"" % [crew(data, n.person), r]
		"read_door":
			var what: String = "the record does not agree with itself" if r.mismatch else "the door opened %d times" % r.openings
			return "Door log, %s, %s: %s." % [room(data, n.room), watch(n.watch), what]
		"read_record":
			var log: String = "Ration dispenser" if n.room == "mess" else "Bunk monitor"
			return "%s, %s: %s." % [log, watch(n.watch), _names(data, r)]
		"read_integrity":
			if not r.altered:
				return "Day %d. Record check: the ship's record is sound." % n.day
			return "Day %d. Record check: door records for %s were altered on %s." % [n.day,
				" and ".join(r.rooms.map(func(x): return "the " + room(data, x))), watch(r.watch)]
		"inspect":
			var texts: Array = r.map(func(f): return f.text)
			return "Day %d, the %s: %s" % [n.day, room(data, n.room), "nothing out of place." if texts.is_empty() else " ".join(texts)]
		"search":
			var things: Array = r.map(func(f): return f.text.trim_suffix(".") + (" (used in the last few days)" if f.get("recent", false) else ""))
			return "Day %d, %s's locker: %s." % [n.day, crew(data, n.person), "; ".join(things)]
		"confront":
			var about: String = {"secret": "what was in the locker", "alibi": "the record against their story"}.get(n.about, "")
			if n.about == "trace":
				about = data.spy_case.trace_items[n.ref].clue
			return "Day %d. You put %s to %s. \"%s\"" % [n.day, about, crew(data, n.person), r]
	return ""


# What pressing a button for this action would do.
static func action(game, a: Dictionary) -> String:
	var data = game.data
	match a.type:
		"travel":
			if a.get("dark", false):
				match Jobs.dark_reason(game, a.to):
					"closed":
						return "Run silent to %s, for its black market" % port(data, a.to)
					"taking":
						return "Run silent to %s, to come in unseen" % port(data, a.to)
					"blockade":
						return "Run silent to %s, through the blockade" % port(data, a.to)
					"choir":
						return "Run silent to %s, with a relic the Choir forbids" % port(data, a.to)
					"":
						return "Run silent to %s (the crew will object)" % port(data, a.to)
				return "Run silent to %s, unseen by inspectors" % port(data, a.to)
			return "Set course for %s" % port(data, a.to)
		"wait":
			var until: int = game.watch + a.watches
			var late: String = " (past your deadline)" if game.verdict == "" and 1 + until / 4 > game.deadline else ""
			return "Wait %d watch%s, until %s%s" % [a.watches, "" if a.watches == 1 else "es", watch(until), late]
		"accept":
			return "Take the job: %s" % job_name(game, a.job)
		"decide":
			return option_text(game, Jobs.scene(game).options[a.option])
		"buy", "sell":
			return "%s %d %s" % [a.type.capitalize(), a.crates, good(data, a.good)]
		"borrow":
			return "Borrow from %s" % shark(a.shark)
		"repay":
			return "Repay %s" % shark(a.shark)
		"rollover":
			return "Roll the debts over"
		"treat":
			return "Give the crew a night on the town"
		"go_station":
			return "Go to the %s (%d days out)" % [data.stations[a.station].name.to_lower(), data.stations[a.station].days]
		"claim":
			return "Claim the %s (a die roll)" % data.stations[game.at].name.to_lower()
		"stash":
			return "Store %d %s" % [a.crates, good(data, a.good)]
		"fetch":
			return "Take out %d %s" % [a.crates, good(data, a.good)]
		"leave":
			return "Leave the station"
		"hunt":
			return "Turn and hunt it"
		"bar_round":
			var bar = load("res://core/bar.gd")
			return bar.venue_info(game).round % bar.price(game)
		"strike":
			return data.storylets.decks.strike
		"study":
			return data.storylets.decks.study
		"talent":
			var set: Dictionary = data.storylets.decks.kinds[data.jobs[game.job.id].type]
			return set.pods[a.post] if set.get("pods", {}).has(a.post) else set.talents[a.post].replace("{name}", holder(game, a.post))
		"bring":
			var coming: bool = a.who in game.visit.get("with", {})
			return "%s %s" % [holder(game, a.who), "is coming: leave behind" if coming else ": bring along"]
		"take_warrant":
			var job: Dictionary = Bounty.entry(game, a.warrant)
			return {"": "Take the warrant: %s", "snatch": "Take the job: bring %s in", "mark": "Take the contract on %s"}[Bounty.kind(job)] % job.name
		"ask_around":
			return "Ask after them (%d cr)" % game.data.bounty.ask
		"seize":
			var quarry: Dictionary = Bounty.entry(game, game.warrant.id)
			return ("Go for %s now" if Bounty.kind(quarry) == "mark" else "Take %s now") % quarry.name
		"deliver":
			var held: Dictionary = Bounty.entry(game, game.prisoner.id)
			return ("Claim the fee for %s" if Bounty.kind(held) == "mark" else "Hand over %s") % held.name
		"sign_on":
			return "Sign %s on as %s" % [candidate(data, a.post, a.candidate).name, data.crew[a.post].role]
		"hire_merc":
			return "Hire %s, mercenary (%d cr)" % [candidate(data, "rauth", a.who).name, data.bar.merc_fee]
		"fight_move":
			return "Move %s" % holder(game, game.fight.units[a.who].id)
		"fight_go":
			return "Carry out the orders"
		"fight_leave":
			return "%s slips out by the door" % holder(game, game.fight.units[a.who].id).capitalize()
		"salvage_lab":
			return "Bring the wrecked ship's laboratory aboard"
		"take_backing":
			return "Borrow %d cr from the plant buyers' consortium" % game.data.expeditions.backing.loan
		"take_trace":
			return "Take the work: follow the %s" % Tracking.entry(game, a.trace).ship
		"ask_ship":
			return "Ask after the ship (%d cr)" % game.data.tracking.ask
		"shadow":
			return "Lie in its shadow and listen"
		"report_trace":
			return "Tell your client"
		"send_command":
			return "Send it to Haldmark Command"
		"take_brief":
			return "Take the brief"
		"waking":
			return data.waking.stages[game.waking.stage].choices[a.choice]
		"add_bay":
			return "Open a second bay (%d cr, %d days)" % [data.passenger.bay.cost, data.passenger.bay.days]
		"take_host":
			var how: Dictionary = data.passenger.ways[a.way]
			return how.label % data.dossier.leaders[Passenger.here(game)].name + (" (%d cr)" % how.cash if how.cash > 0 else "")
		"moon_hand":
			return "Give %s what it asked for" % data.moons.moons[a.moon].name
		"last_word":
			return data.chord.last.choices[a.choice].label
		"release":
			return "Hold the window at %s (%d cr)" % [port(data, game.port), data.chord.cost]
		"recall":
			return "Take back %d days (%d left)" % [data.chord.recall_days, Gifts.recalls(game)]
		"talk":
			return (data.matters.texts.gentle_label if a.how == "gentle" else data.matters.texts.firm_label) % holder(game, a.post)
		"calm_word":
			return data.matters.texts.calm_label % holder(game, a.post)
		"check_room":
			return data.matters.texts.check_label % holder(game, a.post)
		"bring_together":
			var pair: Dictionary = game.matters.get("open", {}).get(a.post, {})
			return data.matters.texts.together_label % [holder(game, a.post), holder(game, pair.get("with", a.post))]
		"scan":
			return "Scan from the Signals Room (%d watches)" % data.scanner.cost
		"stalk":
			return "Answer the call" if Scanner.contact(game).get("kind", "") == "distress" else "Go after the wake"
		"take_courier":
			return "Take Command's package to Cantor"
		"choir_say":
			return Choir.stage(game).choices[a.choice]
		"visit_moon":
			return "Listen at the cold place"
		"moon_chime":
			return "Let the others speak"
		"moon_pick":
			return Moons.stage(game).choices[a.choice]
		"assay":
			return "Have the surgeon assay them (a day)"
		"host_fate":
			return data.passenger.fates[a.choice].label
		"tell_brandt":
			return "Tell Brandt about %s" % data.dossier.leaders[a.leader].name
		"watch_leader":
			return data.dossier.ways[a.way].label % data.dossier.leaders[Dossier.here(game)].name + (" (%d cr)" % data.dossier.ways[a.way].cash if data.dossier.ways[a.way].cash > 0 else " (a day)")
		"embed":
			return "Settle in for %d days" % a.days
		"take_career":
			return "Take up %s" % game.data.rules.career.names[a.career]
		"report_warrant":
			return "Tell Haldmark Command instead"
		"lab_deal":
			return "Take the laboratory now, and pay from your sales"
		"sweep":
			return "Sweep (a sure fix; it may notice)"
		"listen":
			return "Listen (its heading only)"
		"creep":
			return "Creep " + ["east", "south", "west", "north"][a.way]
		"surface":
			var reach: int = data.rules.duel.view
			var across: int = 2 * reach + 1
			return "Surface %d east, %d south" % [a.cell % across - reach, a.cell / across - reach]
		"break_off":
			return "Break off the hunt"
		"jump":
			var view: int = data.rules.duel.view
			var wide: int = 2 * view + 1
			return "Jump %d east, %d south" % [a.cell % wide - view, a.cell / wide - view]
		"hold":
			return "Hold still and read its next jump"
		"yield":
			return "Do not fight (it costs what losing costs)"
		"board_hunter":
			return "Board the disabled ship (a die roll)"
		"leave_hunter":
			return "Leave it drifting"
		"survey":
			return "Go planetside and explore (%d day)" % data.expeditions.survey_days
		"take":
			var id: String = game.expedition.finds[a.find]
			var entry: Dictionary = Expedition.item(data, id)
			var learned: String = " (you rate it %s)" % game.known[id] if game.known.has(id) else ""
			return "Take the %s: %s%s" % [entry.name.to_lower(), entry.text, learned]
		"finish":
			return "Return to the ship"
		"test_finds":
			return "Test the finds in the lab (%d days; it shows what they are worth)" % data.expeditions.test_days
		"sell_finds":
			var n: int = Expedition.can_sell(game, a.item, a.which)
			return "Sell %d %s %s (%d cr%s)" % [n, a.which, Expedition.item(data, a.item).name.to_lower(), n * Expedition.price(game, a.item, a.which), ", a dock hand's low price" if Expedition.scrap_here(game, a.item) else ""]
		"discard_finds":
			return "Throw out the %s (%d crates), unpaid" % [Expedition.item(data, a.item).name.to_lower(), game.finds[a.item].raw + game.finds[a.item].tested]
		"fit":
			return "Fit the %s (%d cr, %d days)" % [data.pods[a.pod].name.to_lower(), Pods.price(game, a.pod), data.pods[a.pod].days]
		"upgrade":
			return "Fit the %s (%d cr)" % [data.rules.upgrades[a.part].name.to_lower(), data.rules.upgrades[a.part].cost]
		"unfit":
			if a.pod in game.loaned:
				var name: String = data.pods[a.pod].name.to_lower()
				if game.port in data.rules.command_return_at:
					return "Return the %s to Command (Haldmark will think well of you)" % name
				return "Sell the %s (%d cr, but Haldmark will mind)" % [name, data.pods[a.pod].cost * data.rules.unfit_refund_percent / 100]
			return "Take off the %s (%d cr back)" % [data.pods[a.pod].name.to_lower(), data.pods[a.pod].cost * data.rules.unfit_refund_percent / 100]
		"patch":
			return "Patch the %s (%d cr)" % [data.faults[a.get("fault", "recycler")].name.to_lower(), data.faults[a.get("fault", "recycler")].patch.cost]
		"repair":
			return "Repair the %s properly (%d cr)" % [data.faults[a.get("fault", "recycler")].name.to_lower(), data.faults[a.get("fault", "recycler")].repair.cost if game.port == data.rules.repair_port else data.faults[a.get("fault", "recycler")].bar_repair.cost]
		"accuse":
			return "Accuse %s (no going back)" % crew(data, a.person)
		"hire":
			return "Take on %s" % candidate(data, game.vacancy, a.candidate).name
		"name_spy":
			return "Name %s as the spy (no going back)" % crew(data, a.person)
		"name_none":
			return "Name no one, and let the spy go"
		"order":
			return data.rules.dive.orders[a.order].name
		"ask_where":
			return "Ask %s where they were, %s" % [crew(data, a.person), watch(a.watch)]
		"ask_saw":
			return "Ask %s who they saw, %s" % [crew(data, a.person), watch(a.watch)]
		"ask_about":
			return "Ask %s about %s" % [crew(data, a.person), crew(data, a.who)]
		"ask_attack":
			return "Ask %s about the attack" % crew(data, a.person)
		"ask_home":
			return "Ask %s where they are from" % crew(data, a.person)
		"read_door":
			return "Door log, %s, %s" % [room(data, a.room), watch(a.watch)]
		"read_record":
			return "Records, %s, %s" % [room(data, a.room), watch(a.watch)]
		"read_ship":
			return "%s, %s" % [data.spy_case.ship_records[a.record].name, watch(a.watch)]
		"read_integrity":
			return "Check records for tampering"
		"inspect":
			return "Inspect the %s" % room(data, a.room)
		"search":
			return "Search %s's locker" % crew(data, a.person)
		"confront":
			var what: String = {"secret": "the locker", "alibi": "their story"}.get(a.about, "")
			if a.about == "trace":
				what = data.spy_case.trace_items[a.ref].clue
			return "Put %s to %s" % [what, crew(data, a.person)]
	return ""


# A crew member's short name, or a replacement's full one.
static func candidate(data, post: String, id: String) -> Dictionary:
	for c in data.replacements[post].candidates:
		if c.id == id:
			return c
	for c in data.bar.mercs:
		if c.id == id:
			return c
	return {}


# The surname of whoever is meant: a post's first holder, one who came after, or a mercenary.
static func ship(data, id: String) -> String:
	for t in data.tracking.traces:
		if t.id == id:
			return t.ship
	return "ship"


static func _ship_text(data, id: String) -> String:
	for k in data.scanner.kinds:
		if k.id == id:
			return "%s (%s)" % [k.label, k.text]
	return "a ship"


# A choice's words: a crew member's option names whoever holds the post now.
static func option_text(game, option: Dictionary) -> String:
	return option.text.replace("{name}", holder(game, option.crew)) if option.has("crew") else option.text


# What a job costs the ship: days, fuel and heat (core/storylets.gd).
static func profile(game, job_id: String) -> String:
	var p: Dictionary = Storylets.profile(game, job_id)
	return "About %d day%s' travel and %d cr of fuel." % [p.days, "" if p.days == 1 else "s", p.fuel]


# What can go wrong with a job and what it costs, taken from the job's own record; "" when there is nothing to lose but time.
static func risk(game, job_id: String) -> String:
	var entry: Dictionary = game.data.jobs[job_id]
	if entry.has("deck"):
		var names: Array = entry.deck.standing_fail.keys().map(func(f): return faction(f))
		return "Risk: if it goes wrong you won't be paid, you'll owe %d cr, and your standing with %s will fall." % [entry.deck.fail_cost, " and ".join(names)]
	if entry.get("hunt", "") != "":
		return "Risk: raiders fight back, and you won't be paid unless you catch one."
	if entry.has("boarding"):
		return "Risk: the other crew may fight back, and people could get hurt."
	if entry.get("intercept", false):
		return "Risk: if you miss the drone, you lose the job."
	var chancy: Array = entry.get("decision", {}).get("options", []).filter(func(o): return o.roll_needed > 0)
	if chancy.is_empty():
		return ""
	var fine: int = chancy.map(func(o): return o.fail_cost).max()
	var losses: Array = []
	if chancy.any(func(o): return not o.paid_on_fail):
		losses.append("lose your pay")
	if fine > 0:
		losses.append("be fined %d cr" % fine)
	if losses.is_empty():
		losses.append("lose standing with %s" % " and ".join(chancy[0].standing_fail.keys().filter(func(f): return chancy[0].standing_fail[f] < 0).map(func(f): return faction(f))))
	return "Risk: you'll have a choice to make when you arrive. You can play it safe, or take a chance. If that goes wrong, you could %s." % " and ".join(losses)


# How the last job from this place went, told once above its offers (core/jobs.gd, client_percent); "" when nobody remembers.
static func reputation(game, place: String) -> String:
	var percent: int = Jobs.client_percent(game, place)
	if percent == 100:
		return ""
	var lines: Array = game.data.flavour.reputation["warm" if percent > 100 else "cold"]
	return lines[Rng._fnv1a("%s:reputation:%d" % [place, game.day() / game.data.rules.job_renew_days]) % lines.size()].replace("{n}", str(absi(percent - 100)))


static func person(data, id: String) -> String:
	if id == "captain" or data.crew.has(id):
		return crew(data, id)
	for post in data.replacements:
		var c := candidate(data, post, id)
		if not c.is_empty():
			return c.name.split(" ")[-1]
	return id


# Who holds each post now, as the screen last knew it; set from the game before text is made (events carry no game).
static var hired_now: Dictionary = {}


# A post's present holder by surname, for lines about now (matters, moods); old events keep the old name.
static func now(data, post: String) -> String:
	var id: String = hired_now.get(post, post)
	return person(data, id if id != "" else post)


# Who is at a post now, by surname.
static func holder(game, post: String) -> String:
	var id: String = game.hired.get(post, post)
	return person(game.data, id if id != "" else post)


# Other wordings of the narration: written by the local model, each one read and kept by hand.
static var _others: Dictionary = {}


static func others() -> Dictionary:
	if _others.is_empty():
		_others = JSON.parse_string(FileAccess.get_file_as_string("res://data/narration.json"))
	return _others


# What an event says. With a salt, one of its wordings; the same salt always gives the same one,
# so the Log repeats what was shown. The choice never depends on the game's dice or its case.
static func event(data, e: Dictionary, salt: int = -1) -> String:
	var key: String = e.kind
	if e.kind == "assassin":
		key = "wounded" if e.wounded else "missed"
	elif e.kind == "dive_over":
		key = e.outcome
	var more: Array = others().get(key, [])
	if e.kind == "dive_over" and key == "found" and not e.get("duel", false):
		more = []       # no duel follows: the plain line, which says what it cost
	var pick: int = salt % (more.size() + 1) if salt >= 0 else 0
	if pick == 0:
		return _plain(data, e)
	return more[pick - 1].format(_parts(data, e))


# The named pieces an event's wordings are built from.
static func _parts(data, e: Dictionary) -> Dictionary:
	var out := {}
	for name in e:
		out[name] = str(e[name])
	if e.has("at"):
		out.at = port(data, e.at)
	if e.has("good"):
		out.good = good(data, e.good)
	if e.has("goods"):
		out.goods = ", ".join(e.goods.map(func(g): return good(data, g)))
	if e.has("shark"):
		out.shark = shark(e.shark)
	if e.has("person"):
		out.person = crew(data, e.person)
	if e.has("candidate"):
		out.name = candidate(data, e.post, e.candidate).name
	if e.kind == "paid":
		out.late = " (%d days late)" % e.late if e.late > 0 else ""
	return out


static func _plain(data, e: Dictionary) -> String:
	match e.kind:
		"accepted":
			return "Job taken: %s." % job(data, e.job, e.get("day", 0) / data.rules.job_renew_days)
		"departed":
			return "En route to %s: %d days, %d cr (wages, reactant and docking)." % [port(data, e.to), e.days, e.cost]
		"arrived":
			return "Arrived at %s." % port(data, e.at)
		"snared":
			return "The ship jumps across their bow: %s. Their drive is dead." % data.jobs[e.job].boarding.target
		"let_go":
			return "You let them go. The job is lost."
		"boarded":
			return "Back aboard, with what you came for. You will be paid on arrival."
		"looted":
			var lines: Array = []
			for name in e.goods:
				lines.append("%d %s" % [e.goods[name], good(data, name)])
			return "The hold takes %s." % ", ".join(lines) if not lines.is_empty() else "There is no room in the hold for anything more."
		"decision":
			return "Before you are paid, there is a choice to make." if not (e.has("job") and data.jobs[e.job].has("deck")) else "The work is laid out: a deck of outcomes, face down."
		"deck_struck":
			return "You strike a card, and it is a %s one." % ("good" if e.good else "bad")
		"deck_studied":
			return "You give it a day, and a bad card is struck."
		"deck_talent":
			return "%s helps, and a bad card is struck." % now(data, e.post) if data.crew.has(e.post) else "The %s helps, and a bad card is struck." % data.pods[e.post].name.to_lower()
		"deck_end":
			var kind: Dictionary = data.storylets.decks.kinds[data.jobs[e.job].type]
			return kind.win if e.won else kind.lose
		"paid":
			return "Paid %d cr%s." % [e.amount, " (%d days late)" % e.late if e.late > 0 else ""]
		"rolled":
			return "The die shows %d, making %d; %d was needed. %s" % [e.die, e.total, e.needed, "It works." if e.passed else "It fails."]
		"bought":
			return "Bought %d %s for %d cr." % [e.crates, good(data, e.good), e.cost]
		"sold":
			return "Sold %d %s for %d cr." % [e.crates, good(data, e.good), e.got]
		"borrowed":
			return "%s lends you %d cr." % [shark(e.shark), e.got]
		"refinanced":
			return "%s has noticed where the money went, and adds %d cr to what you owe." % [shark(e.shark), e.extra]
		"repaid":
			return "%s is repaid %d cr." % [shark(e.shark), e.cost]
		"rolled_over":
			return "%s buys your debts: you owe %d cr." % [shark(e.shark), e.owed]
		"overdue":
			return "You're late paying %s. You now owe %d cr, and a collector has taken %d crates." % [shark(e.shark), e.owed, e.taken]
		"assassin":
			return "An assassin finds you. You're wounded, and can't travel for a while." if e.wounded else "Someone tries to kill you, and misses. The crew are shaken."
		"recycler_failed":
			return "The water recycler has failed."
		"seized":
			return "Customs find your %s. They take it all and fine you %d cr." % [", ".join(e.goods.map(func(g): return good(data, g))), e.fine]
		"treat":
			return "You give the crew a night on the town."
		"forfeited":
			return "You've lost the job \"%s\". Its cargo has been taken back, and your standing with %s falls." % [job(data, e.job, e.get("day", 0) / data.rules.job_renew_days), faction(data.ports[data.jobs[e.job].from_port].faction)]
		"treat_missed":
			return "The crew were expecting a night on the town. Morale falls."
		"accident":
			return "The crew are tired and careless, and there's been an accident."
		"patched":
			return "The recycler is patched. It will not last."
		"repaired":
			return "The recycler is repaired."
		"station_found":
			return data.stations[e.station].told if e.how == "told" else data.stations[e.station].heard
		"departed_station":
			return "You set course for the %s, %d days out of the way." % [data.stations[e.station].name.to_lower(), e.days]
		"arrived_station":
			return data.stations[e.station].arrived
		"station_seen":
			return data.stations[e.station].seen
		"station_claimed":
			return data.stations[e.station].claimed
		"station_claim_failed":
			return data.stations[e.station].claim_failed
		"stashed":
			return "%d crates of %s go into the store." % [e.crates, good(data, e.good)]
		"fetched":
			return "%d crates of %s come out of the store." % [e.crates, good(data, e.good)]
		"left_station":
			return "You leave the %s behind and head back to port." % data.stations[e.station].name.to_lower()
		"fault_omen":
			return data.faults[e.fault].text.omen
		"fault_started":
			return data.faults[e.fault].text.started
		"fault_patched":
			return data.faults[e.fault].text.patched
		"fault_repaired":
			return data.faults[e.fault].text.repaired
		"fault_patch_failed":
			return "%s (a %d against the %d needed.)" % [data.faults[e.fault].text.patch_failed, e.total, e.needed]
		"bank_warning":
			return "Quillon Bank reminds you: %d cr by day %d, or it takes the ship." % [e.owed, e.due]
		"seized":
			return "%s's people take %d cr off you, toward what you owe." % [shark(e.shark), e.cost]
		"certified":
			return "The firms certify your laboratory. From now on their agents will take fine and rare plants it has tested at any market, and send couriers for them."
		"warrant_taken":
			return "You take on %s." % e.name
		"sighted":
			return "They are here: %s was seen in the back not an hour ago." % e.name
		"trail":
			return "Not here. Word is that %s is at %s now." % [e.name, port(data, e.place)]
		"prisoner_taken":
			return "%s goes down and is taken alive, %s." % [e.name, "into the brig" if e.brig else "cuffed in the bunk room, which the crew do not care for"]
		"snatched":
			return "%s is down, bound and carried aboard. People saw, and the crew will not meet your eye." % e.name
		"marked":
			return "%s goes down and does not get up. People saw, and the crew will not meet your eye." % e.name
		"fee_paid":
			return "The work on %s is paid for: %d cr." % [e.name, e.amount]
		"got_away":
			return "%s is gone, and will not stay in this place." % e.name
		"delivered_up":
			return "%s is handed over. %d cr." % [e.name, e.amount]
		"escaped":
			return "%s has slipped the cuffs and is off the ship. A brig would have held them." % e.name
		"warrant_lapsed":
			return "The warrant for %s has run out." % e.name
		"driven_off":
			return "You are driven back to your own ship, and theirs gets away. The job is lost."
		"prize_lost":
			return "They hold their forward cabin, and you cast off with nothing."
		"raid_beaten_off":
			return "The last of them goes back through the lock. They cut loose and are gone."
		"skill_up":
			return "%s has learned from that: %s now." % [person(data, e.who).capitalize(), data.fight.skill.names[e.rank]]
		"died":
			return ("%s does not get up. The post is empty until you sign someone on at a bar." if e.post != "" else "%s does not get up. That is what the fee was for.") % person(data, e.who).capitalize()
		"signed":
			return "%s signs on." % person(data, e.who).capitalize()
		"merc_hired":
			return "%s takes your %d cr and comes aboard." % [person(data, e.who).capitalize(), e.cost]
		"brought":
			return ("%s comes along." if e.coming else "%s stays aboard.") % person(data, e.who).capitalize()
		"fight_start":
			if e.why == "warrant":
				return "Blades out: %d of yours against %d. The one with the gold ring is who you came for." % [e.ours, e.theirs]
			var aboard := {"boarding": "Their crew make a stand inside the lock", "prize": "Their crew will not give up the ship", "raid": "They have jammed your drive and are coming through the lock"}
			if aboard.has(e.why):
				return "%s: %d of them, blades drawn, against %d of yours." % [aboard[e.why], e.theirs, e.ours]
			if e.why == "host":
				return "The household guard comes out of the dark with blades drawn: %d of them against %d of yours. The one you want is behind them." % [e.theirs, e.ours]
			if e.why == "doom":
				return "The doors are shut behind you, and nobody is beside you. %d of them, and you alone." % e.theirs
			if e.why == "sharks":
				return "The lenders' people have found you: %d of them, blades drawn, against %d of yours." % [e.theirs, e.ours]
			return "Somebody has been listening. %d of them come in with blades drawn, against %d of yours." % [e.theirs, e.ours]
		"fight_hit":
			return "%s strikes %s for %d%s." % [fighter(data, e.who).capitalize(), fighter(data, e.whom), e.n, ": down" if e.down else ""]
		"fight_left":
			return "%s is out of the door." % fighter(data, e.who).capitalize()
		"bank_took_ship":
			return "You didn't pay in time. Quillon Bank takes the ship from its dock and turns the crew out with nothing but the clothes they're wearing. Then the bank's people come for you."
		"shark_demand":
			if e.again:
				return "The lenders' man is back, and not smiling. \"%d cr, and you know it. Pay it down below 20,000 by day %d, or I stop being patient.\"" % [e.owed, e.by]
			return "A lender's man finds you at the dock. \"You owe %d cr. That is too much to carry. Bring it below 20,000 by day %d, and we stay friends.\"" % [e.owed, e.by]
		"shark_ruin":
			return "\"Oh well,\" says the lender, \"shame. I'll have your ship, then. I hear it's special.\""
		"robbed_hurt":
			return "Someone who knew what the ship carries was waiting. You are robbed, and hurt in it. You lie up for two days%s." % (", and the medical pod is no comfort the second time" if e.times >= 2 else "")
		"crew_gave_out":
			return "Your crew, not healed from the last fight, tire early and fall back. You are left standing alone in the middle of the room."
		"fight_end":
			return {"won": "They have had enough, and run.", "lost": "It goes against you, and you are lucky to get back aboard.",
				"fled": "You are out of the door and away.", "broken_up": "Wardens are coming, and everyone scatters.",
				"slipped": "They are out of the door before anyone can lay a hand on them."}[e.result]
		"patched_up":
			return "%s is badly hurt. Patching up costs %d cr and two days." % [person(data, e.who).capitalize(), e.cost]
		"bar_job":
			var entry: Dictionary = data.jobs[e.job]
			return "A quiet word: there is work from here to %s that is on no board. Look under Jobs." % port(data, entry.to_port)
		"bar_tip":
			var where: String = port(data, e.to)
			if data.system_of(e.to) != data.system_of(e.from):
				where += ", in %s" % data.systems[data.system_of(e.to)].name
			return "A trader's tip: %s is %d cr a crate here and fetches %d cr at %s." % [data.goods[e.good].name.to_lower(), e.buy, e.sell, where]
		"bar_relic":
			return "A prospector, talkative: \"Things nobody made, at %s in %s. Take a landing party.\"" % [port(data, e.place), data.systems[data.system_of(e.place)].name]
		"bar_lead":
			return "Someone in %s says: %s" % [data.bar.venues[e.get("where", "bar")].said, e.text]
		"bar_repair":
			return "Whoever mends the %s talks while they work." % data.faults[e.fault].name.to_lower()
		"bar_nothing":
			return "Much talk and nothing in it."
		"wreck_lab":
			return "Past the growing ground the landing party comes on a crashed ship. Its laboratory pod is whole. Nobody is left to ask for it."
		"salvaged_lab":
			return "The laboratory is winched aboard and bolted into the bay."
		"brief_taken":
			return "You take Brandt's brief. It is on the Jobs tab."
		"sighting":
			return "%s\n\nYou put it in the file for Brandt." % data.dossier.facts[e.leader][e.way]
		"choir_said":
			return data.choir.talk[e.stage].replies[e.choice]
		"choir_closed":
			return data.choir.close
		"courier_taken":
			return data.choir.taken
		"relics_seized":
			return "\n\n".join(PackedStringArray(data.choir.seized)) if e.errand == 1 else "The Choir's people take %d relic%s out of your hold at the lock. The law of Choir's Vigil allows none." % [e.n, "" if e.n == 1 else "s"]
		"courier_done":
			var told := PackedStringArray(data.choir.delivered if e.seen == 0 else [])
			told.append_array(data.choir.told)
			told.append("%s\n\nYou are paid %d cr." % [data.choir.relay, data.choir.pay])
			return "\n\n".join(told)
		"moon_proof":
			return "%s wants: %s. %d of %d." % [data.moons.moons[e.moon].name, e.what, e.n, e.need]
		"moon_stage":
			return data.moons.trials[e.moon].stages[e.stage].ask
		"moon_hand":
			return data.moons.trials[e.moon].hand + "\n\n" + data.moons.trials[e.moon].gift
		"moons_gathered":
			return data.moons.all + "\n\n" + data.chord.intro
		"chord_consent":
			return data.chord.last.agreed
		"chord_open":
			return data.chord.opened % port(data, e.world)
		"chord_released":
			return data.chord.released % [port(data, e.world), e.n]
		"chord_failed":
			return data.chord.failed % port(data, e.world)
		"chord_free":
			return data.chord.free
		"war_over":
			return data.chord.peace_title + "\n\n" + data.chord.peace
		"recalled":
			return data.chord.recall % e.days
		"moon_heard":
			return data.moons.moons[e.moon].heard
		"moon_visit":
			return data.moons.moons[e.moon].meet
		"moon_said":
			return "Hollow: \"Yes.\"" if e.right == 1 else data.moons.stages[e.stage].back
		"moon_chimed":
			return "\n\n".join(PackedStringArray(data.moons.stages[e.stage].chime))
		"moon_met":
			return "\n\n".join(PackedStringArray(data.moons.close)) + "\n\n" + data.moons.learned
		"scan_empty":
			return data.scanner.texts.empty
		"scan_picket":
			return data.scanner.texts.picket
		"scan_contact":
			return (data.scanner.texts.contact_distress if e.ship == "distress" else data.scanner.texts.contact) % _ship_text(data, e.ship)
		"scan_faint":
			return (data.scanner.texts.faint_distress if e.ship == "distress" else data.scanner.texts.faint) % _ship_text(data, e.ship)
		"upgraded":
			return "The yard fits the %s. That part will not trouble the ship again." % data.rules.upgrades[e.part].name.to_lower()
		"rich_warning":
			return data.flavour.texts.rich_warning
		"thief":
			return data.flavour.texts.thief % e.cash
		"lure_sprung":
			return data.flavour.texts.lure_sprung
		"distress_real":
			return data.scanner.texts.distress_real % e.cash
		"distress_trick":
			return data.scanner.texts.distress_trick
		"prey_boarded":
			var t: Dictionary = data.scanner.texts
			if e.get("hunt", 0) == 1:
				return data.scanner.texts.hunt_done % e.cash
			if not e.goods.is_empty():
				var good_id: String = e.goods.keys()[0]
				return t.prize_freighter % e.goods[good_id] + " (%s)" % good(data, good_id).to_lower()
			if e.cash > 0:
				return t["prize_" + e.ship] % e.cash
			return t.prize_none
		"raiders_board":
			return data.scanner.texts.raiders_board
		"raiders_beaten":
			return data.scanner.texts.raiders_beaten % e.amount
		"marque_bounty":
			return "Command's letter covers it, and Haldmark pays %d cr for the ship you destroyed." % e.amount
		"hunt_empty":
			return data.scanner.texts.hunt_empty
		"scan_tired":
			return data.scanner.texts.tired
		"scan_report":
			return data.scanner.texts.report % [person(data, e.who), e.line]
		"matter_begun", "matter_found":
			return _matter_line(data, e, "report" if e.kind == "matter_begun" else "found")
		"matter_brought":
			return data.matters.texts.brought + _matter_line(data, e, "report")
		"matter_festers":
			if e.get("with", "") != "":
				return data.matters.texts.festers_pair % [now(data, e.post), now(data, e.with)]
			return data.matters.texts.festers % now(data, e.post)
		"matter_unease":
			return data.matters.texts.unease
		"room_clear":
			return data.matters.texts.clear % now(data, e.post)
		"matter_settled":
			return _matter_line(data, e, e.how)
		"matter_failed":
			return _matter_line(data, e, "fail_" + e.how)
		"matter_calmed":
			return data.matters.texts.calm % now(data, e.post)
		"stalk_begin":
			return data.scanner.texts.stalk
		"contact_lost":
			return data.scanner.texts.lost
		"prey_destroyed":
			return data.scanner.texts.spared % _ship_text(data, e.ship)
		"blockade_run":
			var navigator: String = person(data, e.who) if e.get("who", "") != "" else "The Navigator"
			return "%s, on the intercom: \"Captain, Haldmark's pickets hold the way to %s. I have put us under and we are going in silent. If a hunter finds us here, it will not be a friendly one.\"" % [navigator, port(data, e.to)]
		"blockade_started":
			return "Signals Room, on the radio: Haldmark's warships have closed the lanes into Halden Gate and Cairn. Only a ship that runs silent will get in. Smugglers are already talking of it."
		"blockade_lifted":
			return "Signals Room, on the radio: the pickets are leaving Halden Gate and Cairn. The lanes there are open again."
		"blockade_returned":
			return "Signals Room, on the radio: Haldmark's warships are back across the lanes into Halden Gate and Cairn. A ship that runs silent can still get in."
		"waking":
			return "The console has started talking. It is on the Dock page."
		"waking_said":
			return "%s\n\n%s" % [data.waking.stages[e.stage].choices[e.choice], data.waking.stages[e.stage].replies[e.choice]]
		"waking_closed":
			return "The crew go back to their posts."
		"passenger_asked":
			return "Brandt has a new brief for you. It is on the Dock page."
		"bay_added":
			return "The yard cuts a second bay."
		"host_missed":
			return data.passenger.missed % data.dossier.leaders[e.leader].name
		"host_taken":
			return data.passenger.ways[e.way].said
		"assayed":
			var said := PackedStringArray(data.passenger.assay.lines)
			said.append(data.passenger.assay.hour[e.leader])
			said.append_array(data.passenger.assay.after)
			return "\n\n".join(said)
		"host_gone":
			return data.passenger.fates[e.choice].reply
		"passenger_closed":
			return "The hour is over."
		"conduct_closed":
			return data.dossier.close.news
		"told_brandt":
			var said := PackedStringArray([data.dossier.report.say % data.dossier.leaders[e.leader].name])
			for kind in e.kinds:
				said.append(data.dossier.report.kinds[kind])
			said.append(data.dossier.report[e.verdict])
			return "\n\n".join(said)
		"file_note":
			return "%s\n\nIt goes into the file on %s." % [data.dossier.facts[e.leader][e.way], data.dossier.leaders[e.leader].name]
		"trace_taken":
			return "You take the work of following the %s." % ship(data, e.trace)
		"ship_sighted":
			return "The %s is here, taking on stores." % ship(data, e.trace)
		"ship_trail":
			return "Not here. The %s was last talked of at %s." % [ship(data, e.trace), port(data, e.place)]
		"shadowing":
			return "You slip under, into the wake of the %s." % ship(data, e.trace)
		"overheard":
			return "You are close enough to hear: %d of %d." % [e.got, e.need]
		"slipped_away":
			return "It draws out of earshot before you have enough. You can try again where you next find it."
		"intercepted":
			return "You lie quietly in the shadow of the %s and take down every word it sends." % ship(data, e.trace)
		"spotted":
			return "The %s sees you and runs. Its owners will hear of it, and the work is lost." % ship(data, e.trace)
		"trace_paid":
			return "Your client reads it through twice and pays %d cr." % e.amount
		"trace_told":
			return "Command takes it without comment and pays %d cr. Your client will not be hearing from you." % e.amount
		"trace_lapsed":
			return "The %s is long gone; your client has stopped waiting." % ship(data, e.trace)
		"career":
			if e.id == "freelance":
				return "You tell Command you will go your own way: no money from them and nothing owed. Any line of work is still open to you, once the ship is fitted for it."
			var line: String = data.rules.career.names[e.id]
			var out: String = "Command notes that you have taken up %s." % line
			if e.amount > 0:
				out += " They put up %d cr toward it." % e.amount
			if e.lent > 0:
				out += " They advance %d cr, to be paid back out of what it earns." % e.lent
			if e.pod != "":
				out += " %s is fitted for you" % ("A brig" if e.pod == "brig" else "A listening rig") + (", on the same terms: %d cr owed in all." % e.owed if e.owed > 0 else ", at their cost.")
			return out
		"backed":
			return "The consortium lends %d cr against your samples. %d cr is owed, taken as %d%% of each sale of plants, with no date." % [e.got, e.owed, e.share]
		"warrant_reported":
			return "You tell Command who wants %s. They thank you, quietly, and pay %d cr. Someone on this moon will have noticed." % [e.name, e.amount]
		"lab_deal":
			return "The buyer knows you by now, and has a laboratory fitted for you: %d cr, taken as %d%% of each sale of finds, with no interest and no date." % [e.cost, e.share]
		"surveyed":
			return "The landing party lays out what it has found. Choose what to bring back."
		"took":
			var found: String = load("res://core/expedition.gd").item(data, e.item).name.to_lower()
			return ("The %s spoils as it is lifted." if e.lost else "A crate of %s comes aboard.") % found
		"tested":
			return "The laboratory has its results."
		"sold_finds":
			var sold: String = load("res://core/expedition.gd").item(data, e.item).name.to_lower()
			return "Sold %d of %s for %d cr.%s" % [e.crates, sold, e.got, " %d cr of it goes to the laboratory." % e.paid if e.get("paid", 0) > 0 else ""]
		"discarded_finds":
			return "%d crates of %s go over the side; the hold is clear." % [e.crates, load("res://core/expedition.gd").item(data, e.item).name.to_lower()]
		"fitted":
			return "The yard fits the %s. The ship stays in the yard while they work." % data.pods[e.pod].name.to_lower()
		"lent":
			return "Haldmark Command fits a %s for the job, free. It is the ship's to keep, but it is Command's pod: hand it back at %s and they will remember it kindly. Sell it elsewhere and they will not." % [data.pods[e.pod].name.to_lower(), " or ".join(data.rules.command_return_at.map(func(p): return port(data, p)))]
		"returned":
			return "The %s goes back to Command. Haldmark thinks well of you." % data.pods[e.pod].name.to_lower()
		"sold_lent":
			return "The yard buys the %s. It was Command's, and Haldmark will mind." % data.pods[e.pod].name.to_lower()
		"unfitted":
			return "The yard takes the %s off and pays you back part of its cost." % data.pods[e.pod].name.to_lower()
		"report":
			return "Something has happened aboard: see the Officers' Mess."
		"accused":
			return "You charge %s. They are %s until you can put them off the ship." % [crew(data, e.person), "locked in the brig" if e.get("brig", false) else "cuffed in the bunk room"]
		"last_call":
			return data.rules.last_call_text
		"named_no_one":
			return "You name no one."
		"handed_over":
			return "%s is put off the ship. It was the right one." % crew(data, e.person)
		"released":
			return "%s was not the spy, and stays, bitterly." % crew(data, e.person)
		"left":
			return "%s was not the spy, and will not serve under you again: they leave the ship." % crew(data, e.person)
		"fled":
			return "%s has slipped off the ship and reported you. The ship is taken and the crew arrested." % crew(data, e.person)
		"hired":
			return "%s joins the ship." % candidate(data, e.post, e.candidate).name
		"state_started":
			return "News: " + data.states[e.state].headline % data.systems[e.system].name
		"state_ended":
			return "News: the %s in %s is over." % [data.states[e.state].name.to_lower(), data.systems[e.system].name]
		"hunt":
			return "The ship turns on the hunter. The array draws it in the hologram."
		"hunt_hot":
			return "The heat cannot be held any longer: the ship is coming up, and it knows where."
		"hunt_fix":
			return "The sweep comes back: there it is."
		"hunt_heard":
			return "We lie still and listen. We have its heading."
		"hunt_crept":
			return "We creep a square."
		"hunt_noticed":
			return "It has felt the sweeps. It turns to fight."
		"hunt_missed":
			return "We surface wide of it. It powers its jump drive: a duel of jumps."
		"hunt_lost":
			return "The hunter slips away. The strain of the chase shakes something loose."
		"duel":
			return "The hunter has found the ship and powers its jump drive. It is a duel of jumps."
		"duel_miss":
			return "Both ships jump, and neither is caught."
		"duel_destroyed":
			return "We come out right in front of it. Space collapses in its path, and the hunter is gone."
		"duel_crippled":
			return "We come out right behind it. Its drive fails."
		"duel_lost":
			return "It comes out on us. The collapse catches the ship, and we are thrown clear, hurt."
		"duel_broke_off":
			return "The hunter gives up the chase. Something was shaken loose in all that jumping."
		"duel_boarded":
			return ("Our party comes back with %d cr in goods and papers." if e.won else "The boarding is beaten back. Treating the wounded costs %d cr.") % e.amount
		"duel_left":
			return "We leave it drifting. The crew are pleased with themselves."
		"thrown":
			return "The hunter jumps in front of the ship and throws it off its course: we are making for %s, not %s." % [port(data, e.to), port(data, e.meant)]
		"black_market":
			return "Nobody saw the ship come in to %s. Nobody inspects it, and the black market will deal with you this once." % port(data, e.at)
		"crew_protest":
			return "The crew object: there is nothing to hide at %s, and a ship running silent for no reason draws attention. Hunters will take note." % port(data, e.to)
		"hunter":
			return "A hunter is overhead. Silent running."
		"raider":
			return data.scanner.texts.raider_dive
		"patrol":
			return data.scanner.texts.patrol_dive
		"area_watch":
			return (data.scanner.area.warn if e.level == 1 else data.scanner.area.warship) % data.systems[e.system].name
		"raided":
			var parts: Array = []
			for good in e.goods:
				parts.append("%d %s" % [e.goods[good], data.goods[good].name.to_lower()])
			if parts.is_empty():
				return data.scanner.texts.raided_none % e.cash
			return data.scanner.texts.raided % [", ".join(parts), e.cash]
		"swept":
			return "The sweep passes over you. Search %d, heat %d." % [e.search, e.heat]
		"neglect_warning":
			if e.level == 1:
				return "The crew mutter about the ship. It has gone too long without mending, and spirits are low. Someone says the drive will not take many more runs like this."
			return "The engineer will not be moved: the ship is not fit for warp. \"Mend her before the next run, Captain, or I will not answer for where we come out.\""
		"warp_bomb":
			if e.get("first", false):
				return "A flat thump rolls through the hull: a warp bomb. The hunters have learned that the ship hides in a hole in subspace, and they drop charges to shake it shut. Each one heats the hull and tells them where to look. Enough of them close the hole and throw the ship out. A ship in poor repair, or a crew low in heart, feels them worse."
			return "Another warp bomb. The hole shudders: %d of %d." % [e.hole, e.most]
		"trouble_started":
			return "Trouble aboard: %s" % data.peril.troubles.kinds[e.trouble].text
		"trouble_worse":
			return data.peril.troubles.kinds[e.trouble].worse
		"trouble_fixed":
			return "%s goes to it. %s" % [person(data, e.who), data.peril.troubles.kinds[e.trouble].fixed]
		"trouble_failed":
			return "%s goes to it. %s" % [person(data, e.who), data.peril.troubles.kinds[e.trouble].failed]
		"trouble_neglected":
			var k2: Dictionary = data.peril.troubles.kinds[e.trouble]
			var cost: Array = []
			if e.cash > 0:
				cost.append("%d cr of damage" % e.cash)
			if e.morale < 0:
				cost.append("spirits are lower")
			return "%s was left too long: %s." % [k2.name, " and ".join(cost)]
		"hunter_lingers":
			return "This hunter is not leaving. It hangs over the hole and waits, and the wait will be long. The heat will have to be vented before it builds."
		"silence":
			return "Nothing but the hull ticking. Search %d, heat %d." % [e.search, e.heat]
		"dive_over":
			return {"clean": "The hunter moves off, none the wiser. The crew breathe out.",
				"costly": "The hunter gives up, but not before shaking something loose.",
				"found": "You are found." if e.get("duel", false) else "You are found, and it costs days and money to get clear."}[e.outcome]
		"deep":
			return "The ship goes under and waits for the courier drone."
		"drone_heard":
			return "The array catches something new: a messenger drone, the faster-than-light mail, drops out of subspace, sends, and is gone. No other ship could have heard it from here. Yours could catch what such a drone carries. There may be work in that."
		"captured":
			return "The drone's report is caught."
		"report_got":
			return "You surface with the report."
		"intercept_lost":
			return "The drone is gone, and the job with it."
		"pursued":
			return "The hunters have taken an interest. Expect one soon."
		"chapter":
			return "Command: the agent is off your ship."
		"ended":
			if data.peril.endings.has(e.get("outcome", "")):
				return data.peril.endings[e.outcome].line
			return {"impounded": "The day has passed. Quillon Bank has the port authority take your ship.", "killed": "The lenders have finished with you.", "fell": "You do not get up."}.get(e.get("outcome", ""), "The case is closed.")
	return ""


# One line of a matter's words: the kinds that involve two people take both names, the one spoken to first.
static func _matter_line(data, e: Dictionary, field: String) -> String:
	var kind: Dictionary = Matters.kind_of_data(data, e.matter)
	if kind.get("pair", false):
		return kind[field] % [now(data, e.post), now(data, e.get("with", e.post))]
	return kind[field] % now(data, e.post)
