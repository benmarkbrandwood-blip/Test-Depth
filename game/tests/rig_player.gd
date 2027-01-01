# How a careful crew works rock or gas (core/rigs.gd): used by the tests and by the player bot.
extends RefCounted

const Rigs = preload("res://core/rigs.gd")


# The best choice that can't break anything; else take the strain off; else go home.
static func pick(game) -> Dictionary:
	var legal: Array = Rigs.moves(game)
	var limit: int = game.data.rigs.limit
	var best := ""
	for way in ["easy", "full", "deep"]:
		if legal.has({"type": "rig", "do": way}) and game.matters.rig.strain + Rigs.strain_of(game, way)[1] < limit:
			best = way
	if Rigs.sign_of(game) == 2 and legal.has({"type": "rig", "do": "ease"}) and game.matters.rig.turn < game.data.rigs.turns - 1:
		best = "ease"
	if best == "":
		best = "ease" if legal.has({"type": "rig", "do": "ease"}) and game.matters.rig.turn < game.data.rigs.turns - 1 else "back"
	return {"type": "rig", "do": best}
