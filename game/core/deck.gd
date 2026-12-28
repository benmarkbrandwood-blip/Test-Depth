# The elimination deck (E9, docs/plan-g48-deck.md): decryption and shadowing as one small puzzle. A deck of good and bad outcome cards
# lies face down; cards are struck out until only good ones (success) or only bad ones (failure) are left. Striking is blind. Studying
# costs a day and removes one bad card; each crew member aboard can remove one more, once. The odds are shown as bands.
extends RefCounted

const Jobs = preload("jobs.gd")
const Money = preload("money.gd")
const Storylets = preload("storylets.gd")


static func active(game) -> bool:
	return game.deciding.has("deck")


# Kept flat in game.deciding (a save holds whole numbers only): good, bad, studied, and used_<post> for each talent spent.
static func state(game) -> Dictionary:
	return game.deciding


# The plain words for the chance now: the share of good cards left.
static func band(game) -> String:
	var d: Dictionary = state(game)
	var share: int = 100 * d.good / maxi(1, d.good + d.bad)
	var words: Array = game.data.storylets.decks.bands
	return words[0] if share < 34 else (words[1] if share < 51 else (words[2] if share < 76 else words[3]))


static func start(game, entry: Dictionary, late: int) -> void:
	game.deciding = {"late": late, "deck": 1, "good": entry.deck.good, "bad": maxi(1, entry.deck.bad + game.job.get("edge", 0)), "studied": 0}
	game.events.append({"kind": "decision", "job": entry.id})


# Posts whose talent can still strike a bad card: filled, not yet used, and (as with every crew choice) only once the spy case is closed.
static func helpers(game) -> Array:
	var kind: String = game.data.jobs[game.job.id].type
	var d: Dictionary = state(game)
	var out: Array = []
	var set: Dictionary = game.data.storylets.decks.kinds[kind]
	for post in set.talents:
		if not d.has("used_" + post) and Storylets.usable(game, {"crew": post}):
			out.append(post)
	for pod in set.get("pods", {}):                # a fitted pod lends its talent too, whoever is aboard
		if game.pods.has(pod) and not d.has("used_" + pod):
			out.append(pod)
	return out


static func moves(game) -> Array:
	var out: Array = [{"type": "strike"}]
	var d: Dictionary = state(game)
	if d.bad > 0:
		if d.studied < game.data.storylets.decks.study_max:
			out.append({"type": "study"})
		for post in helpers(game):
			out.append({"type": "talent", "post": post})
	return out


static func strike(game) -> String:
	if not active(game):
		return "there is no deck"
	var d: Dictionary = state(game)
	var drawn_good: bool = game.rng.between("dice", 1, d.good + d.bad) <= d.good
	if drawn_good:
		d.good -= 1
	else:
		d.bad -= 1
	game.events.append({"kind": "deck_struck", "good": drawn_good})
	_check(game)
	return ""


static func study(game) -> String:
	if not active(game) or state(game).bad <= 0 or state(game).studied >= game.data.storylets.decks.study_max:
		return "there's nothing more to study"
	var d: Dictionary = state(game)
	d.studied += 1
	game.lay_up(1)
	Money.pay(game, Jobs._day_cost(game, game.port))
	d.bad -= 1
	d.late = maxi(0, game.day() + d.studied - game.job.day - Jobs.allowed(game, game.job))      # the day spent is not yet gone, but it is counted against the deadline
	game.events.append({"kind": "deck_studied"})
	_check(game)
	return ""


static func talent(game, post: Variant) -> String:
	if not active(game) or not post is String or not post in helpers(game) or state(game).bad <= 0:
		return "nobody can help with that"
	var d: Dictionary = state(game)
	d["used_" + post] = 1
	d.bad -= 1
	game.events.append({"kind": "deck_talent", "post": post})
	_check(game)
	return ""


# Only good cards left is success; only bad is failure.
static func _check(game) -> void:
	var d: Dictionary = state(game)
	if d.bad > 0 and d.good > 0:
		return
	var entry: Dictionary = game.data.jobs[game.job.id]
	var late: int = game.deciding.late
	var won: bool = d.bad == 0
	if won:
		Jobs._pay(game, Jobs.scaled(entry.pay, game.job.scale), late)
		game.change_standing(entry.deck.standing, true)
	else:
		Money.pay(game, entry.deck.fail_cost)
		game.change_standing(entry.deck.standing_fail, true)
	game.events.append({"kind": "deck_end", "won": won, "job": entry.id, "type": entry.type})
	game.job = {}
	game.deciding = {}
