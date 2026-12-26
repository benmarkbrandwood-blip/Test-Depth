# The reel shown after the game, at an ending (docs/todo-demon-appearance.md): a figure, glimpsed in ten parts. How many parts
# the player sees depends on how much of the main plot was done by the end; from the sixth part it speaks, a line to a part.
# A win (the seventh release, the wave) adds a last scene, and is shown whole as the game goes on. Never shown in play, and worked out from the game as it stands, so nothing is saved for it.
extends RefCounted

const Chord = preload("chord.gd")
const Moons = preload("moons.gd")


# The parts earned: 0 before the passenger chapter, up to 10.
static func parts(game) -> int:
	var met: Array = game.moons.get("met", [])
	var trials: int = game.data.moons.trials.keys().filter(func(k): return k in met).size()
	var released: int = Chord.released(game).size()
	var steps := [
		not game.passenger.is_empty(),
		game.passenger.has("done"),
		"hollow" in met,
		trials >= 1,
		Chord.begun(game),
		released >= 1,
		released >= 3,
		released >= 5,
		released >= 6,
		Chord.freed(game)]
	var n := 0
	for step in steps:
		if not step:
			break
		n += 1
	return n


static func won(game) -> bool:
	return Chord.freed(game) or (not game.ending.is_empty() and game.ending.outcome in game.data.reel.wins)


# Parts to show, and the win scene after them if there was one.
static func scenes(game) -> int:
	if game.ending.is_empty() and not Chord.freed(game):
		return 0
	return parts(game) + (1 if won(game) else 0)


static func picture(part: int) -> String:
	return "events/reel-%d" % part


# What the figure says in this part, or "".
static func line(game, part: int) -> String:
	return game.data.reel.lines.get(str(part), "")
