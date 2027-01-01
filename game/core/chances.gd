# What a trip throws up (docs/plan-g62-luck-and-balance.md): now and then the ship drops out of warp and the Captain must choose
# between losing time and taking a risk, and now and then something goes right. Both depend on the setting and on how the ship is kept.
# The numbers and words are in data/chances.json. Chosen by the game's own number and the watch, so the dice stream is untouched.
extends RefCounted

const Rng = preload("rng.gd")
const Money = preload("money.gd")
const Career = preload("career.gd")
const Faults = preload("faults.gd")
const Market = preload("market.gd")


static func cfg(game) -> Dictionary:
	return game.data.chances


# How often things go wrong or right, out of a hundred, by the two figures on the settings page.
static func by_setting(game) -> Dictionary:
	var out := {}
	for key in cfg(game).base:
		out[key] = cfg(game).base[key] * (game.difficulty.luck if key == "luck" else game.difficulty.trouble) / 100
	return out


# On leaving: is something waiting on the way? Never on a trip that already has a hunter, a prize or a station on it.
static func plan(game) -> void:
	var c: Dictionary = cfg(game)
	var v: Dictionary = game.voyage
	if c.on != 1 or game.day() < c.from_day or v.has("station") or v.has("dark") or ["hunter", "deep", "board", "mail"].any(func(k): return v.has(k)):
		return
	var by: Dictionary = by_setting(game)
	var snag: int = by.snag + (c.unkept if not Faults.broken_ids(game).is_empty() else 0)
	snag = maxi(2, snag - c.per_part * mini(6, game.matters.get("upgrades", []).size()))      # a ship with good parts in it stops less often
	var roll: int = Rng._fnv1a("%d:lane:%d" % [game.game_seed, game.watch]) % 100
	var when: int = game.watch + maxi(1, (v.arrive - game.watch) / 2)
	if when >= v.arrive:
		return
	if roll < snag:
		v["snag"] = when
	elif roll < snag + by.luck:
		v["luck"] = when


static func _pick(game, list: Array) -> Dictionary:
	return list[Rng._fnv1a("%d:which:%d" % [game.game_seed, game.watch]) % list.size()]


static func open(game) -> bool:
	return game.matters.has("snag")


static func now(game) -> Dictionary:
	return cfg(game).snags.filter(func(s): return s.id == game.matters.snag)[0]


# The ship has dropped out of warp: nothing else can be done until the Captain has chosen.
static func meet(game) -> void:
	var s: Dictionary = _pick(game, cfg(game).snags)
	game.matters["snag"] = s.id
	game.events.append({"kind": "snag", "snag": s.id})


static func moves() -> Array:
	return [{"type": "snag", "how": "mend"}, {"type": "snag", "how": "push"}]


# What the delay costs in wages, besides anything the repair itself costs.
static func price(game, part: Dictionary) -> int:
	return part.get("cost", 0) + Money.wage(game) * part.get("watches", 0) / game.WATCHES_PER_DAY


static func choose(game, how: Variant) -> String:
	if not open(game):
		return "the ship is running well"
	if not how in ["mend", "push"]:
		return "there's no such choice"
	var s: Dictionary = now(game)
	var part: Dictionary = s[how]
	game.matters.erase("snag")
	var well: bool = how == "mend" or part.need <= 0 or game.roll() >= part.need
	var result := "mended" if how == "mend" else ("good" if well else "bad")
	if how == "push" and well and part.need > 0:
		part = {}
	var cost: int = price(game, part)
	game.voyage.arrive += part.get("watches", 0)
	if part.get("morale", 0) != 0:
		game.change_morale(part.morale)
	game.events.append({"kind": "snag_over", "snag": s.id, "result": result, "watches": part.get("watches", 0), "cost": cost})
	if cost > 0:
		Money.pay(game, cost)
	elif cost < 0:
		game.cash -= cost
	return ""


# Something goes right.
static func lucky(game) -> void:
	var l: Dictionary = _pick(game, cfg(game).luck)
	var sooner: int = mini(l.get("watches", 0), game.voyage.arrive - game.watch - 1)
	if l.has("watches") and sooner <= 0:
		l = cfg(game).luck.filter(func(x): return x.has("morale"))[0]
	game.voyage.arrive -= maxi(0, sooner)
	game.cash += l.get("cash", 0)
	if l.has("morale"):
		game.change_morale(l.morale)
	game.events.append({"kind": "luck", "luck": l.id, "cash": l.get("cash", 0)})


# ---- Another crew at a relic site ----

static func rivals(game) -> bool:
	var c: Dictionary = cfg(game)
	return c.on == 1 and Rng._fnv1a("%d:rivals:%s:%d" % [game.game_seed, game.port, game.day()]) % 100 < by_setting(game).rivals


static func face(game, how: Variant) -> String:
	if not game.expedition.has("rivals"):
		return "there's nobody else here"
	if how == "share":
		game.expedition.erase("rivals")
		game.expedition.left = mini(game.expedition.left, 1)
		game.events.append({"kind": "rivals_over", "result": "shared"})
		return ""
	if how != "fight":
		return "there's no such choice"
	load("res://core/fight.gd").start(game, "site", load("res://core/bar.gd").companions(game).slice(0, 3), cfg(game).rivals.foes, "rivals")
	return ""


static func after(game, e: Dictionary) -> void:
	load("res://core/bar.gd").after(game, e, false)
	if not game.ending.is_empty():
		return
	game.expedition.erase("rivals")
	if e.result != "won":
		game.expedition = {}
	game.events.append({"kind": "rivals_over", "result": "won" if e.result == "won" else "lost"})


# ---- Dig sickness: relic sites only. A medical bay deals with it; without one the crew are laid up, and in no state to fight ----

static func sicken(game, kind: String) -> void:
	var c: Dictionary = cfg(game)
	if c.on != 1 or kind != "relic" or Rng._fnv1a("%d:dig:%s:%d" % [game.game_seed, game.port, game.day()]) % 100 >= by_setting(game).sickness:
		return
	var treated: bool = game.pods.has("medibay")
	game.events.append({"kind": "dig_sickness", "treated": treated})
	if not treated:
		load("res://core/peril.gd").state(game)["hurt_day"] = game.day() + c.sickness.days
		game.lay_up(c.sickness.days)
