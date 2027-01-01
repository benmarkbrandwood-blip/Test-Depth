# Turns ids, events and notes into sentences. Reads the data, never the spy case.
extends RefCounted

const Yards = preload("res://core/yards.gd")
const Chances = preload("res://core/chances.gd")
const Moons = preload("res://core/moons.gd")
const Gifts = preload("res://core/gifts.gd")
const Chord = preload("res://core/chord.gd")
const Matters = preload("res://core/matters.gd")
const Places = preload("res://core/places.gd")
const Choir = preload("res://core/choir.gd")
const Routes = preload("res://core/routes.gd")
const Orders = preload("res://core/orders.gd")
const Dossier = preload("res://core/dossier.gd")
const Passenger = preload("res://core/passenger.gd")
const Pods = preload("res://core/pods.gd")
const Rng = preload("res://core/rng.gd")
const Faults = preload("res://core/faults.gd")

const Bounty = preload("res://core/bounty.gd")
const Tracking = preload("res://core/tracking.gd")
const Jobs = preload("res://core/jobs.gd")
const Hunt = preload("res://core/hunt.gd")
const Storylets = preload("res://core/storylets.gd")
const Scanner = preload("res://core/scanner.gd")
const Expedition = preload("res://core/expedition.gd")
const Rigs = preload("res://core/rigs.gd")
const RigPage = preload("res://ui/rig_page.gd")
const AfterWords = preload("res://ui/after_words.gd")

const SHARKS := {"vell": "Mother Vell", "dace": "Dace", "bank": "Quillon Bank"}


# Where the crew would have the ship put right for good: the yard, and how far it is.
static func repair_advice(game) -> String:
	var said := _yard_advice(game)
	if Faults.active_ids(game).any(func(id): return game.data.faults[id].has("bar_repair")):
		said += "\n" + "The crew: \"For the scanner, the array or the food dispenser, a mechanic in a bar will often do it for less. Try the Bar tab wherever there is one.\""
	return said


static func _yard_advice(game) -> String:
	var yard: String = Yards.nearest(game, game.data.rules.full_yards + game.data.rules.small_yards.keys())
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


# A hunter overhead on a silent run: one of the crew says what coming up would cost, before the Captain chooses.
static func stay_under(game) -> String:
	if not game.voyage.has("to") or not Hunt.offered(game):
		return ""
	var who: String = Jobs.navigator(game)
	if game.voyage.get("dark", 0) != 1:       # an open trip: hiding from this hunter doesn't hide the ship when it docks
		return "" if Jobs.dark_reason(game, game.voyage.to) == "" else "%s: \"We set out openly, Captain, so they'll see us arrive at %s, even if this one never finds us. Once it's gone, we can run silent the rest of the way.\"" % [person(game.data, who) if who != "" else "The Navigator", port(game.data, game.voyage.to)]
	var place: String = port(game.data, game.voyage.to)
	var why: String = "If we come up now, they'll see us arrive at %s." % place
	match Jobs.dark_reason(game, game.voyage.to):
		"taking":
			why = "If we come up now, they'll see us coming at %s, and we'll have lost our chance to get in quietly." % place
		"blockade":
			why = "If we come up now, every warship on this blockade will know we're here."
		"closed":
			why = "If we come up now, they'll see us arrive, and nobody at %s will trade with us." % place
		"smuggling", "contraband", "choir":
			why = "If we come up now, they'll see us arrive at %s, and we've got things aboard they shouldn't find." % place
	var after: String = "If we do have to come up, we can go back under once we're rid of the hunter, but it'll take half a day, and it may have called another one by then. A signals jammer would stop that. A shipyard could fit us one."
	if Jobs.jammed(game):
		after = "If we do have to come up, the jammer will keep the hunter quiet. Get rid of it, and we can go back under, and nobody will be any the wiser. It'll take us half a day."
		why = ""
	return "%s: \"Stay under if you can, Captain. %s\"" % [person(game.data, who) if who != "" else "The Navigator", (why + " " + after).strip_edges()]


static func room(data, id: String) -> String:
	return data.rooms[id].name


static func port(data, id: String) -> String:
	return data.ports[id].name


static func good(data, id: String) -> String:
	return data.goods[id].name


static func faction(id: String) -> String:
	return id.capitalize()


# The same inside a sentence: "the Union", but plain "Haldmark".
static func the_faction(id: String) -> String:
	return faction(id) if id == "haldmark" else "the " + faction(id)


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


# Where a job starts and ends: its name does not always say both.
static func from_to(data, id: String) -> String:
	var entry: Dictionary = data.jobs[id]
	var there: String = data.system_of(entry.to_port)
	return "From %s to %s%s" % [port(data, entry.from_port), port(data, entry.to_port), "" if there == data.system_of(entry.from_port) else " (in %s)" % data.systems[there].name]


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
			return "%s says you can always tell when it's %s: %s." % [crew(data, n.person), crew(data, n.who), r]
		"ask_attack":
			return "%s, about the attack: \"%s\"" % [crew(data, n.person), r]
		"ask_home":
			return "%s, about where they're from: \"%s\"" % [crew(data, n.person), r]
		"read_door":
			var what: String = "the record doesn't agree with itself" if r.mismatch else "the door opened %d times" % r.openings
			return "Door log, %s, %s: %s." % [room(data, n.room), watch(n.watch), what]
		"read_record":
			var log: String = "Ration dispenser" if n.room == "mess" else "Bunk monitor"
			return "%s, %s: %s." % [log, watch(n.watch), _names(data, r)]
		"read_integrity":
			if not r.altered:
				return "Day %d. Record check: nobody has altered the ship's records." % n.day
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
# How long a delay is: watches are six hours.
static func shifts(watches: int) -> String:
	if watches % 4 == 0:
		return "a day" if watches == 4 else "%d days" % (watches / 4)
	return "%d hours" % (watches * 6) if watches < 8 else "%d and a half days" % (watches / 4)


# What a choice costs when the ship has dropped out of warp, told before it is made.
static func snag_terms(game, part: Dictionary) -> String:
	var cost: int = Chances.price(game, part)
	var sum: String = "" if cost == 0 else (", %d cr" % cost if cost > 0 else ", and they'll pay you")
	if not part.has("need"):
		return shifts(part.watches) + sum
	if part.need <= 0:
		return "no delay"
	return "%d in 6 that it works; if not, %s%s" % [7 - part.need, shifts(part.watches), sum]


static func action(game, a: Dictionary) -> String:
	var data = game.data
	if a.type == "carry_on" or String(a.type).begins_with("after_"):
		return AfterWords.action(game, a)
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
					"watching":
						return "Run silent to %s, to watch from hiding" % port(data, a.to)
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
			return "Put all the debts into one loan"
		"rivals":
			return game.data.chances.rivals[a.how]
		"snag":
			var snag: Dictionary = Chances.now(game)
			return "%s (%s)" % [snag[a.how].label, snag_terms(game, snag[a.how])]
		"bank_in":
			return "Put %d cr in the bank" % a.amount
		"bank_out":
			return "Take %d cr out" % a.amount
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
			return "Turn round and hunt it"
		"bar_round":
			var bar = load("res://core/bar.gd")
			return bar.venue_info(game).round % bar.price(game)
		"sample":
			return data.moons.samples.ask[a.of if a.of == "people" else game.port]
		"compare":
			return data.moons.samples.ask.compare
		"invite":
			var way: Dictionary = data.moons.samples.ways[a.way]
			return "%s (%d%% chance%s)" % [way.label, way.chance, ", %d cr" % way.cash if way.cash > 0 else ""]
		"break_in":
			return data.hack.texts.break_in
		"hack":
			var h: Dictionary = data.hack.texts
			if a.do == "go":
				return h.go % load("res://core/hack.gd").room_name(game, a.room)
			if a.do == "alone":
				return h.alone % load("res://core/hack.gd").chance(game)
			return h.leave_with if a.do == "leave" and game.deciding.get("got", 0) == 1 else h[a.do]
		"strike":
			return data.storylets.decks.strike
		"study":
			return data.storylets.decks.study
		"talent":
			var set: Dictionary = data.storylets.decks.kinds[data.jobs[game.job.id].type]
			return set.talents[a.post].replace("{name}", holder(game, a.post))
		"bring":
			var coming: bool = a.who in game.visit.get("with", {})
			return "%s %s" % [holder(game, a.who), "is coming: leave behind" if coming else ": bring along"]
		"take_warrant":
			var job: Dictionary = Bounty.entry(game, a.warrant)
			return {"": "Take the warrant: %s", "snatch": "Take the job: bring %s in", "mark": "Take the contract on %s"}[Bounty.kind(job)] % job.name
		"ask_around":
			return "Ask around about them (%d cr)" % game.data.bounty.ask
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
			return "%s slips out through the door" % holder(game, game.fight.units[a.who].id).capitalize()
		"salvage_lab":
			return "Take the wrecked ship's laboratory"
		"take_backing":
			return "Borrow %d cr from the plant buyers' consortium" % game.data.expeditions.backing.loan
		"take_trace":
			return "Take the job: follow the %s" % Tracking.entry(game, a.trace).ship
		"ask_ship":
			return "Ask around about the ship (%d cr)" % game.data.tracking.ask
		"shadow":
			return "Stay in its shadow and listen"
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
		"catch_orders":
			return "Go under, and catch the drone"
		"tell_moon":
			return data.comms.reports[a.moon].label
		"name_hosts":
			return data.comms.command.send + ": " + names_of(data, a.who)
		"clear_command":
			return data.comms.command.label
		"tell_hollow":
			return "Send Brandt a few lines about Hollow"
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
			if a.get("for", "") == "hunters":
				return "Scan for hunters (%d watch, %d cr)" % [data.scanner.hunters.cost, data.scanner.cost_cr]
			return "Scan from the Signals Room (%d watches)" % data.scanner.cost
		"stalk":
			return "Answer the call" if Scanner.contact(game).get("kind", "") == "distress" else "Go after the ship"
		"take_courier":
			return "Take Command's package to Cantor"
		"choir_say":
			return Choir.stage(game).choices[a.choice]
		"visit_moon":
			return "Walk out to the cold place, alone"
		"moon_chime":
			return "Ask the ship what it thinks"
		"moon_pick":
			return Moons.stage(game).choices[a.choice]
		"assay":
			return "Have the surgeon examine them (a day)"
		"tell_brandt":
			return "Send Brandt what you have on %s" % data.dossier.leaders[a.leader].name
		"watch_leader":
			return data.dossier.ways[a.way].label % data.dossier.leaders[Dossier.here(game)].name + (" (%d cr)" % data.dossier.ways[a.way].cash if data.dossier.ways[a.way].cash > 0 else " (a day)")
		"embed":
			return "Rest here for %d days" % a.days
		"take_order":
			return "Take the order: the %s" % Orders.entry(game, a.order).ship
		"take_career":
			return "Take up %s" % game.data.rules.career.names[a.career]
		"report_warrant":
			return "Tell Haldmark Command instead"
		"lab_deal":
			return "Take the laboratory now, and pay from your sales"
		"sweep":
			return "Sweep for it (you'll know where it is, but it may notice)"
		"listen":
			return "Listen (you'll only learn its heading)"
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
			return "Hold still, and work out its next jump"
		"yield":
			return "Don't fight (it costs you the same as losing)"
		"board_hunter":
			return "Board the disabled ship (a die roll)"
		"leave_hunter":
			return "Leave it drifting"
		"rig_out":
			return data.rigs.kinds[Rigs.kind_at(data, game.port)].offer
		"rig":
			if a["do"] == "back":
				return "Go back with what you have"
			var w: Array = Rigs.strain_of(game, a["do"])
			var n: int = data.rigs.ways[a["do"]].crates
			return "%s (%s)" % [data.rigs.kinds[game.matters.rig.kind].ways[a["do"]], "%d crate%s, adds %d to %d" % [n, "" if n == 1 else "s", maxi(0, w[0]), w[1]] if n > 0 else "takes off %d to %d" % [-w[1], -w[0]]]
		"go_down":
			return "Go under anyway, and let the passengers see it"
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
			return "Test the finds in the laboratory (%d days, and you'll know what they're worth)" % data.expeditions.test_days
		"sell_finds":
			var n: int = Expedition.can_sell(game, a.item, a.which)
			if Rigs.is_kind(data, Expedition.kind_of_item(data, a.item)):
				return "Sell %d crate%s of %s (%d cr)" % [n, "" if n == 1 else "s", Expedition.item(data, a.item).name.to_lower(), n * Expedition.price(game, a.item, a.which)]
			return "Sell %d %s %s (%d cr%s)" % [n, a.which, Expedition.item(data, a.item).name.to_lower(), n * Expedition.price(game, a.item, a.which), ", a dock hand's low price" if Expedition.scrap_here(game, a.item) else ""]
		"discard_finds":
			return "Throw out the %s (%d crate%s), unpaid" % [Expedition.item(data, a.item).name.to_lower(), game.finds[a.item].raw + game.finds[a.item].tested, "" if game.finds[a.item].raw + game.finds[a.item].tested == 1 else "s"]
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
		"go_under":
			return ("Go back under (%s, %d cr)" if game.voyage.has("surfaced") else "Run silent the rest of the way (%s, %d cr)") % [shifts(data.rules.go_under.watches), Jobs.go_under_cost(game)]
		"patch":
			return "Patch the %s (%d cr)" % [data.faults[a.get("fault", "recycler")].name.to_lower(), data.faults[a.get("fault", "recycler")].patch.cost]
		"repair":
			return "Repair the %s properly (%d cr)" % [data.faults[a.get("fault", "recycler")].name.to_lower(), data.faults[a.get("fault", "recycler")].repair.cost if Yards.mends(data, game.port) else data.faults[a.get("fault", "recycler")].bar_repair.cost]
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
	return "About %d day%s travel and %d cr of fuel." % [p.days, "'s" if p.days == 1 else "s'", p.fuel]


# How a job on offer differs from its usual self this time; "" for the usual (core/jobs.gd, turn_of).
static func turn(data, offer: Dictionary) -> String:
	return data.flavour.turns.get(offer.get("turn", ""), "")


static func _order(data, id: String) -> Dictionary:
	return data.orders.orders.filter(func(o): return o.id == id)[0]


# What can go wrong with a job and what it costs, taken from the job's own record; "" when there is nothing to lose but time.
static func risk(game, job_id: String) -> String:
	var entry: Dictionary = game.data.jobs[job_id]
	if entry.has("hack"):
		if entry.hack.get("lawful", 0) == 1:
			return "Risk: if the ship's caught you won't be paid. It isn't against the law, because they've asked you to try."
		var minds: Array = entry.hack.standing_fail.keys().map(func(f): return the_faction(f))
		return "Risk: if the ship's caught you won't be paid, you'll owe %d cr, and your standing with %s will fall." % [entry.hack.fail_cost, " and ".join(minds)]
	if entry.has("deck"):
		var names: Array = entry.deck.standing_fail.keys().map(func(f): return the_faction(f))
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
		losses.append("lose standing with %s" % " and ".join(chancy[0].standing_fail.keys().filter(func(f): return chancy[0].standing_fail[f] < 0).map(func(f): return the_faction(f))))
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
# On a drone job, whoever is on the EAR says what to do next, and says it plainly to a Captain who is slipping away as if from a
# hunter. `last` is the order just given. "" when there's nothing to say.
static func drone_word(game, last := "") -> String:
	if not game.dive.has("drone") or game.dive.got:
		return ""
	var turns: int = game.dive.drone - game.dive.turn
	var away: bool = last == "drift"
	if turns < 0:
		return "That was the drone, Captain, and we've missed it. All we can do now is stay hidden until it's safe to go."
	if game.dive.known:
		if turns == 0:
			return "Here it comes, Captain! Capture it now!"
		return "No need to slip away from this one, Captain. We want it to come to us. Be ready to capture it." if away else ""
	var weak: bool = load("res://core/faults.gd").has_effect(game, "array_weak")      # listening tells nothing, but a search still does
	var how: String = "Make an active search" if game.dive.has("sun") or weak else "Listen"
	if weak and not game.dive.has("sun") and not away:
		return "The array's too weak for listening to tell us anything, Captain. Make an active search, and I'll know when the drone's going to pass. Then capture it."
	if away:
		return "Captain, we're supposed to be catching this one, not getting away from it! %s, and I'll tell you when the drone's going to pass." % how
	return "We're here to catch a drone, Captain. %s first, and I'll tell you when it's going to pass. Then capture it." % how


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
	if String(e.kind).begins_with("after_"):
		return AfterWords.event(data, e)
	match e.kind:
		"accepted":
			return "Job taken: %s." % job(data, e.job, e.get("day", 0) / data.rules.job_renew_days)
		"departed":
			return "You set off for %s. It'll take %d days and cost %d cr in wages, fuel and docking fees." % [port(data, e.to), e.days, e.cost]
		"arrived":
			return "You arrive at %s." % port(data, e.at)
		"snared":
			return "You jump right across their path: %s. Their drive is dead." % data.jobs[e.job].boarding.target
		"let_go":
			return "You let them go, and the job goes with them."
		"boarded":
			return "You're back aboard, with what you came for. You'll be paid when you arrive."
		"looted":
			var lines: Array = []
			for name in e.goods:
				lines.append("%d %s" % [e.goods[name], good(data, name)])
			return "You take aboard %s." % ", ".join(lines) if not lines.is_empty() else "There isn't room in the hold for anything else."
		"decision":
			if e.has("job") and data.jobs[e.job].has("hack"):
				return data.hack.texts.begin
			return "You have a decision to make before the job's done." if not (e.has("job") and data.jobs[e.job].has("deck")) else "It's time to do the work. The cards are face down."
		"sampled":
			return data.moons.samples.people_said[e.n] if e.of == "people" else data.moons.samples.animals[e.at]
		"compared":
			return data.moons.samples.compared
		"guest_aboard":
			return data.moons.samples.ways[e.way].done
		"guest_missed":
			return data.moons.samples.ways[e.way].missed
		"archive_open":
			return data.hack.texts.begin
		"archive_read":
			return data.moons.archives_found[e.n] + (" " + data.hack.texts.archive_more % data.hack.archive_extra if e.more else "")
		"records_read":
			return data.moons.archives[e.at].doors[e.n].found
		"archive_lost":
			return data.hack.texts["lost_" + e.how if e.how != "left" else "archive_left"] + " " + data.hack.texts.archive_again % days(e.days)
		"hack_heard":
			return data.hack.texts.heard
		"hack_trail":
			return data.hack.texts.trailed
		"hack_found":
			return data.moons.archives[e.at].doors[e.door].answer if e.has("door") else data.hack.texts["found_" + e.what]
		"hack_end":
			var did: Dictionary = data.jobs[e.job].hack
			return (did.found + (" " + data.hack.texts.with_more if e.more else "")) if e.won else data.hack.texts["lost_" + e.how] + (" " + data.hack.texts.lawful if did.get("lawful", 0) == 1 else "")
		"deck_struck":
			return "You cross out a card. It was a %s one." % ("good" if e.good else "bad")
		"deck_studied":
			return "You take another day over it, and cross out a bad card."
		"deck_talent":
			return "%s helps, and a bad card is crossed out." % now(data, e.post)
		"deck_end":
			var kind: Dictionary = data.storylets.decks.kinds[data.jobs[e.job].type]
			return kind.win if e.won else kind.lose
		"paid":
			return "You're paid %d cr%s." % [e.amount, " (%d days late)" % e.late if e.late > 0 else ""]
		"rolled":
			return "You roll a %d, which makes %d. You needed %d. %s" % [e.die, e.total, e.needed, "It works." if e.passed else "It doesn't work."]
		"bought":
			return "Bought %d %s for %d cr." % [e.crates, good(data, e.good), e.cost]
		"sold":
			return "Sold %d %s for %d cr." % [e.crates, good(data, e.good), e.got]
		"borrowed":
			return "%s lends you %d cr." % [shark(e.shark), e.got]
		"snag":
			return data.chances.snags.filter(func(x): return x.id == e.snag)[0].text
		"rivals":
			return data.chances.rivals.text
		"dig_sickness":
			return data.chances.sickness.treated if e.treated else data.chances.sickness.text
		"rivals_over":
			return data.chances.rivals[e.result]
		"snag_over":
			var over: Dictionary = data.chances.snags.filter(func(x): return x.id == e.snag)[0]
			return (over.mend.text if e.result == "mended" else over.push[e.result]) + (" You'll arrive %s later." % shifts(e.watches) if e.watches > 0 else "")
		"luck":
			var good_turn: String = data.chances.luck.filter(func(x): return x.id == e.luck)[0].text
			return good_turn % e.cash if e.cash > 0 else good_turn
		"bank_in":
			return "You put %d cr in Quillon Bank, and they keep %d cr for looking after it. You have %d cr there now." % [e.amount, e.fee, e.left]
		"bank_out":
			return "You take %d cr out of Quillon Bank. You have %d cr left there." % [e.amount, e.left]
		"bank_draft":
			return "You didn't have the cash, so Quillon Bank has paid %d cr out of your savings, and charged %d cr for it. You have %d cr left there." % [e.amount, e.fee, e.left]
		"refinanced":
			return "%s has found out where the money went, and adds %d cr to what you owe." % [shark(e.shark), e.extra]
		"repaid":
			return "You pay %s back: %d cr." % [shark(e.shark), e.cost]
		"rolled_over":
			return "%s has bought up your debts. You owe them %d cr." % [shark(e.shark), e.owed]
		"overdue":
			return "You're late paying %s. You now owe %d cr, and a collector has taken %d crates." % [shark(e.shark), e.owed, e.taken]
		"assassin":
			return "An assassin finds you. You're wounded, and can't travel for a while." if e.wounded else "Someone tries to kill you, and misses. The crew are shaken."
		"recycler_failed":
			return "The water recycler has broken down."
		"seized":
			if e.has("shark"):          # a lender's people, not customs
				return "%s's people take %d cr from you, towards what you owe." % [shark(e.shark), e.cost]
			return "Customs find your %s. They take it all and fine you %d cr." % [", ".join(e.goods.map(func(g): return good(data, g))), e.fine]
		"treat":
			return "The crew get their night on the town."
		"forfeited":
			return "You've lost the job \"%s\". Its cargo has been taken back, and your standing with %s falls." % [job(data, e.job, e.get("day", 0) / data.rules.job_renew_days), the_faction(data.ports[data.jobs[e.job].from_port].faction)]
		"treat_missed":
			return "The crew were expecting a night on the town. Morale falls."
		"accident":
			return "The crew are tired and careless, and there's been an accident."
		"patched":
			return "The recycler's been patched. It won't last."
		"repaired":
			return "The recycler's been properly repaired."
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
			return "You leave the %s behind and head back." % data.stations[e.station].name.to_lower()
		"fault_omen":
			return data.faults[e.fault].text.omen
		"fault_started":
			return data.faults[e.fault].text.started
		"fault_patched":
			return data.faults[e.fault].text.patched
		"fault_repaired":
			return data.faults[e.fault].text.repaired
		"fault_patch_failed":
			return "%s (You rolled %d and needed %d.)" % [data.faults[e.fault].text.patch_failed, e.total, e.needed]
		"bank_warning":
			return "Quillon Bank sends a polite reminder. You owe %d cr by day %d. After that, they take the ship." % [e.owed, e.due]
		"certified":
			return "Your laboratory has its certificate. From now on you can sell any fine or rare plants it has tested at any market, and the firms will send a courier to collect them."
		"warrant_taken":
			return "You take the job: %s." % e.name
		"sighted":
			return "They're here. %s was in the back room less than an hour ago." % e.name
		"trail":
			return "They aren't here. People say %s is at %s now." % [e.name, port(data, e.place)]
		"prisoner_taken":
			return "%s goes down, and you take them alive, %s." % [e.name, "into the brig" if e.brig else "handcuffed in the bunk room. The crew aren't happy about it"]
		"snatched":
			return "%s goes down, and you tie them up and carry them aboard. People saw. The crew won't look at you." % e.name
		"marked":
			return "%s goes down and doesn't get up. People saw. The crew won't look at you." % e.name
		"fee_paid":
			return "You're paid for %s: %d cr. Nobody shakes your hand." % [e.name, e.amount]
		"got_away":
			return "%s has got away, and won't be staying around here." % e.name
		"delivered_up":
			return "You hand %s over, and you're paid %d cr." % [e.name, e.amount]
		"escaped":
			return "%s has got out of the handcuffs and off the ship. A brig would have held them." % e.name
		"warrant_lapsed":
			return "The warrant for %s has expired." % e.name
		"driven_off":
			return "They drive you back to your own ship, and theirs gets away. You've lost the job."
		"prize_lost":
			return "They hold the forward cabin, and you have to leave with nothing."
		"raid_beaten_off":
			return "The last of them goes back through the airlock, and their ship pulls away."
		"skill_up":
			return "%s learned something from that. They're %s now." % [person(data, e.who).capitalize(), data.fight.skill.names[e.rank]]
		"died":
			return ("%s doesn't get up. Nobody can fill the post until you hire someone at a bar." if e.post != "" else "%s doesn't get up. That was the risk you were paying them to take.") % person(data, e.who).capitalize()
		"signed":
			return "%s signs on." % person(data, e.who).capitalize()
		"merc_hired":
			return "%s takes your %d cr and comes aboard." % [person(data, e.who).capitalize(), e.cost]
		"brought":
			return ("%s comes along." if e.coming else "%s stays aboard.") % person(data, e.who).capitalize()
		"fight_start":
			if e.why == "warrant":
				return "The blades come out: %d of you against %d of them. The one with the gold ring is the one you want." % [e.ours, e.theirs]
			var aboard := {"boarding": "Their crew are waiting for you inside the airlock", "prize": "Their crew won't give up the ship", "raid": "They've jammed your drive, and they're coming through the airlock"}
			if aboard.has(e.why):
				return "%s: %d of them, blades drawn, against %d of yours." % [aboard[e.why], e.theirs, e.ours]
			if e.why == "host":
				return "The household guard comes out of the dark with blades drawn: %d of them, and %d of you. The one you want is behind them." % [e.theirs, e.ours]
			if e.why == "after":
				return "There are %d of them, and they stand up. There are %d of you." % [e.theirs, e.ours]
			if e.why == "rivals":
				return "They don't clear off. There are %d of them, and %d of you." % [e.theirs, e.ours]
			if e.why == "doom":
				return "The doors shut behind you, and there's nobody beside you. There are %d of them, and there's you." % e.theirs
			if e.why == "sharks":
				return "The lenders' people have found you. There are %d of them, with blades drawn, and %d of you." % [e.theirs, e.ours]
			return "Somebody's been listening. %d of them come in with blades drawn, and there are %d of you." % [e.theirs, e.ours]
		"fight_hit":
			return "%s strikes %s for %d%s." % [fighter(data, e.who).capitalize(), fighter(data, e.whom), e.n, ": down" if e.down else ""]
		"fight_left":
			return "%s gets out through the door." % fighter(data, e.who).capitalize()
		"bank_took_ship":
			return "You didn't pay in time. Quillon Bank takes the ship, and turns the crew out with nothing but the clothes they're wearing. Then the bank's people come for you."
		"shark_demand":
			if e.again:
				return "The lenders' man is back, and he isn't smiling. \"%d cr, Captain. Get it under 20,000 by day %d. I've told them you will, so don't make me look silly.\"" % [e.owed, e.by]
			return "A lender's man is waiting for you at the dock. \"You owe %d cr. That's a lot for one ship to carry around. Get it under 20,000 by day %d, and we'll stay friends.\"" % [e.owed, e.by]
		"shark_ruin":
			return "\"Oh well,\" says the lender. \"Shame. I'll have your ship, then. I hear it's special.\""
		"robbed_hurt":
			return "Somebody knew how much money you had, and was waiting for you. You're robbed, and hurt. It takes you two days to get back on your feet%s." % (", and the medical pod isn't any more comfortable the second time" if e.times >= 2 else "")
		"crew_gave_out":
			return "Your crew haven't healed from the last fight. They tire early and fall back, and you're left standing alone in the middle of the room."
		"fight_end":
			return {"won": "They've had enough, and they run.", "lost": "You lose, and you're lucky to get back to the ship.",
				"fled": "You get out of the door and away.", "broken_up": "Someone's called the wardens. Everybody scatters.",
				"slipped": "They're out of the door before anyone can stop them."}[e.result]
		"patched_up":
			return "%s is badly hurt. The doctor costs %d cr, and it takes two days." % [person(data, e.who).capitalize(), e.cost]
		"bar_job":
			var entry: Dictionary = data.jobs[e.job]
			return "Someone has a quiet word with you. There's a job going to %s that nobody's advertising. It's on your Jobs page." % port(data, entry.to_port)
		"bar_tip":
			var where: String = port(data, e.to)
			if data.system_of(e.to) != data.system_of(e.from):
				where += ", in %s" % data.systems[data.system_of(e.to)].name
			return "A trader gives you a tip: %s costs %d cr a crate here, and sells for %d cr at %s." % [data.goods[e.good].name.to_lower(), e.buy, e.sell, where]
		"bar_relic":
			return "A prospector has had a few, and wants to talk. \"There's stuff out at %s, in %s, that no person ever made. Take a landing party.\"" % [port(data, e.place), data.systems[data.system_of(e.place)].name]
		"bar_lead":
			return "Someone in %s tells you: %s" % [data.bar.venues[e.get("where", "bar")].said, e.text]
		"bar_repair":
			return "Whoever's mending the %s likes to talk while they work." % data.faults[e.fault].name.to_lower()
		"bar_nothing":
			return "You hear a lot of talk, and none of it's any use."
		"wreck_lab":
			return "Beyond the plants, the landing party finds a crashed ship. Its laboratory pod is still in one piece, and there's nobody left who needs it."
		"salvaged_lab":
			return "You winch the laboratory aboard and bolt it into the bay."
		"story_paid":
			return data.rules.story_pay.steps[e.step].text % e.amount
		"brief_taken":
			return "You take Brandt's brief. It's on your Jobs page."
		"sighting":
			return "%s\n\nYou add it to Brandt's file." % data.dossier.facts[e.leader][e.way]
		"choir_said":
			return data.choir.talk[e.stage]["replies_met" if e.get("met", 0) > 0 else "replies"][e.choice]
		"choir_closed":
			return data.choir[["close", "close_met", "close_mirror"][e.get("met", 0)]]
		"courier_taken":
			return data.choir.taken
		"relics_seized":
			return "\n\n".join(PackedStringArray(data.choir.seized)) if e.errand == 1 else "At the lock, the Choir's people take %d relic%s out of your hold. They're very polite about it. Relics aren't allowed in Choir's Vigil." % [e.n, "" if e.n == 1 else "s"]
		"courier_done":
			var dark: String = "_dark" if e.seen == 0 else ""
			var told := PackedStringArray(data.choir.delivered if e.seen == 0 else [])
			told.append_array(data.choir.told)
			told.append(data.choir["respect" + dark])
			told.append("%s\n\nYou are paid %d cr." % [data.choir["relay" + dark], data.choir.pay])
			return "\n\n".join(told)
		"moon_proof":
			return "For %s: %s, %d of %d." % [data.moons.moons[e.moon].name, e.what, e.n, e.need] \
				+ ("\n\n" + data.moons.trials[e.moon].heard if e.get("done", 0) == 1 and data.moons.trials[e.moon].has("heard") else "")
		"hollow_told":
			return data.comms.report.said + "\n\n" + "\n\n".join(PackedStringArray(data.comms.report.lines))
		"moon_stage":
			return data.moons.trials[e.moon].stages[e.stage].ask
		"orders_near":
			return data.moons.orders[e.n].near
		"orders_caught":
			return data.moons.orders[e.n].text + (" " + data.moons.seen_turning if e.n == 0 and e.get("seen", 0) == 1 else "")
		"orders_missed":
			return data.moons.orders_missed
		"moon_told":
			return data.comms.reports[e.moon].said + "\n\n" + "\n\n".join(PackedStringArray(data.comms.reports[e.moon].lines))
		"command_named":
			return data.comms.command.named % names_of(data, e.who)
		"command_cleared":
			var c: Dictionary = data.comms.command
			return "\n\n".join(PackedStringArray([c.cleared, c.found[e.n], c.right if e.n == 3 else c.missed, c.after]))
		"moon_hand":
			return data.moons.trials[e.moon].hand + "\n\n" + data.moons.trials[e.moon].gift
		"moons_gathered":
			return data.moons.all + "\n\n" + data.chord.intro
		"chord_consent":
			return data.chord.last.agreed
		"chord_open":
			return data.chord.opened % [port(data, e.world), {7: "seven", 9: "nine"}.get(e.turns, str(e.turns))]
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
		"world_rung":
			return "The ship runs the transducer at the dock for a while, and %s starts to ring. That makes %d worlds." % [port(data, e.world), e.n]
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
		"scan_no_hunter":
			return data.scanner.hunters.texts.nothing
		"scan_hunter":
			return data.scanner.hunters.texts.heard % data.scanner.hunters.ships[e.ship]
		"scan_overheard":
			return data.scanner.hunters.texts.overheard
		"scan_tip":
			return data.scanner.hunters.texts.tip % person(data, e.who)
		"forewarned":
			return data.scanner.hunters.texts.further if e.away > 0 else data.scanner.hunters.texts.closer
		"scan_picket":
			return data.scanner.texts.picket
		"scan_contact":
			return (data.scanner.texts.contact_distress if e.ship == "distress" else data.scanner.texts.contact) % _ship_text(data, e.ship)
		"scan_faint":
			return (data.scanner.texts.faint_distress if e.ship == "distress" else data.scanner.texts.faint) % _ship_text(data, e.ship)
		"upgraded":
			if data.rules.upgrades[e.part].fault == "":
				return "The yard hands over the %s. That's one more thing between your crew and the next bad day." % data.rules.upgrades[e.part].name.to_lower()
			return "The yard fits the %s. That's one part you won't have to worry about again." % data.rules.upgrades[e.part].name.to_lower()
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
			return "Command's letter covers you. Haldmark pays %d cr for the ship you destroyed." % e.amount
		"hunt_empty":
			return data.scanner.texts.hunt_empty
		"scan_tired":
			return data.scanner.texts.tired
		"scan_report":
			return data.scanner.texts.report % [person(data, e.who), e.line]
		"matter_begun", "matter_found":
			return _matter_line(data, e, "report" if e.kind == "matter_begun" else "found")
		"matter_clue":
			return matter_clue(data, e.matter, e.posts.map(func(p): return now(data, p)))
		"matter_left":
			return "That leaves only one answer. " + _matter_line(data, e, "found")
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
			return "%s, on the intercom: \"Captain, Haldmark's pickets are across the way to %s. I've taken us under, and we're going in silent. If a hunter finds us here, it won't want to chat.\"" % [navigator, port(data, e.to)]
		"blockade_slipped":
			return "%s, on the intercom: \"Captain, there are warships blockading the lane to %s. I've taken us under, and we're going through silent. If a hunter finds us here, it won't want to chat.\"" % [person(data, e.who) if e.get("who", "") != "" else "The Navigator", port(data, e.to)]
		"blockade_started":
			return "Signals Room, on the radio: Haldmark's warships have closed the lanes into Halden Gate and Cairn. The only way in is to run silent. The smugglers are already making plans."
		"blockade_lifted":
			return "Signals Room, on the radio: the pickets are leaving Halden Gate and Cairn. The lanes there are open again."
		"blockade_returned":
			return "Signals Room, on the radio: Haldmark's warships are back across the lanes into Halden Gate and Cairn, and nobody will say why. A ship that runs silent can still get in."
		"waking":
			return "The console has started talking. Go to the Dock page."
		"waking_said":
			return "%s\n\n%s" % [data.waking.stages[e.stage].choices[e.choice], data.waking.stages[e.stage].replies[e.choice]]
		"waking_closed":
			return "The crew go back to work."
		"passenger_asked":
			return "A message drone's come from Brandt, with a new brief for you. It's on the Dock page."
		"bay_added":
			return "The yard opens up a second bay. They'll be done by %s, and the bar, the market and the rest are open to you until then." % watch(e.get("by", 0))
		"yard_done":
			return "The yard has finished with the ship. You can leave when you like."
		"host_missed":
			return data.passenger.missed % data.dossier.leaders[e.leader].name
		"host_taken":
			return data.passenger.ways[e.way].said
		"assayed":
			return data.passenger.assay.told % data.dossier.leaders[e.leader].name
		"host_gone":
			return data.passenger.assay.safe % data.dossier.leaders[e.leader].name
		"passenger_closed":
			return "Haldmark has its answer: the other side's leaders have parasites."
		"conduct_reopened":
			var left: PackedStringArray = PackedStringArray(e.leaders.map(func(id): return "%s at %s" % [data.dossier.leaders[id].name, port(data, data.dossier.leaders[id].port)]))
			return "Brandt has been back through your file, and it isn't finished: \"I closed this too soon. I still need something that holds on %s.\"" % " and ".join(left)
		"conduct_closed":
			return data.dossier.close.news
		"told_brandt":
			var said := PackedStringArray([data.dossier.report.say % data.dossier.leaders[e.leader].name])
			for kind in e.kinds:
				said.append(data.dossier.report.kinds[kind])
			said.append(data.dossier.report[e.verdict] if e.verdict != "holds" or e.get("n", 1) < 2 else data.dossier.report.holds_more[mini(e.n, 4) - 2])
			return "\n\n".join(said)
		"file_note":
			return "%s\n\nYou add it to the file on %s." % [data.dossier.facts[e.leader][e.way], data.dossier.leaders[e.leader].name]
		"order_taken":
			var wanted := _order(data, e.order)
			return data.orders.texts.taken % [wanted.ship, port(data, wanted.between[0]), port(data, wanted.between[1])]
		"order_contact":
			return data.orders.texts.contact % _order(data, e.order).ship
		"order_done":
			return data.orders.texts.done % [_order(data, e.order).ship, e.amount]
		"order_wasted":
			return data.orders.texts.wasted % _order(data, e.order).ship
		"order_lapsed":
			return data.orders.texts.lapsed % _order(data, e.order).ship
		"trace_taken":
			return "You take the job of following the %s." % ship(data, e.trace)
		"ship_sighted":
			return "The %s is here, loading supplies." % ship(data, e.trace)
		"ship_trail":
			return "It isn't here. Somebody mentioned seeing the %s at %s." % [ship(data, e.trace), port(data, e.place)]
		"shadowing":
			return "You go under, and fall in behind the %s." % ship(data, e.trace)
		"overheard":
			return "You're close enough to hear them. That's %d of %d." % [e.got, e.need]
		"slipped_away":
			return "It moves out of range before you've heard enough. You can try again when you find it next."
		"intercepted":
			return "You sit quietly in the shadow of the %s, and write down every word it sends." % ship(data, e.trace)
		"spotted":
			return "The %s sees you, and runs. Its owners will hear about it. You've lost the job." % ship(data, e.trace)
		"trace_paid":
			return "Your client reads it twice, goes a bit pale, and pays you %d cr." % e.amount
		"trace_told":
			return "Command takes it without a word and pays you %d cr. Your client will have to go on wondering." % e.amount
		"trace_lapsed":
			return "The %s is long gone, and your client has given up waiting." % ship(data, e.trace)
		"career":
			if e.id == "freelance":
				return "You tell Command you'll go your own way. You won't get any money from them, and you won't owe them any. You can still take up any line of work, once the ship is fitted for it."
			var line: String = data.rules.career.names[e.id]
			var out: String = "Command has made a note that you're taking up %s." % line
			if e.amount > 0:
				out += " They give you %d cr towards it." % e.amount
			if e.lent > 0:
				out += " They lend you %d cr, which you'll pay back out of what you earn." % e.lent
			if e.pod != "":
				out += " %s is fitted for you" % ("A brig" if e.pod == "brig" else "A listening rig") + (", on the same terms: %d cr owed in all." % e.owed if e.owed > 0 else ", at their cost.")
			return out
		"backed":
			return "The consortium lends you %d cr against your samples. You owe %d cr. They'll take %d%% of each sale of plants until it's paid, and there's no deadline." % [e.got, e.owed, e.share]
		"warrant_reported":
			return "You tell Command who wants %s. They thank you, quietly, and pay you %d cr. Somebody here will have noticed." % [e.name, e.amount]
		"lab_deal":
			return "The buyer knows you by now, and has a laboratory fitted for you. It costs %d cr. They'll take %d%% of each sale until it's paid, with no interest and no deadline." % [e.cost, e.share]
		"rig_out":
			return data.rigs.kinds[e.of].start[e.rig]
		"rig_turn":
			return data.rigs.kinds[e.of].did[e.way] + ("" if e.got.is_empty() else " That's %s." % RigPage.load_of(data, e.got))
		"rig_home":
			if e.broke == 1:
				return "%s It costs %d cr to put right, and you have %d crate%s left." % [data.rigs.kinds[e.of].broke, e.cost, e.crates, "" if e.crates == 1 else "s"]
			return data.rigs.kinds[e.of].empty if e.crates == 0 else "%s %d crate%s go%s into the hold." % [data.rigs.kinds[e.of].home, e.crates, "" if e.crates == 1 else "s", "es" if e.crates == 1 else ""]
		"rig_card":
			return data.rigs.kinds[e.of].card
		"fetch_short":
			var want: Dictionary = data.jobs[e.job].fetch
			return "They're waiting here for %s, and you have %d of the %d crates. The job's still yours until its last day." % [wanted(data, want), e.have, want.crates]
		"guests_saw":
			return "The stars go out, and there's a long silence in the passenger bunks. Then somebody says, \"What was *that*?\" They've seen the drive now, and they'll tell people."
		"guests_talk":
			return "Your passengers go ashore, and they can't wait to tell people what they saw. Hunters will be looking harder for you for the next %d days." % e.days
		"surveyed":
			return "The landing party spreads out everything they've found. Choose what to take back."
		"took":
			var found: String = load("res://core/expedition.gd").item(data, e.item).name.to_lower()
			return ("The %s falls apart when you try to lift it." if e.lost else "You take a crate of %s aboard.") % found
		"tested":
			return "The laboratory's finished its tests."
		"sold_finds":
			var sold: String = load("res://core/expedition.gd").item(data, e.item).name.to_lower()
			return "You sell %d crates of %s for %d cr.%s" % [e.crates, sold, e.got, " %d cr of that goes towards the laboratory." % e.paid if e.get("paid", 0) > 0 else ""]
		"discarded_finds":
			return "You throw out %d crates of %s. The hold's clear." % [e.crates, load("res://core/expedition.gd").item(data, e.item).name.to_lower()]
		"fitted":
			return "The yard fits the %s. They'll be done by %s, and the bar, the market and the rest are open to you until then." % [data.pods[e.pod].name.to_lower(), watch(e.get("by", 0))]
		"lent":
			return "Haldmark Command fits a %s for the job, free of charge. You can keep it, but it's still theirs. Hand it back at %s and they'll be grateful. Sell it somewhere else and they won't be." % [data.pods[e.pod].name.to_lower(), " or ".join(data.rules.command_return_at.map(func(p): return port(data, p)))]
		"returned":
			return "You give the %s back to Command, and Haldmark thinks better of you." % data.pods[e.pod].name.to_lower()
		"sold_lent":
			return "The yard buys the %s from you. It was Command's, and Haldmark will mind." % data.pods[e.pod].name.to_lower()
		"unfitted":
			return "The yard takes the %s off, and gives you back part of what it cost." % data.pods[e.pod].name.to_lower()
		"report":
			return "Something's happened aboard. Go to the Officers' Mess."
		"accused":
			return "You charge %s with spying. They're %s until you can put them off the ship." % [crew(data, e.person), "locked in the brig" if e.get("brig", false) else "handcuffed in the bunk room"]
		"last_call":
			return data.rules.last_call_text
		"named_no_one":
			return "You don't accuse anyone."
		"handed_over":
			return "You put %s off the ship. You had the right person." % crew(data, e.person)
		"released":
			return "%s wasn't the spy. They stay aboard, and they won't forget this." % crew(data, e.person)
		"left":
			return "%s wasn't the spy, and won't work for you after this. They leave the ship." % crew(data, e.person)
		"fled":
			return "%s was the spy. They've slipped off the ship and reported you. The ship is seized, and the crew are arrested." % crew(data, e.person)
		"hired":
			return "%s joins the crew." % candidate(data, e.post, e.candidate).name
		"state_started":
			return "News: " + data.states[e.state].headline % data.systems[e.system].name
		"state_ended":
			return "News: the %s in %s is over." % [data.states[e.state].name.to_lower(), data.systems[e.system].name]
		"hunt":
			return "You turn on the hunter. The array draws it for you in the hologram."
		"hunt_hot":
			return "You can't hold the heat any longer. You're coming up, and the hunter knows where."
		"hunt_fix":
			return "The sweep comes back, and there it is."
		"hunt_heard":
			return "You keep still and listen. You have its heading."
		"hunt_crept":
			return "You creep forward one square."
		"hunt_noticed":
			return "It's felt your sweeps. It turns to fight."
		"hunt_missed":
			return "You surface too far away from it. It's charging its jump drive, and now it's a duel."
		"hunt_lost":
			return "The hunter gets away. The chase has shaken something loose."
		"duel":
			if e.get("open", 0) == 1:
				return "A hunter's come out ahead of you, and you have passengers aboard who don't know about the drive. The ship's still in the open. You can out-jump it up here, or take her under."
			return "The hunter has found you, and it's charging its jump drive. It's a duel."
		"duel_miss":
			return "You both jump, and neither of you is caught."
		"duel_destroyed":
			return "You come out right in front of it. Space collapses in its path, and the hunter is gone."
		"duel_crippled":
			return "You come out right behind it, and its drive fails."
		"duel_lost":
			return "It comes out on top of you. The collapse catches the ship and throws it clear, damaged."
		"duel_alongside":
			return "You've been jumping about for too long, and the hunter has worked out where you'll be next. There's a clang as it locks on to the hull. They're coming aboard."
		"duel_broke_off":
			return "The hunter gives up. All that jumping has shaken something loose."
		"duel_boarded":
			return ("Your party comes back with %d cr in goods and papers." if e.won else "They beat your party back. It costs %d cr to treat the wounded.") % e.amount
		"duel_left":
			return "You leave it drifting. The crew are pleased with themselves."
		"thrown":
			return "The hunter jumps in front of you and knocks you off course. You're heading for %s now, not %s." % [port(data, e.to), port(data, e.meant)]
		"black_market":
			return "Nobody saw you come in to %s. There's no inspection, and the black market will deal with you, just this once." % port(data, e.at)
		"back_under":
			return "You let the ship cool down, and then take it under. Nobody will see you come in to %s, if you can stay hidden." % port(data, e.to)
		"crew_protest":
			return "The crew don't like it. There's nothing to hide at %s, and running silent for no reason makes people curious. The hunters will notice." % port(data, e.to)
		"hired_hunter":
			return "There's a ship overhead, and it isn't a navy one. Somebody's paid for it, to stop you asking questions. Silent running."
		"hunter":
			return "There's a hunter overhead. Silent running."
		"raider":
			return data.scanner.texts.raider_dive
		"patrol":
			return data.scanner.texts.blockade_dive if e.has("blockade") else data.scanner.texts.patrol_dive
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
				return "The crew are muttering. The ship's gone too long without repairs, and morale is low. Somebody says that the drive won't take many more runs like this one."
			return "The engineer won't budge. The ship isn't fit for warp. \"Mend her before the next run, Captain. If you don't, I can't tell you where we'll come out.\""
		"warp_bomb":
			if e.get("first", false):
				return "There's a thump, and you feel it all the way through the hull. It's a warp bomb. The hunters know that you're hiding in a hole in subspace, and they're trying to shake it shut. Each bomb heats the hull and helps them to find you. If enough of them go off, the hole will close and throw you out. It's worse if the ship needs repairs, or the crew are unhappy."
			return "Another warp bomb. The hole you're hiding in shudders: %d of %d." % [e.hole, e.most]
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
				cost.append("morale has fallen")
			return "%s was left too long: %s." % [k2.name, " and ".join(cost)]
		"hunter_lingers":
			return "This hunter isn't leaving. It's going to sit there and wait for you, for as long as it takes. You'll have to vent the heat before it builds up."
		"silence":
			return "There's nothing to hear but the hull ticking. Search %d, heat %d." % [e.search, e.heat]
		"dive_over":
			return {"clean": "The hunter moves off. It never knew you were there. The crew breathe out.",
				"costly": "The hunter gives up, but it's shaken something loose.",
				"found": "You've been found." if e.get("duel", false) else "You've been found, and it costs you days and money to get away."}[e.outcome]
		"deep":
			return "You go under, and wait for the messenger drone."
		"drone_heard":
			return "The array has caught something new. A messenger drone, the faster-than-light mail, dropped out of subspace, sent its message and was gone. No other ship could have heard it from here. Yours could catch what those drones carry, and somebody might pay for that."
		"captured":
			return "You've caught the drone's report."
		"report_got":
			return "You surface with the report."
		"intercept_lost":
			return "The drone has gone, and you've lost the job."
		"pursued":
			return "The hunters are taking an interest in you. Expect one soon."
		"chapter":
			return "Command says that the agent is off your ship."
		"ended":
			if data.peril.endings.has(e.get("outcome", "")):
				return data.peril.endings[e.outcome].line
			return {"impounded": "You didn't pay in time. Quillon Bank has had your ship seized.", "killed": "The lenders are finished with you.", "fell": "You don't get up."}.get(e.get("outcome", ""), "The case is closed.")
	return ""


# The sign of a hidden trouble, and who it could be. For a quarrel it's a plain list; for the rest it's one or another.
static func matter_clue(data, matter: String, names: Array) -> String:
	var kind: Dictionary = Matters.kind_of_data(data, matter)
	var list: String = Places.listed(names)
	return kind.clue % (list if kind.get("pair", false) else list.replace(" and ", " or "))


# Brandt's brief for chapter 4 answers what the Captain said at the end of chapter 3.
static func passenger_brief(game) -> Array:
	var brief: Dictionary = game.data.passenger.brief
	var picked: Array = game.waking.get("picked", [])
	return [brief.blind] + brief.lines.slice(1) if picked.size() > 3 and picked[3] == 0 else brief.lines


# The end of chapter 4, told about the leader who was taken.
static func passenger_close(game) -> Array:
	var id: String = game.passenger.id
	return game.data.passenger.close.lines.map(func(line): return line.format({"name": game.data.dossier.leaders[id].name.split(" ")[-1], "hour": game.data.passenger.assay.hour[id]}))


# One line of a matter's words: the kinds that involve two people take both names, the one spoken to first.
static func _matter_line(data, e: Dictionary, field: String) -> String:
	var kind: Dictionary = Matters.kind_of_data(data, e.matter)
	if kind.get("pair", false):
		return kind[field] % [now(data, e.post), now(data, e.get("with", e.post))]
	return kind[field] % now(data, e.post)


# The people picked out of Brandt's six, in a sentence.
static func names_of(data, who: Array) -> String:
	var names: Array = who.map(func(p): return data.comms.command.people[p])
	return ", ".join(PackedStringArray(names.slice(0, -1))) + " and " + names[-1]


# What a contract asks for: "ore", or "copper ore or better".
static func wanted(data, fetch: Dictionary) -> String:
	if fetch.grade == 0:
		return "any " + String(data.rigs.kinds[fetch.kind].need)
	return data.expeditions.kinds[fetch.kind]["items"][fetch.grade].name.to_lower() + " or better"


# What goes with a job: its crates, the passengers, or the ore or gas still to be found.
static func load_of(game, id: String) -> String:
	var entry: Dictionary = game.data.jobs[id]
	if entry.has("fetch"):
		return ", %d crates of %s (you have %d)" % [entry.fetch.crates, wanted(game.data, entry.fetch), Rigs.held_for(game, entry.fetch)]
	if entry.crates == 0:
		return ""
	return ", %d crate%s" % [entry.crates, "" if entry.crates == 1 else "s"]
