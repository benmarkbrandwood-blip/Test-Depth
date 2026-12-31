# Getting ready for a fight the Captain starts (docs/plan-g82-getting-ready.md): which moves can lead to blades, how many will be
# waiting, and who goes. Reading only, but for `bring`. The move itself carries the choice: {"type": ..., "with": [ids]}.
extends RefCounted

const Bar = preload("bar.gd")
const Fight = preload("fight.gd")
const Peril = preload("peril.gd")
const Bounty = preload("bounty.gd")
const Passenger = preload("passenger.gd")


# {least, most, sure, map, why} for a move that starts a fight, or may; {} for any other.
static func facing(game, action: Dictionary) -> Dictionary:
	var may: bool = game.data.rules.board_fight > 0
	match action.get("type"):
		"take_host":
			if action.get("way", "") is String and Passenger.can_take(game, action.get("way", "")):
				return _told(Passenger.guards_for(game, action.way, action.get("with", []).size() if action.get("with") is Array else 0), 0, true, "home", "host")
		"seize":
			if Bounty.can_confront(game):
				return _told(1 + Bounty.entry(game, game.warrant.id).with, 0, true, Bar.room(game), "warrant")
		"board_hunter":
			if may and game.duel.get("crippled", 0) == 1:
				return _told(3, 1, false, "wardroom", "prize")
		"decide":
			if may and Bar.mustering(game) and game.deciding.has("step") and game.data.jobs[game.job.id].has("boarding"):
				var options: Array = load("res://core/jobs.gd").scene(game).options
				var i: Variant = action.get("option")
				if i is int and i >= 0 and i < options.size() and not options[i].get("abort", false):
					return _told(game.data.jobs[game.job.id].boarding.get("crew", 3), 0, false, "hold", "boarding")
		"after_do":
			var After = load("res://core/after.gd")
			var c: Dictionary = _choice(After.scene(game), action)
			if c.get("start", "") == "fight":
				return _told(c.foes, 0, true, "home" if After.finishing(game) else "bar", "after")
		"after_work":
			var Work = load("res://core/work.gd")
			if Work.on(game) and Work.here(game) >= 0 and Work.here(game) < Work.stage(game).size():
				var c: Dictionary = _choice(Work.stage(game)[Work.here(game)], action)
				if c.get("start", "") == "fight":
					return _told(c.foes, 0, true, c.get("map", "bar"), "after")
	return {}


static func _choice(scene: Dictionary, action: Dictionary) -> Dictionary:
	var all: Array = scene.get("choices", [])
	var i: Variant = action.get("choice")
	return all[i] if i is int and i >= 0 and i < all.size() else {}


static func _told(least: int, more: int, sure: bool, map: String, why: String) -> Dictionary:
	return {"least": least, "most": least + more, "sure": sure, "map": map, "why": why}


# Those who go if the Captain says nothing: whoever was picked last here, else the usual two.
static func usual(game) -> Array:
	var with: Array = Bar.party(game)
	return (with if not with.is_empty() else Bar.usual(game)).slice(0, Bar.limit(game))


# The Captain's choice, from the move itself. "" if they can all go.
static func bring(game, action: Dictionary) -> String:
	var with: Variant = action.get("with")
	if facing(game, action).is_empty() or not with is Array or with.size() > Bar.limit(game) or with.any(func(who): return not who is String or not who in Bar.companions(game)):
		return "they can't all come"
	var going := {}
	for who in with:
		going[who] = 1
	game.visit["with"] = going
	return ""


# How the two sides stand, by what each can take: 100 is even.
static func odds(game, with: Array, facing_: Dictionary) -> int:
	var ours: int = Fight.strength(game, "captain")
	for who in with:
		ours += Fight.strength(game, who)
	return 100 * ours / maxi(1, facing_.most * Fight.foe_strength(game, facing_.why))
