# Shift reports (docs/plan-g40-playtest-fixes.md, to-do T3): whoever has the watch tells the Captain how the ship is. Pure reading:
# nothing here writes state, and the one die is a function of the seed and the day, so no random stream moves.
extends RefCounted

const Rng = preload("rng.gd")
const Matters = preload("matters.gd")
const Money = preload("money.gd")


# The post of whoever has this watch, or "" if nobody is aboard.
static func keeper(game) -> String:
	var aboard: Array = Matters.aboard(game)
	if aboard.is_empty():
		return ""
	return aboard[Rng._fnv1a("%d:shift:%d" % [game.game_seed, game.watch]) % aboard.size()]


# What is worth saying: faults and omens, a hint of a trouble not yet reported, the mood, and the money.
static func lines(game) -> Array:
	var cfg: Dictionary = game.data.shifts
	var out: Array = []
	for id in game.data.faults:
		if game.faults[id].broken:
			out.append(game.data.faults[id].text.sign)
	if game.director.get("omen", "") != "":
		out.append(game.data.faults[game.director.omen].text.omen)
	var open: Dictionary = Matters.open_of(game)
	var posts: Array = open.keys()
	posts.sort()
	for post in posts:
		var m: Dictionary = open[post]
		if not m.get("known", true) and m.has("kind") and cfg.hints.has(m.kind) and Matters.roll(game, "shift:" + str(post), game.day()) <= cfg.hint_percent:
			out.append(cfg.hints[m.kind])
	var mood: Array = cfg.morale.high if game.morale >= 4 else (cfg.morale.middle if game.morale == 3 else cfg.morale.low)
	var turn: int = game.day() * 4 + game.watch_of_day()
	out.append(mood[Rng._fnv1a("%d:mood:%d" % [game.game_seed, turn]) % mood.size()])
	if game.cash < Money.wage(game) * 3:
		out.append(cfg.thin)
	return out
