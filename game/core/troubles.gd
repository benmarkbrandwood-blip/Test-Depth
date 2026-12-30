# Trouble aboard while the ship runs silent (docs/plan-g56-trouble-aboard.md): a warp bomb may start a fire, an electrical
# fault, an air leak or a ringing in the drive; very low morale can start a fight in the crew. One at a time, kept in
# game.dive.trouble as numbers only (a save keeps the dive's values as numbers): {"k": which kind, "age", "a", "b": the two who fight}. Sending someone to it takes the turn. The spy case is not touched.
# Every roll is keyed, so the game's random streams are not drawn from and old seeds do not shift.
extends RefCounted

const Losses = preload("losses.gd")
const Matters = preload("matters.gd")
const Money = preload("money.gd")


static func cfg(game) -> Dictionary:
	return game.data.peril.troubles


# A hunter dive only: not a drone wait, not a hold at a chord world.
static func possible(game) -> bool:
	return not game.dive.is_empty() and not game.dive.has("drone") and not game.dive.has("window") and not game.dive.has("after")


static func _stored(game) -> Dictionary:
	var t = game.dive.get("trouble", {})
	return t if t is Dictionary else {}


# The trouble as {"id", "age", "pair": [posts]}, or {} (a copy: change it through the functions here).
static func open(game) -> Dictionary:
	var t: Dictionary = _stored(game)
	if t.is_empty():
		return {}
	var crew: Array = game.data.crew.keys()
	var pair: Array = [] if int(t.a) < 0 else [crew[int(t.a)], crew[int(t.b)]]
	return {"id": cfg(game).kinds.keys()[int(t.k)], "age": int(t.age), "pair": pair}


static func is_open(game) -> bool:
	return not _stored(game).is_empty()


static func kind(game) -> Dictionary:
	return cfg(game).kinds[open(game).id]


static func _roll(game, salt: String) -> int:
	var again: int = game.matters.get("again", 0)          # a loaded save doesn't bring the same troubles (Peril.fresh_roll)
	return Matters.roll(game, "trouble:%s:%d%s" % [salt, game.dive.get("turn", 0), "" if again == 0 else ":%d" % again], game.day())


# The crew aboard, as posts.
static func aboard(game) -> Array:
	return game.data.crew.keys().filter(func(p): return Losses.holder(game, p) != "")


# Posts that may be sent now: those aboard, except the two who are fighting.
static func sendable(game) -> Array:
	if not is_open(game):
		return []
	var pair: Array = open(game).get("pair", [])
	return aboard(game).filter(func(p): return not p in pair)


static func best(game) -> Array:
	return kind(game).best if is_open(game) else []


# A trouble that can be heard: left alone during a sweep, it brings the hunter closer (Dive._distance).
static func noisy(game) -> bool:
	return is_open(game) and open(game).id in cfg(game).noisy


# What an open trouble adds to a turn: Vector2i(search, heat) for a turn that is, or is not, a sweep. It grows from the third turn open.
static func bite(game, swept: bool) -> Vector2i:
	if not is_open(game):
		return Vector2i.ZERO
	var b: Dictionary = kind(game).bite
	if b.sweep_only and not swept:
		return Vector2i.ZERO
	var more: int = 1 if open(game).age >= cfg(game).worse_at else 0
	return Vector2i(b.search + (more if b.search > 0 else 0), b.heat + (more if b.heat > 0 else 0))


# Whether a post would fix it now (the roll is keyed on the turn, so the screen and the order agree).
static func fixes(game, post: String) -> bool:
	if post in best(game):
		return true
	var percent: int = kind(game).get("other_percent", cfg(game).other_percent)
	return _roll(game, "fix:" + post) <= percent


static func start(game, id: String, pair := []) -> void:
	var crew: Array = game.data.crew.keys()
	game.dive["trouble"] = {"k": cfg(game).kinds.keys().find(id), "age": 0, "a": crew.find(pair[0]) if not pair.is_empty() else -1, "b": crew.find(pair[1]) if not pair.is_empty() else -1}
	game.events.append({"kind": "trouble_started", "trouble": id, "pair": pair})


# A warp bomb fell and the hole holds: it may have started something aboard.
static func after_bomb(game) -> void:
	if not possible(game) or is_open(game):
		return
	if _roll(game, "start") > cfg(game).start_percent:
		return
	var ids: Array = cfg(game).kinds.keys().filter(func(k): return cfg(game).kinds[k].bomb and not (k == "harmonics" and "steady_drive" in game.matters.get("upgrades", [])))      # dampers keep the drive quiet
	start(game, ids[_roll(game, "which") % ids.size()])


# The end of a turn: a fight can break out when morale is as low as it goes.
static func after_turn(game) -> void:
	if not possible(game) or is_open(game) or game.morale > cfg(game).fight_morale or game.dive.has("fought"):
		return         # at most one fight in a dive
	var who: Array = aboard(game)
	if who.size() < 3 or _roll(game, "fight") > cfg(game).fight_percent:
		return          # three aboard at least: two to fight and one to part them
	var a: int = _roll(game, "a") % who.size()
	var b: int = (a + 1 + _roll(game, "b") % (who.size() - 1)) % who.size()
	game.dive["fought"] = 1
	start(game, "fight", [who[a], who[b]])


# Extra holes a bomb makes while the drive rings.
static func bomb_extra(game) -> int:
	return kind(game).get("bomb_hole", 0) if is_open(game) else 0


# Someone is sent. Settles it or not; the caller makes the turn pass. Returns "" or why not.
static func send(game, post: Variant) -> String:
	if not is_open(game):
		return "there's nothing wrong aboard"
	if not post is String or not post in sendable(game):
		return "nobody like that can be sent"
	var t: Dictionary = open(game)
	if fixes(game, post):
		game.events.append({"kind": "trouble_fixed", "trouble": t.id, "post": post, "who": Losses.holder(game, post)})
		game.dive.erase("trouble")
	else:
		game.events.append({"kind": "trouble_failed", "trouble": t.id, "post": post, "who": Losses.holder(game, post)})
	return ""


# A turn passed with the trouble left (or not mended): it grows older.
static func age(game) -> void:
	if not is_open(game):
		return
	var t: Dictionary = _stored(game)
	t["age"] = int(t.age) + 1
	if t.age == cfg(game).worse_at:
		game.events.append({"kind": "trouble_worse", "trouble": open(game).id})


# The dive is over (or the player turns to hunt) with something still wrong: what it cost.
static func settle(game) -> void:
	if not is_open(game):
		return
	var t: Dictionary = open(game)
	var cost: Dictionary = kind(game).neglect
	var hurt: bool = t.age >= cfg(game).neglect_after
	game.dive.erase("trouble")
	if not hurt:
		return
	game.events.append({"kind": "trouble_neglected", "trouble": t.id, "cash": cost.cash, "morale": cost.morale})
	if cost.cash > 0:
		Money.pay(game, cost.cash)
	if cost.morale != 0:
		game.change_morale(cost.morale)
