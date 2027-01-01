# Loads and checks the authored data. Read-only during play.
extends RefCounted

const Num = preload("num.gd")
const FILES: Array[String] = ["systems", "ports", "goods", "jobs", "rooms", "crew", "rules", "spy_case", "replacements", "life", "ship_voice", "pods", "faults", "stations", "expeditions", "states", "bar", "fight", "bounty", "tracking", "liaison", "dossier", "waking", "passenger", "comms", "moons", "choir", "chord", "intro", "scanner", "matters", "shifts", "flavour", "lore", "reel", "storylets", "peril", "places", "orders", "chances", "diary", "after", "work", "night", "hack", "rigs"]

var systems: Dictionary = {}  # id -> system: its name, its ports and where they sit on the map
var ports: Dictionary = {}   # id -> port
var spots: Dictionary = {}   # port id -> Vector2: where it is drawn on the system map
var wreck := Vector2.ZERO    # the wrecked station, on the start system's map
var goods: Dictionary = {}
var jobs: Dictionary = {}
var rooms: Dictionary = {}
var chances: Dictionary = {}
var life: Dictionary = {}
var ship_voice: Dictionary = {}
var crew: Dictionary = {}
var rules: Dictionary = {}
var spy_case: Dictionary = {}
var stations: Dictionary = {}       # id -> abandoned station: found, claimed, used as a store
var faults: Dictionary = {}         # id -> ship fault: what it does and how it is fixed
var pods: Dictionary = {}           # id -> pod: what a yard can fit
var replacements: Dictionary = {}   # crew id -> {candidates}
var bar: Dictionary = {}           # which places have one, what a round costs, the talk of the trade
var fight: Dictionary = {}         # the blade fight: styles, fighters and maps
var bounty: Dictionary = {}
var tracking: Dictionary = {}
var liaison: Dictionary = {}
var comms: Dictionary = {}
var moons: Dictionary = {}
var choir: Dictionary = {}
var chord: Dictionary = {}
var intro: Dictionary = {}
var scanner: Dictionary = {}
var matters: Dictionary = {}
var shifts: Dictionary = {}
var flavour: Dictionary = {}
var lore: Dictionary = {}
var orders: Dictionary = {}         # Command's prize orders: see orders.gd
var night: Dictionary = {}          # what the crew get up to on a night on the town (docs/plan-g67-ways-and-people.md)
var places: Dictionary = {}         # what each place and system is like: see places.gd
var reel: Dictionary = {}
var after: Dictionary = {}          # Part 2: see after.gd
var work: Dictionary = {}           # and its work: see work.gd
var hack: Dictionary = {}           # the hacking game: its maps and its words (core/hack.gd)
var storylets: Dictionary = {}      # crew options by kind of job, and each kind's heat profile
var peril: Dictionary = {}          # lost in warp, warp bombs, ruin: see peril.gd
var dossier: Dictionary = {}
var waking: Dictionary = {}
var passenger: Dictionary = {}
var rigs: Dictionary = {}           # mining and gas skimming: where, how, and what it strains
var expeditions: Dictionary = {}    # sites that can be explored: what the finds are, and who pays for them
var states: Dictionary = {}        # id -> trade or war state
var diary_ids: Dictionary = {}     # the Captain's diary: id -> entry
var diary_on: Dictionary = {}      # event kind -> the entries it can bring
var diary_threads: Array = []       # the small stories a game can pick from
var diary_after: Dictionary = {}   # entry id -> the look-backs that may follow it
var errors: PackedStringArray = []
var _travel: Dictionary = {}  # "a>b" -> days


func load_from(dir: String) -> bool:
	errors = []
	var raw: Dictionary = {}
	for file_name in FILES:
		var path := dir.path_join(file_name + ".json")
		var json := JSON.new()
		if not FileAccess.file_exists(path):
			errors.append("missing " + path)
		elif json.parse(FileAccess.get_file_as_string(path)) != OK:
			errors.append("%s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		else:
			raw[file_name] = Num.whole(json.data)
	if not errors.is_empty():
		return false
	systems = _by_id(raw.systems, "systems")
	ports = _by_id(raw.ports, "ports")
	goods = _by_id(raw.goods, "goods")
	jobs = _by_id(raw.jobs, "jobs")
	rooms = _by_id(raw.rooms, "rooms")
	crew = _by_id(raw.crew, "crew")
	pods = _by_id(raw.pods, "pods")
	faults = _by_id(raw.faults, "faults")
	stations = _by_id(raw.stations, "stations")
	rules = raw.rules
	expeditions = raw.expeditions
	rigs = raw.rigs
	bar = raw.bar
	fight = raw.fight
	bounty = raw.bounty
	tracking = raw.tracking
	liaison = raw.liaison
	comms = raw.comms
	moons = raw.moons
	choir = raw.choir
	chord = raw.chord
	intro = raw.intro
	scanner = raw.scanner
	chances = raw.chances
	after = raw.after
	work = raw.work
	matters = raw.matters
	shifts = raw.shifts
	flavour = raw.flavour
	lore = raw.lore
	places = raw.places
	night = raw.night
	for o in night.outings:
		if not o.has_all(["who", "what", "quiet", "text"]):
			errors.append("a night out is not complete")
	if night.notices.is_empty():
		errors.append("no notices for a quiet night out")
	orders = raw.orders
	diary_ids = {}
	diary_on = {}
	diary_after = {}
	diary_threads = []
	for entry in raw.diary.entries:
		diary_ids[entry.id] = entry
		if entry.has("thread") and not entry.thread in diary_threads:
			diary_threads.append(entry.thread)
		for pair in [["on", diary_on], ["after", diary_after]]:
			for key in entry.get(pair[0], []):
				if not pair[1].has(key):
					pair[1][key] = []
				pair[1][key].append(entry)
	for id in ports:
		if not places.places.has(id) or not places.places[id].has_all(["world", "people", "work", "ruler"]):
			errors.append("places: nothing written about %s" % id)
	for id in systems:
		if not places.systems.has(id):
			errors.append("places: nothing written about the system %s" % id)
	reel = raw.reel
	storylets = raw.storylets
	hack = raw.hack
	peril = raw.peril
	dossier = raw.dossier
	waking = raw.waking
	passenger = raw.passenger
	states = _by_id(raw.states, "states")
	spy_case = raw.spy_case
	life = raw.life
	ship_voice = raw.ship_voice
	replacements = _by_id(raw.replacements, "replacements")
	_travel = {}
	_read_home(systems.values()[0])
	_read_legs()
	_check()
	_read_map()
	return errors.is_empty()


# Is there a shipyard here: where the recycler is repaired or a pod is fitted?
func has_yard(place: String) -> bool:
	return place in rules.full_yards or rules.small_yards.has(place) or place in rules.command_return_at or pods.values().any(func(p): return p.offered and place in p.yards)


# The first system is where the game starts (Grenzstern); its map is the one drawn.
func home_system() -> Dictionary:
	return systems.values()[0]


# What belongs to a system (its start, its legs, the sun routes, where debts are paid, where the ship is repaired)
# is kept under the system and shown to the rest of the code as it was, in rules and the travel times.
func _read_home(home: Dictionary) -> void:
	for key in ["start_port", "repair_port", "sun_routes", "repay_at"]:
		if home.has(key):
			rules[key] = home[key]
		else:
			errors.append("system %s: missing %s" % [home.get("id", "?"), key])


# Every system's legs (any two of its places) and its lanes (from one of its lane heads to a place in another system).
# A journey is one leg: between systems the only way is a lane.
func _read_legs() -> void:
	for system in systems.values():
		for leg in system.get("legs", []) + system.get("lanes", []):
			_travel["%s>%s" % [leg[0], leg[1]]] = leg[2]
			_travel["%s>%s" % [leg[1], leg[0]]] = leg[2]


func system_of(port: String) -> String:
	for system in systems.values():
		if port in system.ports:
			return system.id
	return ""


# Is there a single journey between two places?
func linked(a: String, b: String) -> bool:
	return a != b and days_between(a, b) > 0


func _read_map() -> void:
	var home: Dictionary = home_system()
	spots = {}
	for system in systems.values():      # each system's map has its own coordinates; a port is on one map only
		for port in system.spots:
			spots[port] = Vector2(system.spots[port][0], system.spots[port][1])
	wreck = Vector2(home.wreck[0], home.wreck[1])


# The lanes that leave a place: [{far: the place at the other end, days}].
func lanes_from(port: String) -> Array:
	var out: Array = []
	for system in systems.values():
		for lane in system.get("lanes", []):
			if lane[0] == port:
				out.append({"far": lane[1], "days": lane[2]})
			elif lane[1] == port:
				out.append({"far": lane[0], "days": lane[2]})
	return out


# The rooms the spy case is played in. The array room is manned only while under, so no case uses it.
func case_rooms() -> Array:
	return rooms.keys().filter(func(r): return not rooms[r].get("array", false))


func days_between(a: String, b: String) -> int:
	return _travel.get("%s>%s" % [a, b], 0)


func _by_id(list: Array, what: String) -> Dictionary:
	var out: Dictionary = {}
	for item in list:
		if out.has(item.id):
			errors.append("%s: duplicate id %s" % [what, item.id])
		out[item.id] = item
	return out


func _check() -> void:
	var placed: Array = []
	for system in systems.values():
		for key in ["name", "meaning", "ports", "spots", "wreck"]:
			if not system.has(key):
				errors.append("system %s: missing %s" % [system.id, key])
				return
		for port in system.ports:
			if not ports.has(port):
				errors.append("system %s: unknown port %s" % [system.id, port])
			if not system.spots.has(port):
				errors.append("system %s: port %s has no place on the map" % [system.id, port])
			if port in placed:
				errors.append("port %s is in two systems" % port)
			placed.append(port)
		for port in system.spots:
			if not port in system.ports:
				errors.append("system %s: a map spot for %s, which is not its port" % [system.id, port])
	for port in ports:
		if not port in placed:
			errors.append("port %s is in no system" % port)
	for system in systems.values():
		for lane in system.get("lanes", []):
			if lane.size() != 3 or not ports.has(lane[0]) or not ports.has(lane[1]) or system_of(lane[0]) == system_of(lane[1]) or lane[2] < 1:
				errors.append("system %s: a lane must join two places of different systems, with days" % system.id)
	for station in stations.values():
		if not station.has_all(["name", "system", "from", "days", "capacity", "claim_roll", "told", "heard", "arrived", "claimed", "claim_failed", "seen", "traffic_free", "traffic_decay_days"]):
			errors.append("station %s: missing a field" % station.id)
		elif not systems.has(station.system) or not ports.has(station.from) or station.days < 1 or station.capacity < 1:
			errors.append("station %s: unknown system or port, or no days or room" % station.id)
	for job in jobs.values():
		if job.has("reveals") and not stations.has(job.reveals):
			errors.append("job %s reveals an unknown station" % job.id)
	if not faults.has("recycler"):
		errors.append("faults: the recycler is the first fault")
	for fault in faults.values():
		if not fault.has_all(["name", "where", "wear", "start_morale", "text", "effects", "patch", "repair", "events", "picture"]) \
				or not fault.text.has_all(["started", "patched", "repaired", "sign", "patch_failed", "omen"]) or not fault.patch.has_all(["cost", "journeys", "roll"]) or not fault.repair.has("cost"):
			errors.append("fault %s: missing a field" % fault.id)
		elif not rooms.has(fault.where):
			errors.append("fault %s: unknown room %s" % [fault.id, fault.where])
	for pod in pods.values():
		if not pod.has_all(["name", "text", "bays", "offered", "yards", "cost", "days", "hold", "snare"]):
			errors.append("pod %s: missing a field" % pod.id)
			continue
		for yard in pod.yards:
			if not ports.has(yard):
				errors.append("pod %s: unknown yard %s" % [pod.id, yard])
		if pod.offered and (pod.yards.is_empty() or pod.cost < 1 or pod.days < 1 or pod.bays < 0 or pod.bays > rules.bays):
			errors.append("pod %s is offered but cannot be fitted" % pod.id)
	for yard in rules.get("full_yards", []) + rules.get("small_yards", {}).keys():
		if not ports.has(yard) or rules.small_yards.get(yard, []).any(func(id): return not rules.upgrades.has(id)):
			errors.append("yard %s: unknown place or part" % yard)
	for a in ports:
		for b in ports:
			if a != b and system_of(a) == system_of(b) and days_between(a, b) <= 0:
				errors.append("no travel time %s to %s" % [a, b])
		for table in ["buy", "sell"]:
			for good in goods:
				if not ports[a][table].has(good):
					errors.append("port %s has no %s price for %s" % [a, table, good])
	for o in orders.orders:
		if not o.has_all(["id", "ship", "kind", "between", "pay", "why"]) or not linked(o.between[0], o.between[1]) or not scanner.prizes.has(o.kind) \
				or not o.between.any(func(p): return systems[system_of(p)].sovereign in scanner.marque_sovereigns):
			errors.append("order %s: wrong, or not on a stretch the letter covers" % o.id)
	for job in jobs.values():
		for key in ["from_port", "to_port"]:
			if not ports.has(job[key]):
				errors.append("job %s: unknown port %s" % [job.id, job[key]])
		var room: int = rules.hold_crates
		if job.has("lends"):
			if not pods.has(job.lends) or not job.get("faction_job", false):
				errors.append("job %s lends an unknown pod, or is not a faction job" % job.id)
			else:
				room += pods[job.lends].hold
		if job.crates > room:
			errors.append("job %s does not fit the hold" % job.id)
	for kind in rigs.kinds:
		if not expeditions.kinds.has(kind) or not pods.has(rigs.kinds[kind].pod) or not pods[rigs.kinds[kind].pod].offered or not rigs.kinds[kind].sites.keys().all(func(p): return ports.has(p)):
			errors.append("rigs: %s has no finds, or no pod for sale, or an unknown place" % kind)
	for job in jobs.values():
		if job.has("needs") and (not pods.has(job.needs) or not pods[job.needs].offered):
			errors.append("job %s needs a pod that no yard fits" % job.id)
		if job.has("fetch") and (not rigs.kinds.has(job.fetch.get("kind")) or not job.fetch.get("crates") is int or not job.fetch.get("grade") is int or rigs.kinds[job.fetch.kind].sites.has(job.to_port)):
			errors.append("job %s asks for the wrong thing, or for it where it's found" % job.id)
	var factions: Array = ports.values().map(func(port): return port.faction)
	factions.append_array(rules.other_factions)
	for job in jobs.values():
		for option in job.get("decision", {}).get("options", []):
			for faction in option.standing_pass.keys() + option.standing_fail.keys():
				if not faction in factions:
					errors.append("job %s: unknown faction %s" % [job.id, faction])
	for port in ports:
		if jobs.values().filter(func(job): return job.from_port == port).is_empty():
			errors.append("port %s offers no job" % port)
	var sensed: Array = spy_case.door_sensor_rooms
	for room in sensed + spy_case.logged_rooms:
		if not rooms.has(room):
			errors.append("spy case: unknown room %s" % room)
	for person in crew:
		if not spy_case.crew.has(person):
			errors.append("spy case: nothing for %s" % person)
			continue
		var entry: Dictionary = spy_case.crew[person]
		for room in entry.routine:
			if not rooms.has(room):
				errors.append("spy case: %s has unknown room %s" % [person, room])
		for item in entry.items:
			if not spy_case.trace_items.has(item):
				errors.append("spy case: %s has unknown item %s" % [person, item])
	for item in spy_case.trace_items:
		var owners: Array = spy_case.crew.keys().filter(func(p): return item in spy_case.crew[p].items)
		if owners.size() != 2:
			errors.append("spy case: %s needs exactly two owners" % item)
	var incident_rooms: Dictionary = {}
	for incident in spy_case.incident_pool:
		if not incident.room in sensed:
			errors.append("spy case: an incident is in %s, which has no door sensor" % incident.room)
		incident_rooms[incident.room] = true
	if incident_rooms.size() < spy_case.incidents:
		errors.append("spy case: incidents need %d different rooms" % spy_case.incidents)
	for job in jobs.values():
		if not job.has("decision"):
			continue
		for option in job.decision.options:
			if not option.has_all(["text", "pay", "roll_needed", "fail_cost", "standing_pass", "standing_fail", "morale", "extra_days", "up_front_cost", "paid_on_fail"]):
				errors.append("job %s: an option is missing a field" % job.id)
	for job in jobs.values():
		if job.has("boarding") and not rules.board_party.has(job.boarding.get("ship", "")):
			errors.append("job %s: a boarding with no ship kind in rules.board_party" % job.id)
	var kinds := {}
	for job in jobs.values():
		kinds[job.type] = true
		if job.has("deck"):
			if not storylets.decks.kinds.has(job.type) or not job.deck.has_all(["situation", "good", "bad", "fail_cost", "standing", "standing_fail"]) or job.deck.good < 1 or job.deck.bad < 1:
				errors.append("job %s: its deck is wrong" % job.id)
			if job.has("decision") or job.has("boarding"):
				errors.append("job %s: a deck replaces the decision" % job.id)
	for job in jobs.values():
		if job.get("about", "") == "" and (job.type != "cargo" or job.has("decision")):
			errors.append("job %s says nothing about what it is" % job.id)
	for job in jobs.values():
		if (job.type == "hack") != job.has("hack") or job.has("hack") and (not hack.sizes.has(job.hack.get("size", "")) or not hack.rooms.has(job.hack.get("place", ""))
				or not job.hack.has_all(["situation", "record", "found", "fail_cost", "standing", "standing_fail"])):
			errors.append("job %s: its hacking is wrong" % job.id)
	for kind in storylets.crew_options:
		if not kinds.has(kind):
			errors.append("storylets: crew options for %s, which no job has" % kind)
		var posts := {}
		for option in storylets.crew_options[kind]:
			if not option.has_all(["crew", "text", "pay_percent", "roll_needed", "fail_cost", "standing_pass", "standing_fail", "morale", "extra_days", "up_front_cost", "paid_on_fail"]):
				errors.append("storylets: a %s crew option is missing a field" % kind)
			elif not crew.has(option.crew):
				errors.append("storylets: a %s crew option names %s, who is not a post" % [kind, option.crew])
			elif posts.has(option.crew):
				errors.append("storylets: %s has two options from %s" % [kind, option.crew])
			else:
				posts[option.crew] = true
	for key in ["job_renew_days", "job_renew_pay_percents", "late_percent_per_day", "low_standing_pay_percent", "notoriety_wary", "risk_bonus", "risk_bonus_days",
			"buy_good_percent", "sell_good_percent", "buy_poor_percent", "sell_poor_percent", "restock_days",
			"inspection_one_in", "inspection_hide_roll", "inspection_fine", "elixir_port", "elixir_hide_roll", "elixir_fine",
			"sharks", "boarding", "start_adrift", "adrift_watches", "sun_routes", "pursuit_limit", "repay_at", "bank", "shark_hunt", "career", "board_fight", "raid_fight", "job_grace_days", "jobs_held", "forfeit_standing", "faction_forfeit_standing", "loan_amount", "loan_repay", "loan_days", "collector_crates", "rollover_percent",
			"big_debt", "wound_cost", "wound_days", "treat_cost", "treat_every", "treat_early", "accident_cost",
			"repair_port", "full_yards", "small_yards", "looks_per_day", "trust_start", "trust_search_cost", "trust_confront_cost", "case_deadline_day", "wrong_leaves_percent", "dive"]:
		if not rules.has(key):
			errors.append("rules: missing " + key)
	for who in rules.get("sharks", []):
		var places: Array = rules.get("repay_at", {}).get(who, [])
		if places.is_empty() or places.any(func(p): return not ports.has(p)):
			errors.append("rules: %s is paid nowhere, or somewhere unknown" % who)
	for person in crew:
		if not replacements.has(person) or replacements[person].candidates.size() != 2:
			errors.append("replacements: %s needs two candidates" % person)
		if not spy_case.crew.get(person, {}).has("reason"):
			errors.append("spy case: %s has no reason" % person)
	var dive: Variant = rules.get("dive")
	if not dive is Dictionary or not dive.has_all(["first_journey", "last_journey", "turns", "cycle", "search_max", "heat_max",
			"clean_at_most", "costly_repairs", "found_cost", "found_days", "orders"]) or dive.cycle < 1:
		errors.append("rules: the dive is missing a number")
	else:
		for order in dive.orders:
			if not dive.orders[order].has_all(["name", "heat", "gap", "sweep", "spread"]):
				errors.append("rules: dive order %s is missing a field" % order)
	if not ports.has(rules.start_port):
		errors.append("unknown start port")
