# The jump duel (docs/plan-g20-hunters-and-duel.md, H2): turn-based, no weapons. Both ships jump at once on a small grid.
# Come out just ahead of the other ship and it is thrown into subspace; just behind, and its drive fails.
# The array reads which way the hunter will jump, not how far (1 or 2 squares); holding still reads that too.
extends RefCounted

const Money = preload("money.gd")
const Faults = preload("faults.gd")
const DIRS := [[1, 0], [0, 1], [-1, 0], [0, -1]]


static func start(game) -> void:
	var size: int = game.data.rules.duel.size
	var row: int = game.rng.between("events", 1, size - 2)
	game.duel = {"turn": 0, "you": [0, row], "face": [1, 0], "it": [size - 2, game.rng.between("events", 1, size - 2)], "its_face": [-1, 0], "heading": [-1, 0], "dist": 0, "crippled": 0}
	_plan(game)
	game.events.append({"kind": "duel"})


static func inside(data, cell: Array) -> bool:
	return cell[0] >= 0 and cell[1] >= 0 and cell[0] < data.rules.duel.size and cell[1] < data.rules.duel.size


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
	return [1, 2].filter(func(n): return inside(game.data, _add(duel.it, duel.heading, n)))


# The squares the Captain may jump to: within range, on the grid, not the one the ship is in.
static func targets(game) -> Array:
	var size: int = game.data.rules.duel.size
	var you: Array = game.duel.you
	return range(size * size).filter(func(i):
		var far: int = absi(i % size - you[0]) + absi(i / size - you[1])
		return far > 0 and far <= game.data.rules.duel.range)


# The hunter picks its heading for the turn, mostly toward the ship.
static func _plan(game) -> void:
	var duel: Dictionary = game.duel
	var open: Array = DIRS.filter(func(d): return inside(game.data, _add(duel.it, d, 1)))
	var toward: Array = open.filter(func(d): return (duel.you[0] - duel.it[0]) * d[0] + (duel.you[1] - duel.it[1]) * d[1] > 0)
	var pool: Array = toward if not toward.is_empty() and game.rng.between("events", 1, 100) <= 60 else open
	duel.heading = pool[game.rng.between("events", 0, pool.size() - 1)].duplicate()
	duel.dist = 0


static func moves(game) -> Array:
	var duel: Dictionary = game.duel
	if duel.crippled:
		return [{"type": "board_hunter"}, {"type": "leave_hunter"}]
	var out: Array = targets(game).map(func(i): return {"type": "jump", "cell": i})
	if duel.dist == 0:
		out.append({"type": "hold"})
	out.append({"type": "yield"})
	return out


static func jump(game, cell: Variant) -> String:
	if game.duel.is_empty() or game.duel.crippled or not cell is int or not cell in targets(game):
		return "the ship cannot jump there"
	var size: int = game.data.rules.duel.size
	var to: Array = [cell % size, cell / size]
	var move: Array = [to[0] - game.duel.you[0], to[1] - game.duel.you[1]]
	game.duel.face = [signi(move[0]), 0] if absi(move[0]) >= absi(move[1]) else [0, signi(move[1])]
	game.duel.you = to
	_resolve(game)
	return ""


# The ship stays where it is and listens: the hunter jumps, and its next jump is known in full.
static func hold(game) -> String:
	if game.duel.is_empty() or game.duel.crippled or game.duel.dist > 0:
		return "the ship cannot hold now"
	_resolve(game)
	if not game.duel.is_empty() and not game.duel.crippled:
		var open: Array = distances(game)
		game.duel.dist = open[game.rng.between("events", 0, open.size() - 1)]
	return ""


static func _resolve(game) -> void:
	var duel: Dictionary = game.duel
	var rules: Dictionary = game.data.rules.duel
	var open: Array = distances(game)
	if game.rng.between("events", 1, 100) <= rules.skill:      # it guesses well: catch the ship if it can, else keep out of reach
		var catching: Array = open.filter(func(n): return side(duel.you, _add(duel.it, duel.heading, n), duel.heading) != "")
		var safe: Array = open.filter(func(n): return side(_add(duel.it, duel.heading, n), duel.you, duel.face) == "" and side(duel.you, _add(duel.it, duel.heading, n), duel.heading) == "")
		open = catching if not catching.is_empty() else (safe if not safe.is_empty() else open)
	var n: int = open[game.rng.between("events", 0, open.size() - 1)]
	duel.it = _add(duel.it, duel.heading, n)
	duel.its_face = duel.heading.duplicate()
	duel.turn += 1
	var ours: String = side(duel.you, duel.it, duel.its_face)       # where the ship came out, against the hunter
	var theirs: String = side(duel.it, duel.you, duel.face)
	if ours != "" and theirs == "":
		if ours == "front":
			game.events.append({"kind": "duel_thrown_them"})
			game.change_morale(1)
			game.duel = {}
		else:
			duel.crippled = 1
			game.events.append({"kind": "duel_crippled"})
		return
	if theirs != "" and ours == "":
		game.events.append({"kind": "duel_lost"})
		lose(game)
		return
	if duel.turn >= rules.turns:
		game.events.append({"kind": "duel_broke_off"})
		Money.pay(game, game.data.rules.dive.costly_repairs)
		game.duel = {}
		return
	game.events.append({"kind": "duel_miss"})
	_plan(game)


static func board(game) -> String:
	if game.duel.is_empty() or not game.duel.crippled:
		return "there is no ship to board"
	var rules: Dictionary = game.data.rules.duel
	var won: bool = game.roll() >= rules.board_roll
	if won:
		game.cash += rules.loot
	else:
		Money.pay(game, game.data.rules.wound_cost)
		game.change_morale(-1)
	game.events.append({"kind": "duel_boarded", "won": won, "amount": rules.loot if won else game.data.rules.wound_cost})
	game.duel = {}
	return ""


static func leave(game) -> String:
	if game.duel.is_empty() or not game.duel.crippled:
		return "there is nothing to leave behind"
	game.change_morale(1)
	game.events.append({"kind": "duel_left"})
	game.duel = {}
	return ""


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
	game.voyage.arrive += rules.found_days * game.WATCHES_PER_DAY
	var to: String = game.voyage.to
	var places: Array = game.data.systems[game.data.system_of(to)].ports.filter(func(p): return p != to and p != game.port)
	if not places.is_empty():
		game.voyage.to = places[game.rng.between("events", 0, places.size() - 1)]
		game.events.append({"kind": "thrown", "to": game.voyage.to, "meant": to})
	var sound: Array = game.data.faults.keys().filter(func(id): return game.data.faults[id].wear == 0 and not game.faults[id].broken and not game.faults[id].patched)
	if not sound.is_empty():
		Faults.start(game, sound[game.rng.between("events", 0, sound.size() - 1)])
