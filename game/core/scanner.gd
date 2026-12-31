# The long-range scanner (docs/plan-g36-scanner.md): on a journey the ship can scan for other ships' wakes. Mostly it finds
# nothing. A rolled contact can be stalked with the hunt. Rolls are a pure function of the game and the watch, so no random
# stream moves.
extends RefCounted

const Rng = preload("rng.gd")
const World = preload("world.gd")
const Market = preload("market.gd")
const Career = preload("career.gd")
const Money = preload("money.gd")
const Faults = preload("faults.gd")
const Upgrades = preload("upgrades.gd")
const Losses = preload("losses.gd")
const Orders = preload("orders.gd")


static func roll(game, salt: String) -> int:
	return Rng._fnv1a("%d:scan:%s:%d:%d:%d" % [game.game_seed, salt, game.voyage.get("left", 0), game.watch, game.voyage.get("scans", 0)]) % 100 + 1


static func can_scan(game, takes: int = game.data.scanner.cost) -> bool:
	var v: Dictionary = game.voyage
	return not Faults.has_effect(game, "scanner_out") and game.cash >= game.data.scanner.cost_cr and not v.is_empty() and not game.kept_in_port() and v.has("to") and v.has("left") and not v.has("station") and v.get("from", "") != "wreck" and game.dive.is_empty() and game.hunt.is_empty() \
		and game.duel.is_empty() and game.fight.is_empty() and game.expedition.is_empty() and game.at == "" and game.deciding.is_empty() and game.vacancy == "" \
		and game.ending.is_empty() and v.get("scans", 0) < game.data.scanner.max_scans and v.arrive - game.watch > takes


# On a silent run, before the hunter comes: a short scan for hunters alone (docs/plan-g87-hear-it-coming.md). It isn't offered
# once it has told something, or once the hunter has been met. Whether one is due at all is never given away.
static func can_scan_hunters(game) -> bool:
	var v: Dictionary = game.voyage
	return v.has("dark") and not v.has("past") and not v.has("warned") and not v.has("deep") and can_scan(game, game.data.scanner.hunters.cost)


# What the short scan found: the hunter heard in time, the ship heard instead, or nothing.
static func hunters_result(game) -> void:
	var cfg: Dictionary = game.data.scanner.hunters
	game.voyage["scans"] = game.voyage.get("scans", 0) + 1
	Money.pay(game, game.data.scanner.cost_cr)      # no wear: a part broken now would cost the run more than the scan gains (measured)
	var rolled: int = roll(game, "hunters:%d" % game.matters.get("again", 0))      # a loaded save is a new try
	var hear: int = cfg.hear_percent + (cfg.deep_scanner_more if Upgrades.has(game, "deep_scanner") else 0)
	if not game.voyage.has("hunter") or rolled > hear + cfg.heard_percent:
		game.events.append({"kind": "scan_no_hunter"})
	elif rolled <= hear:
		game.voyage["warned"] = 1
		game.events.append({"kind": "scan_hunter", "ship": "warship" if game.voyage.has("patrol") else ("raider" if game.voyage.has("raider") else "hunter")})
	else:
		game.voyage["warned"] = -1
		game.events.append({"kind": "scan_overheard"})


static func contact(game) -> Dictionary:
	var v: Dictionary = game.voyage
	if v.get("contact_kind", "") == "" or game.watch > v.get("contact_until", -1):
		return {}
	return {"kind": v.contact_kind, "until": v.contact_until, "bearing": v.get("contact_bearing", 0)}


static func _clear(game) -> void:
	for key in ["contact_kind", "contact_until", "contact_bearing", "contact_named", "picket"]:
		game.voyage.erase(key)


static func can_stalk(game) -> bool:
	return not contact(game).is_empty() and game.dive.is_empty() and game.hunt.is_empty() and game.duel.is_empty() and game.fight.is_empty() and game.deciding.is_empty()


# Raiders work the fringe: a leg that starts or ends in a system of asteroids and wreck.
static func fringe(game) -> bool:
	var data = game.data
	return data.system_of(game.voyage.to) in game.data.scanner.fringe or data.system_of(game.voyage.get("from", game.voyage.to)) in game.data.scanner.fringe


# What a boarded ship yields, by kind. Takes piracy on a merchant as a deed against the lane's owner; a raider is bounty.
static func prize(game, prey: String) -> Dictionary:
	var cfg: Dictionary = game.data.scanner.prizes.get(prey, {})
	var special: bool = lawful(game) and game.data.scanner.marque.prizes.has(prey)       # with the letter, some ships are worth taking whole
	if special:
		cfg = game.data.scanner.marque.prizes[prey]
	var out := {"ship": prey, "cash": 0, "goods": {}, "ransom": 0}
	if prey == "raider" and hunting(game):
		game.job["got"] = 1
		out["hunt"] = 1
	if cfg.is_empty():
		return out
	var more: int = game.data.scanner.marque_percent if lawful(game) and not special else 100
	if cfg.has("crates"):
		var goods: Array = game.data.goods.keys().filter(func(g): return game.data.goods[g].legal == "legal")
		goods.sort()
		var good: String = goods[game.rng.between("dice", 0, goods.size() - 1)]
		var n: int = mini(game.rng.between("dice", cfg.crates[0], cfg.crates[1]) * more / 100, Market.space(game))
		if n > 0:
			game.cargo[good] = game.cargo.get(good, 0) + n
			game.cargo_cost[good] = game.cargo_cost.get(good, 0)
			out.goods[good] = n
	var cash: int = (cfg.get("cash", 0) + cfg.get("ransom", 0)) * more / 100 * Career.kind_percent(game, "prize") / 100      # richer on the harder settings, where a boarding costs more
	if cash > 0:
		game.cash += cash - Career.repay(game, cash)
		out.cash = cash
		out.ransom = cfg.get("ransom", 0) * more / 100 * Career.kind_percent(game, "prize") / 100
	if cfg.has("morale"):
		game.change_morale(cfg.morale)
	if not cfg.has("bounty") and not lawful(game):      # a merchant robbed is a deed against whoever holds the lane, unless Command's letter covers it
		game.change_standing({game.data.ports[game.voyage.to].faction: -1}, true)
		out["deed"] = 1
	return out


# What searching does to the ship: power and rations, tired crew, a chat on watch, and the rig itself wearing.
static func _life(game) -> void:
	var cfg: Dictionary = game.data.scanner
	Money.pay(game, cfg.cost_cr)
	if game.voyage.scans == cfg.tired_at:
		game.change_morale(-1)
		game.events.append({"kind": "scan_tired"})
	if roll(game, "talk") <= cfg.report_percent:
		var lines: Array = game.data.life.remarks
		var who := ""
		for post in ["lindqvist", "vass", "marsh", "teller", "okoye", "rauth", "kovac"]:
			if Losses.holder(game, post) != "":
				who = Losses.holder(game, post)
				break
		if who != "":
			game.events.append({"kind": "scan_report", "who": who, "line": lines[roll(game, "line") * lines.size() / 101]})
	if roll(game, "burn") <= cfg.burn_percent and not Faults.is_broken(game, "scanner"):
		Faults.start(game, "scanner")
	elif roll(game, "dispenser") <= cfg.dispenser_percent and not Faults.is_broken(game, "dispenser"):
		Faults.start(game, "dispenser")


static func blockaded(game) -> bool:
	return World.cordon(game, game.voyage.from, game.voyage.to) or World.cordon(game, game.voyage.to, game.voyage.from)


# The result of a scan, after its watches have passed.
static func result(game) -> void:
	var cfg: Dictionary = game.data.scanner
	game.voyage["scans"] = game.voyage.get("scans", 0) + 1
	_life(game)
	_clear(game)
	if blockaded(game) and roll(game, "picket") <= cfg.picket_chance:
		game.voyage["picket"] = 1
		game.events.append({"kind": "scan_picket"})
		return
	if Orders.on_leg(game) and roll(game, "named") <= game.data.orders.find_percent:       # the ship on Command's order
		_contact(game, Orders.held(game).kind)
		game.voyage["contact_named"] = 1
		game.events.append({"kind": "order_contact", "order": Orders.held(game).id})
		return
	var letter: bool = lawful(game)
	if not blockaded(game) and roll(game, "ship") <= (cfg.marque.ship_chance if letter else cfg.ship_chance):
		var kinds: Array = []
		var total := 0
		for k in cfg.kinds:
			var weight: int = (cfg.hunt_weight if hunting(game) else cfg.raider_weight) if k.id == "raider" and fringe(game) else k.weight
			if weight > 0:
				kinds.append([k, weight])
				total += weight
		var pick: int = roll(game, "kind") * total / 101
		var kind: Dictionary = kinds[0][0]
		var run := 0
		for pair in kinds:
			run += pair[1]
			if pick < run:
				kind = pair[0]
				break
		if roll(game, "lost") <= (cfg.marque.lost_at_once if letter else cfg.lost_at_once) - (game.data.rules.deep_scanner_lost if Upgrades.has(game, "deep_scanner") else 0):
			game.events.append({"kind": "scan_faint", "ship": kind.id})
			return
		_contact(game, kind.id)
		game.events.append({"kind": "scan_contact", "ship": kind.id})
		return
	game.events.append({"kind": "scan_empty"})


static func _contact(game, kind: String) -> void:
	game.voyage["contact_kind"] = kind
	game.voyage["contact_until"] = game.watch + game.data.scanner.stalk_window
	game.voyage["contact_bearing"] = roll(game, "bearing") * 36 / 10


# A call for help on the open band: usually from people who need it and are grateful, sometimes bait for a raider.
static func answer(game) -> String:
	var cfg: Dictionary = game.data.scanner
	if roll(game, "distress") <= cfg.distress_real_percent:
		game.cash += cfg.distress_reward
		game.change_morale(1)
		game.events.append({"kind": "distress_real", "cash": cfg.distress_reward})
	else:
		game.events.append({"kind": "distress_trick"})
		rob(game)
	return ""


# A raider lies in wait on a fringe leg that has no hunter due.
# The first run into a fringe system very likely meets one; after that it is likely, and rare for a ship the raiders know.
static func ambush(game) -> bool:
	if not fringe(game):
		return false
	var cfg: Dictionary = game.data.scanner
	if hunting(game):
		return roll(game, "ambush") <= cfg.hunt_percent
	if known_to_raiders(game):
		return roll(game, "ambush") <= cfg.ambush_known_percent
	return (first_run(game) and roll(game, "first") <= cfg.first_run_percent) or roll(game, "ambush") <= cfg.ambush_percent


# Haldmark's letter of marque covers ships of the opposition: a leg that starts or ends in the lands of an enemy nation.
static func lawful(game) -> bool:
	if game.career.get("id", "") != "marque" or not game.voyage.has("to"):
		return false
	var data = game.data
	for place in [game.voyage.to, game.voyage.get("from", game.voyage.to)]:
		if data.ports.has(place) and data.systems[data.system_of(place)].sovereign in data.scanner.marque_sovereigns:
			return true
	return false


# A pirate-hunt job in hand and not yet done: the raiders are sought, and come more often.
static func hunting(game) -> bool:
	return not game.job.is_empty() and game.data.jobs[game.job.id].get("hunt", "") == "raider" and not game.job.has("got")


# Raiders let their own pass: those who work kidnapping or killing for hire, deal with the Syndicates, or are feared by any faction.
static func known_to_raiders(game) -> bool:
	var cfg: Dictionary = game.data.scanner
	return game.career.get("id", "") in cfg.known_careers or game.notoriety.get("syndicates", 0) >= 2 \
		or game.notoriety.values().any(func(n): return n >= cfg.known_notoriety)


# The fringe system this leg runs into (or out of), and whether the ship has not been run at there before.
static func run_system(game) -> String:
	var data = game.data
	for place in [game.voyage.to, game.voyage.get("from", game.voyage.to)]:
		if data.system_of(place) in data.scanner.fringe:
			return data.system_of(place)
	return ""


static func first_run(game) -> bool:
	return run_system(game) != "" and not game.matters.get("runs", {}).has(run_system(game))


# Called once the raider is set: this system has had its welcome.
static func note_run(game) -> void:
	var sys := run_system(game)
	if sys == "":
		return
	var runs: Dictionary = game.matters.get("runs", {})
	runs[sys] = 1
	game.matters["runs"] = runs


# Too much robbery of one faction's ships brings a small warship from that faction after the ship.
# Robbing in one area too long brings one too, whoever's ships they were (docs/plan-g50-area-warship.md).
static func patrol(game) -> bool:
	var faction: String = game.data.ports[game.voyage.to].faction
	var area := area_warship(game)
	if not area and game.notoriety.get(faction, 0) < game.data.scanner.patrol_at:
		return false
	if roll(game, "patrol") > (game.data.scanner.area.percent if area else game.data.scanner.patrol_percent):
		return false
	game.voyage["area"] = 1 if area else 0
	return true


# Boardings, lootings and ships robbed without a letter to cover it are counted by system; the count falls by one every `forget_days` of quiet.
static func piracy(game, system: String) -> int:
	var e: Dictionary = game.matters.get("piracy", {}).get(system, {})
	if e.is_empty():
		return 0
	return maxi(0, e.n - (game.day() - e.day) / game.data.scanner.area.forget_days)


static func area_warship(game) -> bool:
	var systems: Array = [game.data.system_of(game.voyage.to), game.data.system_of(game.voyage.get("from", game.port))]
	return systems.any(func(s): return piracy(game, s) >= game.data.scanner.area.warship_at)


# Run after every action: a boarding or a looting counts against the area the ship is in.
static func note_piracy(game) -> void:
	var acts := 0
	for e in game.events:
		if e.kind in ["boarded", "looted"] or e.kind == "prey_boarded" and e.has("deed"):
			acts = 1
	if acts == 0:
		return
	var system: String = game.data.system_of(game.voyage.to if game.voyage.has("to") else game.port)
	if system == "":
		return
	var cfg: Dictionary = game.data.scanner.area
	var book: Dictionary = game.matters.get("piracy", {})
	var before := piracy(game, system)
	book[system] = {"n": before + 1, "day": game.day()}
	game.matters["piracy"] = book
	if before + 1 == cfg.warn_at:
		game.events.append({"kind": "area_watch", "system": system, "level": 1})
	elif before + 1 == cfg.warship_at:
		game.events.append({"kind": "area_watch", "system": system, "level": 2})


# A raider that wins the duel always comes across the lock.
static func raiders_board(game) -> bool:
	return roll(game, "board") <= board_percent(game)


# A raider is bolder against a crew that has never been in a fight; every fight the crew have lived through (up to six) cools it.
static func board_percent(game) -> int:
	var cfg: Dictionary = game.data.scanner
	var fights := 0
	for n in game.skill.values():
		fights += n
	return maxi(cfg.raiders_board_least, cfg.raiders_board_percent - cfg.raiders_board_less * mini(fights, 6))


static func patrolled(game) -> bool:
	return game.voyage.has("patrol")


# A raider wins: a share of the hold and the strongbox goes. Whatever the Captain carries for a job is left alone.
static func rob(game) -> void:
	var cfg: Dictionary = game.data.scanner.raid
	var goods := {}
	var held: Array = game.cargo.keys()
	held.sort()
	for good in held:
		var take: int = game.cargo[good] * cfg.crates_percent / 100
		if take > 0:
			Market.remove(game, good, take)
			goods[good] = take
	var cash: int = maxi(0, game.cash) * cfg.cash_percent / 100
	game.cash -= cash
	game.events.append({"kind": "raided", "goods": goods, "cash": cash})
