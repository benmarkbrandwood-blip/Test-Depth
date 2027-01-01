# Who in Haldmark Command has been moving the war plans (docs/plan-g90-command-and-the-rigs.md, spoilers). Once Brandt has Ledger's
# calendar, six people's orders are laid beside its marked days: three of them land on one every time. They are left where they are, so
# that nothing behind them knows it has been read, until Warden has its proof. Then the ship holds the note in one room, and they are let go.
# Brandt is never on the list, and nothing here says what Brandt is.
extends RefCounted

const Matters = preload("matters.gd")
const Moons = preload("moons.gd")


static func cfg(game) -> Dictionary:
	return game.data.comms.command


# The marked days of this year on the calendar, and each of the six with four orders: {"marked": [], "people": [[[from, to], ...], ...]}.
static func plan(game) -> Dictionary:
	var marked: Array = []
	var day := 20
	while marked.size() < cfg(game).marked:
		day += 7 + Matters.roll(game, "command:day:%d" % marked.size(), 0) % 9
		marked.append(day)
	var who: Array = hosts(game)
	var near := 0
	var people: Array = []
	for p in cfg(game).people.size():
		var moved: Array = []
		var hits: int = 4
		if not p in who:          # by luck alone: one or two of the four, and for one of them three
			hits = 3 if near == 0 else 1 + Matters.roll(game, "command:hits:%d" % p, 0) % 2
			near = 1
		var miss: int = Matters.roll(game, "command:miss:%d" % p, 0) % 4
		for n in 4:
			var to: int = marked[(Matters.roll(game, "command:to:%d" % p, 0) + n * 2 + p) % marked.size()]
			if (n + miss) % 4 >= hits:
				to += 2 + Matters.roll(game, "command:off:%d:%d" % [p, n], 0) % 4
			var from: int = to - 5 - Matters.roll(game, "command:from:%d:%d" % [p, n], 0) % 9
			moved.append([from - 1 if from in marked else from, to])      # marked days are at least seven apart
		people.append(moved)
	return {"marked": marked, "people": people}


# Which three of the six: dealt afresh in each game.
static func hosts(game) -> Array:
	var order: Array = range(cfg(game).people.size())
	var drawn := {}
	for p in order:
		drawn[p] = Matters.roll(game, "command:host:%d" % p, 0) * 10 + p
	order.sort_custom(func(a, b): return drawn[a] < drawn[b])
	var out: Array = order.slice(0, 3)
	out.sort()
	return out


static func open(game) -> bool:
	return "ledger" in game.moons.get("sent", []) and not game.moons.get("chord", {}).has("freed") and game.ending.is_empty()


static func can_name(game) -> bool:
	return open(game) and not game.moons.has("named") and Moons._docked(game) and game.deciding.is_empty() and game.expedition.is_empty()


static func name_them(game, who: Variant) -> String:
	if not can_name(game) or not good(who, game.data):
		return "Brandt is asking for three names"
	var sorted: Array = who.duplicate()
	sorted.sort()
	game.moons["named"] = sorted
	game.events.append({"kind": "command_named", "who": sorted.duplicate()})
	return ""


# Named, left alone, and now the proof is in: all three can be brought into one room.
static func waiting(game) -> bool:
	return open(game) and game.moons.has("named") and not game.moons.has("cleared") and "warden" in game.moons.get("sent", [])


static func can_clear(game) -> bool:
	return waiting(game) and game.port in cfg(game).at and Moons._docked(game) and game.deciding.is_empty() and game.expedition.is_empty()


static func clear(game) -> String:
	if not can_clear(game):
		return "there's nobody to meet here"
	var real: Array = hosts(game)
	var right: int = game.moons.named.filter(func(p): return p in real).size()
	game.moons["cleared"] = right
	game.lay_up(1)
	game.events.append({"kind": "command_cleared", "n": right})
	if right == real.size():
		game.change_standing({"haldmark": 1})
		game.change_morale(1)
	else:                     # whoever was missed has time to send one more order
		game.moons["back"] = game.day()
	return ""


static func good(who: Variant, data) -> bool:
	return who is Array and who.size() == 3 and who.all(func(p): return p is int and p >= 0 and p < data.comms.command.people.size()) and who[0] != who[1] and who[1] != who[2] and who[0] != who[2]


# Every way to name three, for a player that only reads the list of actions.
static func moves(game) -> Array:
	if can_clear(game):
		return [{"type": "clear_command"}]
	var out: Array = []
	if can_name(game):
		var n: int = cfg(game).people.size()
		for a in n:
			for b in range(a + 1, n):
				for c in range(b + 1, n):
					out.append({"type": "name_hosts", "who": [a, b, c]})
	return out
