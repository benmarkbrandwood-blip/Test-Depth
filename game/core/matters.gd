# Crew matters (docs/plan-g39-crew.md, to-do T5): small troubles among the crew that the Captain can settle. They begin by chance,
# fester if left, and a quiet word or a firm one settles them. State: game.matters = {open: {post: {kind, day, tried}}, calm: {post: until_day}, seen: day}.
# Dice are a pure function of the seed and the day, so no random stream moves.
extends RefCounted

const Rng = preload("rng.gd")
const Losses = preload("losses.gd")


static func roll(game, salt: String, day: int) -> int:
	return Rng._fnv1a("%d:matter:%s:%d" % [game.game_seed, salt, day]) % 100 + 1


# Reading never writes: legal_actions and the screens call these.
static func open_of(game) -> Dictionary:
	return game.matters.get("open", {})


static func calm_of(game) -> Dictionary:
	return game.matters.get("calm", {})


static func _writable(game, key: String) -> Dictionary:
	if not game.matters.has(key):
		game.matters[key] = {}
	return game.matters[key]


static func aboard(game) -> Array:
	return game.data.crew.keys().filter(func(post): return Losses.holder(game, post) != "")


static func kind_of(game, id: String) -> Dictionary:
	for k in game.data.matters.kinds:
		if k.id == id:
			return k
	return game.data.matters.kinds[0]


static func settle(game) -> void:
	var day: int = game.day()
	var cfg: Dictionary = game.data.matters
	if not game.matters.has("seen"):
		game.matters["seen"] = day
		return
	var last: int = game.matters.seen
	if day <= last:
		return
	var open: Dictionary = _writable(game, "open")
	for post in open.keys():                       # a post that has changed hands has no matter left
		if Losses.holder(game, post) == "":
			open.erase(post)
	for d in range(maxi(last + 1, day - 8), day + 1):
		for post in open.keys():
			if (d - open[post].day) % cfg.fester_every == 0 and d > open[post].day:
				game.change_morale(-1)
				game.events.append({"kind": "matter_festers", "post": post})
		if open.size() < cfg.max_open and roll(game, "new", d) <= cfg.daily_percent:
			var calm: Dictionary = _writable(game, "calm")
			var posts: Array = aboard(game).filter(func(p): return not open.has(p) and calm.get(p, 0) < d)
			if not posts.is_empty():
				var post: String = posts[roll(game, "who", d) * posts.size() / 101]
				var kind: Dictionary = cfg.kinds[roll(game, "kind", d) * cfg.kinds.size() / 101]
				open[post] = {"kind": kind.id, "day": d, "tried": 0}
				game.events.append({"kind": "matter_begun", "post": post, "matter": kind.id})
	game.matters["seen"] = day


static func moves(game) -> Array:
	var out: Array = []
	if game.at != "" or not game.ending.is_empty():
		return out
	var open: Dictionary = open_of(game)
	var calm: Dictionary = calm_of(game)
	for post in aboard(game):
		if open.has(post):
			if open[post].tried != game.day():
				out.append({"type": "talk", "post": post, "how": "gentle"})
				out.append({"type": "talk", "post": post, "how": "firm"})
		elif calm.get(post, 0) < game.day():
			out.append({"type": "calm_word", "post": post})
	return out


static func talk(game, post: Variant, how: Variant) -> String:
	var open: Dictionary = open_of(game)
	if not post is String or not open.has(post) or not how in ["gentle", "firm"]:
		return "there is nothing to settle there"
	if open[post].tried == game.day():
		return "you have tried today; give it a day"
	var cfg: Dictionary = game.data.matters
	var ok: bool = roll(game, "talk:%s:%s:%d" % [post, how, open[post].day], game.day()) <= cfg[how + "_percent"]
	var kind: Dictionary = kind_of(game, open[post].kind)
	if ok:
		open.erase(post)
		game.change_morale(1)
		game.events.append({"kind": "matter_settled", "post": post, "matter": kind.id, "how": how})
	else:
		open[post].tried = game.day()
		if how == "firm":
			game.change_trust(post, -1)
		game.events.append({"kind": "matter_failed", "post": post, "matter": kind.id, "how": how})
	return ""


static func calm_word(game, post: Variant) -> String:
	if not post is String or not post in aboard(game) or open_of(game).has(post) or calm_of(game).get(post, 0) >= game.day():
		return "no need for that now"
	_writable(game, "calm")[post] = game.day() + game.data.matters.calm_days
	game.events.append({"kind": "matter_calmed", "post": post})
	return ""


static func kind_of_data(data, id: String) -> Dictionary:
	for k in data.matters.kinds:
		if k.id == id:
			return k
	return data.matters.kinds[0]
