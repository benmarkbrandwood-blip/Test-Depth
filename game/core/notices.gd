# Which contracts a bar puts in front of the Captain. Lines of work the Captain follows are always shown; the others
# take turns, one at a time, by place and by the few days, so a bar never reads as a wall of work.
extends RefCounted

const Bounty = preload("bounty.gd")
const Tracking = preload("tracking.gd")

const CAREER := {"": "bounty", "snatch": "kidnap", "mark": "assassin", "trace": "tracking"}
const TURN_DAYS := 3


# Followed: taken up with Command, or a job of the kind has ever been taken on.
static func follows(game, which: String) -> bool:
	if game.career.get("id", "") == CAREER[which]:
		return true
	if which == "trace":
		return not game.trace.is_empty() or game.data.tracking.traces.any(func(t): return game.served.has(t.id))
	var held: Array = [game.warrant.get("id", ""), game.prisoner.get("id", "")]
	return game.data.bounty.warrants.any(func(w): return Bounty.kind(w) == which and (w.id in held or game.served.has(w.id)))


static func shows(game, which: String) -> bool:
	if follows(game, which) or {"trace": "trace_paid", "": "prisoner_taken"}.get(which, "-") in load("res://core/moons.gd").wants(game):      # what a Moon asks for is never held back
		return true
	var waiting: Array = CAREER.keys().filter(func(k): return not follows(game, k) and not (Tracking.listing(game) if k == "trace" else Bounty.listing(game, k)).is_empty())
	var turn: int = game.day() / TURN_DAYS + game.data.ports.keys().find(game.port)
	return not waiting.is_empty() and which == waiting[turn % waiting.size()]
