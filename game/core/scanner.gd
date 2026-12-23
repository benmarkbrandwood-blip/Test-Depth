# The long-range scanner (docs/plan-g36-scanner.md): on a journey the ship can scan for other ships' wakes. Mostly it finds
# nothing. A rolled contact can be stalked with the hunt. Rolls are a pure function of the game and the watch, so no random
# stream moves.
extends RefCounted

const Rng = preload("rng.gd")
const World = preload("world.gd")


static func roll(game, salt: String) -> int:
	return Rng._fnv1a("%d:scan:%s:%d:%d:%d" % [game.game_seed, salt, game.voyage.get("left", 0), game.watch, game.voyage.get("scans", 0)]) % 100 + 1


static func can_scan(game) -> bool:
	var v: Dictionary = game.voyage
	return not v.is_empty() and v.has("to") and v.has("left") and not v.has("station") and v.get("from", "") != "wreck" and game.dive.is_empty() and game.hunt.is_empty() \
		and game.duel.is_empty() and game.fight.is_empty() and game.expedition.is_empty() and game.at == "" and game.deciding.is_empty() and game.vacancy == "" \
		and game.ending.is_empty() and v.get("scans", 0) < game.data.scanner.max_scans and v.arrive - game.watch > game.data.scanner.cost


static func contact(game) -> Dictionary:
	var v: Dictionary = game.voyage
	if v.get("contact_kind", "") == "" or game.watch > v.get("contact_until", -1):
		return {}
	return {"kind": v.contact_kind, "until": v.contact_until, "bearing": v.get("contact_bearing", 0)}


static func _clear(game) -> void:
	for key in ["contact_kind", "contact_until", "contact_bearing", "picket"]:
		game.voyage.erase(key)


static func can_stalk(game) -> bool:
	return not contact(game).is_empty() and game.dive.is_empty() and game.hunt.is_empty() and game.duel.is_empty() and game.fight.is_empty() and game.deciding.is_empty()


static func blockaded(game) -> bool:
	return World.cordon(game, game.voyage.from, game.voyage.to) or World.cordon(game, game.voyage.to, game.voyage.from)


# The result of a scan, after its watches have passed.
static func result(game) -> void:
	var cfg: Dictionary = game.data.scanner
	game.voyage["scans"] = game.voyage.get("scans", 0) + 1
	_clear(game)
	if blockaded(game) and roll(game, "picket") <= cfg.picket_chance:
		game.voyage["picket"] = 1
		game.events.append({"kind": "scan_picket"})
		return
	if not blockaded(game) and roll(game, "ship") <= cfg.ship_chance:
		var pick: int = roll(game, "kind") - 1
		var kind: Dictionary = cfg.kinds[0]
		var run := 0
		for k in cfg.kinds:
			run += k.weight
			if pick < run:
				kind = k
				break
		if roll(game, "lost") <= cfg.lost_at_once:
			game.events.append({"kind": "scan_faint", "ship": kind.id})
			return
		game.voyage["contact_kind"] = kind.id
		game.voyage["contact_until"] = game.watch + cfg.stalk_window
		game.voyage["contact_bearing"] = roll(game, "bearing") * 36 / 10
		game.events.append({"kind": "scan_contact", "ship": kind.id})
		return
	game.events.append({"kind": "scan_empty"})
