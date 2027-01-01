# People being carried somewhere (docs/plan-g90-command-and-the-rigs.md). The drive that takes the ship into subspace is a secret, so it
# isn't used with them aboard: a hunter that comes is faced in the open. The Captain can order the ship under all the same, or run silent.
# Then they've seen it, and once they're ashore they talk, and for a while hunters come after the ship more often.
extends RefCounted

const Career = preload("career.gd")
const After = preload("after.gd")

const KINDS := ["passage", "witness", "rescue"]


static func guests(game) -> Array:
	var all: Array = [] if game.job.is_empty() else [game.job] + game.matters.get("jobs", [])
	return all.filter(func(j): return game.data.jobs[j.id].type in KINDS)


# Is there a secret to keep from somebody aboard? In Part 2 nobody hunts the ship, and everybody knows.
static func carrying(game) -> bool:
	return not guests(game).is_empty() and not After.on(game)


# The ship goes under, and they're looking out of the window.
static func saw(game) -> void:
	if not carrying(game):
		return
	var fresh: Array = guests(game).filter(func(j): return not j.has("seen"))
	for job in fresh:
		job["seen"] = 1
	if not fresh.is_empty():
		game.events.append({"kind": "guests_saw"})


# They go ashore, one way or another.
static func ashore(game, job: Dictionary) -> void:
	if job.has("seen") and not After.on(game):
		game.matters["talk"] = game.day()
		game.events.append({"kind": "guests_talk", "days": game.data.rules.guests.days})


static func talked(game) -> bool:
	return game.matters.has("talk") and game.day() - game.matters.talk < game.data.rules.guests.days and not After.on(game)


# Does a hunter come this time because of what they said?
static func hunted(game) -> bool:
	return talked(game) and game.rng.between("events", 1, 100) <= game.data.rules.guests.hunters[Career.setting(game)]
