# Hunting back in subspace (docs/plan-g20-hunters-and-duel.md, H3). The quarry is not seen: a sweep fixes it but may be
# noticed, listening tells only its heading. It moves one square a turn and may turn. Surfacing right in front of it
# destroys it, right behind it disables it; anything else, and it becomes a jump duel from where both ships are.
extends RefCounted

const Peril = preload("peril.gd")
const Gifts = preload("gifts.gd")
const Duel = preload("duel.gd")
const Dive = preload("dive.gd")
const Troubles = preload("troubles.gd")
const Tracking = preload("tracking.gd")
const Scanner = preload("scanner.gd")
const Money = preload("money.gd")
const Bar = preload("bar.gd")
const Career = preload("career.gd")
const Orders = preload("orders.gd")


# Listening (docs/plan-g26-tracking.md): the same hunt, but the aim is to stay close and unheard until enough is taken down.
static func quiet(game) -> bool:
	return game.hunt.has("quiet")


static func shadow(game) -> void:
	var x: int = game.rng.between("events", 2, 3) * (1 if game.rng.between("events", 0, 1) == 1 else -1)
	var it: Array = [x, game.rng.between("events", -1, 1)]
	var heading: Array = Duel.DIRS[game.rng.between("events", 0, 3)].duplicate()
	game.hunt = {"turn": 0, "you": [0, 0], "it": it, "heading": heading, "seen": it.duplicate(), "seen_turn": 0, "way": heading.duplicate(), "alert": 0, "quiet": 1, "got": 0, "heat": 0, "trail": {}}


# A night's listening for Part 2 (work.gd) is over: it is told how it went.
static func _listened(game, ok: bool) -> bool:
	if not game.hunt.has("after"):
		return false
	game.hunt = {}
	load("res://core/work.gd").tried(game, ok)
	return true


static func near(game) -> bool:
	return absi(game.hunt.you[0] - game.hunt.it[0]) + absi(game.hunt.you[1] - game.hunt.it[1]) <= game.data.tracking.reach


# A hunt can be begun from a hunter's dive on a journey (not a drone wait or a station trip).
static func offered(game) -> bool:
	return not game.dive.is_empty() and not game.dive.has("drone") and game.voyage.has("to") and not game.voyage.has("station")


# A ship found on the scanner is stalked: the same hunt, but it knows nothing of the ship, never fights back, and losing it costs nothing.
static func stalk(game) -> String:
	if not Scanner.can_stalk(game):
		return "there's nothing to stalk"
	var c: Dictionary = Scanner.contact(game)
	var named: bool = game.voyage.has("contact_named")
	load("res://core/aboard.gd").saw(game)
	Scanner._clear(game)
	game.voyage.erase("named")
	if named:
		game.voyage["named"] = 1
	if c.kind == "distress":
		return Scanner.answer(game)
	var x: int = game.rng.between("events", 2, 4) * (1 if game.rng.between("events", 0, 1) == 1 else -1)
	var it: Array = [x, game.rng.between("events", -3, 3)]
	var heading: Array = Duel.DIRS[game.rng.between("events", 0, 3)].duplicate()
	game.hunt = {"turn": 0, "you": [0, 0], "it": it, "heading": heading, "seen": it.duplicate(), "seen_turn": 0, "way": heading.duplicate(), "alert": 0, "heat": 0, "trail": {}, "prey": c.kind}
	game.events.append({"kind": "stalk_begin", "ship": c.kind})
	return ""


static func prey(game) -> bool:
	return game.hunt.has("prey")


static func _lose_prey(game) -> void:
	game.hunt = {}
	game.voyage.erase("named")
	game.events.append({"kind": "contact_lost"})


static func start(game) -> String:
	if not offered(game):
		return "there is no hunter to turn on"
	var heat: int = game.dive.heat
	var trail: Dictionary = game.dive.get("trail", {}).duplicate()
	Troubles.settle(game)               # turning to hunt is no way out of what is wrong aboard
	game.dive = {}
	game.voyage.erase("dark")
	game.voyage["surfaced"] = 1         # once it's dealt with, the ship may go back under (Jobs.go_under)
	var x: int = game.rng.between("events", 2, 4) * (1 if game.rng.between("events", 0, 1) == 1 else -1)
	var it: Array = [x, game.rng.between("events", -3, 3)]
	var heading: Array = Duel.DIRS[game.rng.between("events", 0, 3)].duplicate()
	game.hunt = {"turn": 0, "you": [0, 0], "it": it, "heading": heading, "seen": it.duplicate(), "seen_turn": 0, "way": heading.duplicate(), "alert": 0, "heat": heat, "trail": trail}
	game.events.append({"kind": "hunt"})
	return ""


static func moves(game) -> Array:
	var out: Array = [{"type": "sweep"}, {"type": "listen"}]
	for i in 4:
		out.append({"type": "creep", "way": i})
	for i in ([] if quiet(game) else targets(game) + [here(game)]):
		out.append({"type": "surface", "cell": i})
	out.append({"type": "break_off"})
	return out


# The scope is the duel's: centred on the ship, the same numbering of squares.
static func pos_of(game, index: int) -> Array:
	var view: int = game.data.rules.duel.view
	var wide: int = Duel.width(game.data)
	return [game.hunt.you[0] + index % wide - view, game.hunt.you[1] + index / wide - view]


static func targets(game) -> Array:
	var view: int = game.data.rules.duel.view
	var wide: int = Duel.width(game.data)
	return range(wide * wide).filter(func(i):
		var far: int = absi(i % wide - view) + absi(i / wide - view)
		return far > 0 and far <= game.data.rules.duel.range)


# The scope's middle square: surfacing where the ship already lies.
static func here(game) -> int:
	var view: int = game.data.rules.duel.view
	return view * Duel.width(game.data) + view


# Where the quarry should be when the ship next comes out, going by the last fix and the last heading heard.
static func estimate(game) -> Array:
	var hunt: Dictionary = game.hunt
	var n: int = hunt.turn - hunt.seen_turn + 1
	return [hunt.seen[0] + hunt.way[0] * n, hunt.seen[1] + hunt.way[1] * n]


# What surfacing there would do if the estimate is right: "destroy", "disable" or "".
static func outlook(game, index: int) -> String:
	var side: String = Duel.side(pos_of(game, index), estimate(game), game.hunt.way)
	return {"front": "destroy", "behind": "disable"}.get(side, "")


static func _within(game, at: Array) -> Array:
	var view: int = game.data.rules.duel.view
	var you: Array = game.hunt.you
	return [clampi(at[0], you[0] - view, you[0] + view), clampi(at[1], you[1] - view, you[1] + view)]


# The quarry's square of movement, after the ship's.
static func _step(game) -> void:
	var hunt: Dictionary = game.hunt
	hunt.turn += 1
	if game.rng.between("events", 1, 100) <= game.data.rules.hunt.turns_aside:
		hunt.heading = Duel.DIRS[game.rng.between("events", 0, 3)].duplicate()
	var next: Array = [hunt.it[0] + hunt.heading[0], hunt.it[1] + hunt.heading[1]]
	if _within(game, next) != next:                  # it does not leave the array's reach
		hunt.heading = [-hunt.heading[0], -hunt.heading[1]]
		next = [hunt.it[0] + hunt.heading[0], hunt.it[1] + hunt.heading[1]]
	hunt.it = _within(game, next)


# The ship keeps warming while it hunts; a sweep costs the most. Too hot, and it has to come up.
static func _warm(game, by: int) -> void:
	game.hunt["heat"] = game.hunt.get("heat", 0) + by
	Dive._record(game.hunt, game.hunt.heat)


static func _after(game) -> void:
	if game.hunt.is_empty():
		return
	if prey(game):
		if game.hunt.get("heat", 0) >= Gifts.heat_max(game) or game.hunt.turn >= game.data.rules.hunt.turns:
			_lose_prey(game)
		return
	if game.hunt.get("heat", 0) >= Gifts.heat_max(game) and not (quiet(game) and near(game) and game.hunt.got + 1 >= game.data.tracking.need):
		if _listened(game, false):
			return
		if quiet(game):
			game.hunt = {}
			game.events.append({"kind": "slipped_away"})
		else:
			game.events.append({"kind": "hunt_hot"})
			_fight(game, game.hunt.you, [1, 0])
		return
	if quiet(game):
		if near(game):
			game.hunt.got += 1
			game.events.append({"kind": "overheard", "got": game.hunt.got, "need": game.data.tracking.need})
		if game.hunt.got >= game.data.tracking.need:
			if _listened(game, true):
				return
			game.hunt = {}
			Tracking.heard(game)
		elif game.hunt.turn >= game.data.rules.hunt.turns:
			if _listened(game, false):
				return
			game.hunt = {}
			game.events.append({"kind": "slipped_away"})
		return
	if game.hunt.turn >= game.data.rules.hunt.turns:
		game.events.append({"kind": "hunt_lost"})
		Money.pay(game, game.data.rules.dive.costly_repairs)
		game.hunt = {}


static func sweep(game) -> String:
	if game.hunt.is_empty():
		return "there's nothing to sweep for"
	_step(game)
	_warm(game, 2)
	var hunt: Dictionary = game.hunt
	hunt.seen = hunt.it.duplicate()
	hunt.seen_turn = hunt.turn
	hunt.way = hunt.heading.duplicate()
	hunt.alert += 1
	if hunt.alert >= game.data.rules.hunt.alert_max:
		if prey(game):
			_lose_prey(game)
			return ""
		if _listened(game, false):
			return ""
		if quiet(game):
			game.hunt = {}
			Tracking.spotted(game)
			return ""
		game.events.append({"kind": "hunt_noticed"})
		_fight(game, hunt.you, [1, 0])
		return ""
	game.events.append({"kind": "hunt_fix"})
	_after(game)
	return ""


static func listen(game) -> String:
	if game.hunt.is_empty():
		return "there's nothing to listen for"
	_step(game)
	_warm(game, 1)
	game.hunt.way = game.hunt.heading.duplicate()
	game.events.append({"kind": "hunt_heard"})
	_after(game)
	return ""


static func creep(game, way: Variant) -> String:
	if game.hunt.is_empty() or not way is int or way < 0 or way > 3:
		return "the ship can't creep that way"
	var dir: Array = Duel.DIRS[way]
	game.hunt.you = [game.hunt.you[0] + dir[0], game.hunt.you[1] + dir[1]]
	_step(game)
	_warm(game, 1)
	game.hunt.it = _within(game, game.hunt.it)
	game.events.append({"kind": "hunt_crept"})
	_after(game)
	return ""


static func surface(game, cell: Variant) -> String:
	if game.hunt.is_empty() or quiet(game) or not cell is int or not cell in targets(game) and cell != here(game):
		return "the ship can't surface there"
	if Peril.strain(game):
		return ""
	var to: Array = pos_of(game, cell)
	var face: Array = Duel.facing(game.hunt.you, to if to != game.hunt.you else estimate(game))
	if face == [0, 0]:
		face = [1, 0]
	_step(game)
	var side: String = Duel.side(to, game.hunt.it, game.hunt.heading)     # it never saw us coming
	if side == "front":
		if prey(game):
			game.events.append({"kind": "prey_destroyed", "ship": game.hunt.prey})
			game.change_morale(-1)
			if Scanner.lawful(game):          # the letter pays for it all the same
				var pay: int = game.data.scanner.marque_bounty
				game.cash += pay - Career.repay(game, pay)
				game.events.append({"kind": "marque_bounty", "amount": pay})
			Orders.destroyed(game)
		else:
			game.events.append({"kind": "duel_destroyed"})
			game.change_morale(1)
		game.hunt = {}
		return ""
	if side == "behind":
		game.duel = {"turn": 0, "you": to, "face": face, "it": game.hunt.it, "its_face": game.hunt.heading, "heading": game.hunt.heading, "dist": 0, "crippled": 1}
		if prey(game):
			game.duel["prey"] = game.hunt.prey
			Bar.muster(game)                  # somebody goes across with the Captain, unless told otherwise
		game.events.append({"kind": "duel_crippled"})
		game.hunt = {}
		return ""
	if prey(game):
		_lose_prey(game)
		return ""
	game.events.append({"kind": "hunt_missed"})
	_fight(game, to, face)
	return ""


static func break_off(game) -> String:
	if game.hunt.is_empty():
		return "there is no hunt to break off"
	if prey(game):
		_lose_prey(game)
		return ""
	if _listened(game, false):
		return ""
	if quiet(game):
		game.hunt = {}
		game.events.append({"kind": "slipped_away"})
		return ""
	game.events.append({"kind": "hunt_lost"})
	Money.pay(game, game.data.rules.dive.costly_repairs)
	game.hunt = {}
	return ""


static func _fight(game, you: Array, face: Array) -> void:
	var view: int = game.data.rules.duel.view           # on the scope as seen from where the ship now is
	var it: Array = [clampi(game.hunt.it[0], you[0] - view, you[0] + view), clampi(game.hunt.it[1], you[1] - view, you[1] + view)]
	game.duel = {"turn": 0, "you": you.duplicate(), "face": face.duplicate(), "it": it, "its_face": game.hunt.heading.duplicate(), "heading": game.hunt.heading.duplicate(), "dist": 0, "crippled": 0}
	game.hunt = {}
	Duel.engage(game)
