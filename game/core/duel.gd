# The jump duel (docs/plan-g20-hunters-and-duel.md, H2): turn-based, no weapons. Both ships jump at once on a grid.
# Come out just ahead of the other ship and space collapses in front of it, destroying it; just behind, and its drive fails.
# The array reads which way the hunter will jump, not how far (1 or 2 squares); holding still reads that too.
extends RefCounted

const Upgrades = preload("upgrades.gd")
const Peril = preload("peril.gd")
const Gifts = preload("gifts.gd")
const Money = preload("money.gd")
const Career = preload("career.gd")
const Scanner = preload("scanner.gd")
const Orders = preload("orders.gd")
const Fight = preload("fight.gd")
const Bar = preload("bar.gd")
const Faults = preload("faults.gd")
const DIRS := [[1, 0], [0, 1], [-1, 0], [0, -1]]


static func start(game) -> void:
	var at: Array = [game.rng.between("events", 2, 3), game.rng.between("events", -2, 2)]     # where the hunter is, from the ship
	game.duel = {"turn": 0, "you": [0, 0], "face": [1, 0], "it": at, "its_face": [-1, 0], "heading": [-1, 0], "dist": 0, "crippled": 0}
	if game.voyage.has("raider"):
		game.duel["prey"] = "raider"          # beaten and boarded, it pays its bounty
	_plan(game)
	game.events.append({"kind": "duel"})


# A duel come to from a hunt: the positions are as they are, and the hunter chooses its jump.
static func engage(game) -> void:
	var view: int = game.data.rules.duel.view
	if game.duel.it == game.duel.you:                # on top of one another: it shies off a square
		game.duel.it = [game.duel.you[0] + mini(1, view), game.duel.you[1]]
	_plan(game)


# The scope is centred on the ship: a square of this many cells a side, numbered row by row.
static func width(data) -> int:
	return 2 * data.rules.duel.view + 1


static func cell_of(game, at: Array) -> int:
	var view: int = game.data.rules.duel.view
	return (at[1] - game.duel.you[1] + view) * width(game.data) + at[0] - game.duel.you[0] + view


static func pos_of(game, index: int) -> Array:
	var view: int = game.data.rules.duel.view
	return [game.duel.you[0] + index % width(game.data) - view, game.duel.you[1] + index / width(game.data) - view]


static func inside(game, at: Array) -> bool:
	return absi(at[0] - game.duel.you[0]) <= game.data.rules.duel.view and absi(at[1] - game.duel.you[1]) <= game.data.rules.duel.view


# The way a ship faces after a jump: the way it went, the longer leg if it turned a corner.
static func facing(from: Array, to: Array) -> Array:
	var move: Array = [to[0] - from[0], to[1] - from[1]]
	return [signi(move[0]), 0] if absi(move[0]) >= absi(move[1]) else [0, signi(move[1])]


static func _add(cell: Array, dir: Array, n: int) -> Array:
	return [cell[0] + dir[0] * n, cell[1] + dir[1] * n]


# Is "cell" just ahead of, or just behind, a ship at "at" facing "face"? "front", "behind" or "".
static func side(cell: Array, at: Array, face: Array) -> String:
	if cell == _add(at, face, 1):
		return "front"
	return "behind" if cell == _add(at, face, -1) else ""


# The distances the hunter can jump on its heading.
static func distances(game) -> Array:
	var duel: Dictionary = game.duel
	if duel.dist > 0:
		return [duel.dist]
	return [1, 2].filter(func(n): return inside(game, _add(duel.it, duel.heading, n)))


# The squares the Captain may jump to: within range, not the one the ship is in.
static func targets(game) -> Array:
	var view: int = game.data.rules.duel.view
	var reach: int = game.data.rules.duel.range
	return range(width(game.data) * width(game.data)).filter(func(i):
		var far: int = absi(i % width(game.data) - view) + absi(i / width(game.data) - view)
		return far > 0 and far <= reach)


# What a jump to this square would do, for each distance the hunter may jump: "destroy", "disable", "exposed" or "".
static func outlook(game, index: int) -> Dictionary:
	var duel: Dictionary = game.duel
	var to: Array = pos_of(game, index)
	var face: Array = facing(duel.you, to)
	var out := {}
	for n in distances(game):
		var it: Array = _add(duel.it, duel.heading, n)
		var ours: String = side(to, it, duel.heading)
		var theirs: String = side(it, to, face)
		out[n] = ("destroy" if ours == "front" else "disable") if ours != "" and theirs == "" else ("exposed" if theirs != "" and ours == "" else "")
	return out


# The hunter picks its heading for the turn, mostly toward the ship.
static func _plan(game) -> void:
	var duel: Dictionary = game.duel
	var open: Array = DIRS.filter(func(d): return inside(game, _add(duel.it, d, 1)))
	var toward: Array = open.filter(func(d): return (duel.you[0] - duel.it[0]) * d[0] + (duel.you[1] - duel.it[1]) * d[1] > 0)
	var pool: Array = toward if not toward.is_empty() and game.rng.between("events", 1, 100) <= 60 else open
	duel.heading = pool[game.rng.between("events", 0, pool.size() - 1)].duplicate()
	duel.dist = 0


static func moves(game) -> Array:
	var duel: Dictionary = game.duel
	if duel.crippled:
		var alongside: Array = [{"type": "board_hunter"}, {"type": "leave_hunter"}]
		for who in Bar.choosable(game):
			alongside.append({"type": "bring", "who": who})
		return alongside
	var out: Array = targets(game).map(func(i): return {"type": "jump", "cell": i})
	if duel.dist == 0:
		out.append({"type": "hold"})
	out.append({"type": "yield"})
	if duel.has("open") and duel.turn == 0:      # passengers aboard: the Captain may still take the ship under
		out.append({"type": "go_down"})
	return out


# A hunter, with people aboard who mustn't see the drive used: it's met in the open unless the Captain says otherwise (aboard.gd).
static func in_the_open(game) -> void:
	start(game)
	game.duel["open"] = 1
	game.voyage["surfaced"] = 1      # once it's dealt with, the ship may go under for the rest of the way, as after any duel
	game.events[-1]["open"] = 1


static func go_down(game) -> String:
	if not game.duel.has("open") or game.duel.turn != 0:
		return "it's too late to go under"
	game.duel = {}
	game.voyage.erase("surfaced")
	load("res://core/dive.gd").start(game)
	return ""


static func jump(game, cell: Variant) -> String:
	if game.duel.is_empty() or game.duel.crippled or not cell is int or not cell in targets(game):
		return "the ship can't jump there"
	if Peril.strain(game):
		return ""
	var to: Array = pos_of(game, cell)
	var open: Array = distances(game)      # as read before the ship moves
	game.duel.face = facing(game.duel.you, to)
	game.duel.you = to
	_resolve(game, open)
	return ""


# The ship stays where it is and listens: the hunter jumps, and its next jump is known in full.
static func hold(game) -> String:
	if game.duel.is_empty() or game.duel.crippled or game.duel.dist > 0:
		return "the ship can't hold now"
	_resolve(game, distances(game))
	if not game.duel.is_empty() and not game.duel.crippled:
		var open: Array = distances(game)
		game.duel.dist = open[game.rng.between("events", 0, open.size() - 1)]
	return ""


static func _resolve(game, open: Array) -> void:
	var duel: Dictionary = game.duel
	var rules: Dictionary = game.data.rules.duel
	if game.rng.between("events", 1, 100) <= rules.skill - Gifts.skill_less(game) + (game.data.scanner.patrol_skill_more if Scanner.patrolled(game) else 0):      # it guesses well: catch the ship if it can, else keep out of reach
		var caught := func(n): return side(_add(duel.it, duel.heading, n), duel.you, duel.face) != ""     # it comes out on us
		var ours := func(n): return side(duel.you, _add(duel.it, duel.heading, n), duel.heading) != ""    # we are on it
		var catching: Array = open.filter(func(n): return caught.call(n) and not ours.call(n))
		var safe: Array = open.filter(func(n): return not ours.call(n))
		open = catching if not catching.is_empty() else (safe if not safe.is_empty() else open)
	var n: int = open[game.rng.between("events", 0, open.size() - 1)]
	duel.it = _add(duel.it, duel.heading, n)
	duel.its_face = duel.heading.duplicate()
	duel.turn += 1
	var ours: String = side(duel.you, duel.it, duel.its_face)       # where the ship came out, against the hunter
	var theirs: String = side(duel.it, duel.you, duel.face)
	if ours != "" and theirs == "":
		if ours == "front" and not Scanner.patrolled(game):          # a patrol is shielded: it is disabled, not destroyed
			game.events.append({"kind": "duel_destroyed"})
			game.change_morale(1)
			if Scanner.lawful(game):
				var pay: int = game.data.scanner.marque_bounty
				game.cash += pay - Career.repay(game, pay)
				game.events.append({"kind": "marque_bounty", "amount": pay})
			game.duel = {}
		else:
			duel.crippled = 1
			game.events.append({"kind": "duel_crippled"})
			if game.data.rules.board_fight > 0:
				Bar.muster(game)
		return
	if theirs != "" and ours == "":
		if theirs == "front" and Peril.swallow(game):
			return
		var raiders: bool = game.voyage.has("raider") and Scanner.raiders_board(game)
		if raiders or game.data.rules.raid_fight > 0 and game.roll() <= Peril.by_setting(game).board_on:      # they come across to finish it
			if raiders:
				game.events.append({"kind": "raiders_board"})
			_boarded_by(game)
			return
		game.events.append({"kind": "duel_lost"})
		lose(game)
		return
	if duel.turn >= rules.turns:
		if Peril.live(game) and game.data.rules.raid_fight > 0 and game.rng.between("events", 1, 100) <= Peril.by_setting(game).alongside:      # dodged for too long: it has come alongside
			game.events.append({"kind": "duel_alongside"})
			_boarded_by(game)
			return
		game.events.append({"kind": "duel_broke_off"})
		Money.pay(game, game.data.rules.dive.costly_repairs)
		game.duel = {}
		return
	game.events.append({"kind": "duel_miss"})
	var view: int = game.data.rules.duel.view           # it keeps up: it never falls off the scope
	duel.it = [clampi(duel.it[0], duel.you[0] - view, duel.you[0] + view), clampi(duel.it[1], duel.you[1] - view, duel.you[1] + view)]
	_plan(game)


# The enemy's crew come across, and everyone aboard fights for the ship.
static func _boarded_by(game) -> void:
	game.duel = {}
	Fight.start(game, "home", Bar.companions(game).slice(0, 4), 3 + game.rng.between("events", 0, 2) - (1 if Upgrades.has(game, "strong_hatches") else 0), "raid")


static func board(game) -> String:
	if game.duel.is_empty() or not game.duel.crippled:
		return "there is no ship to board"
	var rules: Dictionary = game.data.rules.duel
	var prey: String = game.duel.get("prey", "")
	if prey != "":
		game.voyage["prey"] = prey
	if game.data.rules.board_fight > 0 and game.roll() <= game.data.rules.board_fight:
		game.duel = {}
		Fight.start(game, "wardroom", Bar.party(game), 3 + game.rng.between("events", 0, 1), "prize")
		return ""
	var won: bool = game.roll() >= rules.board_roll
	if won and prey != "":
		game.duel = {}
		game.voyage.erase("prey")
		_prey_taken(game, prey)
		return ""
	if won:
		game.cash += rules.loot - Career.repay(game, rules.loot)
	else:
		Money.pay(game, Peril.wound_cost(game))
		game.change_morale(-1)
	game.events.append({"kind": "duel_boarded", "won": won, "amount": rules.loot if won else Peril.wound_cost(game)})
	game.duel = {}
	return ""


static func leave(game) -> String:
	if game.duel.is_empty() or not game.duel.crippled:
		return "there's nothing to leave behind"
	game.change_morale(1)
	game.events.append({"kind": "duel_left"})
	game.duel = {}
	return ""


# What a fight aboard settles: the prize taken, or the raiders beaten off; lost, it costs what it always did.
static func after(game, e: Dictionary) -> void:
	Bar.after(game, e, false)
	if not game.ending.is_empty():
		return
	if e.why == "prize":
		var prey: String = game.voyage.get("prey", "")
		game.voyage.erase("prey")
		if e.result == "won" and prey != "":
			_prey_taken(game, prey)
		elif e.result == "won":
			game.cash += game.data.rules.duel.loot - Career.repay(game, game.data.rules.duel.loot)
			game.events.append({"kind": "duel_boarded", "won": true, "amount": game.data.rules.duel.loot})
		else:
			game.events.append({"kind": "prize_lost"})
	elif e.result == "won" and game.voyage.has("raider"):      # the raiders who came aboard are beaten, and what they brought is kept
		var spoil: int = game.data.scanner.raiders_spoil
		game.cash += spoil - Career.repay(game, spoil)
		game.change_morale(1)
		game.events.append({"kind": "raiders_beaten", "amount": spoil})
	elif e.result == "won":
		game.change_morale(1)
		game.events.append({"kind": "raid_beaten_off"})
	else:
		game.events.append({"kind": "duel_lost"})
		lose(game)


static func _prey_event(game, prey: String) -> Dictionary:
	var got: Dictionary = Scanner.prize(game, prey)
	got["kind"] = "prey_boarded"
	return got


static func _prey_taken(game, prey: String) -> void:
	game.events.append(_prey_event(game, prey))
	Orders.taken(game)


# Declining the fight costs what losing it costs.
static func give_up(game) -> String:
	if game.duel.is_empty() or game.duel.crippled:
		return "there is no duel to decline"
	lose(game)
	return ""


# The hunter has the better of it: money, days and spirit, and the ship comes out somewhere else with something broken.
static func lose(game) -> void:
	game.duel = {}
	var rules: Dictionary = game.data.rules.dive
	Money.pay(game, rules.found_cost + rules.found_days * (Money.wage(game) + Money.fuel(game, game.port)))
	game.change_morale(-1)
	if game.voyage.has("raider"):
		Scanner.rob(game)
	game.voyage.arrive += rules.found_days * game.WATCHES_PER_DAY
	game.voyage.erase("surfaced")
	game.voyage["beaten"] = 1                # beaten and thrown off course: no going back under
	var to: String = game.voyage.to
	var places: Array = game.data.systems[game.data.system_of(to)].ports.filter(func(p): return p != to and p != game.port)
	if not places.is_empty():
		game.voyage.to = places[game.rng.between("events", 0, places.size() - 1)]
		game.events.append({"kind": "thrown", "to": game.voyage.to, "meant": to})
	var sound: Array = game.data.faults.keys().filter(func(id): return game.data.faults[id].wear == 0 and not game.faults[id].broken and not game.faults[id].patched)
	if not sound.is_empty():
		Faults.start(game, sound[game.rng.between("events", 0, sound.size() - 1)])
