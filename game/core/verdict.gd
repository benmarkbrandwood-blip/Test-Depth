# Accusing, the spy leaving, replacements and the end of the story.
extends RefCounted

const Strength = preload("strength.gd")
const Money = preload("money.gd")


# The first day on which charges can be brought: every watch the case covers is then past,
# so nothing it holds can happen after someone is confined or has left.
static func first_day(game) -> int:
	return game.case.schedule[game.case.crew[0]].size() / game.WATCHES_PER_DAY + 1


# Who the player's notes are strong enough to accuse now.
static func accusable(game) -> Array:
	if game.day() < first_day(game) or game.verdict != "" or not game.held.is_empty() or not game.deciding.is_empty():
		return []
	return game.data.crew.keys().filter(func(p): return not p in game.gone and not p in game.accused and Strength.level(game.notes, p) >= 2)


static func accuse(game, person: Variant) -> String:
	if not person in accusable(game):
		return "you can't make that charge stick"
	game.accused.append(person)
	game.held = {"person": person, "level": Strength.level(game.notes, person)}
	game.events.append({"kind": "accused", "person": person, "brig": game.pods.has("brig")})
	return ""


# The last call (2026-12-24): when the time is up and the spy has not been named, the Captain is asked once, and may name
# anyone aboard, strong case or not. A right name removes the spy; a wrong one costs what a wrong charge costs, and then
# the spy leaves. The verdict reads "asked" while the question stands and "told" once it is answered.
static func asking(game) -> bool:
	return game.verdict == "asked" and game.ending.is_empty()


static func nameable(game) -> Array:
	return game.data.crew.keys().filter(func(p): return not p in game.gone and not p in game.accused)


static func name_spy(game, person: Variant) -> String:
	if not asking(game) or not person in nameable(game):
		return "there is no one to name now"
	game.accused.append(person)
	game.held = {"person": person, "level": Strength.level(game.notes, person)}
	game.verdict = "told"
	game.events.append({"kind": "accused", "person": person, "brig": game.pods.has("brig")})
	return ""


static func name_none(game) -> String:
	if not asking(game):
		return "there's nothing to answer"
	game.verdict = "told"
	game.events.append({"kind": "named_no_one"})
	return ""


static func hire(game, candidate: Variant) -> String:
	if game.vacancy == "" or not game.data.replacements[game.vacancy].candidates.any(func(c): return c.id == candidate):
		return "no such person is looking for that post"
	game.hired[game.vacancy] = candidate
	game.events.append({"kind": "hired", "post": game.vacancy, "candidate": candidate})
	game.vacancy = ""
	return ""


static func _leave(game, person: String) -> void:
	game.gone.append(person)
	game.vacancy = person


# The story is over, for the reason given: the ship is lost, or the Captain is. Anything under way stops.
static func close(game, outcome: String) -> void:
	if not game.ending.is_empty():
		return
	Money.cover(game)
	var owed := 0
	for debt in game.debts.values():
		owed += debt.owed
	game.ending = {"outcome": outcome, "spy": game.case.spy, "day": game.day(), "reason": game.data.spy_case.crew[game.case.spy].reason,
		"wrong": game.wrong.duplicate(), "hired": game.hired.duplicate(), "cash": game.cash + Money.savings(game), "owed": owed, "morale": game.morale}
	game.deciding = {}
	game.fight = {}
	game.duel = {}
	game.hunt = {}
	game.expedition = {}
	game.events.append({"kind": "ended", "outcome": outcome})


# Run after every action. Only here is the truth about the spy consulted.
static func settle(game) -> void:
	var rules: Dictionary = game.data.rules
	if not game.ending.is_empty() or not game.chapter.is_empty() or not (game.voyage.is_empty() or (game.voyage.to == game.port and game.voyage.get("from", "") != "wreck")):
		return                      # nobody can be put off the ship at sea
	var spy: String = game.case.spy
	if not game.held.is_empty() and game.vacancy == "":
		var person: String = game.held.person
		if person == spy:
			game.verdict = "exposed" if game.held.level >= 3 else "removed"
			_leave(game, person)
			game.events.append({"kind": "handed_over", "person": person})
		else:
			game.wrong.append(person)
			game.change_morale(-1)
			for other in game.trust:
				game.change_trust(other, -1)
			if game.rng.between("events", 1, 100) <= rules.wrong_leaves_percent:
				_leave(game, person)
				game.events.append({"kind": "left", "person": person})
			else:
				game.events.append({"kind": "released", "person": person})
		game.held = {}
	if game.vacancy == "" and game.held.is_empty() and not spy in game.gone and game.day() > game.deadline and game.verdict == "":
		game.verdict = "asked"            # one last chance to name them before they go
		game.events.append({"kind": "last_call"})
		return
	if game.vacancy == "" and game.held.is_empty() and not spy in game.gone and game.day() > game.deadline and game.verdict == "told":
		# The spy slips ashore and reports the ship: no post to fill, the story is over.
		game.verdict = "arrested"
		game.gone.append(spy)
		game.events.append({"kind": "fled", "person": spy})
	if game.vacancy == "" and spy in game.gone:
		var owed := 0
		for debt in game.debts.values():
			owed += debt.owed
		var told := {"outcome": game.verdict, "spy": spy, "day": game.day(), "reason": game.data.spy_case.crew[spy].reason,
			"wrong": game.wrong.duplicate(), "hired": game.hired.duplicate(), "cash": game.cash + Money.savings(game), "owed": owed, "morale": game.morale}
		if game.verdict == "arrested":
			game.ending = told
			game.events.append({"kind": "ended"})
		else:
			game.chapter = told
			game.events.append({"kind": "chapter"})
