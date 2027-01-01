# The whole game state. It changes only through apply(). No Node or screen code here.
extends RefCounted

const Rng = preload("rng.gd")
const SpyCase = preload("spy_case.gd")
const Jobs = preload("jobs.gd")
const Storylets = preload("storylets.gd")
const Deck = preload("deck.gd")
const Hack = preload("hack.gd")
const Blood = preload("blood.gd")
const Market = preload("market.gd")
const Chances = preload("chances.gd")
const Diary = preload("diary.gd")
const Comms = preload("comms.gd")
const Money = preload("money.gd")
const Ship = preload("ship.gd")
const Investigate = preload("investigate.gd")
const Verdict = preload("verdict.gd")
const Peril = preload("peril.gd")
const Losses = preload("losses.gd")
const Collectors = preload("collectors.gd")
const Boarding = preload("boarding.gd")
const Dive = preload("dive.gd")
const Pods = preload("pods.gd")
const Upgrades = preload("upgrades.gd")
const Yards = preload("yards.gd")
const Expedition = preload("expedition.gd")
const Bar = preload("bar.gd")
const Ready = preload("ready.gd")
const Bounty = preload("bounty.gd")
const Career = preload("career.gd")
const Dossier = preload("dossier.gd")
const Waking = preload("waking.gd")
const Passenger = preload("passenger.gd")
const Tracking = preload("tracking.gd")
const Fight = preload("fight.gd")
const Faults = preload("faults.gd")
const Director = preload("director.gd")
const World = preload("world.gd")
const Moons = preload("moons.gd")
const Command = preload("command.gd")
const Rigs = preload("rigs.gd")
const Aboard = preload("aboard.gd")
const Mail = preload("mail.gd")
const Funds = preload("funds.gd")
const Chord = preload("chord.gd")
const Scanner = preload("scanner.gd")
const Orders = preload("orders.gd")
const Matters = preload("matters.gd")
const Gifts = preload("gifts.gd")
const After = preload("after.gd")
const Choir = preload("choir.gd")
const Duel = preload("duel.gd")
const Hunt = preload("hunt.gd")
const Stations = preload("stations.gd")

const WATCHES_PER_DAY := 4

var data
var game_seed: int = 0
var watch: int = 0          # watches since the start; the clock's only unit
var port: String = ""
var cash: int = 0
var morale: int = 0
var standing: Dictionary = {}     # faction -> -2..2
var notoriety: Dictionary = {}    # faction -> 0..4: bad deeds, which only add up (docs/plan-g15-e7-standing.md)
var job: Dictionary = {}          # the job in hand: {id, day, pay, scale}; empty if none
var deciding: Dictionary = {}     # set while an arrival choice is open: {late}
var voyage: Dictionary = {}       # set while under way: {to, arrive} (the watch of arrival)
var taken: Dictionary = {}        # job id -> day it was last taken
var pay_percent: Dictionary = {}  # job id -> pay change for its next offer
var delivered: Dictionary = {}    # port id -> ordinary jobs delivered for it
var nerve_until: int = 0          # last day on which a recent risk still helps a roll
var cargo: Dictionary = {}        # good -> crates held for trade
var cargo_cost: Dictionary = {}   # good -> what those crates cost
var bought_day: Dictionary = {}   # "port:good" -> day last bought
var bought_n: Dictionary = {}     # "port:good" -> crates bought since it last restocked
var debts: Dictionary = {}        # shark -> {owed, due}
var visit: Dictionary = {}        # what has been done since arriving
var pods: Array = []              # pods fitted in the bays, by id
var finds: Dictionary = {}        # expedition finds in the hold: item -> {raw, tested}
var surveyed: Dictionary = {}     # site -> the day it was last searched
var party_chosen := false         # for this move only: the Captain said who goes (ready.gd)
var expedition: Dictionary = {}   # the landing party out now: kind, the finds laid out, the picks left
var states: Dictionary = {}       # system -> {id, until}: its trade or war state, or the quiet after one
var hunt: Dictionary = {}         # the ship hunting a hunter in subspace (hunt.gd)
var lab_deal: Dictionary = {}     # {visits: {place: selling visits}, owed: cr still to pay for a laboratory taken on payments}
var heard: Array = []             # ids of the jobs heard of in a bar
var ledger: Array = []            # [day, cash, owed] at the end of each day something was done, for the money chart
var fight: Dictionary = {}        # the blade fight under way (fight.gd)
var duel: Dictionary = {}         # the jump duel under way (duel.gd)
var difficulty: Dictionary = {}   # the settings this game is played at: a preset name, percents, and the day they were changed (0: never)
var states_day: int = 0           # the last day the states have been run for
var known: Dictionary = {}        # item -> what the Captain has learned it is worth (poor, fair, fine, rare)
var loaned: Array = []            # the pods among them that Haldmark Command gave
var faults: Dictionary = {}       # ship faults: id -> {broken, patched, in} ("in": journeys until it fails or fails again)
var next_treat: int = 0           # day the crew next expect one
var notes: Array = []             # what the Captain has seen and been told
var looks: Dictionary = {}        # investigating done today: {day, n}
var trust: Dictionary = {}        # crew id -> 0..trust_start
var gone: Array = []              # crew who have left the ship
var accused: Array = []           # everyone ever charged
var wrong: Array = []             # those charged who were not the spy
var held: Dictionary = {}         # the accused awaiting a port: {person, level}
var diary: Dictionary = {}        # the Captain's diary: see diary.gd
var thought := ""                 # what the diary would say aloud about the last action (not saved)
var matters: Dictionary = {}      # crew matters: see matters.gd
var vacancy: String = ""          # the post that must be filled before anything else
var hired: Dictionary = {}        # post -> replacement; "" when the holder has died and nobody is signed yet
var dead: Array = []              # who has died, by person
var mercs: Array = []             # hired fighters aboard, beside the four posts
var warrant: Dictionary = {}      # the bounty in hand (core/bounty.gd)
var prisoner: Dictionary = {}     # someone taken on a warrant; never the spy, who is `held`
var career: Dictionary = {}       # {id, owed}: the line of work taken up on Command's offer
var times: Dictionary = {}        # warrant id -> how often it has been closed: the next is somebody else
var picked: Dictionary = {}       # place -> the day it last gave up something scarce
var glut: Dictionary = {}         # "place|find" -> the day one was last sold there
var quotes: Dictionary = {}       # place -> what each good sold for when last seen there
var trace: Dictionary = {}        # the ship being followed (core/tracking.gd)
var served: Dictionary = {}       # warrant id -> the day it was closed
var skill: Dictionary = {}        # person -> fights they have traded blows in and lived through
var verdict: String = ""          # how it ended: exposed, removed or arrested
var deadline: int = 0             # after this day the spy gets away
var ending: Dictionary = {}       # set once the story is over
var pursuit: int = 0              # the hunters' interest; at the limit another comes
var seen: Dictionary = {}         # port -> good -> what it paid when the ship was last there
var dossier: Dictionary = {}      # {brief, seen}: what the liaison asked, and what has been seen for the file
var waking: Dictionary = {}       # {day, stage, picked, done}: chapter 3, the ship speaking
var passenger: Dictionary = {}    # {asked, id, way, assayed, fate, done}: chapter 4, the host taken
var moons: Dictionary = {}       # {day, heard, met, talk, back}: chapter 5, the Moons
var extra_bay: int = 0            # a second bay, opened at a yard in chapter 4
var chapter: Dictionary = {}      # set once the spy has been put off: that chapter is closed, the game goes on
var dive: Dictionary = {}         # set while a hunter is overhead: {turn, search, heat, offset, known}
var dive_in: int = 0              # journeys until the hunter; 0 once it has come
var stations: Dictionary = {}     # abandoned stations: id -> {known, claimed, stock, cost, traffic, last}
var at: String = ""               # the station the ship is docked at, or ""
var director: Dictionary = {}     # the director: {asked (the last day it was asked), omen (a fault about to begin), due, last}
var events: Array = []            # what the last action caused, for the screens; not saved
var rng = Rng.new()
var case              # the spy case, rebuilt from the seed; never saved
var history: Array = []     # every action applied, in order
var told: Dictionary = {"from": 0, "lines": []}     # the Log: what the player was told, as [day, words], written down at the time by the screen; from: the actions before it was kept


func _init(game_data) -> void:
	data = game_data


# The percents asked for, over Normal; the preset's name is worked out from them.
func _settings(chosen: Dictionary) -> Dictionary:
	var rules: Dictionary = data.rules.difficulty
	var out := {"changed": 0, "preset": "custom"}
	for key in rules.order:
		out[key] = clampi(int(chosen.get(key, rules.presets.normal[key])), rules.min, rules.max)
	for name in rules.presets:
		if rules.order.all(func(k): return out[k] == rules.presets[name][k]):
			out.preset = name
	return out


# Changing the settings during a game. Starting cash and the spy deadline were fixed when it began.
func set_difficulty(chosen: Dictionary) -> void:
	var next := _settings(chosen)
	next.cash = difficulty.cash
	next.deadline = difficulty.deadline
	if data.rules.difficulty.order.any(func(k): return next[k] != difficulty[k]):
		next.changed = day()
		next.preset = "custom"
		for name in data.rules.difficulty.presets:
			if data.rules.difficulty.order.all(func(k): return next[k] == data.rules.difficulty.presets[name][k]):
				next.preset = name
		difficulty = next


# Seeds are cut to 32 bits: a larger number would not survive the trip through a save file.
func new_game(new_seed: int, chosen: Dictionary = {}) -> void:
	difficulty = _settings(chosen)
	game_seed = new_seed & Rng.MASK
	watch = 0
	port = data.rules.start_port
	cash = Money.percent(data.rules.start_cash, difficulty.cash)
	history = []
	told = {"from": 0, "lines": []}
	morale = data.rules.start_morale
	standing = {}
	for place in data.ports.values():
		standing[place.faction] = 0
	for faction in data.rules.other_factions:
		standing[faction] = 0
	notoriety = {}
	for faction in standing:
		notoriety[faction] = 0
	job = {}
	deciding = {}
	voyage = {}
	taken = {}
	pay_percent = {}
	delivered = {}
	nerve_until = 0
	events = []
	cargo = {}
	cargo_cost = {}
	bought_day = {}
	bought_n = {}
	debts = {}
	pods = []
	loaned = []
	finds = {}
	surveyed = {}
	expedition = {}
	known = {}
	states = {}
	states_day = 0
	duel = {}
	fight = {}
	hunt = {}
	ledger = []
	heard = []
	lab_deal = {"visits": {}, "owed": 0}
	visit = new_visit()
	next_treat = data.rules.treat_every
	notes = []
	looks = {"day": 1, "n": 0}
	gone = []
	accused = []
	wrong = []
	held = {}
	vacancy = ""
	hired = {}
	dead = []
	mercs = []
	skill = {}
	warrant = {}
	prisoner = {}
	served = {}
	trace = {}
	times = {}
	picked = {}
	glut = {}
	quotes = {}
	career = {}
	dossier = {}
	waking = {}
	passenger = {}
	moons = {}
	matters = {}
	extra_bay = 0
	verdict = ""
	deadline = Money.percent(data.rules.case_deadline_day, difficulty.deadline)
	ending = {}
	chapter = {}
	seen = {}
	pursuit = 0
	trust = {}
	for person in data.crew:
		trust[person] = data.rules.trust_start
	dive = {}
	rng.setup(game_seed)
	dive_in = rng.between("events", data.rules.dive.first_journey, data.rules.dive.last_journey)
	Faults.start_wear(self)
	director = Director.blank(day())
	stations = {}
	for id in data.stations:
		stations[id] = Stations.blank()
	at = ""
	case = SpyCase.generate(data, game_seed)
	if data.rules.start_adrift:      # out from the wrecked station: nothing to trade with until Haven
		voyage = {"to": port, "arrive": data.rules.adrift_watches, "from": "wreck", "left": 0}
	else:
		Market.look(self)
	note_money()
	Diary.begin(self)


static func new_visit() -> Dictionary:
	return {"sold": {}, "borrowed": {}, "repaid": {}, "extra_treat": 0, "rolled": 0}


# The hunters grow more interested; enough of it brings one to the next journey.
func pursue() -> void:
	Dive.pursue(self)


# A die roll. A miserable crew does everything worse.
func roll() -> int:
	return rng.between("dice", 1, 6) - (1 if morale <= 2 else 0)


func day() -> int:
	return 1 + watch / WATCHES_PER_DAY


func watch_of_day() -> int:
	return watch % WATCHES_PER_DAY


# Every action that would be accepted now. Screens offer these as chips.
func legal_actions() -> Array:
	if not ending.is_empty():
		return []
	if not hunt.is_empty():
		return Hunt.moves(self)
	if not fight.is_empty():
		return Fight.actions(self)
	if not duel.is_empty():
		return Duel.moves(self)
	if expedition.has("rivals"):
		return [{"type": "rivals", "how": "share"}, {"type": "rivals", "how": "fight"}]
	if not expedition.is_empty():
		var picks: Array = []
		for i in expedition.finds.size():
			if expedition.left > 0 and Market.space(self) > 0:
				picks.append({"type": "take", "find": i})
		picks.append({"type": "finish"})
		return picks
	if Rigs.out(self):
		return Rigs.moves(self)
	if not dive.is_empty():
		var orders: Array = Dive.orders_now(self).map(func(o): return {"type": "order", "order": o}) + Dive.sends(self)
		if Hunt.offered(self):
			orders.append({"type": "hunt"})
		return orders
	if Chances.open(self):
		return Chances.moves()
	if Money.short(self) and deciding.is_empty():
		return Money.options(self)
	if vacancy != "" and deciding.is_empty():
		return data.replacements[vacancy].candidates.map(func(c): return {"type": "hire", "candidate": c.id})
	if Verdict.asking(self) and deciding.is_empty() and fight.is_empty() and voyage.is_empty() and at == "":
		var named: Array = Verdict.nameable(self).map(func(p): return {"type": "name_spy", "person": p})
		named.append({"type": "name_none"})
		return named
	var out := _moves()
	out.append_array(Investigate.examples(self))
	for person in Verdict.accusable(self):
		out.append({"type": "accuse", "person": person})
	return out


# The lanes between systems open once the spy is off the ship (the first chapter closes). Until then the ship keeps to its own system.
func lanes_open() -> bool:
	return not chapter.is_empty()


# Is there one journey from a to b that the ship may take now?
func can_sail(a: String, b: String, dark := false) -> bool:
	var from: String = data.system_of(a)
	var to: String = data.system_of(b)
	if World.picketed(self, a, b) and not dark:
		return false
	return data.linked(a, b) and (from == to or lanes_open())


func _moves() -> Array:
	var out: Array = []
	if not deciding.is_empty():
		if deciding.has("hack"):
			return Hack.moves(self)
		if deciding.has("deck"):
			return Deck.moves(self)
		var scene: Dictionary = Jobs.scene(self)
		for i in scene.options.size():
			if not Storylets.usable(self, scene.options[i]):
				continue
			out.append({"type": "decide", "option": i})
		if Bar.mustering(self):
			for who in Bar.choosable(self):
				out.append({"type": "bring", "who": who})
		return out
	out.append({"type": "wait", "watches": 1})
	out.append_array(Matters.moves(self))
	if not voyage.is_empty():      # under way: the passing watches, and the crew can patch what is broken
		for id in data.faults:
			if faults[id].broken:
				out.append({"type": "patch", "fault": id})
		if Jobs.can_go_under(self):
			out.append({"type": "go_under"})
		if Mail.can_catch(self):
			out.append({"type": "catch_orders"})
		if Scanner.can_scan(self):
			out.append({"type": "scan"})
		if Scanner.can_scan_hunters(self):
			out.append({"type": "scan", "for": "hunters"})
		if Scanner.can_stalk(self):
			out.append({"type": "stalk"})
		return out
	if at != "":                   # at a station: only its own business
		out.append({"type": "leave"})
		if stations[at].claimed == 0:
			out.append({"type": "claim"})
		else:
			for good in cargo:
				out.append({"type": "stash", "good": good, "crates": 1})
			for good in stations[at].stock:
				out.append({"type": "fetch", "good": good, "crates": 1})
			for id in pods:
				if Pods.can_unfit(self, id) == "":
					out.append({"type": "unfit", "pod": id})
		return out
	for id in data.stations:
		if Stations.can_go(self, id) == "":
			out.append({"type": "go_station", "station": id})
	for place in data.ports if not yard_busy() else {}:
		if can_sail(port, place):
			out.append({"type": "travel", "to": place})
		if can_sail(port, place, true) and Jobs.can_run_dark(self, place) and Jobs.dark_reason(self, place) != "":
			out.append({"type": "travel", "to": place, "dark": true})
	for offer in Jobs.offers(self):
		out.append({"type": "accept", "job": offer.id})
	for good in data.goods:          # one crate stands for any number the hold and purse allow
		if Market.can_buy(self, good) > 0:
			out.append({"type": "buy", "good": good, "crates": 1})
		if Market.can_sell(self, good) > 0:
			out.append({"type": "sell", "good": good, "crates": 1})
	for who in data.rules.sharks:
		if not visit.borrowed.has(who):
			out.append({"type": "borrow", "shark": who})
		if debts.has(who) and cash >= debts[who].owed and Money.paid_here(self, who):
			out.append({"type": "repay", "shark": who})
	if debts.has("bank"):
		if cash >= debts.bank.owed:
			out.append({"type": "repay", "shark": "bank"})
	elif Money.bank_refuses(self) == "":
		out.append({"type": "borrow", "shark": "bank"})
	out.append_array(Money.saving_moves(self))
	if Bar.here(self):
		for post in Losses.empty_posts(self):
			for c in Losses.looking(self, post):
				out.append({"type": "sign_on", "post": post, "candidate": c.id})
		if Losses.for_hire(self) != "" and cash >= data.bar.merc_fee:
			out.append({"type": "hire_merc", "who": Losses.for_hire(self)})
		for which in Bounty.KINDS:
			var job: Dictionary = Bounty.offered(self, which)
			if not job.is_empty() and Bounty.can_hold(self, job):
				out.append({"type": "take_warrant", "warrant": job.id})
		if not Tracking.offered(self).is_empty():
			out.append({"type": "take_trace", "trace": Tracking.offered(self).id})
		if Tracking.can_ask(self):
			out.append({"type": "ask_ship"})
		if Tracking.can_shadow(self):
			out.append({"type": "shadow"})
		if Bounty.can_report(self):
			out.append({"type": "report_warrant"})
		if Bounty.can_ask(self):
			out.append({"type": "ask_around"})
		if Bounty.can_confront(self):
			out.append({"type": "seize"})
	if Dossier.offered(self):
		out.append({"type": "take_brief"})
	for way in data.dossier.ways:
		if Dossier.can_watch(self, way):
			out.append({"type": "watch_leader", "way": way})
	if not Waking.stage(self).is_empty():
		for i in Waking.stage(self).choices.size():
			out.append({"type": "waking", "choice": i})
	if Passenger.can_add_bay(self):
		out.append({"type": "add_bay"})
	for way in data.passenger.ways:
		if Passenger.can_take(self, way):
			out.append({"type": "take_host", "way": way})
	if Choir.talking(self):
		for i in Choir.stage(self).choices.size():
			out.append({"type": "choir_say", "choice": i})
	if Choir.can_ask(self):
		out.append({"type": "take_courier"})
	if Chord.can_choose(self):
		for i in data.chord.last.choices.size():
			out.append({"type": "last_word", "choice": i})
	if Chord.can_release(self):
		out.append({"type": "release"})
	if Gifts.can_recall(self):
		out.append({"type": "recall"})
	if Moons.can_visit(self):
		out.append({"type": "visit_moon"})
	if Moons.can_report(self):
		out.append({"type": "tell_hollow"})
	if Moons.to_tell(self) != "":
		out.append({"type": "tell_moon", "moon": Moons.to_tell(self)})
	out.append_array(Command.moves(self))
	if Hack.can_break_in(self):
		out.append({"type": "break_in"})
	out.append_array(Blood.moves(self))
	if Moons.ready_here(self) != "":
		out.append({"type": "moon_hand", "moon": Moons.ready_here(self)})
	if Moons.talking(self) and Moons.docked_at(self):
		for i in Moons.stage(self).choices.size():
			out.append({"type": "moon_pick", "choice": i})
		if Moons.can_chime(self):
			out.append({"type": "moon_chime"})
	if Passenger.can_assay(self):
		out.append({"type": "assay"})
	for leader in Dossier.untold(self):
		out.append({"type": "tell_brandt", "leader": leader})
	if Career.embed_pending(self):
		for days in data.rules.pace.embed_days:
			out.append({"type": "embed", "days": days})
	for kind in Career.KINDS:
		if Career.can_take(self, kind):
			out.append({"type": "take_career", "career": kind})
	for o in Orders.offered(self):
		out.append({"type": "take_order", "order": o.id})
	if After.on(self):
		out.append_array(After.moves(self))
	if Tracking.can_report(self):
		out.append({"type": "report_trace"})
	if Tracking.can_tell_command(self):
		out.append({"type": "send_command"})
	if Bounty.can_deliver(self):
		out.append({"type": "deliver"})
	if not Money.shark_debts(self).is_empty() and visit.rolled == 0:
		out.append({"type": "rollover"})
	if cash >= data.rules.treat_cost and (Ship.treat_is_due(self) or (visit.extra_treat == 0 and morale < 5)):
		out.append({"type": "treat"})
	for id in data.rules.upgrades:
		if Upgrades.offered(self, id) and cash >= data.rules.upgrades[id].cost:
			out.append({"type": "upgrade", "part": id})
	for id in data.pods:
		if Pods.yard_offers(self, id) and Pods.can_fit(self, id) == "":
			out.append({"type": "fit", "pod": id})
	for id in pods:
		if Pods.can_unfit(self, id) == "":
			out.append({"type": "unfit", "pod": id})
	if Bar.can_drink(self):
		out.append({"type": "bar_round"})
		for who in Bar.choosable(self):
			out.append({"type": "bring", "who": who})
	if Expedition.why_not_survey(self) == "":
		out.append({"type": "survey"})
	if Rigs.why_not(self) == "":
		out.append({"type": "rig_out"})
	if Expedition.can_salvage(self):
		out.append({"type": "salvage_lab"})
	if Expedition.deal_offered(self):
		out.append({"type": "lab_deal"})
	if Expedition.backing_offered(self):
		out.append({"type": "take_backing"})
	if Expedition.why_not_test(self) == "":
		out.append({"type": "test_finds"})
	for id in finds:
		for which in ["raw", "tested"]:
			if Expedition.can_sell(self, id, which) > 0:
				out.append({"type": "sell_finds", "item": id, "which": which})
		if expedition.is_empty():
			out.append({"type": "discard_finds", "item": id})
	for id in data.faults:
		if faults[id].broken:
			out.append({"type": "patch", "fault": id})
		if (faults[id].broken or faults[id].patched) and Faults.repair_cost(self, id) >= 0:
			out.append({"type": "repair", "fault": id})
	return out


# Returns "" on success, otherwise why the action was refused (and nothing changes).
func apply(action: Dictionary) -> String:
	if action.get("type") == "diary":       # finishing an open page takes no time and touches nothing else
		var no: String = Diary.choose(self, action.get("choice"))
		if no == "":
			events = []
			history.append(action.duplicate(true))
		return no
	if action.get("type") == "clear_message":    # putting a message away takes no time either
		var none: String = Comms.clear(self)
		if none == "":
			events = []
			history.append(action.duplicate(true))
		return none
	if action.get("type") == "again":        # a save was loaded: the bombs and troubles of a dive fall differently this time
		if not action.get("n") is int or action.n < 1 or not ending.is_empty():
			return "nothing to do again"
		matters["again"] = action.n
		history.append(action.duplicate(true))
		return ""
	if action.get("type") == "carry_on":    # the answer to the question after the wave: it takes no time, and waits for no dock
		if not After.can_ask(self):
			return "there's nothing to carry on from"
		events = []
		After.begin(self)
		history.append(action.duplicate(true))
		Diary.tick(self, action)
		return ""
	var looking: bool = action.get("type") in Investigate.KINDS     # possible at any time
	if looking and not Investigate.open(self):
		return "there's nothing left to look into"
	if not ending.is_empty():
		return "the story is over"
	if action.get("type") != "hunt" and dive.is_empty() == (action.get("type") == "order"):
		return "a hunter is overhead" if not dive.is_empty() else "there is no hunter overhead"
	if not looking and Chances.open(self) != (action.get("type") == "snag"):
		return "the ship has dropped out of warp, and that has to be settled first" if Chances.open(self) else "the ship is running well"
	if Money.short(self) and deciding.is_empty() and not Money.busy(self) and not action.get("type") in ["borrow", "sell", "unfit"]:
		return "the cost isn't covered: borrow from someone, or sell something, first"
	if vacancy != "" and not Rigs.out(self) and deciding.is_empty() and fight.is_empty() and action.get("type") != "hire" and not (Money.short(self) and action.get("type") in ["borrow", "sell", "unfit"]):
		return "a post is empty: choose a replacement first"
	if Verdict.asking(self) and at == "" and deciding.is_empty() and fight.is_empty() and voyage.is_empty() and expedition.is_empty() and not Rigs.out(self) and dive.is_empty() and hunt.is_empty() and duel.is_empty() and not action.get("type") in ["name_spy", "name_none"] and not (Money.short(self) and action.get("type") in ["borrow", "sell", "unfit"]):
		return "the time is up: name the spy, or name no one"
	if not looking and not deciding.is_empty() and fight.is_empty() and not action.get("type") in ["decide", "bring", "strike", "study", "talent", "hack"]:
		return "a decision is waiting"
	if not looking and not hunt.is_empty() and not action.get("type") in ["sweep", "listen", "creep", "surface", "break_off"]:
		return "the ship is hunting: see to the hunt"
	if not looking and not fight.is_empty() and not action.get("type") in ["fight_move", "fight_go", "fight_leave"]:
		return "there is a fight going on"
	if not looking and not duel.is_empty() and not action.get("type") in ["jump", "hold", "yield", "board_hunter", "leave_hunter", "bring", "go_down"]:
		return "a hunter is on the ship: see to the duel"
	if not looking and fight.is_empty() and expedition.has("rivals") != (action.get("type") == "rivals"):
		return "another crew wants what you found: settle that first" if expedition.has("rivals") else "there's nobody else here"
	if not looking and fight.is_empty() and not expedition.is_empty() and not action.get("type") in ["take", "finish", "rivals"]:
		return "the landing party is out: finish the visit first"
	if not looking and fight.is_empty() and Rigs.out(self) != (action.get("type") == "rig"):
		return "the crew are out with the rig: finish that first" if Rigs.out(self) else "nobody is out with a rig"
	if not looking and at != "" and not action.get("type") in Stations.AT:
		return "the ship is at the %s: leave first" % data.stations[at].name.to_lower()
	if not looking and deciding.is_empty() and fight.is_empty() and not voyage.is_empty() and not action.get("type") in ["wait", "patch", "go_under", "catch_orders", "snag", "accuse", "hire", "order", "jump", "hold", "yield", "go_down", "board_hunter", "leave_hunter", "bring", "hunt", "sweep", "listen", "creep", "surface", "break_off", "scan", "stalk", "talk", "calm_word", "bring_together", "check_room"]:
		return "the ship is still in transit"
	var why := ""
	var happened: Array = events
	var told: Dictionary = action            # as it was given, for the history
	var with_was: Variant = visit.get("with")
	party_chosen = action.has("with")
	if party_chosen:
		why = Ready.bring(self, action)
		if why != "":
			return why
		action = action.duplicate()
		action.erase("with")
	events = []
	match action.get("type"):
		"wait":
			var watches: Variant = action.get("watches")
			if not watches is int or watches < 1:
				why = "wait needs a positive whole number of watches"
			elif not voyage.is_empty() and watches > voyage.arrive - watch:
				why = "that would pass the arrival"
			else:
				_pass(watches)
		"talk":
			why = Matters.talk(self, action.get("post"), action.get("how"))
		"calm_word":
			why = Matters.calm_word(self, action.get("post"))
		"bring_together":
			why = Matters.bring_together(self, action.get("post"))
		"check_room":
			why = Matters.check_room(self, action.get("post"))
		"scan":
			if action.get("for", "") == "hunters":
				why = _scan_for_hunters()
			elif not Scanner.can_scan(self):
				why = "the scanner has nothing to look at now"
			else:
				var at_watch: int = watch
				_pass(data.scanner.cost)
				if not voyage.is_empty() and dive.is_empty() and duel.is_empty() and watch == at_watch + data.scanner.cost:
					Scanner.result(self)
		"stalk":
			why = Hunt.stalk(self)
		"accept":
			why = Jobs.accept(self, action.get("job"))
		"travel":
			why = Jobs.travel(self, action.get("to"), action.get("dark", false) == true)
		"catch_orders":
			why = Mail.catch_it(self)
		"go_under":
			why = Jobs.go_under(self)
		"decide":
			why = Jobs.decide(self, action.get("option"))
		"sample":
			why = Blood.sample(self, action.get("of"))
		"compare":
			why = Blood.compare(self)
		"invite":
			why = Blood.invite(self, action.get("way"))
		"break_in":
			why = Hack.break_in(self)
		"hack":
			why = Hack.act(self, action.get("do"), action.get("room", -1))
		"strike":
			why = Deck.strike(self)
		"study":
			why = Deck.study(self)
		"talent":
			why = Deck.talent(self, action.get("post"))
		"buy":
			why = Market.buy(self, action.get("good"), action.get("crates"))
		"sell":
			why = Market.sell(self, action.get("good"), action.get("crates"))
		"borrow":
			why = Money.borrow(self, action.get("shark"))
		"repay":
			why = Money.repay(self, action.get("shark"))
		"rollover":
			why = Money.rollover(self)
		"rivals":
			why = Chances.face(self, action.get("how"))
		"snag":
			why = Chances.choose(self, action.get("how"))
		"bank_in", "bank_out":
			why = Money.save(self, action.get("amount"), action.type == "bank_in")
		"treat":
			why = Ship.treat(self)
			if why == "":
				Bar.trouble(self, Bar.companions(self).slice(0, 4))      # a night out is seen: the whole crew goes
		"go_station":
			why = Stations.go(self, action.get("station"))
		"claim":
			why = Stations.claim(self)
		"stash":
			why = Stations.stash(self, action.get("good"), action.get("crates"))
		"fetch":
			why = Stations.fetch(self, action.get("good"), action.get("crates"))
		"leave":
			why = Stations.leave(self)
		"upgrade":
			why = Upgrades.buy(self, action.get("part"))
		"fit":
			why = Pods.fit(self, action.get("pod"))
		"unfit":
			why = Pods.unfit(self, action.get("pod"))
		"rig_out":
			why = Rigs.start(self)
		"rig":
			why = Rigs.act(self, action.get("do"))
		"go_down":
			why = Duel.go_down(self)
		"survey":
			why = Expedition.survey(self)
		"take":
			why = Expedition.take(self, action.get("find"))
		"finish":
			why = Expedition.finish(self)
		"test_finds":
			why = Expedition.test(self)
		"bring":
			why = Bar.bring(self, action.get("who"))
		"fight_move":
			why = Fight.order(self, action.get("who"), action.get("cell")) if not fight.is_empty() else "there is no fight"
		"fight_go":
			why = Fight.go(self) if not fight.is_empty() else "there is no fight"
		"fight_leave":
			why = Fight.leave(self, action.get("who")) if not fight.is_empty() else "there is no fight"
		"bar_round":
			why = Bar.drink(self)
		"salvage_lab":
			why = Expedition.salvage(self)
		"sign_on":
			why = Losses.sign_on(self, action.get("post"), action.get("candidate")) if Bar.here(self) else "there is no bar here"
		"take_warrant":
			why = Bounty.take(self, action.get("warrant"))
		"take_trace":
			why = Tracking.take(self, action.get("trace"))
		"ask_ship":
			why = Tracking.ask(self)
		"shadow":
			why = Tracking.shadow(self)
		"report_trace":
			why = Tracking.report(self)
		"send_command":
			why = Tracking.tell_command(self)
		"take_brief":
			why = Dossier.take(self)
		"waking":
			why = Waking.answer(self, action.get("choice"))
		"add_bay":
			why = Passenger.add_bay(self)
		"take_host":
			why = Passenger.take(self, action.get("way"))
		"take_courier":
			why = Choir.ask(self)
		"choir_say":
			why = Choir.say(self, action.get("choice"))
		"visit_moon":
			why = Moons.visit(self)
		"last_word":
			why = Chord.choose(self, action.get("choice"))
		"release":
			why = Chord.open(self)
			if why == "":
				Dive.start(self)
				Chord.mark(self)
		"recall":
			why = Gifts.recall(self)
		"moon_pick":
			why = Moons.answer(self, action.get("choice")) if Moons.docked_at(self) else "there is nobody to answer"
		"tell_hollow":
			why = Moons.report(self)
		"tell_moon":
			why = Moons.tell(self, action.get("moon"))
		"name_hosts":
			why = Command.name_them(self, action.get("who"))
		"clear_command":
			why = Command.clear(self)
		"moon_hand":
			why = Moons.hand_in(self, action.get("moon"))
		"moon_chime":
			why = Moons.chime(self) if Moons.docked_at(self) else "nobody is here"
		"assay":
			why = Passenger.assay(self)
		"tell_brandt":
			why = Dossier.tell(self, action.get("leader"))
		"watch_leader":
			why = Dossier.watch(self, action.get("way"))
		"embed":
			why = Career.embed(self, action.get("days"))
		"after_terms", "after_do", "after_line", "after_name", "after_settle", "after_face", "after_favour", "after_work", "after_ask", "after_doubt", "after_hint", "after_try":
			why = After.apply(self, action)
		"take_order":
			why = Orders.take(self, action.get("order"))
		"take_career":
			why = Career.take(self, action.get("career"))
		"report_warrant":
			why = Bounty.report(self)
		"ask_around":
			why = Bounty.ask(self)
		"seize":
			why = Bounty.confront(self)
		"deliver":
			why = Bounty.deliver(self)
		"hire_merc":
			why = Losses.hire_merc(self, action.get("who")) if Bar.here(self) else "there is no bar here"
		"take_backing":
			why = Expedition.take_backing(self)
		"lab_deal":
			why = Expedition.take_deal(self)
		"sell_finds":
			why = Expedition.sell(self, action.get("item"), action.get("which"))
		"discard_finds":
			why = Expedition.discard(self, action.get("item"))
		"patch":
			why = Faults.patch(self, action.get("fault", "recycler"))
		"repair":
			var at_yard: bool = Yards.mends(data, port) and not yard_busy()
			why = Faults.repair(self, action.get("fault", "recycler"))
			if why == "" and not at_yard:
				Bar.after_repair(self, action.get("fault", "recycler"))
		"accuse":
			why = Verdict.accuse(self, action.get("person"))
		"hire":
			why = Verdict.hire(self, action.get("candidate"))
		"name_spy":
			why = Verdict.name_spy(self, action.get("person"))
		"name_none":
			why = Verdict.name_none(self)
		"order":
			why = Dive.give(self, action.get("order"), action.get("post", ""))
		"hunt":
			why = Hunt.start(self)
		"sweep":
			why = Hunt.sweep(self)
		"listen":
			why = Hunt.listen(self)
		"creep":
			why = Hunt.creep(self, action.get("way"))
		"surface":
			why = Hunt.surface(self, action.get("cell"))
		"break_off":
			why = Hunt.break_off(self)
		"jump":
			why = Duel.jump(self, action.get("cell"))
		"hold":
			why = Duel.hold(self)
		"yield":
			why = Duel.give_up(self)
		"board_hunter":
			why = Duel.board(self)
		"leave_hunter":
			why = Duel.leave(self)
		_:
			why = Investigate.look(self, action) if looking else "unknown action"
	if why != "":
		events = happened
		if party_chosen and with_was == null:
			visit.erase("with")
		elif party_chosen:
			visit["with"] = with_was
		return why
	for e in events.duplicate():
		if e.kind == "fight_end":
			Peril.after_fight(self, e)
			Losses.after(self, e)
			Fight.learn(self, e)
		if e.kind == "fight_end" and e.why == "ambush":
			Bar.after(self, e)
		elif e.kind == "fight_end" and e.why == "boarding":
			Boarding.after(self, e)
		elif e.kind == "fight_end" and e.why in ["prize", "raid"]:
			Duel.after(self, e)
		elif e.kind == "fight_end" and e.why == "sharks":
			Collectors.after(self, e)
		elif e.kind == "fight_end" and e.why == "warrant":
			Bounty.after(self, e)
		elif e.kind == "fight_end" and e.why == "rivals":
			Chances.after(self, e)
		elif e.kind == "fight_end" and e.why == "host":
			Passenger.after(self, e)
		elif e.kind == "fight_end" and e.why == "after":
			After.fought(self, e)
		if e.kind == "fight_end":
			Peril.fight_time(self, e)
	Jobs.expire(self)
	Bounty.expire(self)
	Tracking.expire(self)
	Orders.expire(self)
	if voyage.is_empty():            # collectors and the crew's patience wait for port
		Ship.missed_treats(self)
		Money.overdue(self)
	Money.settle_short(self)
	Matters.settle(self)
	Verdict.settle(self)
	Dossier.settle(self)
	Waking.settle(self)
	Passenger.settle(self)
	Moons.settle(self)
	Moons.note(self)
	Funds.settle(self)
	Scanner.note_piracy(self)
	Moons.tick(self)
	Investigate.reports(self)
	Director.tick(self)
	World.tick(self)
	history.append(told.duplicate(true))
	note_money()
	Diary.tick(self, action)
	return ""


# Written down as it is told, so that no later change to the rules or the words can alter it.
func write_log(lines: Array) -> void:
	for line in lines:
		told.lines.append([day(), line])
	if told.lines.size() > 4000:
		told.lines = told.lines.slice(told.lines.size() - 4000)


# Today's cash and debt; a later action the same day overwrites it. The last 400 days are kept.
func note_money() -> void:
	Market.remember(self)
	var owed := 0
	for debt in debts.values():
		owed += debt.owed
	var row: Array = [day(), cash + Money.savings(self), owed]
	if not ledger.is_empty() and ledger[-1][0] == row[0]:
		ledger[-1] = row
	else:
		ledger.append(row)
	if ledger.size() > 400:
		ledger.pop_front()


# Days spent in port that must be waited out: a chosen delay, or a wound. They add up.
# In port but kept there for some days: somebody laid up hurt, or a delay.
func kept_in_port() -> bool:
	return at == "" and not voyage.is_empty() and voyage.to == port and not voyage.has("from") and not voyage.has("back") and not voyage.has("station")


# The yard has the ship for some days. The Captain and crew are free of the port meanwhile (the market, the bar, jobs, money):
# only setting out, and more work in the yard, must wait. Kept with the visit, since the ship can't leave before it is done.
func yard_busy() -> bool:
	return visit.get("yard", 0) > watch


func yard_work(days: int, pod := "", job := "") -> void:
	visit["yard"] = watch + days * WATCHES_PER_DAY
	visit.erase("yard_pod")
	visit.erase("yard_job")
	if job != "":
		visit["yard_job"] = job
	if pod != "":
		visit["yard_pod"] = pod


# Days that have turned over in port since a watch: the crew's wages (those for the yard's days were paid with the work), and
# word from the yard when it has finished.
func port_days(since: int) -> void:
	var paid: int = 1 + mini(watch, maxi(since, visit.get("yard", 0))) / WATCHES_PER_DAY
	if day() > paid:
		Money.pay(self, (day() - paid) * Money.wage(self))
	if visit.get("yard", 0) > since and not yard_busy():
		events.append({"kind": "yard_done"})


func lay_up(days: int) -> void:
	var from: int = watch if voyage.is_empty() else voyage.arrive
	voyage = {"to": port, "arrive": from + days * WATCHES_PER_DAY}


# A deed is something the Captain chose; a failure (a job lost) is not. Only a bad deed adds notoriety.
func change_standing(changes: Dictionary, deed := false) -> void:
	for faction in changes:
		standing[faction] = clampi(standing[faction] + changes[faction], -2, 2)
		if deed and changes[faction] < 0:
			notoriety[faction] = mini(4, notoriety[faction] - changes[faction])


func change_trust(person: String, by: int) -> void:
	trust[person] = clampi(trust[person] + by, 0, data.rules.trust_start)


func change_morale(by: int) -> void:
	morale = clampi(morale + by, 0, 5)

func _scan_for_hunters() -> String:
	if not Scanner.can_scan_hunters(self):
		return "there's no use scanning for hunters now"
	var since: int = watch
	_pass(data.scanner.hunters.cost)
	if not voyage.is_empty() and dive.is_empty() and watch == since + data.scanner.hunters.cost:
		Scanner.hunters_result(self)
	return ""


# Time passes: a wait, or the watches a scan takes. A hunter, a drone, a boarding or the arrival cuts it short.
func _pass(watches: int) -> void:
	var since: int = watch
	var under_way: bool = not voyage.is_empty()
	Mail.gone(self)
	for stop in ["hunter", "deep", "board", "snag", "luck", "mail"]:      # the wait is cut short; refusing would warn of the hunter
		if voyage.has(stop):
			watches = mini(watches, voyage[stop] - watch)
	watch += watches
	Jobs.expire(self)       # before any arrival: too late is too late
	if under_way:
		if voyage.has("board") and watch == voyage.board:
			voyage.erase("board")
			if Boarding.due(self, voyage.to):      # the job may have run out this very watch
				Boarding.start(self)
		elif voyage.has("deep") and watch == voyage.deep:
			voyage.erase("deep")
			if Jobs.intercepting(self, voyage.to):
				Dive.start(self, true)
		elif voyage.has("mail") and watch == voyage.mail:
			voyage.erase("mail")
			Mail.come(self)
		elif voyage.has("snag") and watch == voyage.snag:
			voyage.erase("snag")
			Chances.meet(self)
		elif voyage.has("luck") and watch == voyage.luck:
			voyage.erase("luck")
			Chances.lucky(self)
		elif voyage.has("hunter") and watch == voyage.hunter:
			voyage.erase("hunter")
			if Aboard.carrying(self) and voyage.get("dark", 0) != 1 and not voyage.has("dark"):
				voyage["past"] = 1
				Duel.in_the_open(self)
			else:
				Dive.start(self)
		elif watch == voyage.arrive:
			Jobs.arrive(self)
	else:      # crew wages run in port too; at sea they were paid on leaving
		port_days(since)
